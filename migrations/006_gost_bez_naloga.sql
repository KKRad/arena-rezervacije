-- Rezervacija bez stvarnog gostinskog naloga (nema telefon) — samo ime za prikaz, bez vezivanja za korisnika.
ALTER TABLE reservations ADD COLUMN guest_label VARCHAR(160) NULL;
