#!/bin/bash
DB="lab5_db"
USER="postgres"

echo "=== ДЕМОНСТРАЦИЯ ЖИЗНЕННОГО ЦИКЛА ПАРТИЦИИ ==="

# Гарантируем наличие данных для демонстрации, если их нет
docker exec -it postgres-coordinator psql -U $USER -d $DB -c "
INSERT INTO orders (id, created_at, status, total)
SELECT 1, '2025-01-01 07:09:00+00', 'created', 100.00 WHERE NOT EXISTS (SELECT 1 FROM orders WHERE id = 1);
INSERT INTO orders (id, created_at, status, total)
SELECT 2, '2025-01-01 07:18:00+00', 'paid', 200.00 WHERE NOT EXISTS (SELECT 1 FROM orders WHERE id = 2);
INSERT INTO orders (id, created_at, status, total)
SELECT 3, '2025-01-01 07:27:00+00', 'shipped', 150.00 WHERE NOT EXISTS (SELECT 1 FROM orders WHERE id = 3);
INSERT INTO orders (id, created_at, status, total)
SELECT 4, '2025-01-01 07:36:00+00', 'ready', 300.00 WHERE NOT EXISTS (SELECT 1 FROM orders WHERE id = 4);
INSERT INTO orders (id, created_at, status, total)
SELECT 5, '2025-01-01 07:45:00+00', 'completed', 250.00 WHERE NOT EXISTS (SELECT 1 FROM orders WHERE id = 5);
" > /dev/null 2>&1

echo -e "\n1. Проверяем наличие данных в первой партиции (ID 1-5):"
docker exec -it postgres-coordinator psql -U $USER -d $DB -c "SELECT id, created_at, status FROM orders WHERE id BETWEEN 1 AND 5;"

echo -e "\n2. ОТСОЕДИНЯЕМ партицию orders_1 (имитация архивации):"
docker exec -it postgres-coordinator psql -U $USER -d $DB -c "ALTER TABLE orders DETACH PARTITION orders_1;"

echo -e "\n3. Проверяем те же ID в основной таблице (данных быть не должно):"
docker exec -it postgres-coordinator psql -U $USER -d $DB -c "SELECT count(*) FROM orders WHERE id BETWEEN 1 AND 5;"

echo -e "\n4. ПРИСОЕДИНЯЕМ новую партицию для будущих заказов (диапазон 50001-62501):"
docker exec -it postgres-coordinator psql -U $USER -d $DB -c "DROP TABLE IF EXISTS orders_5 CASCADE;"
docker exec -it postgres-coordinator psql -U $USER -d $DB -c "CREATE TABLE orders_5 (LIKE orders INCLUDING ALL);"
docker exec -it postgres-coordinator psql -U $USER -d $DB -c "ALTER TABLE orders ATTACH PARTITION orders_5 FOR VALUES FROM (50001) TO (62501);"
echo "Результат: Новая партиция orders_5 успешно подключена."

echo -e "\n5. УДАЛЯЕМ старую (отсоединенную) таблицу orders_1:"
docker exec -it postgres-coordinator psql -U $USER -d $DB -c "DROP TABLE IF EXISTS orders_1 CASCADE;"
echo "Результат: Таблица orders_1 физически удалена из БД."

echo -e "\n=== СЦЕНАРИЙ ЖИЗНЕННОГО ЦИКЛА ЗАВЕРШЕН ==="
