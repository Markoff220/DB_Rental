\set ON_ERROR_STOP on
BEGIN;
\ir sql/01_schema.sql
\ir sql/01_periods.sql
\ir sql/check.sql
\ir sql/02_seed.sql
\ir sql/check_data.sql
\ir sql/check_periods.sql
SET CONSTRAINTS ALL IMMEDIATE;
\ir sql/03_queries.sql
\ir sql/check_reports.sql
SELECT * FROM rent.cards ORDER BY id LIMIT 5;
SELECT * FROM rent.changes WHERE listing_id=4 ORDER BY step;
\ir sql/04_plan.sql
\ir sql/05_star.sql
\ir sql/check_star.sql
COMMIT;
