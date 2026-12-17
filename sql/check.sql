SET search_path = rent, pg_catalog;
DO $$
BEGIN
 IF (SELECT count(*) FROM pg_tables WHERE schemaname='rent') <> 8 THEN
   RAISE EXCEPTION 'Expected 8 operational tables';
 END IF;
 BEGIN
   INSERT INTO apartment VALUES (-1,1,'test',0,1);
   RAISE EXCEPTION 'Zero area accepted';
 EXCEPTION WHEN check_violation THEN NULL; END;
 BEGIN
   INSERT INTO favorite VALUES (-1,-1,now());
   RAISE EXCEPTION 'Invalid reference accepted';
 EXCEPTION WHEN foreign_key_violation THEN NULL; END;
 BEGIN
   INSERT INTO account VALUES (-1,NULL);
   RAISE EXCEPTION 'Missing email accepted';
 EXCEPTION WHEN not_null_violation THEN NULL; END;
END $$;
