-- Горизонтальное шардинг shops по региону
CREATE TABLE shops_region_a (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    location VARCHAR(100),
    rating DECIMAL(3,2),
    INDEX idx_region_a (id, location)
) ENGINE=InnoDB;

CREATE TABLE shops_region_b LIKE shops_region_a;

CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    book_id INT,
    shop_id INT,
    date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'new',
    INDEX idx_orders (user_id, book_id)
) ENGINE=InnoDB;

-- Тестовые данные
INSERT INTO shops_region_a VALUES 
(1, 'КнигаМир Москва', 'Москва', 4.8),
(2, 'Буква СПб', 'Санкт-Петербург', 4.5);

INSERT INTO shops_region_b VALUES 
(3, 'ЧитайКниги Новосиб', 'Новосибирск', 4.2);
