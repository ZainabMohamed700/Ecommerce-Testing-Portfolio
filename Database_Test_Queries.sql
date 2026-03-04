-- ============================================================
-- DATABASE TESTING SQL QUERIES
-- QA Project: E-Commerce Web Application
-- Database: MySQL 8.0
-- Author: Senior QA Engineer
-- Version: 1.0
-- ============================================================
-- USAGE: Execute these queries against the TEST MySQL instance
-- using MySQL Workbench or CLI after functional test events.
-- Each section corresponds to a specific test verification goal.
-- ============================================================

-- ────────────────────────────────────────────────────────────
-- SECTION 1: USER REGISTRATION VALIDATION
-- Purpose: Confirm new user records are created correctly in
-- the database after successful registration via the UI/API.
-- ────────────────────────────────────────────────────────────

-- 1.1 Verify user was created with correct fields
-- Expected: 1 row returned with matching email, hashed password,
-- active status, and a valid created_at timestamp.
SELECT
    id,
    first_name,
    last_name,
    email,
    is_active,
    email_verified,
    created_at,
    updated_at
FROM users
WHERE email = 'testuser@ecommerce.com'
ORDER BY created_at DESC
LIMIT 1;

-- 1.2 Confirm password is stored as a hash (not plaintext)
-- Expected: The password column should NOT equal the raw input.
-- The stored value should look like a bcrypt hash ($2b$...).
SELECT
    id,
    email,
    password_hash,
    CASE
        WHEN password_hash = 'Test@1234'        THEN '❌ FAIL – Password stored as plaintext!'
        WHEN password_hash LIKE '$2%'           THEN '✅ PASS – bcrypt hash detected'
        WHEN password_hash LIKE '$argon2%'      THEN '✅ PASS – Argon2 hash detected'
        WHEN LENGTH(password_hash) >= 60        THEN '✅ PASS – Password appears hashed'
        ELSE '⚠️  WARN – Verify hashing algorithm'
    END AS password_storage_check
FROM users
WHERE email = 'testuser@ecommerce.com';

-- 1.3 Check no duplicate user records with same email
-- Expected: COUNT = 1. Any value > 1 indicates a uniqueness
-- constraint failure that must be reported as a Critical bug.
SELECT
    email,
    COUNT(*) AS record_count,
    CASE WHEN COUNT(*) = 1 THEN '✅ PASS' ELSE '❌ FAIL – Duplicate email' END AS status
FROM users
WHERE email = 'testuser@ecommerce.com'
GROUP BY email;

-- 1.4 Confirm email_verified defaults to 0 (false) on registration
-- Expected: email_verified = 0 for newly registered users.
SELECT
    id,
    email,
    email_verified,
    CASE WHEN email_verified = 0 THEN '✅ PASS' ELSE '❌ FAIL' END AS status
FROM users
WHERE email = 'testuser@ecommerce.com'
ORDER BY created_at DESC
LIMIT 1;

-- 1.5 Verify created_at and updated_at timestamps are populated
SELECT
    id,
    email,
    created_at,
    updated_at,
    CASE
        WHEN created_at IS NULL THEN '❌ FAIL – created_at is NULL'
        WHEN updated_at IS NULL THEN '❌ FAIL – updated_at is NULL'
        WHEN created_at > NOW() THEN '❌ FAIL – Future timestamp'
        ELSE '✅ PASS – Timestamps valid'
    END AS timestamp_check
FROM users
WHERE email = 'testuser@ecommerce.com';

-- 1.6 Count total users registered in the past 24 hours (sanity check)
SELECT COUNT(*) AS new_users_last_24h
FROM users
WHERE created_at >= NOW() - INTERVAL 24 HOUR;


-- ────────────────────────────────────────────────────────────
-- SECTION 2: ORDER RECORD VALIDATION AFTER CHECKOUT
-- Purpose: Confirm order data is persisted accurately in the
-- database after a successful checkout via UI/API.
-- ────────────────────────────────────────────────────────────

