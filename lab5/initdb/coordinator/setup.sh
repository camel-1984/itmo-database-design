#!/bin/bash
set -e

echo "=== Waiting for /repo to be mounted ==="
for i in {1..10}; do
    if [ -f /repo/schema.sql ]; then
        break
    fi
    echo "Waiting for /repo mount... ($i)"
    sleep 1
done

echo "=== 1. Creating schema ==="
psql -U postgres -d lab5_db -f /repo/schema.sql

echo "=== 2. Importing data from CSV ==="
# Fix paths in import script to point to container volume
sed 's|seed/csv/|/repo/seed/csv/|g' /repo/seed/import_csv.sql | psql -U postgres -d lab5_db

echo "=== 3. Preparing order_items for sharding ==="
psql -U postgres -d lab5_db <<-EOSQL
    -- Drop constraint before renaming, as partitioning.sql expects to do this but we might move tables
    ALTER TABLE IF EXISTS order_items DROP CONSTRAINT IF EXISTS order_items_order_id_fkey;
    -- Add shard_id column and distribute data
    ALTER TABLE order_items ADD COLUMN shard_id INT;
    UPDATE order_items SET shard_id = (order_id % 3);
EOSQL

echo "=== 4. Running partitioning.sql ==="
psql -U postgres -d lab5_db -f /repo/partitioning.sql

echo "=== 5. Running sharding.sql ==="
# Rename order_items to order_items_old as sharding.sql expects
psql -U postgres -d lab5_db -c "ALTER TABLE IF EXISTS order_items RENAME TO order_items_old;" || true
psql -U postgres -d lab5_db -f /repo/sharding.sql

echo "=== SETUP COMPLETE ==="
