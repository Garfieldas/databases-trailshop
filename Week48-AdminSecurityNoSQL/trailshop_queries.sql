SELECT
    o.order_id,
    o.order_date::date                    AS order_date,
    c.first_name || ' ' || c.last_name    AS customer,
    p.name                                AS product,
    oi.quantity,
    oi.unit_price,
    oi.quantity * oi.unit_price           AS line_total
FROM orders AS o
JOIN customers   AS c  ON c.customer_id = o.customer_id
JOIN order_items AS oi ON oi.order_id   = o.order_id
JOIN products    AS p  ON p.product_id  = oi.product_id
ORDER BY o.order_id, p.name;

SELECT
    c.customer_id,
    c.first_name || ' ' || c.last_name  AS customer,
    COUNT(DISTINCT o.order_id)          AS orders,
    SUM(oi.quantity * oi.unit_price)    AS total_spent
FROM customers AS c
JOIN orders      AS o  ON o.customer_id = c.customer_id
JOIN order_items AS oi ON oi.order_id   = o.order_id
WHERE o.status <> 'cancelled'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING SUM(oi.quantity * oi.unit_price) > 200
ORDER BY total_spent DESC;

SELECT
    c.category_name,
    p.name  AS product,
    p.price
FROM products AS p
JOIN product_categories AS pc ON pc.product_id = p.product_id
JOIN categories         AS c  ON c.category_id = pc.category_id
WHERE p.price > (
    SELECT AVG(p2.price)
    FROM products AS p2
    JOIN product_categories AS pc2 ON pc2.product_id = p2.product_id
    WHERE pc2.category_id = pc.category_id
)
ORDER BY c.category_name, p.price DESC;

WITH category_revenue AS (
    SELECT
        c.category_name,
        SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items AS oi
    JOIN orders             AS o  ON o.order_id    = oi.order_id
    JOIN product_categories AS pc ON pc.product_id = oi.product_id
    JOIN categories         AS c  ON c.category_id = pc.category_id
    WHERE o.status <> 'cancelled'
    GROUP BY c.category_name
)
SELECT
    category_name,
    revenue,
    ROUND(100 * revenue / SUM(revenue) OVER (), 1) AS percent_of_total
FROM category_revenue
ORDER BY revenue DESC;

SELECT
    o.order_id,
    o.status,
    SUM(oi.quantity * oi.unit_price) AS order_total,
    CASE
        WHEN SUM(oi.quantity * oi.unit_price) >= 300 THEN 'Large'
        WHEN SUM(oi.quantity * oi.unit_price) >= 150 THEN 'Medium'
        ELSE 'Small'
    END AS order_size
FROM orders AS o
JOIN order_items AS oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.status
ORDER BY order_total DESC;

SELECT p.product_id, p.name
FROM products AS p
JOIN wishlist_items AS wi ON wi.product_id = p.product_id
EXCEPT
SELECT p.product_id, p.name
FROM products AS p
JOIN order_items AS oi ON oi.product_id = p.product_id
ORDER BY product_id;

SELECT c.customer_id, c.email, 'has ordered' AS engagement
FROM customers AS c
JOIN orders AS o ON o.customer_id = c.customer_id
UNION
SELECT c.customer_id, c.email, 'has a wishlist'
FROM customers AS c
JOIN wishlists AS w ON w.customer_id = c.customer_id
ORDER BY customer_id, engagement;

SELECT product_id FROM wishlist_items
INTERSECT
SELECT product_id FROM products WHERE stock_quantity = 0
ORDER BY product_id;

SELECT
    w.wishlist_id,
    c.first_name || ' ' || c.last_name           AS owner,
    w.name                                       AS wishlist,
    p.name                                       AS product,
    wi.desired_quantity,
    CASE wi.priority WHEN 1 THEN 'High' WHEN 2 THEN 'Medium' ELSE 'Low' END AS priority,
    SUM(wi.desired_quantity * p.price) OVER (PARTITION BY w.wishlist_id) AS wishlist_value
FROM wishlists AS w
JOIN customers      AS c  ON c.customer_id = w.customer_id
JOIN wishlist_items AS wi ON wi.wishlist_id = w.wishlist_id
JOIN products       AS p  ON p.product_id  = wi.product_id
ORDER BY w.wishlist_id, wi.priority;

SELECT
    p.name,
    COUNT(*)                 AS on_wishlists,
    SUM(wi.desired_quantity) AS wanted_quantity,
    p.stock_quantity
FROM wishlist_items AS wi
JOIN products AS p ON p.product_id = wi.product_id
GROUP BY p.product_id, p.name, p.stock_quantity
HAVING COUNT(*) >= 2
ORDER BY on_wishlists DESC, p.name;

SELECT
    o.order_id,
    o.order_date::date AS order_date,
    o.status,
    c.email
FROM orders AS o
JOIN customers AS c ON c.customer_id = o.customer_id
WHERE o.status <> 'cancelled'
  AND NOT EXISTS (
      SELECT 1
      FROM payments AS pay
      WHERE pay.order_id = o.order_id
        AND pay.status = 'completed'
  )
ORDER BY o.order_date;

WITH wishlist_totals AS (
    SELECT
        w.customer_id,
        SUM(wi.desired_quantity * p.price) AS wishlist_value
    FROM wishlists AS w
    JOIN wishlist_items AS wi ON wi.wishlist_id = w.wishlist_id
    JOIN products       AS p  ON p.product_id   = wi.product_id
    GROUP BY w.customer_id
)
SELECT
    c.first_name || ' ' || c.last_name AS customer,
    wt.wishlist_value,
    COALESCE((
        SELECT SUM(oi.quantity * oi.unit_price)
        FROM orders AS o
        JOIN order_items AS oi ON oi.order_id = o.order_id
        WHERE o.customer_id = c.customer_id
          AND o.status <> 'cancelled'
    ), 0) AS already_spent
FROM wishlist_totals AS wt
JOIN customers AS c ON c.customer_id = wt.customer_id
ORDER BY wt.wishlist_value DESC;

SELECT product_name, stock_quantity, on_wishlists, wanted_quantity
FROM v_wishlist_demand
WHERE wanted_quantity > stock_quantity
ORDER BY wanted_quantity DESC;
