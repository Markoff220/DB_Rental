CREATE EXTENSION IF NOT EXISTS btree_gist WITH SCHEMA public;
ALTER TABLE rent.listing ADD CONSTRAINT no_overlap
  EXCLUDE USING gist (apartment_id WITH =,
    daterange(published_on, closed_on, '[)') WITH &&);

-- Сначала создаём публикацию, затем в той же транзакции её цену.
ALTER TABLE rent.listing ADD CONSTRAINT initial_price
  FOREIGN KEY (id, published_on) REFERENCES rent.price(listing_id, valid_from)
  DEFERRABLE INITIALLY DEFERRED;

CREATE FUNCTION rent.check_day() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE event_day date;
BEGIN
  CASE TG_TABLE_NAME
    WHEN 'visit' THEN event_day := NEW.viewed_at::date;
    WHEN 'favorite' THEN event_day := NEW.saved_at::date;
    WHEN 'price' THEN event_day := NEW.valid_from;
  END CASE;
  -- Блокировка не даёт закрыть объявление одновременно с записью события.
  PERFORM 1 FROM rent.listing WHERE id = NEW.listing_id
    AND event_day >= published_on AND (closed_on IS NULL OR event_day < closed_on)
    FOR SHARE;
  IF NOT FOUND THEN
    IF NOT EXISTS (SELECT FROM rent.listing WHERE id=NEW.listing_id) THEN
      RAISE foreign_key_violation USING MESSAGE='Unknown listing';
    END IF;
    RAISE check_violation USING MESSAGE='Event outside listing period';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER visit_day BEFORE INSERT OR UPDATE ON rent.visit
  FOR EACH ROW EXECUTE FUNCTION rent.check_day();
CREATE TRIGGER price_day BEFORE INSERT OR UPDATE ON rent.price
  FOR EACH ROW EXECUTE FUNCTION rent.check_day();
CREATE TRIGGER favorite_day BEFORE INSERT OR UPDATE ON rent.favorite
  FOR EACH ROW EXECUTE FUNCTION rent.check_day();

CREATE FUNCTION rent.check_period() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE period daterange := daterange(NEW.published_on, NEW.closed_on, '[)');
BEGIN
  IF EXISTS (SELECT FROM rent.visit WHERE listing_id=NEW.id
             AND NOT (viewed_at::date <@ period))
  OR EXISTS (SELECT FROM rent.favorite WHERE listing_id=NEW.id
             AND NOT (saved_at::date <@ period))
  OR EXISTS (SELECT FROM rent.price WHERE listing_id=NEW.id
             AND NOT (valid_from <@ period)) THEN
    RAISE check_violation USING MESSAGE='Existing event outside new period';
  END IF;
  RETURN NEW;
END $$;
CREATE TRIGGER listing_dates AFTER UPDATE ON rent.listing
  FOR EACH ROW WHEN (OLD.published_on IS DISTINCT FROM NEW.published_on
                     OR OLD.closed_on IS DISTINCT FROM NEW.closed_on)
  EXECUTE FUNCTION rent.check_period();
