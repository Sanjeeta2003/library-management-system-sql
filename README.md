# 📚 Library Management System (MySQL Project)


## 🧾 Overview
A simple **SQL-based project** to manage books, authors, members, and loans in a library.  
It supports book borrowing, returns, and analytical queries like overdue books and most borrowed authors.

---

## 🧱 Tables
- **Authors:** Author details  
- **Books:** Book info and availability  
- **Members:** Library users  
- **Loans:** Borrowed book records  

---

## ⚙️ Features
- Add, view, and track books and members  
- Find overdue books  
- Find most borrowed author  
- Trigger to auto-update available copies  
- Stored procedure for member loan history  

---

## 💾 Setup
```sql
CREATE DATABASE library_db;
USE library_db;
SOURCE Library_Management_System_MySQL.sql;
-- Find overdue books
SELECT B.title, M.member_name, L.due_date
FROM Loans L
JOIN Books B ON L.book_id = B.book_id
JOIN Members M ON L.member_id = M.member_id
WHERE L.return_date IS NULL AND L.due_date < CURDATE();

-- Most borrowed author
SELECT A.author_name, COUNT(*) AS total_borrows
FROM Loans L
JOIN Books B ON L.book_id = B.book_id
JOIN Authors A ON B.author_id = A.author_id
GROUP BY A.author_name
ORDER BY total_borrows DESC
LIMIT 1;





