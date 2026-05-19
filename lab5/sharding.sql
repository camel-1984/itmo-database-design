CREATE EXTENSION IF NOT EXISTS postgres_fdw;

DROP SERVER IF EXISTS shard1_server CASCADE;
DROP SERVER IF EXISTS shard2_server CASCADE;

CREATE SERVER shard1_server
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'postgres-shard1', port '5432', dbname 'shard_db');

CREATE SERVER shard2_server
    FOREIGN DATA WRAPPER postgres_fdw
    OPTIONS (host 'postgres-shard2', port '5432', dbname 'shard_db');

CREATE USER MAPPING FOR postgres
    SERVER shard1_server
    OPTIONS (user 'postgres', password 'password');

CREATE USER MAPPING FOR postgres
    SERVER shard2_server
    OPTIONS (user 'postgres', password 'password');

DROP TABLE IF EXISTS order_items;

CREATE TABLE order_items (
    order_id BIGINT,
    product_id BIGINT,
    quantity INT,
    price_at_order NUMERIC(9,2),
    shard_id INT
) PARTITION BY LIST (shard_id);

CREATE TABLE order_items_local PARTITION OF order_items
    FOR VALUES IN (0);
ALTER TABLE order_items_local ADD PRIMARY KEY (order_id, product_id);

CREATE FOREIGN TABLE order_items_shard1
    PARTITION OF order_items
    FOR VALUES IN (1)
    SERVER shard1_server
    OPTIONS (table_name 'order_items_shard');

CREATE FOREIGN TABLE order_items_shard2
    PARTITION OF order_items
    FOR VALUES IN (2)
    SERVER shard2_server
    OPTIONS (table_name 'order_items_shard');

INSERT INTO order_items SELECT order_id, product_id, quantity, price_at_order, shard_id FROM order_items_old;

DROP TABLE IF EXISTS order_items_old CASCADE;
DROP TABLE IF EXISTS orders_old CASCADE;
