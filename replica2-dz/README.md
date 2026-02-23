# Домашнее задание к занятию "Репликация и масштабирование. Часть 2" - Кучин Виталий



### Инструкция по выполнению домашнего задания

   1. Сделайте `fork` данного репозитория к себе в Github и переименуйте его по названию или номеру занятия, например, https://github.com/имя-вашего-репозитория/git-hw или  https://github.com/имя-вашего-репозитория/7-1-ansible-hw).
   2. Выполните клонирование данного репозитория к себе на ПК с помощью команды `git clone`.
   3. Выполните домашнее задание и заполните у себя локально этот файл README.md:
      - впишите вверху название занятия и вашу фамилию и имя
      - в каждом задании добавьте решение в требуемом виде (текст/код/скриншоты/ссылка)
      - для корректного добавления скриншотов воспользуйтесь [инструкцией "Как вставить скриншот в шаблон с решением](https://github.com/netology-code/sys-pattern-homework/blob/main/screen-instruction.md)
      - при оформлении используйте возможности языка разметки md (коротко об этом можно посмотреть в [инструкции  по MarkDown](https://github.com/netology-code/sys-pattern-homework/blob/main/md-instruction.md))
   4. После завершения работы над домашним заданием сделайте коммит (`git commit -m "comment"`) и отправьте его на Github (`git push origin`);
   5. Для проверки домашнего задания преподавателем в личном кабинете прикрепите и отправьте ссылку на решение в виде md-файла в вашем Github.
   6. Любые вопросы по выполнению заданий спрашивайте в чате учебной группы и/или в разделе “Вопросы по заданию” в личном кабинете.
   
Желаем успехов в выполнении домашнего задания!
   
### Дополнительные материалы, которые могут быть полезны для выполнения задания

1. [Руководство по оформлению Markdown файлов](https://gist.github.com/Jekins/2bf2d0638163f1294637#Code)

---

### Задание 1
Масштабирование баз данных с помощью master-slave репликации позволяет эффективно распределять нагрузку и повышать отказоустойчивость. 

***Активный master и пассивный slave***   
Cхема сочетает производительность с высокой доступностью: запросы на чтение распределяются между master (для записи) и slave, что ускоряет обработку. При сбое master возможен быстрый failover — slave становится новым master без значительного downtime.

В пассивном режиме slave служит резервом, минимизируя риски потери данных и обеспечивая непрерывность сервиса.
​

***Master и несколько slave***  
Добавление множества slave значительно разгружает master от чтения, распределяя SELECT-запросы по репликам, что повышает общую пропускную способность системы. Избыточность растет пропорционально числу slave, усиливая доступность и fault tolerance.

Это идеально для read-heavy нагрузок, типичных в веб-приложениях, где чтение доминирует над записью. 


### Задание 2

План горизонтального и вертикального шардинга для базы данных с таблицами **пользователи**, **книги** и **магазины** позволит эффективно распределить нагрузку и данные.  
Вертикальный шардинг разделит таблицы по бизнес-логике, а горизонтальный — разобьёт крупные таблицы на шарды по ключу.

***Вертикальный шардинг***  
Разделяем таблицы по смысловым доменам на отдельные серверы БД.

| **DB1 (Пользователи)** | **DB2 (Каталог)** | **DB3 (Продажи)** |
|----------------------|-----------------|-----------------|
| **users** (*id, name, email, password_hash, registration_date, balance*) | **books** (*id, title, author, isbn, price, category, stock_count*) | **shops** (*id, name, location, rating*), **orders** (*user_id, book_id, shop_id, date, status*) |  


**Принципы разграничения:**  
**DB1** — вся информация о клиентах (регистрация, профиль, баланс).  
**DB2** — каталог товаров (книги с характеристиками).  
**DB3** — транзакции и магазины (заказы с JOIN между пользователями, книгами и магазинами).  

**Режимы серверов:**  
Каждый сервер работает в master-slave репликации (master для записи, slaves для чтения).  
DB1 — read/write,  
DB2/DB3 — преимущественно read с редкими write.

**Горизонтальный шардинг**  
Дробим крупные таблицы по ключу (hash или range) на несколько шардов.  
**users** - 4 шарда по hash(user_id % 4):  
*Shard1:* user_id 1-25%,  
*Shard2:* 26-50%,  
*Shard3:* 51-75%,  
*Shard4:* 76-100%,  
**books** - 3 шарда по hash(book_id % 3) или по категории (Fiction/Non-fiction).  
**shops** - 2 шарда по региону (location_hash % 2).  

**Разбивка между БД:**  
Вертикальный шардинг остается базой:  
**DB1 (Users)**: горизонтально шардируется на Users_Shard1, Users_Shard2  
**DB2 (Books)**: горизонтально на Books_Shard1, Books_Shard2    
**DB3 (Shops/Orders)**: Shops_Shard1, Shops_Shard2  
Приложение знает, куда маршрутизировать запрос по user_id/book_id (шардинг-ключ).  

**Блок-схема**  
```mermaid
graph TB
    App[Приложение<br/>Router по shard_key]
    
    %% Вертикальные шарды
    DB1[DB1: Пользователи<br/>Master + Slaves]
    DB2[DB2: Книги<br/>Master + Slaves] 
    DB3[DB3: Магазины/Заказы<br/>Master + Slaves]
    
    %% Горизонтальные шарды внутри вертикальных
    subgraph Users_Sharding["Горизонтальный шардинг DB1"]
        U1[Users_Shard1<br/>user_id 0-25%]
        U2[Users_Shard2<br/>user_id 26-50%]
        U3[Users_Shard3<br/>user_id 51-75%]
        U4[Users_Shard4<br/>user_id 76-100%]
    end
    
    subgraph Books_Sharding["Горизонтальный шардинг DB2"]
        B1[Books_Shard1<br/>Fiction]
        B2[Books_Shard2<br/>Non-fiction]
    end
    
    subgraph Shops_Sharding["Горизонтальный шардинг DB3"]
        S1[Shops_Shard1<br/>Регион A]
        S2[Shops_Shard2<br/>Регион B]
    end
    
    App --> DB1
    App --> DB2
    App --> DB3
    DB1 -.-> U1 & U2 & U3 & U4
    DB2 -.-> B1 & B2
    DB3 -.-> S1 & S2
    
    classDef master fill:#90EE90
    classDef slave fill:#ADD8E6
    class U1,U2,B1,S1 master
```
**Режимы работы серверов**  
**Master (активный)**: Все шарды принимают WRITE (INSERT/UPDATE/DELETE). Один master на шард.  
**Slave (реплика passive)**: Только READ (SELECT). Несколько slaves для распределения чтения и failover.  
**Failover**: При падении master slave продвигается через pacemaker/Patroni (downtime < 30 сек).  

***Пошаговый план внедрения:***
Вертикальный шардинг (разделить таблицы).  
Репликация master-slave на каждом вертикальном шарде.  
Горизонтальное шардирование крупных таблиц (users/books).  
Router в приложении (по hash_id).  
Тестирование JOIN'ов через application-level joins.  

### Задание 3

1) Создаем dockerfile и в нём 9 контейнеров MySQL: 3 вертикальных шарда (каждый с master + 2 slaves) для полной отказоустойчивости.  
mysql_users_master:3307     (Пользователи Master)  
mysql_users_slave1:3308     (Пользователи Slave 1)    
mysql_users_slave2:3309     (Пользователи Slave 2)  
mysql_books_master:3310     (Книги Master)  
mysql_books_slave1:3311     (Книги Slave 1)  
mysql_books_slave2:3314     (Книги Slave 2)  
mysql_shops_master:3312     (Магазины Master)  
mysql_shops_slave1:3313     (Магазины Slave 1)  
mysql_shops_slave2:3315     (Магазины Slave 2)  
 
2)Создаем таблицы для каждого мастера (users, books, shops) используя скрипт из файлов users_master.sql, books_master.sql и shops_master.sql.  
3) Подключаемся к каждому мастеру, создаем пользователя для репликации и настраиваем репликацию. Запоминаем **File** и **Position**.       
**users_master**  
USERS Master (3307): mysql-bin.000003:5156
**books_master**  
BOOKS Master (3310): mysql-bin.000003:2601
**shops_master**   
SHOPS Master (3312): mysql-bin.000003:2837
4) Создаем таблицы на slaves так как DDL операции (CREATE TABLE) не реплицируются.   
5) Теперь для slaves создаем файлы настройки репликации, подставляем туда FILE и POSITION, покдлючаемся по очереди к каждому slave1/slave2 соответственно БД users, books, shops, вставляем в консоль mysql код и настриваем репликацию.  
6) Отображаем диаграммы БД из графического клиента DBeaver для всех нод.  
7)   
**Полная структура нод**  

