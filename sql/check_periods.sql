SAVEPOINT period_cases;
SET LOCAL search_path = rent, pg_catalog;
-- Две соседние публикации и события на допустимых границах.
INSERT INTO listing VALUES
 (-101,1,1,'2024-01-01','2024-02-01'),
 (-102,1,1,'2024-02-01','2024-03-01');
INSERT INTO price VALUES (-101,'2024-01-01',10000),(-102,'2024-02-01',11000);
INSERT INTO visit VALUES (-101,-101,501,'2024-01-31 23:59:59');
INSERT INTO favorite VALUES (501,-101,'2024-01-01');
SET CONSTRAINTS ALL IMMEDIATE;
DO $$
DECLARE cmd text;
BEGIN
 BEGIN
   INSERT INTO listing VALUES (-103,1,1,'2024-01-15','2024-02-15');
   RAISE EXCEPTION 'Overlapping dates accepted';
 EXCEPTION WHEN exclusion_violation THEN NULL; END;
 BEGIN
   UPDATE listing SET closed_on='2024-02-02' WHERE id=-101;
   RAISE EXCEPTION 'Overlap on update';
 EXCEPTION WHEN exclusion_violation THEN NULL; END;
 FOREACH cmd IN ARRAY ARRAY[
   $q$INSERT INTO price VALUES (-101,'2023-12-31',12000)$q$,
   $q$INSERT INTO visit VALUES (-102,-101,501,'2024-02-01')$q$,
   $q$INSERT INTO favorite VALUES (502,-101,'2024-02-01')$q$,
   $q$UPDATE price SET valid_from='2024-02-01' WHERE listing_id=-101$q$,
   $q$UPDATE visit SET listing_id=-102 WHERE id=-101$q$,
   $q$UPDATE favorite SET saved_at='2023-12-31' WHERE listing_id=-101$q$,
   $q$UPDATE listing SET closed_on='2024-01-31' WHERE id=-101$q$
 ] LOOP
   BEGIN
     EXECUTE cmd;
     RAISE EXCEPTION 'Invalid statement accepted: %', cmd;
   EXCEPTION WHEN check_violation THEN NULL; END;
 END LOOP;
 BEGIN
   DELETE FROM price WHERE listing_id=-101;
   RAISE EXCEPTION 'Initial price removed';
 EXCEPTION WHEN foreign_key_violation THEN NULL; END;
 BEGIN
   INSERT INTO listing VALUES (-104,1,1,'2024-04-01','2024-05-01');
   RAISE EXCEPTION 'Missing initial price';
 EXCEPTION WHEN foreign_key_violation THEN NULL; END;
END $$;
ROLLBACK TO period_cases;
RELEASE SAVEPOINT period_cases;
