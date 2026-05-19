#!/bin/bash
AUTH="-u root -p password --authenticationDatabase admin"
DB="lab6_db"

echo "--- Сброс индексов ---"
docker exec -i mongodb mongosh $AUTH $DB --quiet --eval "db.users.dropIndexes(); db.orders.dropIndexes(); db.products.dropIndexes();"

echo "--- Запуск анализа индексов из JS-файла ---"
docker exec -i mongodb mongosh $AUTH $DB --quiet < scripts/indexes.js
