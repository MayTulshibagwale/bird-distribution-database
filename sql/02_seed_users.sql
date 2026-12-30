-- Demo accounts. The password_hash values are placeholders: have the backend
-- create real hashes (e.g. bcrypt) when you register these users through the app.
USE bird_distribution;
INSERT INTO users (email, password_hash, display_name, role) VALUES
  ('admin@demo.test',  'REPLACE_WITH_HASH', 'Demo Admin',  'admin'),
  ('user1@demo.test',  'REPLACE_WITH_HASH', 'Demo User 1', 'user'),
  ('user2@demo.test',  'REPLACE_WITH_HASH', 'Demo User 2', 'user');
