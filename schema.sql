-- MySQL 8; run in a new empty database
CREATE TABLE customers(id INT PRIMARY KEY, name VARCHAR(100) NOT NULL);
CREATE TABLE products(id INT PRIMARY KEY, name VARCHAR(100) NOT NULL, price DECIMAL(10,2) NOT NULL CHECK(price>=0));
CREATE TABLE orders(id INT PRIMARY KEY, customer_id INT NOT NULL, order_date DATE NOT NULL, FOREIGN KEY(customer_id) REFERENCES customers(id));
CREATE TABLE order_items(order_id INT, product_id INT, quantity INT NOT NULL CHECK(quantity>0), unit_price DECIMAL(10,2) NOT NULL CHECK(unit_price>=0), PRIMARY KEY(order_id,product_id), FOREIGN KEY(order_id) REFERENCES orders(id), FOREIGN KEY(product_id) REFERENCES products(id));
INSERT INTO customers VALUES(1,'Sample Customer'),(2,'Demo Customer');
INSERT INTO products VALUES(1,'Notebook',100),(2,'Pen',20);
INSERT INTO orders VALUES(1,1,'2026-01-01'),(2,2,'2026-01-02');
INSERT INTO order_items VALUES(1,1,2,100),(1,2,3,20),(2,2,5,20);
CREATE VIEW order_totals AS SELECT order_id,SUM(quantity*unit_price) AS total FROM order_items GROUP BY order_id;
SELECT c.name, o.id, t.total FROM customers c JOIN orders o ON c.id=o.customer_id JOIN order_totals t ON o.id=t.order_id;
SELECT p.name,SUM(i.quantity) AS units_sold FROM products p JOIN order_items i ON p.id=i.product_id GROUP BY p.id,p.name ORDER BY units_sold DESC;
SELECT name FROM customers WHERE id IN (SELECT customer_id FROM orders WHERE id IN (SELECT order_id FROM order_totals WHERE total>150));
DELIMITER //
CREATE PROCEDURE CustomerOrders(IN customer INT)
BEGIN
 SELECT o.id,t.total FROM orders o JOIN order_totals t ON o.id=t.order_id WHERE o.customer_id=customer;
END //
DELIMITER ;
CALL CustomerOrders(1);
