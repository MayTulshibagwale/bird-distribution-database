USE bird_distribution;
SHOW TABLES;
SELECT user_id, email, role FROM users;


SET GLOBAL event_scheduler = ON;
SHOW VARIABLES LIKE 'event_scheduler';

CREATE USER 'bird_app'@'localhost' IDENTIFIED BY 'CHANGE_ME';  -- choose your own password
GRANT SELECT, INSERT, UPDATE, DELETE ON bird_distribution.* TO 'bird_app'@'localhost';
FLUSH PRIVILEGES;
SHOW GRANTS FOR 'bird_app'@'localhost';
