---Library Management System Project--

-- Creating branch table--
DROP TABLE IF EXISTS branch;

CREATE TABLE branch (
    branch_id VARCHAR(10) PRIMARY KEY,
    manager_id VARCHAR(10),
    branch_address VARCHAR(55),
    contact_no VARCHAR(10)
);

CREATE TABLE IF NOT EXISTS employees (
    emp_id VARCHAR(10) PRIMARY KEY,
    emp_nam VARCHAR(25),
    position VARCHAR(15),
    salary INT,
    branch_id VARCHAR(25)
);

ALTER TAB

CREATE TABLE IF NOT EXISTS books (
    isbn VARCHAR(20) PRIMARY KEY,
    book_title VARCHAR(75),
    category VARCHAR(20),
    rental_price FLOAT,
    status VARCHAR(15),
    author VARCHAR(35),
    publisher VARCHAR(55)
);

CREATE TABLE IF NOT EXISTS members (
    member_id VARCHAR(10) PRIMARY KEY,
    member_name VARCHAR(75),
    member_address VARCHAR(75),
    reg_date DATE
);

DROP TABLE IF EXISTS issued_status;

CREATE TABLE issued_status (
    issued_id VARCHAR(10) PRIMARY KEY,
    issued_member_id VARCHAR(10),
    issued_book_name VARCHAR(75),
    issued_date DATE,
    issued_book_isbn VARCHAR(25),
    issued_emp_id VARCHAR(10)
);

CREATE TABLE return_status (
    return_id VARCHAR(10) PRIMARY KEY,
    issued_id VARCHAR(10),
    return_book_name VARCHAR(75),
    return_date DATE,
    return_book_isbn VARCHAR(20)
);

---- Adding FK--

ALTER TABLE issued_status
ADD CONSTRAINT fk_members
FOREIGN KEY (issued_member_id)
REFERENCES members(member_id),

ADD CONSTRAINT fk_employee
FOREIGN KEY (issued_emp_id)
REFERENCES employees(emp_id),

ADD CONSTRAINT fk_isbn
FOREIGN KEY (issued_book_isbn)
REFERENCES books(isbn);

ALTER TABLE employees
ADD CONSTRAINT fk_branch
FOREIGN KEY (branch_id)
REFERENCES branch(branch_id);

ALTER TABLE return_status
ADD CONSTRAINT fk_return
FOREIGN KEY (issued_id)
REFERENCES issued_status(issued_id);

--- Importing table data--

SELECT *
FROM books;

ALTER TABLE branch
ALTER COLUMN contact_no TYPE VARCHAR(20);

SELECT *
FROM branch;

ALTER TABLE employees
ALTER COLUMN salary TYPE FLOAT;

SELECT *
FROM employees;

SELECT *
FROM issued_status;

ALTER TABLE return_status
DROP CONSTRAINT fk_return;

SELECT *
FROM return_status;

DROP TABLE IF EXISTS return_status;

CREATE TABLE return_status (
    return_id VARCHAR(10) PRIMARY KEY,
    issued_id VARCHAR(30),
    return_book_name VARCHAR(80),
    return_date DATE,
    return_book_isbn VARCHAR(50),

    FOREIGN KEY (issued_id)
    REFERENCES issued_status(issued_id)
);

SELECT *
FROM return_status;

---- Task 1: Creating a new book record--

INSERT INTO books (
    isbn,
    book_title,
    category,
    rental_price,
    status,
    author,
    publisher
)
VALUES (
    '978-1-60129-456-2',
    'To Kill a Mockingbird',
    'Classic',
    6.00,
    'yes',
    'Harper Lee',
    'J.B. Lippincott & Co.'
);

SELECT *
FROM books;

-- Update an existing member's address--

UPDATE members
SET member_address = '125 oak st'
WHERE member_id = 'C103';

---- Task 3: Delete a Record from the Issued Status Table --

