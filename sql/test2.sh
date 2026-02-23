echo "=== ТЕСТ 9 NODES: РЕПЛИКАЦИЯ + ШАРДИНГ ==="

# 1. ПРОВЕРКА РЕПЛИКАЦИИ (Slave_IO_Running + Slave_SQL_Running)
echo "СТАТУС РЕПЛИКАЦИИ:"
for service in users books shops; do
  echo -e "\n${service^^}:"
  docker exec mysql_${service}_slave1 mysql -u root -proot123 -e "SHOW SLAVE STATUS\G" | grep -E "(Slave_IO_Running|Slave_SQL_Running)"
done

# 2. ТЕСТ ШАРДИНГА (INSERT → Master → READ → Slave)
echo -e "\n=== LIVE ТЕСТ РЕПЛИКАЦИИ ==="

# USERS: shard2 → Master → Slave2  
echo "USERS shard2:"
docker exec mysql_users_master mysql -u root -proot123 bookstore_users -e "
  INSERT INTO users_shard2 (id,name) VALUES (9999,'TEST_USER') ON DUPLICATE KEY UPDATE name='TEST_USER';
"
sleep 3
docker exec mysql_users_slave2 mysql -u root -proot123 bookstore_users -e "
  SELECT id,name FROM users_shard2 WHERE id=9999;
"

# BOOKS: nonfiction → Master → Slave1
echo -e "\nBOOKS nonfiction:"
docker exec mysql_books_master mysql -u root -proot123 bookstore_books -e "
  INSERT INTO books_nonfiction (id,title) VALUES (9999,'TEST_BOOK') ON DUPLICATE KEY UPDATE title='TEST_BOOK';
"
sleep 3
docker exec mysql_books_slave1 mysql -u root -proot123 bookstore_books -e "
  SELECT id,title FROM books_nonfiction WHERE id=9999;
"

# SHOPS: region_a → Master → Slave1
echo -e "\nSHOPS region_a:"
docker exec mysql_shops_master mysql -u root -proot123 bookstore_shops -e "
  INSERT INTO shops_region_a (id,name,location,rating) VALUES (9999,'TEST_SHOP','Москва',5.0) ON DUPLICATE KEY UPDATE name='TEST_SHOP';
"
sleep 3
docker exec mysql_shops_slave1 mysql -u root -proot123 bookstore_shops -e "
  SELECT id,name FROM shops_region_a WHERE id=9999;
"

# 3. DB ROUTER ТЕСТ (автоматический роутинг)
echo -e "\n=== DB ROUTER ТЕСТ ==="
python3 -c "
from db_router import get_shard
print('USERS (123):', get_shard('users', user_id=123, is_write=True))
print('BOOKS (history):', get_shard('books', category='history', is_write=False))
print('SHOPS (Москва):', get_shard('shops', location='Москва', is_write=True))
"

echo -e "\nТЕСТ ЗАВЕРШЕН!"
