create database sql_case_study;
use sql_case_study;

create table members (id int primary key ,name varchar(20)not null,email varchar(50) check (email like '%@gmail.com'));
insert into members values(101,'hari','hari@gmail.com');
insert into members values(102,'arun','arun@gmail.com');
insert into members values(103,'ram','ram@gmail.com');
insert into members values(104,'sam','sam@gmail.com');
insert into members values(105,'kumar','kumar@gmail.com');
insert into members values(106,'mari','mari@gmail.com');
insert into members values(107,'mani','mani@gmail.com');
insert into members values(108,'surya','surya@gmail.com');
insert into members values(109,'sudhan','sudhan@gmail.com');
select *from members;

create table authors(id int primary key ,name varchar(100) not null);
insert into authors values(101,'William Shakespeare'); 
insert into authors values(102,'Jane Austen'); 
insert into authors values(103,'Charles Dickens'); 
insert into authors values(104,'Leo Tolstoy'); 
insert into authors values(105,'Fyodor Dostoevsky'); 
insert into authors values(106,'Triruvalluvar'); 
insert into authors values(107,'kambar'); 
insert into authors values(108,'avvaiyar'); 
insert into authors values(109,'Subramania Bharati'); 
insert into authors values(110,'Bharathidasan'); 
select*from authors;

create table books(id int primary key identity(1,1), Title varchar(100)not null,genre varchar(50)not null,author_id int foreign key references authors(id) on delete cascade ,price int not null,book_copies int not null default 0,unique(Title));
--book by William Shakespeare (author_id =101)
insert into books values('Julius Caesar','tragedies',101,1000,10);
insert into books values('Hamlet','tragedies',101,2000,12);
insert into books values('The Comedy of Errors','comedies',101,1500,55);
insert into books values('As You Like It','comedies',101,200,40);
insert into books values('King John','histories',101,2500,80);
insert into books values('Henry V','histories',101,1700,76);

-- Books by Jane Austen (author_id = 102)
INSERT INTO books VALUES ('Pride and Prejudice', 'romance', 102, 1200, 30);
INSERT INTO books VALUES ('Sense and Sensibility', 'romance', 102, 1100, 25);

-- Books by Charles Dickens (author_id = 103)
INSERT INTO books VALUES ('Oliver Twist', 'novel', 103, 1300, 20);
INSERT INTO books VALUES ('A Christmas Carol', 'novel', 103, 1000, 15);

-- Books by Leo Tolstoy (author_id = 104)
INSERT INTO books VALUES ('War and Peace', 'historical', 104, 2500, 10);
INSERT INTO books VALUES ('Anna Karenina', 'romance', 104, 2200, 12);

-- Books by Fyodor Dostoevsky (author_id = 105)
INSERT INTO books VALUES ('Crime and Punishment', 'psychological', 105, 1800, 18);
INSERT INTO books VALUES ('The Brothers Karamazov', 'philosophical', 105, 2000, 14);

-- Tamil classics
INSERT INTO books VALUES ('Tirukkural', 'ethics', 106, 500, 100);
INSERT INTO books VALUES ('Kamba Ramayanam', 'epic', 107, 800, 60);
INSERT INTO books VALUES ('Aathichudi', 'didactic', 108, 300, 90);
INSERT INTO books VALUES ('Kuyil Paatu', 'poetry', 109, 400, 70);
INSERT INTO books VALUES ('Pudhiya Aathichudi', 'rationalist', 110, 350, 50);

select * from books;

create table borrowed_books(borrow_id int primary key identity(1,1), member_id int foreign key references members(id) on delete cascade,book_id int foreign key references books(id) on delete cascade,borrow_date datetime not null default  getdate(),return_date datetime default dateadd(day,+30,getdate()) ,status varchar(20) check (status in('borrowed','returned')));

create trigger copies_books on borrowed_books after insert as update books set book_copies=book_copies-1 where id in(select book_id from inserted where status='borrowed');

INSERT INTO borrowed_books (member_id, book_id, status) VALUES (101, 1, 'borrowed');
INSERT INTO borrowed_books (member_id, book_id, status) VALUES (101, 2, 'borrowed');
INSERT INTO borrowed_books (member_id, book_id, status) VALUES (101, 3, 'borrowed');

INSERT INTO borrowed_books (member_id, book_id, status) VALUES (102, 4, 'borrowed');
INSERT INTO borrowed_books (member_id, book_id, status) VALUES (102, 5, 'borrowed');

