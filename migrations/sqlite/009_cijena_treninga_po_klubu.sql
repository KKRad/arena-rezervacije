-- GENERISANO iz ../009_cijena_treninga_po_klubu.sql (tools/mysql2sqlite.py) — ne uređivati ručno

ALTER TABLE clubs ADD COLUMN training_lane_hour_cents INT NULL;
