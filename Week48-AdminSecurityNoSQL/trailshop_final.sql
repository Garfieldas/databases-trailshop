DROP TABLE IF EXISTS wishlist_items     CASCADE;
DROP TABLE IF EXISTS wishlists          CASCADE;
DROP TABLE IF EXISTS payments           CASCADE;
DROP TABLE IF EXISTS order_items        CASCADE;
DROP TABLE IF EXISTS orders             CASCADE;
DROP TABLE IF EXISTS product_categories CASCADE;
DROP TABLE IF EXISTS products           CASCADE;
DROP TABLE IF EXISTS customers          CASCADE;
DROP TABLE IF EXISTS categories         CASCADE;

CREATE TABLE categories (
    category_id   SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description   VARCHAR(500)
);

CREATE TABLE customers (
    customer_id    SERIAL PRIMARY KEY,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(255) NOT NULL UNIQUE,
    phone          VARCHAR(25),
    street_address VARCHAR(150),
    city           VARCHAR(100),
    postal_code    VARCHAR(20),
    country        VARCHAR(100),
    registered_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT chk_customers_email_format
        CHECK (email ~* '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);

CREATE TABLE products (
    product_id     SERIAL PRIMARY KEY,
    name           VARCHAR(150)  NOT NULL,
    description    VARCHAR(1000),
    price          NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    weight_kg      NUMERIC(8,3)  CHECK (weight_kg > 0),
    stock_quantity INTEGER       NOT NULL DEFAULT 0
                   CHECK (stock_quantity >= 0),
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE TABLE product_categories (
    category_id INTEGER NOT NULL,
    product_id  INTEGER NOT NULL,
    PRIMARY KEY (category_id, product_id),
    CONSTRAINT fk_pc_category FOREIGN KEY (category_id)
        REFERENCES categories (category_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_pc_product FOREIGN KEY (product_id)
        REFERENCES products (product_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE orders (
    order_id         SERIAL PRIMARY KEY,
    order_date       TIMESTAMPTZ NOT NULL DEFAULT now(),
    status           VARCHAR(20) NOT NULL DEFAULT 'pending'
                     CHECK (status IN
                         ('pending', 'paid', 'shipped', 'delivered', 'cancelled')),
    shipping_address VARCHAR(300),
    customer_id      INTEGER NOT NULL,
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE order_items (
    order_id   INTEGER NOT NULL,
    product_id INTEGER NOT NULL,
    quantity   INTEGER       NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),
    PRIMARY KEY (order_id, product_id),
    CONSTRAINT fk_oi_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_oi_product FOREIGN KEY (product_id)
        REFERENCES products (product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id   INTEGER       NOT NULL,
    amount     NUMERIC(10,2) NOT NULL CHECK (amount > 0),
    method     VARCHAR(20)   NOT NULL
               CHECK (method IN ('card', 'paypal', 'bank_transfer', 'gift_card')),
    status     VARCHAR(20)   NOT NULL DEFAULT 'pending'
               CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
    paid_at    TIMESTAMPTZ   NOT NULL DEFAULT now(),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE wishlists (
    wishlist_id SERIAL PRIMARY KEY,
    customer_id INTEGER      NOT NULL,
    name        VARCHAR(100) NOT NULL CHECK (length(trim(name)) > 0),
    is_public   BOOLEAN      NOT NULL DEFAULT false,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    CONSTRAINT uq_wishlists_customer_name UNIQUE (customer_id, name),
    CONSTRAINT fk_wishlists_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE wishlist_items (
    wishlist_id      INTEGER     NOT NULL,
    product_id       INTEGER     NOT NULL,
    desired_quantity INTEGER     NOT NULL DEFAULT 1 CHECK (desired_quantity > 0),
    priority         SMALLINT    NOT NULL DEFAULT 2 CHECK (priority BETWEEN 1 AND 3),
    added_at         TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (wishlist_id, product_id),
    CONSTRAINT fk_wi_wishlist FOREIGN KEY (wishlist_id)
        REFERENCES wishlists (wishlist_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_wi_product FOREIGN KEY (product_id)
        REFERENCES products (product_id)
        ON DELETE CASCADE ON UPDATE CASCADE
);

INSERT INTO categories (category_name, description) VALUES
    ('Footwear',    'Boots and sandals for the trail'),
    ('Backpacks',   'Day packs and hydration packs'),
    ('Tents',       'Shelters for one or more people'),
    ('Clothing',    'Weatherproof and thermal layers'),
    ('Accessories', 'Small gear: bottles, lights, poles, stoves');

INSERT INTO customers (first_name, last_name, email, phone, street_address, city, postal_code, country, registered_at) VALUES
    ('John',  'Doe',      'johndoe@gmail.com',         '+358 40 123 4567',  'Mikpolku 3',          'Mikkeli',   '50100',     'Finland', '2026-01-10'),
    ('Rosa',  'Hinton',   'rosahin@gmail.com',         NULL,                NULL,                  NULL,        NULL,        'Brazil',  '2026-02-03'),
    ('Anna',  'Korhonen', 'anna.korhonen@outlook.com', '+358 50 987 6543',  'Satamakatu 12',       'Helsinki',  '00160',     'Finland', '2026-03-15'),
    ('Liam',  'Murphy',   'liam.murphy@yahoo.com',     '+353 85 111 2233',  '14 O''Connell Street', 'Dublin',   'D01',       'Ireland', '2026-04-21'),
    ('Sofia', 'Silva',    'sofia.silva@gmail.com',     '+55 11 91234 5678', 'Rua Augusta 500',     'São Paulo', '01304-001', 'Brazil',  '2026-05-30'),
    ('Mikko', 'Virtanen', 'mikko.virtanen@gmail.com',  '+358 44 555 1212',  'Hallituskatu 5',      'Tampere',   '33200',     'Finland', '2026-09-01');

INSERT INTO products (name, description, price, weight_kg, stock_quantity) VALUES
    ('Hiking Boots',           'Waterproof leather boots',          120.00, 1.200,  50),
    ('Trail Sandals',          NULL,                                 69.99, 0.450,   0),
    ('Samsonite Backpack',     '30L day pack',                       80.00, 0.800, 100),
    ('Hydration Pack 12L',     'Pack with 2L water bladder',         89.90, 0.600,   0),
    ('Double Tent',            NULL,                                150.00, 2.500,  30),
    ('Ultralight Bivy Tent',   'One-person shelter',                229.00, 1.100,   0),
    ('Rain Jacket',            'Breathable 3-layer shell',           90.00, 0.500,  75),
    ('Thermal Base Layer Set', 'Merino top and leggings',            54.95, 0.300,   0),
    ('Water Bottle',           NULL,                                 25.00, 0.300,   0),
    ('Headlamp 400lm',         NULL,                                 45.50, 0.090,   0),
    ('Trekking Poles',         'Carbon, adjustable, pair',           79.00, 0.480,  12),
    ('Camping Stove',          'Gas stove with piezo ignition',      59.90, 0.350,   4);

INSERT INTO product_categories (category_id, product_id) VALUES
    (1, 1), (1, 2),
    (2, 3), (2, 4),
    (3, 5), (3, 6),
    (4, 7), (4, 8),
    (5, 9), (5, 10), (5, 11), (5, 12),
    (5, 4);

INSERT INTO orders (order_date, status, shipping_address, customer_id) VALUES
    ('2026-09-05 10:15+02', 'pending',   'Mikpolku 3, 50100 Mikkeli, Finland',           1),
    ('2026-09-18 14:40+02', 'paid',      'Satamakatu 12, 00160 Helsinki, Finland',       3),
    ('2026-10-02 09:05+02', 'shipped',   '14 O''Connell Street, D01 Dublin, Ireland',    4),
    ('2026-10-20 18:30+02', 'delivered', 'Rua Augusta 500, 01304-001 São Paulo, Brazil', 5),
    ('2026-11-11 12:00+02', 'cancelled', NULL,                                           2),
    ('2026-11-25 16:45+02', 'delivered', 'Satamakatu 12, 00160 Helsinki, Finland',       3);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 1, 120.00),
    (1, 9, 2,  25.00),
    (1, 10, 1, 45.50),
    (2, 6, 1, 229.00),
    (3, 3, 1,  80.00),
    (3, 8, 2,  54.95),
    (4, 5, 1, 150.00),
    (4, 4, 1,  89.90),
    (4, 7, 1,  90.00),
    (5, 2, 1,  69.99),
    (6, 7, 1,  90.00),
    (6, 9, 1,  25.00);

INSERT INTO payments (order_id, amount, method, status, paid_at) VALUES
    (1, 215.50, 'bank_transfer', 'pending',   '2026-09-05 10:20+02'),
    (2, 229.00, 'card',          'failed',    '2026-09-18 14:41+02'),
    (2, 229.00, 'paypal',        'completed', '2026-09-18 14:45+02'),
    (3, 189.90, 'card',          'completed', '2026-10-02 09:06+02'),
    (4, 329.90, 'card',          'completed', '2026-10-20 18:31+02'),
    (5,  69.99, 'gift_card',     'refunded',  '2026-11-11 12:01+02'),
    (6, 115.00, 'paypal',        'completed', '2026-11-25 16:46+02');

INSERT INTO wishlists (customer_id, name, is_public, created_at) VALUES
    (1, 'Summer hike',      false, '2026-06-01'),
    (1, 'Gift ideas',       true,  '2026-11-20'),
    (2, 'Camping trip',     false, '2026-07-12'),
    (3, 'Winter gear',      false, '2026-10-05'),
    (4, 'Lapland trek',     true,  '2026-08-15'),
    (6, 'First hiking kit', false, '2026-09-02');

INSERT INTO wishlist_items (wishlist_id, product_id, desired_quantity, priority, added_at) VALUES
    (1, 11, 1, 1, '2026-06-01'),
    (1, 4,  1, 2, '2026-06-02'),
    (2, 10, 2, 2, '2026-11-20'),
    (2, 12, 1, 3, '2026-11-21'),
    (3, 5,  1, 1, '2026-07-12'),
    (3, 12, 1, 1, '2026-07-12'),
    (4, 8,  2, 1, '2026-10-05'),
    (4, 7,  1, 2, '2026-10-06'),
    (5, 11, 1, 1, '2026-08-15'),
    (5, 6,  1, 2, '2026-08-16'),
    (6, 1,  1, 1, '2026-09-02'),
    (6, 3,  1, 2, '2026-09-02'),
    (6, 11, 1, 3, '2026-09-03');

CREATE OR REPLACE VIEW v_product_catalog AS
SELECT
    p.product_id,
    p.name AS product_name,
    c.category_name,
    p.price,
    CASE
        WHEN p.stock_quantity = 0  THEN 'Out of Stock'
        WHEN p.stock_quantity < 20 THEN 'Low Stock'
        ELSE 'In Stock'
    END AS stock_status
FROM products AS p
JOIN product_categories AS pc ON pc.product_id = p.product_id
JOIN categories AS c          ON c.category_id = pc.category_id;

CREATE OR REPLACE VIEW v_customer_summary AS
SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name             AS full_name,
    c.email,
    COUNT(DISTINCT o.order_id)                     AS number_of_orders,
    COALESCE(SUM(oi.quantity * oi.unit_price), 0)  AS total_spent
FROM customers AS c
LEFT JOIN orders AS o       ON o.customer_id = c.customer_id
                           AND o.status <> 'cancelled'
LEFT JOIN order_items AS oi ON oi.order_id = o.order_id
GROUP BY c.customer_id, c.first_name, c.last_name, c.email;

CREATE OR REPLACE VIEW v_wishlist_demand AS
SELECT
    p.product_id,
    p.name                                 AS product_name,
    p.stock_quantity,
    COUNT(wi.wishlist_id)                  AS on_wishlists,
    COALESCE(SUM(wi.desired_quantity), 0)  AS wanted_quantity
FROM products AS p
LEFT JOIN wishlist_items AS wi ON wi.product_id = p.product_id
GROUP BY p.product_id, p.name, p.stock_quantity;

CREATE INDEX idx_orders_customer_date ON orders (customer_id, order_date);

CREATE INDEX idx_order_items_product_id ON order_items (product_id);

CREATE INDEX idx_payments_order_id ON payments (order_id);

CREATE INDEX idx_wishlist_items_product_id ON wishlist_items (product_id);

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ts_reporting') THEN
        CREATE ROLE ts_reporting LOGIN PASSWORD 'reporting_pass';
    END IF;
END
$$;

GRANT USAGE  ON SCHEMA public                 TO ts_reporting;
GRANT SELECT ON ALL TABLES IN SCHEMA public   TO ts_reporting;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'ts_webshop') THEN
        CREATE ROLE ts_webshop LOGIN PASSWORD 'webshop_pass';
    END IF;
END
$$;

GRANT USAGE ON SCHEMA public TO ts_webshop;
GRANT SELECT ON products, categories, product_categories, v_product_catalog TO ts_webshop;
GRANT UPDATE (stock_quantity) ON products TO ts_webshop;
GRANT SELECT, INSERT, UPDATE ON customers, orders, order_items, payments TO ts_webshop;
GRANT SELECT, INSERT, UPDATE, DELETE ON wishlists, wishlist_items TO ts_webshop;
GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO ts_webshop;

BEGIN;

INSERT INTO orders (order_date, status, shipping_address, customer_id)
VALUES ('2026-12-01 11:00+02', 'paid', 'Hallituskatu 5, 33200 Tampere, Finland', 6);

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (currval('orders_order_id_seq'), 1,  1, 120.00),
    (currval('orders_order_id_seq'), 11, 1,  79.00);

INSERT INTO payments (order_id, amount, method, status, paid_at)
VALUES (currval('orders_order_id_seq'), 199.00, 'card', 'completed', '2026-12-01 11:01+02');

UPDATE products SET stock_quantity = stock_quantity - 1 WHERE product_id = 1;
UPDATE products SET stock_quantity = stock_quantity - 1 WHERE product_id = 11;

DELETE FROM wishlist_items WHERE wishlist_id = 6 AND product_id = 11;

COMMIT;