---- Objective: Delete the record with issued_id = 'IS121' from the issued_status table--

DELETE FROM issued_status
WHERE issued_id = 'IS121';

---- Task 4: Retrieve All Books Issued by a Specific Employee --

---- Objective: Select all books issued by the employee with emp_id = 'E101'--

SELECT *
FROM employees;

SELECT *
FROM issued_status
WHERE issued_emp_id = 'E101';

---- Task 5: List Members Who Have Issued More Than One Book --

--- Objective: Use GROUP BY to find members who have issued more than one book---

SELECT *
FROM issued_status;

SELECT
    issued_emp_id,
    COUNT(*) AS no_of_books_issued
FROM issued_status
GROUP BY 1
HAVING COUNT(*) > 1
ORDER BY no_of_books_issued ASC;

-- Task 6: Create Summary Tables: Used CTAS to generate new tables based on query results --

---- Each book and total book_issued_cnt----

-- Step 1--

SELECT *
FROM books;

-- Step 2--

SELECT *
FROM books AS b
JOIN issued_status AS ist
    ON b.isbn = ist.issued_book_isbn;

--- Step 3--

SELECT
    b.isbn,
    COUNT(ist.issued_id) AS no_issued
FROM books AS b
JOIN issued_status AS ist
    ON b.isbn = ist.issued_book_isbn
GROUP BY b.isbn;

-- Step 4--

SELECT
    b.isbn,
    b.book_title,
    COUNT(ist.issued_id) AS no_issued
FROM books AS b
JOIN issued_status AS ist
    ON b.isbn = ist.issued_book_isbn
GROUP BY
    b.isbn,
    b.book_title;

-- Step 5--

CREATE TABLE book_cnts AS

SELECT
    b.isbn,
    b.book_title,
    COUNT(ist.issued_id) AS no_issued
FROM books AS b
JOIN issued_status AS ist
    ON b.isbn = ist.issued_book_isbn
GROUP BY 1, 2;

--- Step 6--

SELECT *
FROM book_cnts;

--- Task 7: Retrieve All Books in a Specific Category---

SELECT *
FROM books
WHERE category = 'Classic';

-- Task 8: Find Total Rental Income by Category--

SELECT
    b.category,
    SUM(b.rental_price),
    COUNT(*)
FROM books AS b
JOIN issued_status AS ist
    ON b.isbn = ist.issued_book_isbn
GROUP BY b.category;

--- Task 9: List Members Who Registered in the Last 180 Days---

-- Step 1--

SELECT *
FROM members;

-- Step 2--

INSERT INTO members (
    member_id,
    member_name,
    member_address,
    reg_date
)
VALUES
    ('C121', 'sam', '145 main st', '2026-02-10'),
    ('C122', 'shaziya', '148 main st', '2026-04-18'),
    ('C120', 'nikhath', '122 main st', '2026-07-01');

-- Step 3--

SELECT *
FROM members
WHERE reg_date >= CURRENT_DATE - INTERVAL '180 days';

--- Task 10: List Employees with Their Branch Manager's Name and Their Branch Details---

-- Step 1--

SELECT *
FROM employees AS e1
JOIN branch AS b
    ON b.branch_id = e1.branch_id;

-- Step 2: Join with employee table--

SELECT *
FROM employees AS e1
JOIN branch AS b
    ON e1.branch_id = b.branch_id
JOIN employees AS emp
    ON b.manager_id = emp.emp_id;

--- Step 3---

SELECT
    e1.emp_id,
    e1.emp_name,
    e1.position,
    e1.salary,
    b.*,
    emp.emp_name AS manager
FROM employees AS e1
JOIN branch AS b
    ON e1.branch_id = b.branch_id
JOIN employees AS emp
    ON b.manager_id = emp.emp_id;

--- Task 11: Create a Table of Books with Rental Price Above a Certain Threshold---

-- Step 1--

CREATE TABLE expensive_books AS

