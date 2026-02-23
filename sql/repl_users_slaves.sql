-- Подключить к мастеру (заменить File/Position)
CHANGE MASTER TO 
    MASTER_HOST='mysql_users_master',
    MASTER_USER='repl',
    MASTER_PASSWORD='replpass',
    MASTER_LOG_FILE='mysql-bin.000003',
    MASTER_LOG_POS=5156;

START SLAVE;
SHOW SLAVE STATUS\G;
