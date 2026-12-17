CREATE SCHEMA rent;
SET search_path = rent, pg_catalog;

CREATE TABLE district (
    id integer PRIMARY KEY,
    name text NOT NULL UNIQUE CHECK (btrim(name) <> '')
);
CREATE TABLE building (
    id integer PRIMARY KEY,
    district_id integer NOT NULL REFERENCES district,
    address text NOT NULL UNIQUE CHECK (btrim(address) <> '')
);
CREATE TABLE apartment (
    id integer PRIMARY KEY,
    building_id integer NOT NULL REFERENCES building,
    unit_no text NOT NULL CHECK (btrim(unit_no) <> ''),
    area_m2 numeric(6,2) NOT NULL CHECK (area_m2 > 0 AND area_m2 < 10000),
    rooms smallint NOT NULL CHECK (rooms BETWEEN 0 AND 20),
    UNIQUE (building_id, unit_no)
);
CREATE TABLE account (
    id integer PRIMARY KEY,
    email text NOT NULL UNIQUE CHECK (email = lower(email) AND position('@' IN email)>1)
);
CREATE TABLE listing (
    id integer PRIMARY KEY,
    apartment_id integer NOT NULL REFERENCES apartment,
    owner_id integer NOT NULL REFERENCES account,
    published_on date NOT NULL,
    closed_on date CHECK (closed_on > published_on),
    UNIQUE (apartment_id, published_on)
);
CREATE UNIQUE INDEX one_open_offer ON listing(apartment_id) WHERE closed_on IS NULL;

CREATE TABLE price (
    listing_id integer REFERENCES listing,
    valid_from date,
    rub integer NOT NULL CHECK (rub > 0),
    PRIMARY KEY (listing_id, valid_from)
);
CREATE TABLE favorite (
    account_id integer REFERENCES account,
    listing_id integer REFERENCES listing,
    saved_at timestamp NOT NULL,
    PRIMARY KEY (account_id, listing_id)
);
CREATE TABLE visit (
    id bigint PRIMARY KEY,
    listing_id integer NOT NULL REFERENCES listing,
    viewer_id integer NOT NULL REFERENCES account,
    viewed_at timestamp NOT NULL
);
