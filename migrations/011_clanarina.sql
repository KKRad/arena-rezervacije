-- Članarina za djecu (npr. Arena Pomladak): fiksan iznos i trajanje po klubu, NULL = klub nema ovu opciju.
ALTER TABLE clubs ADD COLUMN membership_cents INT NULL;
ALTER TABLE clubs ADD COLUMN membership_days INT NOT NULL DEFAULT 30;
-- Uplata članarine se evidentira kao payments.kind='monthly' (isti kolonski tip kao mjesečna), category='membership' je razlikuje.

CREATE TABLE club_memberships (
  id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  club_id INT NOT NULL,
  amount_cents INT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  payment_id INT NULL,
  status ENUM('active','ended') NOT NULL DEFAULT 'active',
  ended_reason VARCHAR(120) NULL,
  created_by INT NULL,
  created_utc DATETIME NOT NULL,
  KEY (user_id, start_date),
  CONSTRAINT fk_cm_user FOREIGN KEY (user_id) REFERENCES users(id),
  CONSTRAINT fk_cm_club FOREIGN KEY (club_id) REFERENCES clubs(id)
) ENGINE=InnoDB;
