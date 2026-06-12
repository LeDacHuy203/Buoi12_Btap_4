CREATE DATABASE buoi12_btap_4;


CREATE TABLE products
(
    product_id SERIAL PRIMARY KEY,
    name       VARCHAR(50),
    price      NUMERIC(10, 2)
);

INSERT INTO products(name, price)
VALUES ('Laptop', 2000),
       ('Phone', 1000),
       ('Keyboard', 500);

CREATE TABLE orders
(
    order_id     SERIAL PRIMARY KEY,
    product_id   INT REFERENCES products (product_id),
    quantity     INT,
    total_amount NUMERIC
);

CREATE OR REPLACE FUNCTION calculate_total_amount()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS
$$
DECLARE
    product_price NUMERIC(10,2);
BEGIN

    SELECT price
    INTO product_price
    FROM products
    WHERE product_id = NEW.product_id;

    IF product_price IS NULL THEN
        RAISE EXCEPTION 'San pham % khong ton tai',
            NEW.product_id;
    END IF;

    NEW.total_amount := NEW.quantity * product_price;

    RETURN NEW;
END;
$$;

CREATE TRIGGER before_insert_orders
    BEFORE INSERT
    ON orders
    FOR EACH ROW
EXECUTE FUNCTION
    calculate_total_amount();



INSERT INTO orders(product_id, quantity)
VALUES (1,5);
SELECT * FROM orders;