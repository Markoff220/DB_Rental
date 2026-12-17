SET search_path = rent, pg_catalog;
INSERT INTO district VALUES (1,'Речной'),(2,'Парковый'),(3,'Южный'),(4,'Озёрный'),(5,'Центральный');
INSERT INTO building
SELECT i, 1+(i-1)%5, 'Улица Мира, д. '||i FROM generate_series(1,100) i;
INSERT INTO apartment
SELECT i, 1+(i-1)/20, (1+(i-1)%20)::text, 24+12*(i%4)+i%11, i%4
FROM generate_series(1,2000) i;
INSERT INTO account
SELECT i, 'user'||i||'@example.org' FROM generate_series(1,5500) i;
INSERT INTO listing
SELECT i,i,1+(i-1)%500,DATE '2025-12-01'+i%28,
       CASE WHEN i%7=0 THEN DATE '2026-12-01' END
FROM generate_series(1,2000) i;
INSERT INTO price
SELECT id, published_on, 25000+9000*(id%4)+500*(id%23) FROM listing;
INSERT INTO price
SELECT listing_id, DATE '2026-04-01', rub-2000 FROM price WHERE listing_id%2=0;
INSERT INTO price
SELECT listing_id, DATE '2026-09-01', rub+1000 FROM price WHERE valid_from='2026-04-01' AND listing_id%4=0;
INSERT INTO favorite
SELECT 501+(i*29)%5000, i, TIMESTAMP '2026-01-10' + i*interval '1 minute'
FROM generate_series(1,2000,3) i;

-- Повторы допустимы. У первых 100 объявлений больше показов.
INSERT INTO visit
SELECT i, CASE WHEN i%5=0 THEN 1+(i/5)%100 ELSE 1+((i*71+i/127)%2000) END,
       501+((i*13+i/83)%5000),
       TIMESTAMP '2026-01-01' + ((i*7919::bigint)%28857600)*interval '1 second'
FROM generate_series(1,300000) i;
ANALYZE visit;
