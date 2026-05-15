create database KetThucMon;
use KetThucMon;

create table courses(
course_id int primary key,
course_name varchar(50) not null,
course_code varchar(15) unique ,
department varchar(50) not null,
creation_date date 
);

create table students(
student_id int primary key,
full_name varchar(50) not null,
major varchar(50) not null,
phone_number int not null unique,
gpa float default 4.0 check (gpa between 0.0 and 4.0)
);

create table enrollments(
enrollment_id int primary key,
course_id int not null ,
student_id int not null ,
enroll_time datetime not null,
credits int check (credits > 0 ),
status varchar(25) check (status in ('Pending','Complete','Dropped')),
foreign key (course_id) references courses (course_id),
foreign key (student_id) references students (student_id)
);

create table enrollment_details(
detail_id int primary key,
enrollment_id int ,
attendance_check varchar(50) not null,
detail_date datetime default current_timestamp,
foreign key (enrollment_id) references enrollments (enrollment_id)
);

create table  academic_logs(
log_id int primary key,
detail_id int not null ,
student_id int not null ,
log_time datetime not null,
note varchar(100),
foreign key (detail_id) references enrollment_details (detail_id),
foreign key (student_id) references students  (student_id)
);

-- PHẦN 2

-- câu 1
insert into courses (course_id, course_name, course_code, department, creation_date)
values 
(1,'Lập trình Java','JAVA01','CNTT','2023-12-03'),
(2,'Cấu trúc dữ liệu','DSA02','Khoa học máy tính','1996-11-25'),
(3,'Cơ sở dữ liệu','SQL03','CNTT','2001-07-08'),
(4,'Mạng máy tính','NET04','Truyền thông','1998-01-19'),
(5,'Trí tuệ nhân tạo','AI05','Khoa học máy tính','2000-09-30');

insert into students (student_id, full_name, major, phone_number, gpa )
values 
(1,'Nguyễn Văn Hải','Hệ thống TT',0931112223,3.8),
(2,'Trần Thu Hà','Kỹ thuật PM',0932223334,4.0),
(3,'Lê Quốc Tuấn','An toàn TT',0933334445,3.6),
(4,'Phạm Minh Châu','Dữ liệu lớn',0934445556,3.9),
(5,'Hoàng Gia Bảo','Kỹ thuật PM',0935556667,3.7);

insert into  enrollments (enrollment_id, course_id, student_id, enroll_time, credits, status )
values
(7001,1,1,'2024-05-20 08:00',3,'Pending'),
(7002,2,2,'2024-05-20 09:30',4,'Completed'),
(7003,3,3,'2024-05-20 10:15',3,'Pending'),
(7004,4,5,'2024-05-21 07:00',3,'Completed'),
(7005,5,4,'2024-05-21 08:45',4,'Dropped');

insert into enrollment_details (detail_id, enrollment_id, attendance_check, detail_date )
values 
(8001,7002,'Đủ điều kiện thi','2024-05-20 10:00'),
(8002,7004,'Vắng 1 buổi','2024-05-21 08:00'),
(8003,7001,'Đang học','2024-05-20 09:00'),
(8004,7003,'Nghỉ phép','2024-05-20 11:00'),
(8005,7005,'Không đi học','2024-05-21 09:00');


insert into academic_logs (log_id, detail_id, student_id, log_time, note )
values 
(1,8003,1,'2024-05-20 09:05','Bắt đầu lớp học'),
(2,8001,2,'2024-05-20 10:05','Hoàn tất môn học'),
(3,8004,3,'2024-05-20 11:10','Đang sắp xếp lịch bù'),
(4,8002,5,'2024-05-21 08:10','Chờ phê duyệt điểm'),
(5,8005,4,'2024-05-21 09:05','Hủy do vắng quá số buổi');

-- câu 2

-- 1
update enrollments
set credits = credits + 1
where status = 'Completed' and creation_date < 2000;

-- 2
delete from academic_logs 
where  log_time < 20/05/2024;

-- PHẦN 3

-- câu 1
select full_name, major, gpa from students
where gpa > 3.8 or major =  'Kỹ thuật PM' ;

-- câu 2
select course_name ,  course_code from courses
where creation_date between '1998-01-01' and '2001-12-31'
	 and course_code like 'A%';
     
-- câu 3
select enrollment_id, enroll_time, credits from  enrollments
order by credits DESC
limit 2
offset 1;

-- PHẦN 4 

-- câu 1
select c. course_name, s. full_name, e. credits, s. major, e. enroll_time from courses c
join enrollments e on e. course_id = c. course_id
join students s on s. student_id = e. student_id;

-- câu 2 

select s. full_name, count(e. credits) as count_credits from students s
join  enrollments e on e. student_id = s. student_id
where status = 'Completed'
group by s. student_id , s. full_name 
having count(e. credits) > 120;

-- câu 3

select student_id, full_name, avg (gpa) as avg_gpa from students
order by avg (gpa) DESC;

-- PHẦN 5

-- câu 1
create index index_enrollments on enrollments (status, credits);

-- câu 2
create view view_thongtin 
as
select s. full_name , count(c. course_id) as count_course , count(e. credits) as total_credits
from courses c 
join enrollments e on e. course_id = c. course_id
join students s on s. student_id = e. student_id
where e. status <> 'Dropped';

-- PHẦN 6 

-- câu 1
DELIMITER //
create trigger after_insert_academic_logs 
after insert on academic_logs
for each row 
begin
insert into academic_logs (detail_id, student_id, note, log_time )
values 
(new.detail_id, old.student_id, 'Course completed', now() );

end //
DELIMITER ;

-- câu 2
DELIMITER //
create trigger after_trigger_students
after update on students 
for each row
begin
update students 
set gpa = gpa + 0.1
where gpa <= 4.0;
end //
DELIMITER ;

-- PHẦN 7

-- câu 1
DELIMITER //
create procedure procedure_update_enrollments()
begin
declare v_credits int ;
declare v_status varchar(50);
select credits into v_credits;
select status into v_status;
if v_credits > 100 and v_status = 'Completed' then 
signal sqlstate '45000' set message_text = 'Excellent progress';
elseif v_credits = 100 and v_status = 'Completed' then 
signal sqlstate '45000' set message_text =  'Target met';
else 
signal sqlstate '45000' set message_text = 'Normal progress';
end if ;
end //
DELIMITER ;





