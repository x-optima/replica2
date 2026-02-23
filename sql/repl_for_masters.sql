-- Создать реплика пользователя
CREATE USER 'repl'@'%' IDENTIFIED BY 'replpass';
GRANT REPLICATION SLAVE ON *.* TO 'repl'@'%';

-- Показать статус для slave
SHOW MASTER STATUS;
-- Записать File и Position
