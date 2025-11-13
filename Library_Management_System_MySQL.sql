-- Library Management System SQL Project (MySQL Version)

-- ==========================
-- 1. Create Tables
-- ==========================

CREATE TABLE Authors (
    author_id INT PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL,
    country VARCHAR(50)
);

CREATE TABLE Books (
    book_id INT PRIMARY KEY,
    title VARCHAR(150) NOT NULL,
    author_id INT,
    genre VARCHAR(50),
    published_year INT,
    total_copies INT,
    available_copies INT,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id)
);

CREATE TABLE Members (
    member_id INT PRIMARY KEY,
    member_name VARCHAR(100) NOT NULL,
    membership_date DATE,
    email VARCHAR(100)
);

CREATE TABLE Loans (
    loan_id INT PRIMARY KEY,
    book_id INT,
    member_id INT,
    loan_date DATE,
    due_date DATE,
    return_date DATE,
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (member_id) REFERENCES Members(member_id)
);

-- ==========================
-- 2. Insert Sample Data
-- ==========================

INSERT INTO Authors VALUES (1, 'J.K. Rowling', 'UK');
INSERT INTO Authors VALUES (2, 'George R.R. Martin', 'USA');
INSERT INTO Authors VALUES (3, 'Agatha Christie', 'UK');
INSERT INTO Authors VALUES (4, 'Dan Brown', 'USA');

INSERT INTO Books VALUES (101, 'Harry Potter', 1, 'Fantasy', 1997, 5, 3);
INSERT INTO Books VALUES (102, 'Game of Thrones', 2, 'Fantasy', 1996, 4, 1);
INSERT INTO Books VALUES (103, 'Murder on the Orient Express', 3, 'Mystery', 1934, 3, 2);
INSERT INTO Books VALUES (104, 'The Da Vinci Code', 4, 'Thriller', 2003, 6, 5);
INSERT INTO Books VALUES (105, 'The Casual Vacancy', 1, 'Drama', 2012, 2, 0);

INSERT INTO Members VALUES (201, 'Alice Johnson', '2024-05-12', 'alice@gmail.com');
INSERT INTO Members VALUES (202, 'Bob Smith', '2024-07-20', 'bob@gmail.com');
INSERT INTO Members VALUES (203, 'Charlie Brown', '2025-01-10', 'charlie@gmail.com');

INSERT INTO Loans VALUES (301, 101, 201, '2025-10-20', '2025-11-03', NULL);
INSERT INTO Loans VALUES (302, 102, 202, '2025-09-15', '2025-09-30', '2025-09-28');
INSERT INTO Loans VALUES (303, 105, 203, '2025-10-01', '2025-10-15', NULL);
INSERT INTO Loans VALUES (304, 103, 201, '2025-11-01', '2025-11-15', NULL);
INSERT INTO Loans VALUES (305, 104, 202, '2025-10-25', '2025-11-08', '2025-11-07');

-- ==========================
-- 3. Queries
-- ==========================

-- 1. Find overdue books
SELECT L.loan_id, B.title, M.member_name, L.due_date
FROM Loans L
JOIN Books B ON L.book_id = B.book_id
JOIN Members M ON L.member_id = M.member_id
WHERE L.return_date IS NULL
  AND L.due_date < CURDATE();

-- 2. Most borrowed author
SELECT A.author_name, COUNT(*) AS total_borrows
FROM Loans L
JOIN Books B ON L.book_id = B.book_id
JOIN Authors A ON B.author_id = A.author_id
GROUP BY A.author_name
ORDER BY total_borrows DESC
LIMIT 1;

-- 3. List all books currently borrowed
SELECT B.title, M.member_name, L.loan_date, L.due_date
FROM Loans L
JOIN Books B ON L.book_id = B.book_id
JOIN Members M ON L.member_id = M.member_id
WHERE L.return_date IS NULL;

-- 4. Count of books available by genre
SELECT genre, SUM(available_copies) AS total_available
FROM Books
GROUP BY genre;

-- 5. Top 3 most borrowed books
SELECT B.title, COUNT(L.loan_id) AS times_borrowed
FROM Books B
JOIN Loans L ON B.book_id = L.book_id
GROUP BY B.title
ORDER BY times_borrowed DESC
LIMIT 3;

-- 6. Total members who borrowed at least one book
SELECT COUNT(DISTINCT member_id) AS active_members
FROM Loans;

-- ==========================
-- 4. Trigger Example
-- ==========================

DELIMITER //
CREATE TRIGGER trg_update_available_copies
AFTER UPDATE ON Loans
FOR EACH ROW
BEGIN
    IF NEW.return_date IS NOT NULL THEN
        UPDATE Books SET available_copies = available_copies + 1 WHERE book_id = NEW.book_id;
    END IF;
END;
//
DELIMITER ;

-- ==========================
-- 5. Procedure Example
-- ==========================

DELIMITER //
CREATE PROCEDURE get_member_history(IN p_member_id INT)
BEGIN
    SELECT B.title, L.loan_date, L.due_date, L.return_date
    FROM Loans L
    JOIN Books B ON L.book_id = B.book_id
    WHERE L.member_id = p_member_id;
END;
//
DELIMITER ;