| ШАРД  | MASTER             | SLAVE 1            | SLAVE 2            | ПОРТЫ             |
|-------|--------------------|--------------------|--------------------|-------------------|
| USERS | mysql_users_master | mysql_users_slave1 | mysql_users_slave2 | 3307(M),3308(S1),3309(S2) |
| BOOKS | mysql_books_master | mysql_books_slave1 | mysql_books_slave2 | 3310(M),3311(S1),3314(S2) |
| SHOPS | mysql_shops_master | mysql_shops_slave1 | mysql_shops_slave2 | 3312(M),3313(S1),3315(S2) |


7) Тест репликации(скриншот).  
8) Файл db_router.py распределяет SQL-запросы по точным правилам между 3 шардами × 3 ноды (9 MySQL).  
9) Устанавливаем mysql-connector.  
10) Создаем скрипт test1.py для тестирования db_router.    
11) Тестируем. Всё ок.    




Ссылки на файлы.  

<a href="../sql/docker-compose.shard.yml" target="_blank"> Файл docker-compose.shard.yml</a>  
<a href="../sql/users_master.sql" target="_blank"> Файл users_master.sql</a>  
<a href="../sql/shops_master.sql" target="_blank"> Файл shops_master.sql</a>  
<a href="../sql/books_master.sql" target="_blank"> Файл books_master.sql</a>  

