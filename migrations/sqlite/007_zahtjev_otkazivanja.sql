-- GENERISANO iz ../007_zahtjev_otkazivanja.sql (tools/mysql2sqlite.py) — ne uređivati ručno

CREATE TABLE reservation_cancel_requests (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  reservation_id INT NOT NULL,
  requested_by INT NOT NULL,
  reason VARCHAR(500) NULL,
  status TEXT NOT NULL DEFAULT 'pending',
  created_utc DATETIME NOT NULL,
  decided_by INT NULL,
  decided_utc DATETIME NULL,
  decision_reason VARCHAR(500) NULL
);