-- 2.1 Retrieve the most recently created order for a user
-- Expected: 1 row with correct status, user_id, and a positive total.
SELECT
    o.id            AS order_id,
    o.order_number,
    o.user_id,
    u.email         AS customer_email,
    o.status,
    o.subtotal,
    o.tax_amount,
    o.shipping_cost,
    o.total_amount,
    o.created_at
FROM orders o
INNER JOIN users u ON u.id = o.user_id
WHERE u.email = 'testuser@ecommerce.com'
ORDER BY o.created_at DESC
LIMIT 1;

-- 2.2 Verify order total = subtotal + tax + shipping
-- Expected: difference should be 0.00 (within rounding tolerance).
SELECT
    id,
    order_number,
    subtotal,
    tax_amount,
    shipping_cost,
    total_amount,
    (subtotal + tax_amount + shipping_cost) AS calculated_total,
    ABS(total_amount - (subtotal + tax_amount + shipping_cost)) AS discrepancy,
    CASE
        WHEN ABS(total_amount - (subtotal + tax_amount + shipping_cost)) < 0.01
        THEN '✅ PASS – Total matches'
        ELSE '❌ FAIL – Total mismatch!'
    END AS total_check
FROM orders
WHERE order_number = 'ORD-20250115-001';  -- Replace with actual order number from test

-- 2.3 Verify order items are persisted in order_items table
-- Expected: rows matching each product added to cart during checkout.
SELECT
    oi.id           AS order_item_id,
    oi.order_id,
    o.order_number,
    oi.product_id,
    p.name          AS product_name,
    oi.quantity,
    oi.unit_price,
    oi.line_total,
    CASE
        WHEN oi.line_total = (oi.quantity * oi.unit_price)
        THEN '✅ PASS – Line total correct'
        ELSE '❌ FAIL – Line total mismatch'
    END AS line_total_check
FROM order_items oi
INNER JOIN orders o ON o.id = oi.order_id
INNER JOIN products p ON p.id = oi.product_id
WHERE o.order_number = 'ORD-20250115-001';  -- Replace with actual order number

-- 2.4 Verify shipping address is stored for the order
SELECT
    osa.order_id,
    osa.first_name,
    osa.last_name,
    osa.address_line_1,
    osa.city,
    osa.state,
    osa.postal_code,
    osa.country,
    CASE
        WHEN osa.address_line_1 IS NULL OR osa.city IS NULL
        THEN '❌ FAIL – Required address fields null'
        ELSE '✅ PASS – Shipping address complete'
    END AS address_check
FROM order_shipping_addresses osa
INNER JOIN orders o ON o.id = osa.order_id
WHERE o.order_number = 'ORD-20250115-001';

-- 2.5 Confirm order appears in user's order history view
SELECT
    o.order_number,
    o.status,
    o.total_amount,
    o.created_at,
    COUNT(oi.id) AS item_count
FROM orders o
LEFT JOIN order_items oi ON oi.order_id = o.id
WHERE o.user_id = (SELECT id FROM users WHERE email = 'testuser@ecommerce.com')
GROUP BY o.id, o.order_number, o.status, o.total_amount, o.created_at
ORDER BY o.created_at DESC;

-- 2.6 Verify payment record was created for the order
SELECT
    p.id            AS payment_id,
    p.order_id,
    p.amount,
    p.currency,
    p.status        AS payment_status,
    p.method,
    p.transaction_ref,
    p.created_at
FROM payments p
INNER JOIN orders o ON o.id = p.order_id
WHERE o.order_number = 'ORD-20250115-001';


-- ────────────────────────────────────────────────────────────
-- SECTION 3: CART VALIDATION
-- Purpose: Validate that cart add, update, and remove operations
-- are correctly reflected in the database.
-- ────────────────────────────────────────────────────────────

