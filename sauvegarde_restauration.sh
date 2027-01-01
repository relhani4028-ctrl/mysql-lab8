#!/bin/bash

mysql -u root -p < setup_test_db.sql

mysqldump -u root -p shop_db > backup_shop_db.sql
ls -lh backup_shop_db.sql

mysqldump -u root -p --single-transaction --routines --triggers --add-drop-table shop_db > backup_shop_db_optimized.sql

mysqldump -u root -p shop_db customers > backup_customers_only.sql

mysqldump -u root -p --databases shop_db analytics_db > backup_multiple_dbs.sql

mysqldump -u root -p shop_db | gzip > backup_shop_db.sql.gz

mysqldump -u root -p --ignore-table=shop_db.temp_logs shop_db > backup_no_logs.sql

mysqldump -u root -p shop_db > backup_shop_db_$(date +%Y%m%d_%H%M).sql

mysql -u root -p -e "drop database if exists shop_db; create database shop_db;"
mysql -u root -p shop_db < backup_shop_db.sql
mysql -u root -p -e "use shop_db; select count(*) from customers; select * from orders limit 5;"

mysql -u root -p -e "drop database if exists shop_db; create database shop_db;"
gunzip -c backup_shop_db.sql.gz | mysql -u root -p shop_db
mysql -u root -p -e "use shop_db; select count(*) from customers; select * from orders limit 5;"
