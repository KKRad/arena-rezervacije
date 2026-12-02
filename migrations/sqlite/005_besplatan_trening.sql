-- GENERISANO iz ../005_besplatan_trening.sql (tools/mysql2sqlite.py) — ne uređivati ručno

ALTER TABLE clubs ADD COLUMN free_training TINYINT NOT NULL DEFAULT 0;
