-- Osoblje (bez menadžerskih ovlaštenja) ne može slobodno otkazati rezervaciju (zaštita od manipulacije stazama).
-- Direktan otkaz ostaje moguć samo za rezervaciju koju je upravo samo napravilo (prvih 10 min).
-- Za sve ostalo šalje zahtjev za otkazivanje koji odobrava/odbija menadžer ili vlasnik.
CREATE TABLE reservation_cancel_requests (
  id INT AUTO_INCREMENT PRIMARY KEY,
  reservation_id INT NOT NULL,
  requested_by INT NOT NULL,
  reason VARCHAR(500) NULL,
  status ENUM('pending','approved','rejected') NOT NULL DEFAULT 'pending',
  created_utc DATETIME NOT NULL,
  decided_by INT NULL,
  decided_utc DATETIME NULL,
  decision_reason VARCHAR(500) NULL
) ENGINE=InnoDB;
