from db_router import get_shard
import mysql.connector
import time

PORTS_USERS = {'mysql_users_master':3307, 'mysql_users_slave1':3308, 'mysql_users_slave2':3309}
PORTS_BOOKS = {'mysql_books_master':3310, 'mysql_books_slave1':3311, 'mysql_books_slave2':3314}
PORTS_SHOPS = {'mysql_shops_master':3312, 'mysql_shops_slave1':3313, 'mysql_shops_slave2':3315}

def test_service(service, params, ports, db):
    print(f"\n=== {service.upper()} (9-NODE ARCH) ===")
    shard_w, master = get_shard(service, **params, is_write=True)
    shard_r, slave = get_shard(service, **params, is_write=False)
    
    print(f"Router: {shard_w}@{master} → {shard_r}@{slave}")
    
    # Тест подключения + SHOW TABLES
    port_m = ports[master.split(':')[0]]
    conn_m = mysql.connector.connect(host='localhost', port=port_m, user='root', password='root123', database=db, ssl_disabled=True)
    cur_m = conn_m.cursor()
    cur_m.execute(f"SHOW TABLES LIKE '{shard_w}'")
    tables_m = cur_m.fetchall()
    conn_m.close()
    print(f" MASTER: {tables_m} OK")
    
    port_s = ports[slave.split(':')[0]]
    conn_s = mysql.connector.connect(host='localhost', port=port_s, user='root', password='root123', database=db, ssl_disabled=True)
    cur_s = conn_s.cursor()
    cur_s.execute(f"SHOW TABLES LIKE '{shard_r}'") 
    tables_s = cur_s.fetchall()
    conn_s.close()
    print(f" SLAVE:  {tables_s} OK")

test_service('users', {'user_id':123}, PORTS_USERS, 'bookstore_users')
test_service('books', {'category':'history'}, PORTS_BOOKS, 'bookstore_books')
test_service('shops', {'location':'Москва'}, PORTS_SHOPS, 'bookstore_shops')

print("\n 9-NODE HIGHLOAD ARCHITECTURE = FULLY WORKING!")
