-- Горизонтальное шардинг users по user_id % 4
CREATE TABLE users_shard1 (
    id INT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    password_hash VARCHAR(255),
    registration_date TIMESTAMP,
    balance DECIMAL(10,2),
    INDEX idx_shard1 (id)
) ENGINE=InnoDB;

CREATE TABLE users_shard2 LIKE users_shard1;
CREATE TABLE users_shard3 LIKE users_shard1;
CREATE TABLE users_shard4 LIKE users_shard1;

-- Тестовые данные
INSERT INTO users_shard1 (id, name, email, registration_date, balance) VALUES 
(1, 'Иван', 'ivan@test.ru', NOW(), 1000.00),
(5, 'Мария', 'maria@test.ru', NOW(), 500.00);

INSERT INTO users_shard2 (id, name, email, registration_date, balance) VALUES 
(2, 'Петр', 'petr@test.ru', NOW(), 2000.00);
