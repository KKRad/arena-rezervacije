-- GENERISANO iz ../010_telegram.sql (tools/mysql2sqlite.py) — ne uređivati ručno

ALTER TABLE users ADD COLUMN telegram_chat_id BIGINT NULL;
CREATE TABLE telegram_link_codes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  code VARCHAR(40) NOT NULL,
  user_id INT NOT NULL,
  created_utc DATETIME NOT NULL,
  expires_utc DATETIME NOT NULL,
  used_utc DATETIME NULL,
  UNIQUE (code)
);
