-- GENERISANO iz ../011_clanarina.sql (tools/mysql2sqlite.py) — ne uređivati ručno

ALTER TABLE clubs ADD COLUMN membership_cents INT NULL;
ALTER TABLE clubs ADD COLUMN membership_days INT NOT NULL DEFAULT 30;
CREATE TABLE club_memberships (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  user_id INT NOT NULL,
  club_id INT NOT NULL,
  amount_cents INT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  payment_id INT NULL,
  status TEXT NOT NULL DEFAULT 'active',
  ended_reason VARCHAR(120) NULL,
  created_by INT NULL,
  created_utc DATETIME NOT NULL,
  CONSTRAINT fk_cm_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_cm_club FOREIGN KEY (club_id) REFERENCES clubs(id)
);
