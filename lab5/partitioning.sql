ALTER TABLE IF EXISTS order_items DROP CONSTRAINT IF EXISTS order_items_order_id_fkey;
DROP TABLE IF EXISTS orders_old CASCADE;
ALTER TABLE IF EXISTS orders RENAME TO orders_old;

CREATE TABLE orders (
    id BIGINT,
    user_id BIGINT REFERENCES users(id),
    pickup_point_id BIGINT REFERENCES pickup_points(id),
    created_at TIMESTAMPTZ,
    status VARCHAR(20),
    total NUMERIC(9,2),
    PRIMARY KEY (id)
) PARTITION BY RANGE (id);

CREATE TABLE orders_1 PARTITION OF orders FOR VALUES FROM (1) TO (12501);
CREATE TABLE orders_2 PARTITION OF orders FOR VALUES FROM (12501) TO (25001);
CREATE TABLE orders_3 PARTITION OF orders FOR VALUES FROM (25001) TO (37501);
CREATE TABLE orders_4 PARTITION OF orders FOR VALUES FROM (37501) TO (50001);
CREATE TABLE orders_default PARTITION OF orders DEFAULT;

INSERT INTO orders SELECT * FROM orders_old;

ALTER TABLE order_items ADD CONSTRAINT order_items_order_id_fkey FOREIGN KEY (order_id) REFERENCES orders(id);
