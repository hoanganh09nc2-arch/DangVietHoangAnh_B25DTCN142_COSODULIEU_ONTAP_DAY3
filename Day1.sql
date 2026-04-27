create database mini_mart;
use mini_mart;

create table customers (
  id            int auto_increment primary key,
  full_name     varchar(100) not null,
  phone         varchar(15)  not null unique,
  address       text,
  customer_type enum('Normal', 'VIP') not null default 'Normal'
);

create table products (
  id           int auto_increment primary key,
  product_name varchar(150) not null,
  category     varchar(50)  not null,
  price        decimal(10,2) not null check (price >= 0),
  stock        int not null default 0 check (stock >= 0)
);

create table orders (
  id          int auto_increment primary key,
  customer_id int not null,
  order_date  date not null default (current_date),
  status      enum('completed', 'cancelled') not null default 'completed',
  foreign key (customer_id) references customers(id) on delete restrict
);

create table order_details (
  id          int auto_increment primary key,
  order_id    int not null,
  product_id  int not null,
  quantity    int not null check (quantity > 0),
  total_price decimal(10,2) not null check (total_price >= 0),
  foreign key (order_id)   references orders(id)   on delete cascade,
  foreign key (product_id) references products(id) on delete restrict
);

insert into customers (full_name, phone, address, customer_type) values
  ('Nguyễn Thị Lan',   '0901111001', '12 Lê Lợi, TP.HCM',       'VIP'),
  ('Trần Văn Hùng',    '0912222002', '45 Trần Phú, Hà Nội',      'VIP'),
  ('Phạm Thị Mai',     '0923333003', '89 Nguyễn Huệ, Đà Nẵng',  'Normal'),
  ('Lê Quốc Bảo',     '0934444004', '23 Phan Chu Trinh, Huế',   'Normal'),
  ('Đỗ Minh Tuấn',    '0945555005', '67 Lý Thường Kiệt, HP',   'Normal'),
  ('Hoàng Thị Bích',  '0956666006', '101 Điện Biên, Cần Thơ',  'Normal'),
  ('Vũ Đức Thành',    '0967777007', '55 Bạch Đằng, Nha Trang', 'Normal');

insert into products (product_name, category, price, stock) values
  ('Nước suối Lavie 500ml',      'Đồ uống',   5000,  200),
  ('Trà xanh 0 độ 450ml',        'Đồ uống',   9000,  150),
  ('Coca Cola 330ml',             'Đồ uống',   10000, 120),
  ('Mì Hảo Hảo tôm chua cay',   'Thực phẩm', 4500,  300),
  ('Bánh quy Cosy hộp 400g',     'Thực phẩm', 35000, 80),
  ('Sữa tươi Vinamilk 1L',       'Thực phẩm', 28000, 100),
  ('Dầu ăn Neptune 1L',          'Thực phẩm', 45000, 60),
  ('Nước rửa bát Sunlight 750ml','Gia dụng',  22000, 90),
  ('Nước xả vải Comfort 800ml',  'Gia dụng',  30000, 70),
  ('Bóng đèn LED Điện Quang 9W', 'Gia dụng',  55000, 0);

insert into orders (customer_id, order_date, status) values
  (1, '2025-04-01', 'completed'),
  (2, '2025-04-05', 'completed'),
  (3, '2025-04-10', 'cancelled'),
  (4, '2025-04-15', 'completed'),
  (5, '2025-04-20', 'completed');

insert into order_details (order_id, product_id, quantity, total_price) values
  (1, 1, 4,  4*5000),
  (1, 4, 3,  3*4500),
  (1, 6, 2,  2*28000),
  (2, 2, 5,  5*9000),
  (2, 5, 2,  2*35000),
  (2, 8, 1,  1*22000),
  (3, 3, 6,  6*10000),
  (3, 7, 1,  1*45000),
  (4, 1, 10, 10*5000),
  (4, 9, 2,  2*30000),
  (4, 5, 3,  3*35000),
  (5, 2, 8,  8*9000);
  
update products
set    stock = stock - 5
where  id = 1
  and  stock >= 5;


-- DAY 2
select id, product_name, category, price, stock
from   products
where  category = 'Đồ uống'
  and  price between 10000 and 50000
  and  stock > 0;
  
select id, full_name, phone, address, customer_type
from   customers
where  full_name like 'Nguyễn%'
   or  address  like '%Hà Nội%';
   
select   o.id          as mã_đơn,
         o.order_date  as ngày_mua,
         o.status      as trạng_thái,
         c.full_name   as tên_khách_hàng
from     orders   o
join     customers c on c.id = o.customer_id
order by o.order_date desc;

select   c.full_name    as tên_khách_hàng,
         o.order_date   as ngày_mua,
         p.product_name as tên_sản_phẩm,
         od.quantity    as số_lượng,
         p.price        as đơn_giá
from     order_details od
join     orders   o  on o.id  = od.order_id
join     customers c  on c.id  = o.customer_id
join     products  p  on p.id  = od.product_id
where    c.id = 1;       

select   c.id, c.full_name, c.phone, c.address, c.customer_type
from     customers c
where    c.id not in (
           select distinct customer_id
           from  orders
);


-- DAY 3
select   sum(od.total_price) as tổng_doanh_thu
from     order_details od
join     orders o on o.id = od.order_id
where    o.status = 'completed';

select   category    as tên_danh_mục,
         count(id)   as số_lượng_sp,
         round(avg(price), 2)  as giá_trung_bình
from     products
group by category;

select   c.full_name         as tên_khách_hàng,
         sum(od.total_price) as tổng_tiền_đã_chi
from     order_details od
join     orders    o  on o.id = od.order_id
join     customers c  on c.id = o.customer_id
where    o.status = 'completed'
group by c.id, c.full_name
having   sum(od.total_price) > 500000
order by tổng_tiền_đã_chi desc;

select   id, product_name, category, price
from     products
where    price > (
		 select avg(price)
		 from   products
         )
order by price desc;