# Library Management System

## Database Overview
A MySQL database system designed to manage a library's books, members, loans, and reservations.

## Schema Design

### Core Tables
- **members** - Stores library member information
- **staff** - Manages library staff records
- **books** - Contains book details
- **authors** - Stores author information
- **categories** - Manages book categories
- **book_copies** - Tracks individual copies of books
- **loans** - Records book borrowing transactions
- **reservations** - Handles book reservation requests

### Junction Tables
- **book_authors** - Maps books to their authors
- **book_categories** - Maps books to their categories

## Database Schema

```sql
-- Core entity tables
members (member_id, full_name, email, phone)
staff (staff_id, full_name, role)
books (book_id, title, publisher, publish_year)
authors (author_id, full_name)
categories (category_id, category_name)

-- Junction tables
book_authors (book_id, author_id)
book_categories (book_id, category_id)
book_copies (copy_id, book_id, location, status)
loans (loan_id, member_id, copy_id, staff_id, loan_date, return_date)
reservations (reservation_id, member_id, book_id, reservation_date)
```

## Key Features

### Book Management
- Multiple copies per book
- Location tracking
- Status tracking (Available/Borrowed/Reserved)
- Multiple authors per book
- Category classification

### Member Services
- Member registration
- Book borrowing
- Book reservations
- Loan history tracking

### Staff Operations
- Staff record management
- Loan processing
- Multiple staff roles

## Sample Data
The database includes sample data featuring:
- Popular books (Harry Potter, 1984, etc.)
- Sample members and staff
- Example loans and reservations

## Usage

### Installation
1. Ensure MySQL is installed
2. Run the SQL script:
```sql
source library.sql
```

### Example Queries
1. View all books with authors and categories:
```sql
SELECT b.title, a.full_name AS author, c.category_name 
FROM books b
LEFT JOIN book_authors ba ON b.book_id = ba.book_id
LEFT JOIN authors a ON ba.author_id = a.author_id
LEFT JOIN book_categories bc ON b.book_id = bc.book_id
LEFT JOIN categories c ON bc.category_id = c.category_id;
```

2. Find most borrowed category:
```sql
SELECT c.category_name, COUNT(*) AS total_borrowed
FROM loans l
JOIN book_copies bc ON l.copy_id = bc.copy_id
JOIN books b ON bc.book_id = b.book_id
JOIN book_categories bcg ON b.book_id = bcg.book_id
JOIN categories c ON bcg.category_id = c.category_id
GROUP BY c.category_name
ORDER BY total_borrowed DESC
LIMIT 1;
```

## Constraints
- Unique email addresses for members
- Unique category names
- Referential integrity across all relationships
- Enumerated status values for book copies

