CREATE TABLE customers (
    id INT PRIMARY KEY,
    name VARCHAR(255),
    email VARCHAR(255),
    country VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE orders (
    id INT PRIMARY KEY,
    customer_id INT,
    order_date DATE,
    total DECIMAL(10, 2),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE products (
    id INT PRIMARY KEY,
    name VARCHAR(255),
    price DECIMAL(10, 2)
);

CREATE TABLE order_items (
    id INT PRIMARY KEY,
    order_id INT,
    product_id INT,
    quantity INT,
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);

CREATE TRIGGER trg_insert_orders
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    INSERT INTO order_items (order_id, product_id, quantity)
    SELECT NEW.id, p.id, 1
    FROM products p
    WHERE p.id NOT IN (SELECT product_id FROM order_items WHERE order_id = NEW.id)
    LIMIT 1;
END;

CREATE TRIGGER trg_update_orders
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF NEW.total <> OLD.total THEN
        UPDATE order_items
        SET quantity = quantity * (NEW.total / OLD.total)
        WHERE order_id = NEW.id;
    END IF;
END;

CREATE TRIGGER trg_insert_customers
AFTER INSERT ON customers
FOR EACH ROW
BEGIN
    INSERT INTO orders (customer_id, order_date, total)
    VALUES (NEW.id, CURRENT_DATE, 0);
END;

CREATE TRIGGER trg_update_customers
AFTER UPDATE ON customers
FOR EACH ROW
BEGIN
    IF NEW.country <> OLD.country THEN
        UPDATE orders
        SET order_date = CURRENT_DATE
        WHERE customer_id = NEW.id;
    END IF;
END;

INSERT INTO customers (id, name, email, country)
VALUES (1, 'John Doe', 'john@example.com', 'USA');

INSERT INTO products (id, name, price)
VALUES (1, 'Product A', 10.99),
       (2, 'Product B', 5.99),
       (3, 'Product C', 7.99);

INSERT INTO orders (id, customer_id, order_date, total)
VALUES (1, 1, '2022-01-01', 0);

UPDATE orders
SET total = 10.99
WHERE id = 1;

UPDATE customers
SET country = 'Canada'
WHERE id = 1;

SELECT * FROM customers;
SELECT * FROM orders;
SELECT * FROM products;
SELECT * FROM order_items;