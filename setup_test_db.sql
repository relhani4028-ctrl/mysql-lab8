create database if not exists shop_db;
use shop_db;

create table customers (
    id int auto_increment primary key,
    name varchar(100) not null,
    email varchar(100) unique not null,
    created_at timestamp default current_timestamp
);

create table orders (
    id int auto_increment primary key,
    customer_id int not null,
    total decimal(10, 2) not null,
    status enum('pending', 'shipped', 'delivered') default 'pending',
    order_date timestamp default current_timestamp,
    foreign key (customer_id) references customers(id)
);

insert into customers (name, email) values
('Alice Martin', 'alice@example.com'),
('Bob Smith', 'bob@example.com'),
('Charlie Brown', 'charlie@example.com');

insert into orders (customer_id, total, status) values
(1, 150.50, 'delivered'),
(2, 200.00, 'shipped'),
(3, 75.25, 'pending');
