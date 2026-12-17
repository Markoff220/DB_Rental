SET search_path = rent, pg_catalog;
DO $$
BEGIN
 IF to_regclass('rent.top_day') IS NULL OR to_regclass('rent.cards') IS NULL
    OR to_regclass('rent.changes') IS NULL THEN RAISE EXCEPTION 'Missing reports'; END IF;
 IF (SELECT count(*) FROM top_day) <> 5 OR (SELECT count(*) FROM cards) <> 1715
    OR NOT EXISTS (SELECT FROM cards WHERE saves=0)
    OR NOT EXISTS (SELECT FROM changes WHERE listing_id=4 AND step=3 AND delta=1000)
    OR EXISTS (SELECT FROM changes WHERE step=1 AND delta IS NOT NULL)
 THEN RAISE EXCEPTION 'Unexpected report values'; END IF;
END $$;
