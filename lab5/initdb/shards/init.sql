CREATE TABLE IF NOT EXISTS order_items_shard (
    order_id BIGINT,
    product_id BIGINT,
    quantity INT,
    price_at_order NUMERIC(9,2),
    shard_id INT,
    PRIMARY KEY (order_id, product_id)
);
