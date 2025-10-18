-- Create the database
CREATE DATABASE library_db;
USE library_db;

-- Table for members
CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20)
);

-- Table for staff
CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(50) NOT NULL
);

-- Table for authors
CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL
);

-- Table for categories
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) UNIQUE NOT NULL
);

-- Table for books
CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    publisher VARCHAR(100),
    publish_year INT
);

-- Many-to-Many between books and authors
CREATE TABLE book_authors (
    book_id INT,
    author_id INT,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (author_id) REFERENCES authors(author_id)
);

-- Many-to-Many between books and categories
CREATE TABLE book_categories (
    book_id INT,
    category_id INT,
    PRIMARY KEY (book_id, category_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- Physical copies of books
CREATE TABLE book_copies (
    copy_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    location VARCHAR(100),
    status ENUM('Available', 'Borrowed', 'Reserved') DEFAULT 'Available',
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);

-- Table for book loans
CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    copy_id INT NOT NULL,
    staff_id INT,
    loan_date DATE NOT NULL,
    return_date DATE,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (copy_id) REFERENCES book_copies(copy_id),
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
);

-- Table for reservations
CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATE NOT NULL,
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id)
);

-- Insert sample members
INSERT INTO members (full_name, email, phone) VALUES
('Alice Johnson', 'alice@example.com', '0712345678'),
('Bob Smith', 'bob@example.com', '0723456789'),
('Charlie Brown', 'charlie@example.com', '0734567890');

-- Insert sample staff
INSERT INTO staff (full_name, role) VALUES
('Diana Miller', 'Librarian'),
('Edward Walker', 'Assistant');

-- Insert sample authors
INSERT INTO authors (full_name) VALUES
('J.K. Rowling'),
('George Orwell'),
('Stephen King'),
('Agatha Christie');

-- Insert sample categories
INSERT INTO categories (category_name) VALUES
('Fantasy'),
('Fiction'),
('Mystery'),
('Horror');

-- Insert sample books
INSERT INTO books (title, publisher, publish_year) VALUES
('Harry Potter and the Philosopher''s Stone', 'Bloomsbury', 1997),
('1984', 'Secker & Warburg', 1949),
('The Shining', 'Doubleday', 1977),
('Murder on the Orient Express', 'Collins Crime Club', 1934);

-- Link books to authors (Many-to-Many)
INSERT INTO book_authors (book_id, author_id) VALUES
(1, 1),  -- Harry Potter -> J.K. Rowling
(2, 2),  -- 1984 -> George Orwell
(3, 3),  -- The Shining -> Stephen King
(4, 4);  -- Murder on the Orient Express -> Agatha Christie

-- Link books to categories (Many-to-Many)
INSERT INTO book_categories (book_id, category_id) VALUES
(1, 1),  -- Harry Potter -> Fantasy
(2, 2),  -- 1984 -> Fiction
(3, 4),  -- The Shining -> Horror
(4, 3);  -- Murder -> Mystery

-- Add physical book copies
INSERT INTO book_copies (book_id, location, status) VALUES
(1, 'Shelf A1', 'Available'),
(1, 'Shelf A1', 'Available'),
(2, 'Shelf B2', 'Borrowed'),
(3, 'Shelf C3', 'Available'),
(4, 'Shelf D1', 'Reserved');

-- Insert loans
INSERT INTO loans (member_id, copy_id, staff_id, loan_date, return_date) VALUES
(1, 3, 1, '2025-01-15', NULL),  -- Alice borrowed copy of 1984
(2, 4, 2, '2025-01-18', '2025-01-25');  -- Bob borrowed Shining then returned

-- Insert reservations
INSERT INTO reservations (member_id, book_id, reservation_date) VALUES
(3, 4, '2025-01-20');  -- Charlie reserved Murder on the Orient Express


SELECT 
    b.book_id,
    b.title,
    a.full_name AS author,
    c.category_name AS category
FROM books b
LEFT JOIN book_authors ba ON b.book_id = ba.book_id
LEFT JOIN authors a ON ba.author_id = a.author_id
LEFT JOIN book_categories bc ON b.book_id = bc.book_id
LEFT JOIN categories c ON bc.category_id = c.category_id
ORDER BY b.book_id; 

SELECT 
    c.category_name,
    COUNT(*) AS total_borrowed
FROM loans l
JOIN book_copies bc ON l.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
JOIN book_categories bcg ON b.book_id = bcg.book_id
JOIN categories c ON bcg.category_id = c.category_id
GROUP BY c.category_name
ORDER BY total_borrowed DESC
LIMIT 1;