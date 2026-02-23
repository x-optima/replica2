-- Горизонтальное шардинг books по категории
CREATE TABLE books_fiction (
    id INT PRIMARY KEY,
    title VARCHAR(200),
    author VARCHAR(100),
    isbn VARCHAR(20) UNIQUE,
    price DECIMAL(8,2),
    category VARCHAR(50),
    stock_count INT,
    CHECK (category LIKE '%Fiction%'),
    INDEX idx_fiction (id, category)
) ENGINE=InnoDB;

CREATE TABLE books_nonfiction LIKE books_fiction;

-- Тестовые данные
INSERT INTO books_fiction VALUES 
(1, 'Война и мир', 'Толстой', '1234567890', 1500.00, 'Fiction', 50),
(2, 'Преступление и наказание', 'Достоевский', '0987654321', 1200.00, 'Fiction', 30);

INSERT INTO books_nonfiction VALUES 
(3, 'Искусство программирования', 'Кнуут', '1111111111', 5000.00, 'Non-fiction', 10);
