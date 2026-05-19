#!/bin/bash
AUTH="-u root -p password --authenticationDatabase admin"
DB="lab6_db"

echo "--- Запуск аналитики из JS-файла ---"
docker exec -i mongodb mongosh $AUTH $DB --quiet < scripts/analytics.js
