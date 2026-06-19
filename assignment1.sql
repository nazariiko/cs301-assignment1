with orders_summary as (
    select
        o.order_id,
        o.customer_id,
        o.order_date,
        coalesce(sum(od.quantity * p.price), 0) as total_sum
    from orders o
    left join order_details od on od.order_id = o.order_id
    left join products p on p.product_id = od.product_id
    group by o.order_id, o.customer_id, o.order_date
),
june_orders_summary as (
    select * from orders_summary
    where extract(year from order_date) = 2026 and extract(month from order_date) = 6
),
july_orders_summary as (
    select * from orders_summary
    where extract(year from order_date) = 2026 and extract(month from order_date) = 7
)
select
    combined_data.order_id,
    p.product_name,
    ctg.category_name,
    c.customer_id,
    c.first_name,
    c.last_name,
    combined_data.month_name,
    combined_data.total_sum,
    combined_data.order_date
from (
    select order_id, customer_id, total_sum, order_date, 'Червень' AS month_name FROM june_orders_summary
    union all
    SELECT order_id, customer_id, total_sum, order_date, 'Липень' AS month_name FROM july_orders_summary
) as combined_data
left join customers c on c.customer_id = combined_data.customer_id
left join order_details od on od.order_id = combined_data.order_id
left join products p on p.product_id = od.product_id
left join categories ctg on ctg.category_id = p.category_id
where combined_data.total_sum > 0
order by month_name desc, total_sum desc;



