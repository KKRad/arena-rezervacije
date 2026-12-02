-- Lični QR kod korisnika (za skener osoblja) — nasumičan token, nije lozinka, može se obnoviti.
ALTER TABLE users ADD COLUMN qr_token VARCHAR(40) NULL;
CREATE UNIQUE INDEX idx_users_qr_token ON users (qr_token);