SELECT *
FROM books
WHERE rental_price > 7.00;

-- Step 2--

SELECT *
FROM expensive_books;

-- Task 12: Retrieve the List of Books Not Yet Returned--

-- Step 1: To get issued books and returned books--

SELECT *
FROM issued_status AS ist
LEFT JOIN return_status AS rs
    ON ist.issued_id = rs.issued_id;

-- Step 2--

SELECT DISTINCT
    ist.issued_book_name
FROM issued_status AS ist
LEFT JOIN return_status AS rs
    ON ist.issued_id = rs.issued_id
WHERE rs.return_id IS NULL;


-- Advanced SQL Operations

/*Task 13: Identify Members with Overdue Books
Write a query to identify members who have overdue books (assume a 30-day return period).
Display the member's_id, member's name, book title, issue date, and days overdue.*/

-- Step 1--

SELECT
    m.member_id,
    m.member_name,
    bk.book_title,
    ist.issued_date,
    rs.return_date,
    CURRENT_DATE - issued_date AS over_dues_days
FROM issued_status AS ist
JOIN members AS m
    ON ist.issued_member_id = m.member_id
JOIN books AS bk
    ON bk.isbn = ist.issued_book_isbn
LEFT JOIN return_status AS rs
    ON rs.issued_id = ist.issued_id
WHERE rs.return_id IS NULL
    AND (CURRENT_DATE - issued_date) > 30
ORDER BY 1;


/* Task 14: Update Book Status on Return

Write a query to update the status of books in the books table to "Yes"
when they are returned (based on entries in the return_status table).
*/

ALTER TABLE return_status
ADD COLUMN book_quality VARCHAR(10);


CREATE OR REPLACE PROCEDURE add_return_records(
    p_return_id VARCHAR(10),
    p_issued_id VARCHAR(10),
    p_book_quality VARCHAR(15)
)
LANGUAGE plpgsql
AS $$

DECLARE
    v_isbn VARCHAR(50);
    v_book_name VARCHAR(80);

BEGIN

    -- All your logic and code--

    -- Inserting into return_status based on user's input

    INSERT INTO return_status (
        return_id,
        issued_id,
        return_date,
        book_quality
    )
    VALUES (
        p_return_id,
        p_issued_id,
        CURRENT_DATE,
        p_book_quality
    );

    SELECT issued_book_isbn
    INTO v_isbn
    FROM issued_status
    WHERE issued_id = p_issued_id;

    SELECT v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    +RAISE NOTICE
        'Thank you for returning the book: %',
        v_book_name;

END;

$$;


-- Testing FUNCTION add_return_records

issued_id = IS135

ISBN = WHERE isbn = '978-0-307-58837-1'


SELECT *
FROM books
WHERE isbn = '978-0-307-58837-1';


SELECT *
FROM issued_status
WHERE issued_book_isbn = '978-0-307-58837-1';


SELECT *
FROM return_status
WHERE issued_id = 'IS135';


-- Calling function

CALL add_return_records(
    'RS138',
    'IS135',
    'Good'
);


-- Calling function

CALL add_return_records(
    'RS148',
    'IS140',
    'Good'
);


/* Task 15: Branch Performance Report
Create a query that generates a performance report for each branch,showing the number of books issued, 
the number of books returned,and the total revenue generated from book rentals.*/


CREATE TABLE branch_reports AS

SELECT
    b.branch_id,
    b.manager_id,
    COUNT(ist.issued_id) AS no_of_books_issued,
    COUNT(rs.return_id) AS no_of_books_returned,
    SUM(bk.rental_price) AS total_revenue
FROM issued_status AS ist
JOIN employees AS e
    ON ist.issued_emp_id = e.emp_id
JOIN branch AS b
    ON b.branch_id = e.branch_id
JOIN books AS bk
    ON bk.isbn = ist.issued_book_isbn