**Репликация для masters**  
<a href="../sql/repl_for_masters.sql" target="_blank"> Файл repl_for_masters.sql</a>

**Репликация для slaves**  
<a href="../sql/repl_users_slaves.sql" target="_blank"> Файл repl_users_slaves.sql</a>  
<a href="../sql/repl_books_slaves.sql" target="_blank"> Файл repl_books_slaves.sql</a>  
<a href="../sql/repl_shops_slaves.sql" target="_blank"> Файл repl_shops_slaves.sql</a> 

**Python router**  
<a href="../sql/db_router.py" target="_blank"> Файл db_router.py</a>  

**Тестовые файлы**  
<a href="../sql/test1.py" target="_blank"> Файл test1.py</a>  
<a href="../sql/test2.sh" target="_blank"> Файл test2.sh</a>  


Скриншоты.  
![Задание 3. Скриншот 1](screenshots/scr3_1.png)  
![Задание 3. Скриншот 2](screenshots/scr3_2.png)  
![Задание 3. Скриншот 3](screenshots/scr3_3.png)  
![Задание 3. Скриншот 4](screenshots/scr3_4.png)    
![Задание 3. Скриншот 5](screenshots/scr3_5.png)    
![Задание 3. Скриншот 6](screenshots/scr3_6.png)    
![Задание 3. Скриншот 7](screenshots/scr3_7.png)    
![Задание 3. Скриншот 8](screenshots/scr3_8.png)    
![Задание 3. Скриншот 9](screenshots/scr3_9.png)    
![Задание 3. Скриншот 10](screenshots/scr3_10.png)    
![Задание 3. Скриншот 11](screenshots/scr3_11.png)    
![Задание 3. Скриншот 12](screenshots/scr3_12.png)    