INSERT INTO borrowed_books (member_id, book_id, status) VALUES (103, 6, 'borrowed');

INSERT INTO borrowed_books (member_id, book_id, status) VALUES (104, 7, 'borrowed');
INSERT INTO borrowed_books (member_id, book_id, status) VALUES (104, 8, 'borrowed');

INSERT INTO borrowed_books (member_id, book_id, status) VALUES (104, 2, 'borrowed');
INSERT INTO borrowed_books (member_id, book_id, status) VALUES (104, 3, 'borrowed');
INSERT INTO borrowed_books (member_id, book_id, status) VALUES (105, 3, 'borrowed');
INSERT INTO borrowed_books (member_id, book_id, status) VALUES (105, 3, 'borrowed');
select *from borrowed_books;




---Q1---
select m.id ,m.name from members m join (select member_id , count(*) as borrow_count from borrowed_books group by member_id)bb on bb.member_id=m.id where bb.borrow_count> (select avg(borrow_count) from (select member_id,count (*)as borrow_count from borrowed_books where member_id != m.id group by member_id) all_others );


--Q2--
select * from books where price between 500 and 1000 and Title like '%a%' and Title not like 'The%';

--Q3--

select distinct top 3 b.genre, count(bb.book_id) as total_borrows from borrowed_books bb join books b on bb.book_id= b.id group by b.genre order by  total_borrows desc;

--Q4--

select top 1 A.name,author_id,avg (price) as avg_price from books join authors A on books.author_id=A.id group by author_id ,A.name order by avg_price desc;

--Q5--
select A.name, count(b.id) as written_books ,avg(b.price) as avg_price from books b  join authors A on A.id=b.author_id  group by A.name having count(b.id)>5 and avg(b.price)>750;

--Q6--
select m.name,b.Title,bb.borrow_date,b.price from borrowed_books bb join books b on b.id=bb.book_id join members m on bb.member_id=m.id;

--Q7--
select m.id,m.name,m.email from members m  left join borrowed_books bb  on m.id = bb.member_id where bb.member_id is null; 
--Q8-- 
select name from members union select name from authors order by name asc;

--Q9--
select distinct m.name from borrowed_books bb join members m on bb.member_id=m.id join books b on bb.book_id=b.id where (select avg(price) from books)< b.price;
--Q10--
create proc GetOverDueBooks (@member_id int) as select bb.borrow_id,b.Title as book_name,bb.borrow_date,bb.return_date from borrowed_books bb join books b on bb.book_id=b.id where bb.member_id=@member_id and return_date <cast(getdate() as date)and status='borrowed';
exec GetOverDueBooks 101;

--Q11--
create trigger prevent_insert on borrowed_books instead of insert as insert into borrowed_books(member_id, book_id, status) select member_id, book_id, status from inserted i join books b on i.book_id=b.id where i.status='borrowed' and b.book_copies!=0;

--Q12--

create unique index index_member_email on members(email);
EXEC sp_helpindex 'members';


--Q13--
create view ExpensiveBooks as select b.Title,A.name as Author_name,b.price from books b join authors A on b.author_id=A.id where b.price >1000;

select * from ExpensiveBooks;

--Q14--
select * from INFORMATION_SCHEMA.COLUMNS where TABLE_NAME= 'books';

--Q15--
select*from members m  full join borrowed_books bb on m.id=bb.member_id  full join books b on bb.book_id=b.id;

--Q16--

select top 1 m.name,count(*) as borrow_count from borrowed_books bb join members m on m.id=bb.member_id group by m.name order by borrow_count desc;

--Q17--
select m.name as members ,count(distinct b.author_id) as author_id from members m join borrowed_books bb on bb.member_id=m.id join books b on bb.book_id=b.id where bb.status='borrowed' group by m.name having count(distinct b.author_id) >=3;
--Q18--

select b.genre, count(bb.book_id) as books_borrow ,round(count(bb.book_id)*100/ sum(count(bb.book_id)) over () ,2) as percentage from borrowed_books bb join books b on b.id=bb.book_id group by b.genre; 

--Q19--
select a.name ,count(distinct bb.member_id) as unique_borrow from borrowed_books bb join books b on b.id=bb.book_id join authors a on a.id=b.author_id group by a.name having count(distinct bb.member_id)>=(select count(*)*0.5 from members);
 