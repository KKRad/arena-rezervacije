-- Telegram: svaki korisnik (gost ili osoblje) može jednom povezati svoj Telegram (chat_id) preko bota,
-- poslije čega dobija obavještenja tamo umjesto/pored SMS-a i emaila.
ALTER TABLE users ADD COLUMN telegram_chat_id BIGINT NULL;

CREATE TABLE telegram_link_codes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  code VARCHAR(40) NOT NULL,
  user_id INT NOT NULL,
  created_utc DATETIME NOT NULL,
  expires_utc DATETIME NOT NULL,
  used_utc DATETIME NULL,
  UNIQUE KEY uq_tlc_code (code)
) ENGINE=InnoDB;
