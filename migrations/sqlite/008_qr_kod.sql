-- GENERISANO iz ../008_qr_kod.sql (tools/mysql2sqlite.py) — ne uređivati ručno

ALTER TABLE users ADD COLUMN qr_token VARCHAR(40) NULL;
CREATE UNIQUE INDEX idx_users_qr_token ON users (qr_token);
