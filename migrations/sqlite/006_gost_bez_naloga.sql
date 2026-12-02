-- GENERISANO iz ../006_gost_bez_naloga.sql (tools/mysql2sqlite.py) — ne uređivati ručno

ALTER TABLE reservations ADD COLUMN guest_label VARCHAR(160) NULL;
