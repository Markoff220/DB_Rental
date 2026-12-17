-- Первый запуск прогревает данные. Сравниваем медианы пяти следующих.
SELECT * FROM rent.top_day;
CREATE TEMP TABLE baseline ON COMMIT DROP AS SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
CREATE INDEX visit_time_cover ON rent.visit(viewed_at) INCLUDE (listing_id, viewer_id);
SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM rent.top_day;
DO $$
BEGIN
 IF EXISTS ((TABLE baseline EXCEPT ALL TABLE rent.top_day)
           UNION ALL (TABLE rent.top_day EXCEPT ALL TABLE baseline))
 THEN RAISE EXCEPTION 'Index changed the result'; END IF;
END $$;
