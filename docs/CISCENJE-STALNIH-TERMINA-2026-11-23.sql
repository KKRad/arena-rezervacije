-- Čišćenje stalnih klupskih termina upisanih predaleko unaprijed (greška u kalendaru, 23.11.2026).
-- Uzrok: javni kalendar je za bilo koji traženi datum (npr. 2099-12-31) upisivao pojave stalnih termina do tog datuma.
-- Ispravljeno u kodu (Series::horizon); ovaj skript uklanja samo višak koji je već upisan.
-- Granica: 2027-01-18 = danas + 56 dana (klizni prozor koji koristi i cron). Pojave do te granice se NE diraju.
-- Briše se samo: source='series', aktivna, bez evidentiranog dolaska, nenaplaćena, nakon granice.
--
-- KORAK 1 (samo čitanje) — pokrenuti u phpMyAdmin, pogledati brojke:
SELECT COUNT(*) AS visak_termina, MIN(occurrence_date) AS od, MAX(occurrence_date) AS do_datuma
FROM reservations
WHERE source = 'series' AND occurrence_date > '2027-01-18';

SELECT COUNT(*) AS visak_neobradjenih
FROM reservations
WHERE source = 'series' AND occurrence_date > '2027-01-18'
  AND status = 'active' AND attendance = 'pending' AND processed_utc IS NULL;

SELECT COUNT(*) AS konflikti_visak FROM series_exceptions
WHERE date > '2027-01-18' AND reason = 'Konflikt pri upisu — nema dovoljno slobodnih staza';

SELECT status, COUNT(*) AS obavijesti_konflikt FROM outbox WHERE type = 'series_conflict' GROUP BY status;

-- KORAK 2 (briše) — tek ako su brojke iz koraka 1 očekivane. Sve u jednoj transakciji.
-- START TRANSACTION;
-- CREATE TEMPORARY TABLE ciscenje_ids AS
--   SELECT id FROM reservations
--   WHERE source = 'series' AND occurrence_date > '2027-01-18'
--     AND status = 'active' AND attendance = 'pending' AND processed_utc IS NULL;
-- DELETE FROM lane_slots WHERE reservation_id IN (SELECT id FROM ciscenje_ids);
-- DELETE FROM hour_allocations WHERE reservation_id IN (SELECT id FROM ciscenje_ids);
-- DELETE FROM reservation_lanes WHERE reservation_id IN (SELECT id FROM ciscenje_ids);
-- DELETE FROM reservations WHERE id IN (SELECT id FROM ciscenje_ids);
-- DELETE FROM series_exceptions WHERE date > '2027-01-18' AND reason = 'Konflikt pri upisu — nema dovoljno slobodnih staza';
-- UPDATE recurring_series SET materialized_to = '2027-01-18' WHERE materialized_to > '2027-01-18';
-- DELETE FROM outbox WHERE type = 'series_conflict' AND status IN ('pending', 'not_configured', 'failed');
-- DROP TEMPORARY TABLE ciscenje_ids;
-- COMMIT;
