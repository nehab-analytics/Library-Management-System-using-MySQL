create database library_management
use library_management

drop table if exists branch 
create table branch (branch_id	varchar(20) primary key, 
manager_id varchar(10),
	branch_address	varchar(55),
    contact_no varchar(10)
);

alter table branch 
CHANGE COLUMN branch_address branch_address VARCHAR(75);

alter table branch 
CHANGE COLUMN contact_no contact_no VARCHAR(20);

create table employees (emp_id varchar(10) primary key, 
	emp_name varchar(25),
	position	varchar(20),
    salary int,
	branch_id varchar(10)
);

create table books 
(isbn	varchar(20) primary key,
book_title	varchar(75),
category	varchar(10),
rental_price	float,
status	varchar(15),
author varchar(35),
	publisher   varchar(55)
)


create table members 
( member_id varchar(10) primary key, 
	member_name	varchar(25),
    member_address varchar(75),
	reg_date date
);

create table issued_status
( issued_id varchar(10) primary key,
	issued_member_id varchar(10), --fk--
	issued_book_name varchar(75),
	issued_date date, 
	issued_book_isbn varchar(25),  ---fk---
	issued_emp_id varchar(10) ----fk---
    );
    
create table return_status
( return_id	varchar(10) primary key,
issued_id varchar(10),
return_book_name varchar(75),
    return_date	date,
 return_book_isbn varchar(20)
 );

------add foreign keys--------

alter table issued_status
 add constraint fk_members
 foreign key (issued_member_id)
references members(member_id);

alter table issued_status
 add constraint fk_books
 foreign key (issued_book_isbn)
references books(isbn);

alter table issued_status
 add constraint fk_employees
 foreign key (issued_emp_id)
references employees(emp_id);

alter table employees
 add constraint fk_branch
 foreign key (branch_id)
references branch(branch_id);

alter table return_status
 add constraint fk_issued_status
 foreign key (issued_id)
references issued_status(issued_id);

select * from books
select * from branch
select * from employees
select * from issued_status
select * from members 

 --- Problems--- 

1. Create a New Book Record 

"978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.')"
insert into books (isbn, book_title, category, rental_price, status, author, publisher)
VALUES('978-1-60129-456-2', 'To Kill a Mockingbird', 'Classic', 6.00, 'yes', 'Harper Lee', 'J.B. Lippincott & Co.');

--Task 2: Update an Existing Member's Address--
update members 
set member_address = '125 Oak St'
WHERE member_id = 'C103';

update members 
set member_name = 'Boblan Smith'
where member_id= 'C102'

----Task 3. Delete a Record from the Issued Status Table-- 
Objective: Delete the record with issued_id = 'IS121' from the issued_status table.---

delete from issued_status
where issued_id= 'IS121'

--- Task 4: Retrieve All Books Issued by a Specific Employee. 
Objective: Select all books issued by the employee with emp_id = 'E101'.---

select * from issued_status
where issued_emp_id= 'E101'

--Task 5: List Members Who Have Issued More Than One Book---
-- Objective: Use GROUP BY to find members who have issued more than one book.
select issued_emp_id, count(*) as total from issued_status
group by issued_emp_id
having total>1


----CTAS------

--Task 6: Create Summary Tables: 
Used CTAS to generate new tables based on query results - each book and total book_issued_cnt**---

create table book_counts as 
select b.isbn, b.book_title, count(i.issued_id) as no_issued
from books b
join issued_status i 
on b.isbn= i.issued_book_isbn
group by 1,2

select * from book_counts

-- Task 7. Retrieve All Books in a Specific Category---
select * from books 
where category= 'fiction'

-- Task 8: Find Total Rental Income by Category:---
select b.category, sum(b.rental_price), count(*) from books b
join issued_status i on b.isbn= i.issued_book_isbn
group by b.category

---Task9. List Members Who Registered in the Last 180 Days---
SELECT *
FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL 180 DAY;

insert into members(member_id, member_name, member_address, reg_date)
values('C113', 'Paras Malik', '65 Donald Ficht', '2026-07-01')

--Task 10.List Employees with Their Branch Manager's Name and their branch details---
select * from employees e1
join branch b on e1.branch_id= b.branch_id
join employees e2 on b.manager_id=e2.emp_id

--Task 11. Create a Table of Books with Rental Price Above a Certain Threshold:--

create table books_7 as 
select * from books 
where rental_price>7
    
select * from books_7

-- Task 12: Retrieve the List of Books Not Yet Returned--
SELECT * FROM issued_status as ist
LEFT JOIN
return_status as rs
ON rs.issued_id = ist.issued_id
WHERE rs.return_id IS NULL;

--Task 13: Identify Members with Overdue Books-- 
---Write a query to identify members who have overdue books (assume a 30-day return period). 
Display the member's_id, member's name, book title, issue date, and days overdue.---

