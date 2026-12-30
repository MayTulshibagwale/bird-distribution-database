-- Test cases for the database rules (Stage 3 validation).
-- HOW TO RUN: keep everything in ONE query tab connected to Local instance MySQL80.
-- Highlight one block at a time and run it with Ctrl+Shift+Enter.
-- Tests 2, 3 and 4 are SUPPOSED to fail. A red error in the Output panel means the rule works.
-- Screenshot the Output panel after each test for the report.

USE bird_distribution;

-- =========================================================
-- TEST 1: a report can have at most 5 images (database trigger)
-- =========================================================

-- 1a. Make a test report (should succeed)
INSERT INTO bird_report (user_id, species_id, entered_name, latitude, longitude, observed_at, description)
SELECT (SELECT user_id FROM users WHERE email = 'user1@demo.test'),
       (SELECT species_id FROM species WHERE common_name = 'Barn Swallow'),
       'Barn Swallow', 33.5779, -101.8552, '2026-11-01 09:00:00', 'TEST: image limit';

SET @rid = (SELECT MAX(report_id) FROM bird_report WHERE description = 'TEST: image limit');

-- 1b. Add 5 images (should succeed)
INSERT INTO bird_image (report_id, file_path, format, file_size_bytes) VALUES
  (@rid, 'test/1.jpg', 'jpg', 1000),
  (@rid, 'test/2.jpg', 'jpg', 1000),
  (@rid, 'test/3.jpg', 'jpg', 1000),
  (@rid, 'test/4.jpg', 'jpg', 1000),
  (@rid, 'test/5.jpg', 'jpg', 1000);

-- 1c. Add a 6th image (should FAIL: "A report can have at most 5 images")
INSERT INTO bird_image (report_id, file_path, format, file_size_bytes)
VALUES (@rid, 'test/6.jpg', 'jpg', 1000);

-- 1d. Confirm only 5 were saved (should show 5)
SELECT COUNT(*) AS images_saved FROM bird_image WHERE report_id = @rid;

-- =========================================================
-- TEST 2: duplicate email is rejected (should FAIL: Duplicate entry)
-- =========================================================
INSERT INTO users (email, password_hash, display_name)
VALUES ('admin@demo.test', 'x', 'Copy Cat');

-- =========================================================
-- TEST 3: bad file type is rejected (should FAIL: Data truncated for column 'format')
-- =========================================================
INSERT INTO bird_image (report_id, file_path, format, file_size_bytes)
VALUES (@rid, 'test/virus.exe', 'exe', 1000);

-- =========================================================
-- TEST 4: impossible coordinates are rejected (should FAIL: Check constraint 'chk_lat')
-- =========================================================
INSERT INTO bird_report (user_id, entered_name, latitude, longitude, observed_at)
VALUES ((SELECT user_id FROM users WHERE email = 'user1@demo.test'),
        'Barn Swallow', 95.0, -101.8552, '2026-11-01 09:00:00');

-- =========================================================
-- TEST 5: misspelled bird name ("Did you mean...?" demo)
-- =========================================================

-- 5a. Save a report with a misspelled name. species_id stays NULL until the name is confirmed.
INSERT INTO bird_report (user_id, species_id, entered_name, latitude, longitude, observed_at, description)
VALUES ((SELECT user_id FROM users WHERE email = 'user2@demo.test'),
        NULL, 'Barn Swalow', 33.5779, -101.8552, '2026-11-01 10:00:00', 'TEST: misspelled name');

-- 5b. Look for names that sound like what the user typed (should suggest Barn Swallow)
SELECT common_name AS did_you_mean
FROM species
WHERE SOUNDEX(common_name) = SOUNDEX('Barn Swalow');

-- =========================================================
-- CLEAN UP: remove the test data (images are deleted along with their report)
-- =========================================================
-- Workbench blocks deletes that do not use a key column; turn that off for this tab only
SET SQL_SAFE_UPDATES = 0;
DELETE FROM bird_report WHERE description LIKE 'TEST:%';

-- Should show 0 unless you loaded sample sightings
SELECT COUNT(*) AS reports_left FROM bird_report;

-- NOTES FOR THE REPORT
-- * A report with a future date is rejected by the APP (the website checks it before saving).
--   The database stores whatever it is given, so this test belongs to the website team.
-- * The chatbot failure test (turn off the key or the internet) is also done in the app.
