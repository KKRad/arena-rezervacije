-- Dogovorena cijena treninga po stazi/satu za konkretan klub (npr. KK Zrinski 8 KM) — NULL = koristi opštu cijenu iz cjenovnika.
ALTER TABLE clubs ADD COLUMN training_lane_hour_cents INT NULL;
