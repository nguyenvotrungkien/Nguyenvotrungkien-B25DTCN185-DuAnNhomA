create database rikkei_store;
use rikkei_store;

create table users (
    id int primary key auto_increment,
    full_name varchar(100),
    email varchar(100),
    address varchar(255)
);

create table categories (
    id int primary key auto_increment,
    name varchar(100)
);

create table products (
    id int primary key auto_increment,
    product_name varchar(100),
    price int,
    stock int,
    category_id int,
    foreign key (category_id) references categories(id)
);

create table orders (
    id int primary key auto_increment,
    user_id int,
    order_date datetime,
    status enum('pending','paid','cancelled'),
    total_money int,
    foreign key (user_id) references users(id)
);

create table order_details (
    id int primary key auto_increment,
    order_id int,
    product_id int,
    quantity int,
    price_at_order int,
    foreign key (order_id) references orders(id),
    foreign key (product_id) references products(id)
);

insert into users (full_name,email,address) values
('a','a@gmail.com','hn'),
('b','b@gmail.com','hp'),
('c','c@gmail.com','dn'),
('d','d@gmail.com','hcm'),
('e','e@gmail.com','ct');

insert into categories (name) values
('electronics'),
('fashion'),
('home');

insert into products (product_name,price,stock,category_id) values
('laptop',20000000,10,1),
('phone',10000000,20,1),
('shirt',500000,50,2),
('table',2000000,15,3),
('tv',15000000,5,1);

insert into orders (user_id,order_date,status,total_money) values
(1,now(),'paid',30000000),
(2,now(),'paid',10000000),
(3,now(),'pending',500000),
(1,now(),'paid',2000000),
(4,now(),'cancelled',15000000);

insert into order_details (order_id,product_id,quantity,price_at_order) values
(1,1,1,20000000),
(1,2,1,10000000),
(2,2,1,10000000),
(3,3,1,500000),
(4,4,1,2000000),
(5,5,1,15000000);
-- truy vấn
-- q1 join orders với users để lấy tên khách hàng tương ứng với từng đơn và hiển thị tổng tiền đã được lưu sẵn trong orders
select o.id, o.order_date, u.full_name, o.total_money
from orders o join users u on o.user_id = u.id; 
-- q2 join products với categories để lọc ra những sản phẩm thuộc danh mục electronics
select * from products p
join categories c on p.category_id = c.id
where c.name = 'electronics';
-- q3 lấy thông tin cơ bản của tất cả users
select id, full_name, email from users;
-- q4 dùng sum để tính tổng tiền của toàn bộ đơn hàng trong hệ thống
select sum(total_money) from orders;
-- q5 group by product để tính tổng số lượng đã bán của từng sản phẩm
select p.id, p.product_name, sum(od.quantity)
from order_details od
join products p on od.product_id = p.id
group by p.id;
-- q6 tìm sản phẩm bán nhiều nhất bằng cách group rồi order desc và lấy dòng đầu tiên
select product_id, sum(quantity) total
from order_details
group by product_id
order by total desc
limit 1;
-- q7 join nhiều bảng để vừa lấy thông tin đơn vừa tính tổng số lượng sản phẩm trong từng đơn
select o.id, u.full_name, o.total_money, sum(od.quantity)
from orders o
join users u on o.user_id = u.id
join order_details od on o.id = od.order_id
group by o.id;
-- q8 dùng not in để tìm các sản phẩm chưa từng xuất hiện trong order_details
select * from products
where id not in (select product_id from order_details);
-- q9 join users với orders và dùng count để đếm số đơn mỗi user đã đặt
select u.id, u.full_name, count(o.id)
from users u
join orders o on u.id = o.user_id
group by u.id;
-- q11 tính tổng chi tiêu theo từng user rồi so sánh với mức trung bình bằng having
select user_id, sum(total_money) total
from orders
group by user_id
having total > (select avg(total_money) from orders);
-- q12 sắp xếp đơn hàng theo giá trị giảm dần và lấy đơn lớn nhất
select * from orders
order by total_money desc
limit 1;
-- q13 join 3 bảng để tính doanh thu theo category bằng cách nhân quantity với price_at_order rồi group lại
select c.name, sum(od.quantity * od.price_at_order) revenue
from order_details od
join products p on od.product_id = p.id
join categories c on p.category_id = c.id
group by c.id
order by revenue desc
limit 1;
-- q14 tìm top 3 sản phẩm bán chạy bằng cách group theo product rồi sort theo quantity giảm dần và product_id tăng dần
select product_id, sum(quantity) total
from order_details
group by product_id
order by total desc, product_id asc
limit 3;
-- q15 dùng not exists để tìm những user chưa từng có đơn hàng vì không tồn tại bản ghi trong orders
select *
from users u
where not exists (
    select 1 from orders o where o.user_id = u.id
);