-- 3.1 Verify cart is created for user and item was added
-- Expected: 1 or more rows in cart_items for the user's active cart.
SELECT
    c.id            AS cart_id,
    c.user_id,
    u.email,
    c.status        AS cart_status,
    ci.product_id,
    p.name          AS product_name,
    ci.quantity,
    ci.unit_price,
    (ci.quantity * ci.unit_price) AS line_subtotal,
    ci.created_at   AS item_added_at
FROM carts c
INNER JOIN users u         ON u.id = c.user_id
INNER JOIN cart_items ci   ON ci.cart_id = c.id
INNER JOIN products p      ON p.id = ci.product_id
WHERE u.email = 'testuser@ecommerce.com'
  AND c.status = 'active'
ORDER BY ci.created_at DESC;

-- 3.2 Validate cart quantity after increase operation
-- Expected: quantity = the value set via UI/API.
SELECT
    ci.id           AS cart_item_id,
    ci.cart_id,
    ci.product_id,
    p.name          AS product_name,
    ci.quantity,
    CASE
        WHEN ci.quantity > 0 THEN '✅ PASS – Quantity is positive'
        ELSE '❌ FAIL – Invalid quantity'
    END AS quantity_check,
    ci.updated_at
FROM cart_items ci
INNER JOIN carts c    ON c.id = ci.cart_id
INNER JOIN products p ON p.id = ci.product_id
INNER JOIN users u    ON u.id = c.user_id
WHERE u.email  = 'testuser@ecommerce.com'
  AND c.status = 'active'
  AND ci.product_id = 'PROD-101';  -- Replace with actual product ID used in test

-- 3.3 Confirm item is removed from cart_items table after deletion
-- Expected: 0 rows returned for the removed product in the active cart.
SELECT
    COUNT(*) AS remaining_items,
    CASE
        WHEN COUNT(*) = 0 THEN '✅ PASS – Item successfully removed from cart'
        ELSE '❌ FAIL – Item still present in cart after removal'
    END AS removal_check
FROM cart_items ci
INNER JOIN carts c ON c.id = ci.cart_id
INNER JOIN users u ON u.id = c.user_id
WHERE u.email  = 'testuser@ecommerce.com'
  AND c.status = 'active'
  AND ci.product_id = 'PROD-REMOVED-101';  -- Replace with removed product ID

-- 3.4 Validate cart total calculation matches line item sum
SELECT
    c.id            AS cart_id,
    SUM(ci.quantity * ci.unit_price)  AS calculated_subtotal,
    c.total_amount                    AS stored_total,
    ABS(SUM(ci.quantity * ci.unit_price) - c.total_amount) AS discrepancy,
    CASE
        WHEN ABS(SUM(ci.quantity * ci.unit_price) - c.total_amount) < 0.01
        THEN '✅ PASS – Cart total matches line items'
        ELSE '❌ FAIL – Cart total discrepancy!'
    END AS total_validation
FROM carts c
INNER JOIN cart_items ci ON ci.cart_id = c.id
INNER JOIN users u       ON u.id = c.user_id
WHERE u.email  = 'testuser@ecommerce.com'
  AND c.status = 'active'
GROUP BY c.id, c.total_amount;

-- 3.5 Verify cart status changes to 'ordered' after successful checkout
-- Expected: cart status = 'ordered' (not 'active') once checkout completes.
SELECT
    c.id,
    c.status,
    c.updated_at,
    CASE
        WHEN c.status = 'ordered'   THEN '✅ PASS – Cart converted to order'
        WHEN c.status = 'active'    THEN '❌ FAIL – Cart still active post-checkout'
        ELSE '⚠️  Status: ' || c.status
    END AS checkout_status_check
FROM carts c
INNER JOIN users u ON u.id = c.user_id
WHERE u.email = 'testuser@ecommerce.com'
ORDER BY c.updated_at DESC
LIMIT 1;


