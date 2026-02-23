#db_router.py
SHARDS = {
    'users': {
        'master': 'mysql_users_master:3306',
        'slaves': ['mysql_users_slave1:3306', 'mysql_users_slave2:3306']
    },
    'books': {
        'master': 'mysql_books_master:3306',
        'slaves': ['mysql_books_slave1:3306', 'mysql_books_slave2:3306']
    },
    'shops': {
        'master': 'mysql_shops_master:3306',
        'slaves': ['mysql_shops_slave1:3306', 'mysql_shops_slave2:3306']
    }
}

def get_shard(table, user_id=None, category=None, location=None, is_write=False):
    if table == 'users':
        # ФИКС: используем ТОЛЬКО 2 шарда (slave1/slave2)
        shard_num = user_id % 2 + 1  
        slaves = SHARDS['users']['slaves']
        host = SHARDS['users']['master'] if is_write else slaves[shard_num - 1]
        return f"users_shard{shard_num}", host
        
    elif table == 'books':
        shard = 'fiction' if 'fiction' in (category or '').lower() else 'nonfiction'
        slaves = SHARDS['books']['slaves']
        host = SHARDS['books']['master'] if is_write else slaves[0]
        return f"books_{shard}", host
        
    elif table == 'shops':
        shard = 'region_a' if location in ['Москва', 'Санкт-Петербург'] else 'region_b'
        slaves = SHARDS['shops']['slaves']
        host = SHARDS['shops']['master'] if is_write else slaves[0]
        return f"shops_{shard}", host
