CREATE SCHEMA mart;
SET search_path = mart, pg_catalog;
CREATE TABLE calendar (
    day date PRIMARY KEY,
    month_start date NOT NULL,
    iso_dow smallint NOT NULL CHECK (iso_dow BETWEEN 1 AND 7)
);
CREATE TABLE offer (
    listing_id integer PRIMARY KEY,
    rooms smallint NOT NULL,
    area_m2 numeric(6,2) NOT NULL,
    published_on date NOT NULL
);
CREATE TABLE location (
    building_id integer PRIMARY KEY,
    address text NOT NULL,
    district text NOT NULL
);
CREATE TABLE daily (
    day date REFERENCES calendar,
    listing_id integer REFERENCES offer,
    building_id integer NOT NULL REFERENCES location,
    hits bigint NOT NULL CHECK (hits > 0),
    viewers bigint NOT NULL CHECK (viewers BETWEEN 1 AND hits),
    PRIMARY KEY (day, listing_id)
);
INSERT INTO calendar
SELECT t::date, date_trunc('month',t)::date, extract(isodow FROM t)
FROM generate_series((SELECT min(viewed_at)::date::timestamp FROM rent.visit),
                     (SELECT max(viewed_at)::date::timestamp FROM rent.visit), interval '1 day') t;
INSERT INTO offer
SELECT l.id,a.rooms,a.area_m2,l.published_on FROM rent.listing l
JOIN rent.apartment a ON a.id=l.apartment_id;
INSERT INTO location
SELECT b.id,b.address,d.name FROM rent.building b JOIN rent.district d ON d.id=b.district_id;
INSERT INTO daily
SELECT v.viewed_at::date, v.listing_id, a.building_id, count(*), count(DISTINCT v.viewer_id)
FROM rent.visit v JOIN rent.listing l ON l.id=v.listing_id
JOIN rent.apartment a ON a.id=l.apartment_id GROUP BY 1,2,3;

SELECT c.month_start, g.district, sum(f.hits) AS hits
FROM daily f JOIN calendar c USING(day) JOIN location g USING(building_id)
JOIN offer o USING(listing_id)
WHERE o.rooms=1 AND c.month_start='2026-11-01'
GROUP BY 1,2 ORDER BY hits DESC, g.district;
