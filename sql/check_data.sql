SET search_path = rent, pg_catalog;
DO $$
BEGIN
 IF (SELECT count(*) FROM visit) <> 300000 OR EXISTS (
   SELECT FROM listing l WHERE NOT EXISTS (
     SELECT FROM price p WHERE p.listing_id=l.id AND p.valid_from=l.published_on)
 ) THEN RAISE EXCEPTION 'Missing visits or initial prices'; END IF;
 BEGIN
   INSERT INTO favorite SELECT * FROM favorite LIMIT 1;
   RAISE EXCEPTION 'Duplicate favorite accepted';
 EXCEPTION WHEN unique_violation THEN NULL; END;
 IF EXISTS (SELECT FROM visit v JOIN listing l ON v.listing_id=l.id
            WHERE v.viewed_at::date < l.published_on OR v.viewed_at::date >= l.closed_on)
 THEN RAISE EXCEPTION 'Visit outside publication'; END IF;
 IF EXISTS (SELECT FROM rent.favorite f JOIN rent.listing l ON f.listing_id=l.id
            WHERE f.saved_at::date < l.published_on OR f.saved_at::date >= l.closed_on)
 OR EXISTS (SELECT FROM rent.price p JOIN rent.listing l ON p.listing_id=l.id
            WHERE p.valid_from < l.published_on OR p.valid_from >= l.closed_on)
 THEN RAISE EXCEPTION 'Invalid favorite or price date'; END IF;
END $$;
