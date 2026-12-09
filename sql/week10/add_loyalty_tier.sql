-- Widget: "Loyalty tiers" table.
--
-- 1. ALTER TABLE customers to add a `loyalty_tier TEXT` column.
-- 2. UPDATE it based on how many total orders that PERSON has placed --
--    grouped by customer_unique_id, not customer_id (see the
--    repeat_customers widget in week 4 if you need the reminder: customer_id
--    is per-order here, so counting by it can never find a repeat customer):
--      'platinum' for 4+ orders, 'gold' for 2-3 orders, 'standard' for 1.
-- 3. SELECT loyalty_tier, COUNT(*) AS customer_count FROM customers
--    GROUP BY loyalty_tier -- ordered platinum, gold, standard (best to
--    worst). Plain alphabetical order would put gold before platinum,
--    which isn't what a real loyalty dashboard would want -- a CASE
--    expression inside ORDER BY lets you define a custom sort order that
--    doesn't have to match the text values alphabetically.

ALTER TABLE customers
ADD COLUMN IF NOT EXISTS loyalty_tier TEXT;

UPDATE customers c
SET loyalty_tier = CASE
    WHEN counts.order_count >= 4 THEN 'platinum'
    WHEN counts.order_count >= 2 THEN 'gold'
    ELSE 'standard'
END
FROM (
    SELECT c2.customer_unique_id, COUNT(o.order_id) AS order_count
    FROM customers c2
    LEFT JOIN orders o ON o.customer_id = c2.customer_id
    GROUP BY c2.customer_unique_id
) counts
WHERE c.customer_unique_id = counts.customer_unique_id;

SELECT
    loyalty_tier,
    COUNT(*) AS customer_count
FROM customers
GROUP BY loyalty_tier
ORDER BY CASE loyalty_tier
    WHEN 'platinum' THEN 1
    WHEN 'gold' THEN 2
    WHEN 'standard' THEN 3
    ELSE 4
END;
