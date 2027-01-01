use shop_db;

explain select * from orders where customer_id = 1;

show index from orders;

create index idx_orders_customer_id on orders(customer_id);

explain select * from orders where customer_id = 1;

create index idx_orders_customer_status on orders(customer_id, status);

explain select * from orders where customer_id = 1 and status = 'shipped';

explain select customer_id, sum(total) as total_spent
from orders
where status = 'delivered'
group by customer_id
order by total_spent desc;

create index idx_orders_status_customer on orders(status, customer_id, total);

explain select customer_id, sum(total) as total_spent
from orders
where status = 'delivered'
group by customer_id
order by total_spent desc;

set global slow_query_log = 'ON';
set global long_query_time = 1;
set global slow_query_log_file = '/var/log/mysql/slow.log';

explain select * from orders where total > 100 order by order_date desc;

create index idx_orders_total_date on orders(total, order_date);

explain select * from orders where total > 100 order by order_date desc;

alter table orders add column customer_name varchar(100);

update orders o
join customers c on o.customer_id = c.id
set o.customer_name = c.name;

select id, customer_id, customer_name, total from orders limit 5;