LEFT JOIN return_status AS rs
    ON rs.issued_id = ist.issued_id
GROUP BY
    b.branch_id,
    b.manager_id;


SELECT *
FROM branch_reports;


/* Task 16: CTAS: Create a Table of Active Members
Use the CREATE TABLE AS (CTAS) statement to create a new table active_members containing members who have issued at least one book
in the last 2 months.
*/


CREATE TABLE active_members AS

SELECT *
FROM members
WHERE member_id IN (
    SELECT DISTINCT
        issued_member_id
    FROM issued_status
    WHERE issued_date >= CURRENT_DATE - INTERVAL '2 month'
);


SELECT *
FROM active_members;


/*Task 17: Find Employees with the Most Book Issues Processed
Write a query to find the top 3 employees who have processed the most book issues.
Display the employee name, number of books processed, and their branch.
*/


SELECT
    e.emp_name,
    b.*,
    COUNT(ist.issued_id) AS no_book_issued
FROM issued_status AS ist
JOIN employees AS e
    ON e.emp_id = ist.issued_emp_id
JOIN branch AS b
    ON e.branch_id = b.branch_id
GROUP BY 1, 2
ORDER BY no_book_issued DESC
LIMIT 3;


/* Task 18: Stored Procedure Objective: Create a stored procedure to manage the status of books in a library system.
Description: Write a stored procedure that updates the status of a book in the library based on its issuance. The procedure should function as follows:
The stored procedure should take the book_id as an input parameter. The procedure should first check if the book is available (status = 'yes'). 
If the book is available, it should be issued, and the status in the books table should be updated to 'no'
If the book is not available (status = 'no'), the procedure should return an error message indicating that the book is currently not available.
*/


SELECT *
FROM issued_status;

CREATE OR REPLACE PROCEDURE add_return_records(
    p_issued_id VARCHAR(10),
    p_issued_member_id VARCHAR(10),
    issued_book_isbn VARCHAR(25),
    issued_emp_id VARCHAR(10)
)
LANGUAGE plpgsql
AS $$

DECLARE
    v_isbn VARCHAR(50);

BEGIN

    -- All your logic and code--

    -- Inserting into return_status based on user's input

    INSERT INTO return_status (
        return_id,
        issued_id,
        return_date,
        book_quality
    )
    VALUES (
        p_return_id,
        p_issued_id,
        CURRENT_DATE,
        p_book_quality
    );

    SELECT issued_book_isbn
    INTO v_isbn
    FROM issued_status
    WHERE issued_id = p_issued_id;

    SELECT v_book_name
    FROM issued_status
    WHERE issued_id = p_issued_id;

    UPDATE books
    SET status = 'yes'
    WHERE isbn = v_isbn;

    +RAISE NOTICE
        'Thank you for returning the book: %',
        v_book_name;

END;

$$;


/* Task 19: Create Table As Select (CTAS) Objective: Create a CTAS (Create Table As Select) query to identify overdue books and calculate fines.

Description: Write a CTAS query to create a new table that lists each member and the books they have issued but not returned within 30 days.
The table should include: The number of overdue books. The total fines, with each day's fine calculated at $0.50. The number of books issued by each member.
The resulting table should show: Member ID Number of overdue books Total fines
*/


CREATE TABLE library_fines AS

SELECT
    m.member_id,
    m.member_name,
    COUNT(ist.issued_id) AS overdue_books,
    '$' || SUM(
        (
            '2024-05-01'::DATE
            - ist.issued_date
            - 30
        ) * 0.50
    ) AS total_fines
FROM members m
JOIN issued_status ist
    ON m.member_id = ist.issued_member_id
LEFT JOIN return_status rs
    ON ist.issued_id = rs.issued_id
WHERE rs.return_date IS NULL
    AND (
        '2024-05-01'::DATE
        - ist.issued_date
    ) > 30
GROUP BY 1, 2;


SELECT* FROM library_fines;





