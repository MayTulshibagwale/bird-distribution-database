-- AI Bird Distribution System - MySQL 8.0 schema
-- Built from the Stage 2 class diagram (plus image/AI fields we plan to add).
-- Run:  mysql -u root -p < schema.sql

CREATE DATABASE IF NOT EXISTS bird_distribution
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE bird_distribution;

-- Drop in dependency order so the script can be re-run.
DROP TABLE IF EXISTS audit_log;
DROP TABLE IF EXISTS chat_msg;
DROP TABLE IF EXISTS bird_image;
DROP TABLE IF EXISTS bird_report;
DROP TABLE IF EXISTS migration_record;
DROP TABLE IF EXISTS species;
DROP TABLE IF EXISTS users;

-- User / Administrator (Administrator is a User with role = 'admin')
CREATE TABLE users (
  user_id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  email         VARCHAR(255) NOT NULL UNIQUE,      -- duplicate emails are rejected
  password_hash VARCHAR(255) NOT NULL,             -- never store plain passwords
  display_name  VARCHAR(100) NOT NULL,
  role          ENUM('user','admin') NOT NULL DEFAULT 'user',
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- Species: name validation, bird info page, chatbot context
CREATE TABLE species (
  species_id        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  common_name       VARCHAR(150) NOT NULL UNIQUE,
  scientific_name   VARCHAR(150) NOT NULL UNIQUE,
  family            VARCHAR(100) NULL,
  order_name        VARCHAR(100) NULL,
  range_description TEXT NULL,                     -- "native to" (from Clements checklist)
  behaviors         TEXT NULL,
  features          TEXT NULL,
  migration_pattern TEXT NULL,
  fun_facts         TEXT NULL,
  is_demo_species   BOOLEAN NOT NULL DEFAULT FALSE, -- the 10-15 with full data
  INDEX idx_species_demo (is_demo_species),
  FULLTEXT INDEX ft_species_names (common_name, scientific_name)
) ENGINE=InnoDB;

-- MigrationRecord: one row per species / month / state, feeds the map + compare
CREATE TABLE migration_record (
  record_id  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  species_id INT UNSIGNED NOT NULL,
  month      TINYINT UNSIGNED NOT NULL,
  region     VARCHAR(64) NOT NULL,                 -- US state name
  obs_count  INT UNSIGNED NOT NULL,
  source     VARCHAR(50) NOT NULL DEFAULT 'GBIF',
  CONSTRAINT chk_month CHECK (month BETWEEN 1 AND 12),
  CONSTRAINT fk_mig_species FOREIGN KEY (species_id) REFERENCES species(species_id)
    ON DELETE CASCADE,
  UNIQUE KEY uq_species_month_region (species_id, month, region),
  INDEX idx_mig_month (month)
) ENGINE=InnoDB;

-- BirdReport: what a user submits
CREATE TABLE bird_report (
  report_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id       INT UNSIGNED NOT NULL,
  species_id    INT UNSIGNED NULL,                 -- NULL until the name is confirmed
  entered_name  VARCHAR(150) NOT NULL,             -- exactly what the user typed
  location_text VARCHAR(255) NULL,
  latitude      DECIMAL(9,6) NOT NULL,
  longitude     DECIMAL(9,6) NOT NULL,
  observed_at   DATETIME NOT NULL,                 -- app rejects future dates
  description   TEXT NULL,
  status        ENUM('pending','approved','rejected') NOT NULL DEFAULT 'approved',
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_lat CHECK (latitude BETWEEN -90 AND 90),
  CONSTRAINT chk_lon CHECK (longitude BETWEEN -180 AND 180),
  CONSTRAINT fk_report_user    FOREIGN KEY (user_id)    REFERENCES users(user_id),
  CONSTRAINT fk_report_species FOREIGN KEY (species_id) REFERENCES species(species_id),
  INDEX idx_report_species_time (species_id, observed_at)
) ENGINE=InnoDB;

-- BirdImage: 1..5 per report; AI fields support the image-identification link
CREATE TABLE bird_image (
  image_id             INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  report_id            INT UNSIGNED NOT NULL,
  file_path            VARCHAR(500) NOT NULL,
  format               ENUM('jpg','jpeg','png','webp') NOT NULL,
  file_size_bytes      INT UNSIGNED NOT NULL,
  predicted_species_id INT UNSIGNED NULL,
  confidence           DECIMAL(4,3) NULL,
  CONSTRAINT chk_conf CHECK (confidence IS NULL OR confidence BETWEEN 0 AND 1),
  CONSTRAINT fk_image_report  FOREIGN KEY (report_id) REFERENCES bird_report(report_id)
    ON DELETE CASCADE,                                -- composition: image dies with report
  CONSTRAINT fk_image_predict FOREIGN KEY (predicted_species_id) REFERENCES species(species_id)
) ENGINE=InnoDB;

-- ChatMsg: question + answer, optional image; purged after 30 days
CREATE TABLE chat_msg (
  msg_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id    INT UNSIGNED NOT NULL,
  question   TEXT NOT NULL,
  response   TEXT NULL,
  image_id   INT UNSIGNED NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_chat_user  FOREIGN KEY (user_id)  REFERENCES users(user_id) ON DELETE CASCADE,
  CONSTRAINT fk_chat_image FOREIGN KEY (image_id) REFERENCES bird_image(image_id) ON DELETE SET NULL,
  INDEX idx_chat_created (created_at)
) ENGINE=InnoDB;

-- AuditLog: used by the admin "Review Audit Logs" use case
CREATE TABLE audit_log (
  log_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id    INT UNSIGNED NULL,
  action     VARCHAR(100) NOT NULL,
  target     VARCHAR(255) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_audit_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB;

-- Enforce "at most 5 images per report" (diagram multiplicity 1..5).
-- The "at least 1" side is checked in the app when the report is submitted.
DELIMITER $$
CREATE TRIGGER trg_image_limit BEFORE INSERT ON bird_image
FOR EACH ROW
BEGIN
  IF (SELECT COUNT(*) FROM bird_image WHERE report_id = NEW.report_id) >= 5 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A report can have at most 5 images';
  END IF;
END$$
DELIMITER ;

-- Delete chat messages older than 30 days (needs: SET GLOBAL event_scheduler = ON;)
CREATE EVENT IF NOT EXISTS ev_purge_chat
  ON SCHEDULE EVERY 1 DAY
  DO DELETE FROM chat_msg WHERE created_at < NOW() - INTERVAL 30 DAY;
	