DO $$
BEGIN
 IF to_regclass('mart.daily') IS NULL THEN RAISE EXCEPTION 'Missing mart'; END IF;
 IF EXISTS (
   SELECT FROM (SELECT viewed_at::date AS day, listing_id, count(*) AS hits,
                       count(DISTINCT viewer_id) AS viewers
                FROM rent.visit GROUP BY 1,2) v
   FULL JOIN mart.daily f USING (day,listing_id)
   WHERE (v.hits,v.viewers) IS DISTINCT FROM (f.hits,f.viewers)
 ) THEN RAISE EXCEPTION 'Mart differs from events'; END IF;
END $$;