-- -- 1. КАТЕГОРІЇ ТОВАРІВ (Categories)
-- CREATE TABLE categories (
--     category_id INT PRIMARY KEY,
--     category_name VARCHAR(50) NOT NULL
-- );
--
-- INSERT INTO categories (category_id, category_name) VALUES
-- (1, 'Електроніка'),
-- (2, 'Одяг'),
-- (3, 'Книги');
--
-- -- 2. ТОВАРИ (Products)
-- CREATE TABLE products (
--     product_id INT PRIMARY KEY,
--     product_name VARCHAR(100) NOT NULL,
--     price DECIMAL(10, 2) NOT NULL,
--     category_id INT,
--     FOREIGN KEY (category_id) REFERENCES categories(category_id)
-- );
--
-- INSERT INTO products (product_id, product_name, price, category_id) VALUES
-- (101, 'Смартфон', 15000.00, 1),
-- (102, 'Ноутбук', 35000.00, 1),
-- (103, 'Футболка', 450.00, 2),
-- (104, 'Джинси', 1200.00, 2),
-- (105, 'SQL для початківців', 350.00, 3);
--
-- -- 3. КЛІЄНТИ (Customers)
-- CREATE TABLE customers (
--     customer_id INT PRIMARY KEY,
--     first_name VARCHAR(50) NOT NULL,
--     last_name VARCHAR(50) NOT NULL,
--     city VARCHAR(50)
-- );
--
-- INSERT INTO customers (customer_id, first_name, last_name, city) VALUES
-- (1, 'Іван', 'Петренко', 'Київ'),
-- (2, 'Марія', 'Коваленко', 'Львів'),
-- (3, 'Олександр', 'Шевченко', 'Одеса');
--
-- -- 4. СПІВРОБІТНИКИ / МЕНЕДЖЕРИ (Employees)
-- CREATE TABLE employees (
--     employee_id INT PRIMARY KEY,
--     employee_name VARCHAR(100) NOT NULL,
--     position VARCHAR(50)
-- );
--
-- INSERT INTO employees (employee_id, employee_name, position) VALUES
-- (91, 'Олена Бондар', 'Старший менеджер'),
-- (92, 'Дмитро Ткаченко', 'Менеджер з продажів');
--
-- -- 5. ЗАМОВЛЕННЯ (Orders)
-- CREATE TABLE orders (
--     order_id INT PRIMARY KEY,
--     customer_id INT,
--     employee_id INT,
--     order_date DATE,
--     FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
--     FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
-- );
--
-- INSERT INTO orders (order_id, customer_id, employee_id, order_date) VALUES
-- (501, 1, 92, '2026-06-15'),
-- (502, 2, 91, '2026-06-16'),
-- (503, 3, 92, '2026-06-17');
--
-- -- 6. ДЕТАЛІ ЗАМОВЛЕННЯ (Order Details) — зв'язок багатьох до багатьох між Orders та Products
-- CREATE TABLE order_details (
--     order_id INT,
--     product_id INT,
--     quantity INT NOT NULL,
--     PRIMARY KEY (order_id, product_id),
--     FOREIGN KEY (order_id) REFERENCES orders(order_id),
--     FOREIGN KEY (product_id) REFERENCES products(product_id)
-- );
--
-- INSERT INTO order_details (order_id, product_id, quantity) VALUES
-- (501, 101, 1), -- Іван купив Смартфон
-- (501, 103, 2), -- Іван купив 2 Футболки
-- (502, 102, 1), -- Марія купила Ноутбук
-- (502, 105, 1), -- Марія купила Книгу
-- (503, 104, 1); -- Олександр купив Джинси
--
-- -- ====================================================================
-- -- 1. ДОДАЄМО НОВІ КАТЕГОРІЇ ТА ТОВАРИ
-- -- ====================================================================
-- INSERT INTO categories (category_id, category_name) VALUES
-- (4, 'Спорт та відпочинок'),
-- (5, 'Косметика');
--
-- INSERT INTO products (product_id, product_name, price, category_id) VALUES
-- (106, 'Кросівки для бігу', 2800.00, 4),
-- (107, 'Футбольний м''яч', 950.00, 4),
-- (108, 'Зволожуючий крем', 600.00, 5),
-- (109, 'Парфуми Premium', 4200.00, 5),
-- (110, 'Планшет 10 дюймів', 12000.00, 1);
--
--
-- -- ====================================================================
-- -- 2. ДОДАЄМО НОВИХ КЛІЄНТІВ (у т.ч. тих, хто нічого не купить)
-- -- ====================================================================
-- INSERT INTO customers (customer_id, first_name, last_name, city) VALUES
-- (4, 'Андрій', 'Козак', 'Харків'),
-- (5, 'Юлія', 'Лисенко', 'Дніпро'),
-- (6, 'Олег', 'Гончар', 'Київ'),
-- (7, 'Наталія', 'Мороз', 'Полтава'),     -- Клієнт без замовлень
-- (8, 'Дмитро', 'Павленко', 'Запоріжжя'); -- Клієнт без замовлень
--
--
-- -- ====================================================================
-- -- 3. ДОДАЄМО НОВИХ СПІВРОБІТНИКІВ
-- -- ====================================================================
-- INSERT INTO employees (employee_id, employee_name, position) VALUES
-- (93, 'Анна Семенюк', 'Молодший менеджер'),
-- (94, 'Віталій Кравченко', 'Керівник відділу');
--
--
-- -- ====================================================================
-- -- 4. ДОДАЄМО ЗАМОВЛЕННЯ (різні дати: травень, червень, липень 2026)
-- -- ====================================================================
-- INSERT INTO orders (order_id, customer_id, employee_id, order_date) VALUES
-- -- Травневі замовлення (мають відсікатися у CTE за червень)
-- (504, 1, 93, '2026-05-20'),
-- (505, 4, 91, '2026-05-28'),
--
-- -- Червневі замовлення (основні для нашої попередньої задачі)
-- (506, 4, 92, '2026-06-02'),
-- (507, 5, 93, '2026-06-10'),
-- (508, 6, 94, '2026-06-14'),
-- (509, 1, 91, '2026-06-20'),
-- (510, 2, 92, '2026-06-25'),
--
-- -- Липневі замовлення (мають відсікатися у CTE за червень)
-- (511, 5, 94, '2026-07-01'),
-- (512, 6, 93, '2026-07-04');
--
--
-- -- ====================================================================
-- -- 5. ДОДАЄМО ДЕТАЛІ ЗАМОВЛЕНЬ (через які рахуються суми)
-- -- ====================================================================
-- INSERT INTO order_details (order_id, product_id, quantity) VALUES
-- -- До замовлення 504 (Травень)
-- (504, 105, 2), -- Книги
-- -- До замовлення 505 (Травень)
-- (505, 106, 1), -- Кросівки
--
-- -- До замовлення 506 (Червень)
-- (506, 101, 1), -- Смартфон
-- (506, 107, 1), -- М'яч
-- -- До замовлення 507 (Червень)
-- (507, 108, 3), -- Косметика (Крем)
-- -- До замовлення 508 (Червень)
-- (508, 102, 1), -- Ноутбук
-- (508, 110, 1), -- Планшет
-- -- До замовлення 509 (Червень)
-- (509, 103, 4), -- Футболки
-- (509, 104, 2), -- Джинси
-- -- До замовлення 510 (Червень)
-- (510, 109, 1), -- Парфуми
--
-- -- До замовлення 511 (Липень)
-- (511, 106, 1), -- Кросівки
-- -- До замовлення 512 (Липень)
-- (512, 101, 1); -- Смартфон
