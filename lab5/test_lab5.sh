#!/bin/bash

echo "=== ТЕСТ ПАРТИЦИОНИРОВАНИЯ (Таблица orders) ==="
docker exec -it postgres-coordinator psql -U postgres -d lab5_db -c "EXPLAIN ANALYZE SELECT * FROM orders WHERE id BETWEEN 1000 AND 2000;"
docker exec -it postgres-coordinator psql -U postgres -d lab5_db -c "EXPLAIN ANALYZE SELECT * FROM orders WHERE status = 'paid' LIMIT 10;"

echo -e "\n=== ТЕСТ ШАРДИРОВАНИЯ (Таблица order_items) ==="
docker exec -it postgres-coordinator psql -U postgres -d lab5_db -c "EXPLAIN ANALYZE SELECT * FROM order_items WHERE shard_id = 1;"
docker exec -it postgres-coordinator psql -U postgres -d lab5_db -c "EXPLAIN ANALYZE SELECT * FROM order_items;"