-- ────────────────────────────────────────────────────────────
-- SECTION 4: PRODUCT & INVENTORY VALIDATION
-- ────────────────────────────────────────────────────────────

-- 4.1 Verify product inventory is decremented after order
-- Expected: stock_quantity decreased by the ordered quantity.
SELECT
    p.id,
    p.name,
    p.sku,
    p.stock_quantity  AS current_stock,
    p.updated_at      AS last_updated
FROM products p
WHERE p.id = 'PROD-101';

-- 4.2 Confirm out-of-stock flag is set when stock = 0
SELECT
    id,
    name,
    stock_quantity,
    is_active,
    CASE
        WHEN stock_quantity <= 0 AND is_active = 0 THEN '✅ PASS – Correctly marked inactive/OOS'
        WHEN stock_quantity <= 0 AND is_active = 1 THEN '❌ FAIL – Should be inactive when OOS'
        WHEN stock_quantity > 0 AND is_active = 1  THEN '✅ PASS – In stock and active'
        ELSE '⚠️  Review status'
    END AS stock_status_check
FROM products
WHERE stock_quantity = 0;


-- ────────────────────────────────────────────────────────────
-- SECTION 5: ADMIN / SECURITY VALIDATION
-- ────────────────────────────────────────────────────────────

-- 5.1 Verify admin user has correct role in database
SELECT
    u.id,
    u.email,
    r.name          AS role_name,
    ur.created_at   AS role_assigned_at
FROM users u
INNER JOIN user_roles ur ON ur.user_id = u.id
INNER JOIN roles r       ON r.id = ur.role_id
WHERE u.email = 'admin@ecommerce.com';

-- 5.2 Confirm regular user does NOT have admin role
SELECT
    u.email,
    COUNT(ur.id)    AS admin_role_count,
    CASE
        WHEN COUNT(ur.id) = 0 THEN '✅ PASS – No admin role'
        ELSE '❌ FAIL – User has admin role!'
    END AS role_check
FROM users u
LEFT JOIN user_roles ur ON ur.user_id = u.id
LEFT JOIN roles r       ON r.id = ur.role_id AND r.name = 'admin'
WHERE u.email = 'testuser@ecommerce.com'
GROUP BY u.email;


-- ────────────────────────────────────────────────────────────
-- SECTION 6: DATA INTEGRITY SUMMARY QUERIES
-- Purpose: Run these at end of test cycle for a data health check.
-- ────────────────────────────────────────────────────────────

-- 6.1 Orders without any order_items (orphan orders)
SELECT COUNT(*) AS orphan_orders
FROM orders o
WHERE NOT EXISTS (
    SELECT 1 FROM order_items oi WHERE oi.order_id = o.id
);

-- 6.2 Cart items pointing to non-existent products (broken FK)
SELECT COUNT(*) AS broken_cart_items
FROM cart_items ci
WHERE NOT EXISTS (
    SELECT 1 FROM products p WHERE p.id = ci.product_id
);

-- 6.3 Orders with NULL user_id (data integrity issue)
SELECT COUNT(*) AS orders_without_user
FROM orders
WHERE user_id IS NULL;

-- 6.4 Overall test data summary
SELECT
    (SELECT COUNT(*) FROM users       WHERE created_at >= NOW() - INTERVAL 7 DAY) AS users_this_week,
    (SELECT COUNT(*) FROM orders      WHERE created_at >= NOW() - INTERVAL 7 DAY) AS orders_this_week,
    (SELECT COUNT(*) FROM cart_items  WHERE created_at >= NOW() - INTERVAL 7 DAY) AS cart_items_this_week,
    (SELECT COUNT(*) FROM products    WHERE is_active = 1)                          AS active_products,
    (SELECT COUNT(*) FROM products    WHERE stock_quantity = 0)                     AS out_of_stock_products;

-- ============================================================
-- END OF DATABASE TESTING QUERIES
-- QA Project – E-Commerce Web Application
-- ============================================================
