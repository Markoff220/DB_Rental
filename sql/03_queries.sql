SET search_path = rent, pg_catalog;

-- Какие объявления охватили больше всего разных зрителей 30 ноября?
CREATE VIEW top_day AS
WITH audience AS (
    SELECT listing_id, count(DISTINCT viewer_id) AS viewers, count(*) AS hits
    FROM visit
    WHERE viewed_at >= TIMESTAMP '2026-11-30'
      AND viewed_at <  TIMESTAMP '2026-12-01'
    GROUP BY listing_id
)
SELECT listing_id, viewers, hits
FROM audience
ORDER BY viewers DESC, hits DESC, listing_id
LIMIT 5;

-- Сколько пользователей сохранили каждое действующее на 1 декабря предложение?
CREATE VIEW cards AS
SELECT l.id, d.name AS district, b.address, a.rooms, count(f.account_id) AS saves
FROM listing l
INNER JOIN apartment a ON a.id=l.apartment_id
INNER JOIN building b ON b.id=a.building_id
INNER JOIN district d ON d.id=b.district_id
LEFT JOIN favorite f ON f.listing_id=l.id AND f.saved_at < TIMESTAMP '2026-12-02'
WHERE l.published_on <= DATE '2026-12-01'
  AND (l.closed_on IS NULL OR l.closed_on > DATE '2026-12-01')
GROUP BY l.id, d.name, b.address, a.rooms;

-- Как менялась месячная ставка внутри каждой публикации?
CREATE VIEW changes AS
SELECT listing_id, valid_from, rub,
       row_number() OVER w AS step,
       rub - lag(rub) OVER w AS delta
FROM price
WINDOW w AS (PARTITION BY listing_id ORDER BY valid_from);
