create database kiemtra
create schema if not exists kiemtrahocphan;
set search_path to kiemtrahocphan;

create table Customer(
    customer_id varchar(5) primary key not null ,
    customer_full_name varchar(100) not null ,
    customer_email varchar(100) not null unique ,
    customer_phone varchar(15) not null ,
    customer_address varchar(255) not null
);

create table Room(
    room_id varchar(5) primary key not null ,
    room_type varchar(50) not null ,
    room_price decimal(10,2) not null ,
    room_status varchar(20) not null ,
    room_area int not null
);

create table Booking(
    booking_id int primary key not null ,
    customer_id varchar(5),
    room_id varchar(5),
    check_in_date date,
    check_in_out date,
    total_amount decimal(10,2),
    foreign key (customer_id) references Customer(customer_id),
    foreign key (room_id) references Room(room_id)
);

create table Payment(
    payment_id int primary key not null ,
    booking_id int not null ,
    payment_method varchar(50) not null ,
    payment_date date ,
    payment_amount decimal(10,2) not null ,
    foreign key  (booking_id) references Booking(booking_id)
);

insert into Customer (customer_id,customer_full_name,customer_email,customer_phone,customer_address) values
                     ('C001','Nguyen Anh Tu','tu.nguyen@example.com',0912345678,'Hanoi, Vietnam'),
                      ('C002','Tran Thi Mai','mai.tran@example.com',0923456789,'Ho Chi Minh, Vietnam'),
                      ('C003','Le Minh Hoang','hoang.le@example.com',0934567890,'Danang, Vietnam'),
                      ('C004','Pham Hoang Nam','nam.pham@example.com',0945678901,'Hue, Vietnam'),
                      ('C005','Vu Minh Thu','thu.vu@example.com',0956789012,'Hai Phong, Vietnam');

insert into Room (room_id, room_type, room_price, room_status, room_area)
values ('R001','Single',100.0,'Available',25),
       ('R002','Double',150.0,'Booked',40),
       ('R003','Suite',250.0,'Available',60),
       ('R004','Single',120.0,'Booked',30),
       ('R005','Double',160.0,'Available',35);

insert into Booking(booking_id, customer_id, room_id, check_in_date, check_in_out, total_amount)  values
(1,'C001','R001','2025-03-01','2025-03-05',400.0),
(2,'C002','R002','2025-03-02','2025-03-06',600.0),
(3,'C003','R003','2025-03-03','2025-03-07',1000.0),
(4,'C004','R004','2025-03-04','2025-03-08',480.0),
(5,'C005','R005','2025-03-05','2025-03-09',800.0);

insert into Payment (payment_id, booking_id, payment_method, payment_date, payment_amount)  values
(1,1,'Cash','2025-03-05',400.0),
(2,2,'Credit Card','2025-03-06',600.0),
(3,3,'Bank Transfer','2025-03-07',1000.0),
(4,4,'Cash','2025-03-08',480.0),
(5,5,'Credit Card','2025-03-09',800.);

--Cau 3
update Booking set total_amount=total_amount*0.9 where check_in_date < '2025-03-03';

--Cau 4
delete from Payment where payment_method = 'Cash' and payment_method < '500';

--Cau 5
select customer_id,customer_full_name,customer_email,customer_phone
from Customer
order by customer_full_name DESC ;

--Cau 6
select room_id,room_type,room_price,room_area
from Room
order by room_area ASC ;

--Cau 7
select c.customer_full_name,r.room_id,b.check_in_date,b.check_in_out
from Booking b
JOIN Customer c ON b.customer_id = c.customer_id
JOIN Room r ON b.room_id=r.room_id;

--Cau 8
select c.customer_id,c.customer_full_name,p.payment_method, SUM(p.payment_amount) as total_amount
from Payment p
JOIN Booking b ON p.booking_id = b.booking_id
JOIN Customer c ON b.customer_id = c.customer_id
GROUP BY c.customer_id,c.customer_full_name,p.payment_method
ORDER BY total_amount ASC ;