select * from issued_status
select * from return_status
select * from members 
select * from books 
select current_date 

select i.issued_member_id, m.member_name, b.book_title, i.issued_date, 
current_date - i.issued_date as overdue
from issued_status i
join members m on i.issued_member_id= m.member_id
join books b 
on i.issued_book_isbn= b.isbn
left join return_status rs
on i.issued_id= rs.issued_id
where rs.return_date is null and 
(current_date - i.issued_date)>30
order by 1

----Task 14: Update Book Status on Return
Write a query to update the status of books in the books table to
 "Yes" when they are returned (based on entries in the return_status table)----
 
 select * from issued_status
  where issued_book_isbn= '978-0-679-76489-8'
  
 select * from return_status
 where issued_id= 'IS122'
 
 select * from books
 where isbn= '978-0-451-52993-5'
 
 update books 
 set status = 'no'
 where isbn= '978-0-679-76489-8'
 
 insert into return_status (return_id, issued_id, return_date)
 values ('RS120', 'IS139', current_date)
 
 update books
 set status= 'yes'
where isbn= '978-0-679-76489-8'

--stored procedures--- 

DELIMITER //

CREATE PROCEDURE add_return_records(
    IN p_return_id VARCHAR(10),
    IN p_issued_id VARCHAR(10)
)
BEGIN
    DECLARE v_isbn VARCHAR(50);
    DECLARE v_book_name VARCHAR(100);

    -- Insert return record
    INSERT INTO return_status (
        return_id,
        issued_id,
        return_date
    )
    VALUES (
        p_return_id,
        p_issued_id,
        CURDATE()
    );

    -- Get book details
    SELECT
        issued_book_isbn,
        issued_book_name
    INTO
        v_isbn,
        v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    -- Update book availability
    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    -- Display success message
    SELECT CONCAT(
        'Thank you for returning the book: ',
        v_book_name
    ) AS Message;

END //

DELIMITER ;
CALL add_return_records('RS125', 'IS122');

DROP PROCEDURE IF EXISTS add_return_records;

---Task 15: Branch Performance Report
Create a query that generates a performance report for each branch,
showing the number of books issued, the number of books returned, and the total revenue generated from book rentals.---

select * from branch
select * from issued_status
select * from employees
select * from books 
select * from return_status

create table Branch_Performance_Report as
 select b.branch_id,
 b.manager_id,
 count(i.issued_id) as no_of_issued_books, 
 count(rs.return_id) as no_of_return_books, 
 sum(bk.rental_price) as revenue
 from issued_status i
join employees e on i.issued_emp_id= e.emp_id
join branch b on b.branch_id= e.branch_id
left join return_status rs on rs.issued_id= i.issued_id
join books bk on bk.isbn= i.issued_book_isbn
group by 1,2

select * from Branch_Performance_Report


--Task 16: CTAS: Create a Table of Active Members
Use the CREATE TABLE AS (CTAS) statement to create a new table active_members 
containing members who have issued at least one book in the last 2 months.

create table active_members as 
select * from members
where member_id in (SELECT issued_member_id
FROM issued_status
WHERE issued_date >= CURRENT_DATE - INTERVAL 2 MONTH);

----Task 17: Find Employees with the Most Book Issues Processed
Write a query to find the top 3 employees who have processed the most book issues. 
Display the employee name, number of books processed, and their branch.----

select * from issued_status 
select * from employees
select * from branch 

create table select e.emp_name, b.*, count(i.issued_id) as total_count
from issued_status i join employees e on 
e.emp_id= i.issued_emp_id 
join branch b 
on b.branch_id= e.branch_id
group by 1,2 order by total_count desc limit 3

---Task 18: Create Table As Select (CTAS) Objective: Create a CTAS (Create Table As Select) query to identify overdue books and calculate fines.
Description: Write a CTAS query to create a new table that lists each member and 
the books they have issued but not returned within 30 days. The table should include: 
The number of overdue books. The total fines, with each day's fine calculated at $0.50. The number of books issued by each member. 
The resulting table should show: Member ID Number of overdue books Total fines-----
select * from overdue_books

CREATE TABLE overdue_books AS

SELECT i.issued_member_id AS member_id, COUNT(i.issued_id) AS overdue_books,
SUM((DATEDIFF(CURDATE(), i.issued_date) - 30) * 0.50) AS total_fine,
(SELECT COUNT(*) FROM issued_status i2
        WHERE i2.issued_member_id = i.issued_member_id
    ) AS total_books_issued

FROM issued_status i

LEFT JOIN return_status r
ON i.issued_id = r.issued_id

WHERE r.return_id IS NULL
AND DATEDIFF(CURDATE(), i.issued_date) > 30

GROUP BY i.issued_member_id;