--Cau 9
select * from Customer
ORDER BY  customer_full_name DESC
limit 3 offset 1;

--Cau 10
select c.customer_id, c.customer_full_name, COUNT(DISTINCT b.booking_id) as soluongphong
from Customer c
JOIN Booking b ON  c.customer_id = b.customer_id
GROUP BY c.customer_id,customer_full_name
HAVING COUNT(DISTINCT b.booking_id) >= 2;

--Cau 11
select r.room_id,r.room_type,r.room_price, count(DISTINCT b.customer_id) as solandat
from Room r
JOIN Booking b on r.room_id = b.room_id
GROUP BY  r.room_id,r.room_type,r.room_price
HAVING count(DISTINCT b.customer_id) >= 3;

--Cau 12
select c.customer_id,c.customer_full_name,b.room_id,sum(p.payment_amount) as totalpaid
from Customer c
JOIN Booking b ON  c.customer_id=b.customer_id
JOIN Payment p on b.booking_id = p.booking_id
group by c.customer_id, c.customer_full_name,b.room_id
HAVING sum(p.payment_amount) > 1000;
;

--Cau 13
select c.customer_id,c.customer_full_name,customer_email,customer_phone
from Customer c
where customer_full_name like '%Minh%' or customer_address like '%Hanoi%'
order by  c.customer_full_name ASC ;

--Cau 14
select r.room_id,r.room_type,r.room_price
from Room r
order by room_price DESC
limit 5 offset 5;

--Cau 15
create view  view_booking_before as
select r.room_id, r.room_type,c.customer_id,c.customer_full_name
from Booking b
JOIN Room r ON b.room_id = r.room_id
JOIN Customer c  ON b.customer_id = c.customer_id
where b.check_in_date < '2025-03-04';

--Cau 16
create view view_large_rooms as
select c.customer_id,c.customer_full_name,r.room_id,r.room_area,b.check_in_date
from Booking b
JOIN Room r ON b.room_id = r.room_id
JOIN Customer c ON b.customer_id=c.customer_id
where r.room_area > 30 ;

--Cau 17
CREATE OR REPLACE  FUNCTION func_check_booking_date()
RETURNS TRIGGER AS $$
BEGIN
    if new.check_in_date > new.check_in_out then
        raise exception 'Ngay dat phong khong the sau ngay tra phong duoc !';
    end if;
    return new;
end;
$$ language plpgsql;

CREATE TRIGGER check_insert_booking
    before insert on Booking
    for each row
    execute function func_check_booking_date();

--Cau 18
CREATE OR REPLACE FUNCTION func_update_room_status()
RETURNS TRIGGER AS $$
    begin
        UPDATE Room
        set room_status = 'Booked'
        where room_id=new.room_id;

        return new;
    end;
    $$ language plpgsql;

CREATE TRIGGER update_room_status_on_booking
    after insert on Booking
    for each row
    execute function func_update_room_status();

--Cau 19
CREATE OR REPLACE PROCEDURE add_customer(
    c_id int,
    c_name varchar,
    c_email varchar,
    c_phone varchar,
    c_address varchar
)
language plpgsql
as $$
    begin
        insert into Customer(customer_id,customer_full_name,customer_email,customer_phone,customer_address)
        values (c_id,c_name,c_email,c_phone,c_address);
    end;
$$;

--Cau 20
CREATE OR REPLACE PROCEDURE add_payment(
    p_booking_id int,
    p_payment_method varchar,
    p_payment_amount decimal(10,2),
    p_payment_date date
)
language plpgsql
as $$
    begin
        insert into Payment(payment_id,payment_method,payment_amount,payment_date)
        values (p_booking_id,p_payment_method,p_payment_amount,p_payment_date);
    end;
$$;
