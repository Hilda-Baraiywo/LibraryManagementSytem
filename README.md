# Library Management System Database

A comprehensive relational database schema for managing library operations including book catalog, member management, borrowing system, and staff operations.

## Features

- **Book Catalog Management**: Complete book inventory with author, publisher, and category information
- **Member Management**: Different membership types with customizable borrowing limits
- **Borrowing System**: Track book loans, returns, renewals, and overdue items
- **Fine Management**: Automated fine calculation and payment tracking
- **Reservation System**: Allow members to reserve unavailable books
- **Staff Management**: Employee records and role-based access
- **Audit Trail**: Complete activity logging for all operations

## Database Schema

### Core Entities

- **Authors**: Author information with biographical data
- **Publishers**: Publisher details and contact information
- **Categories**: Hierarchical book categorization system
- **Books**: Main catalog with inventory tracking
- **BookAuthors**: Many-to-many relationship between books and authors

### Member Management

- **MemberTypes**: Different membership categories (Student, Faculty, Public, Staff)
- **Members**: Member registration and profile information

### Staff Management

- **Positions**: Staff roles and job descriptions
- **Staff**: Employee records and contact information

### Borrowing System

- **Loans**: Book borrowing transactions and status tracking
- **Fines**: Fine calculation and payment records
- **Reservations**: Book reservation queue management

### Audit & Logging

- **ActivityLog**: Comprehensive audit trail for all system operations

## Relationships

### One-to-Many
- Publishers → Books
- Categories → Books  
- MemberTypes → Members
- Members → Loans
- Books → Loans
- Staff → Loans

### Many-to-Many
- Books ↔ Authors (via BookAuthors junction table)

### Self-Referencing
- Categories can have parent categories (hierarchical structure)

## Key Constraints

- **Primary Keys**: Auto-incrementing IDs for all tables
- **Foreign Keys**: Referential integrity between related tables
- **Unique Constraints**: ISBN, email addresses, membership numbers
- **Check Constraints**: Data validation (positive numbers, logical relationships)
- **Business Rules**: Available copies cannot exceed total copies

## Installation

1. Execute the SQL file in your MySQL database:
   ```sql
   source library_management_system.sql
   ```

2. The script will:
   - Create the database
   - Create all tables with proper constraints
   - Add performance indexes
   - Insert sample reference data

## Sample Data Included

- **Member Types**: Student, Faculty, Public, Staff with different borrowing limits
- **Staff Positions**: Head Librarian, Assistant Librarian, Library Clerk, IT Support
- **Categories**: Fiction, Non-Fiction, Science, History, Technology, Children

## Performance Optimization

The schema includes indexes on frequently queried columns:
- Book titles, ISBN, and availability
- Member names, emails, and status
- Loan status and due dates
- Fine status and dates
- Activity log timestamps

## Usage Examples

### Adding a New Book
```sql
INSERT INTO Books (isbn, title, publisher_id, category_id, total_copies, available_copies) 
VALUES ('978-0123456789', 'Sample Book Title', 1, 1, 5, 5);
```

### Registering a New Member
```sql
INSERT INTO Members (membership_number, first_name, last_name, email, type_id, membership_expiry)
VALUES ('MEM2024001', 'John', 'Doe', 'john.doe@email.com', 1, '2025-12-31');
```

### Recording a Book Loan
```sql
INSERT INTO Loans (member_id, book_id, staff_id, due_date)
VALUES (1, 1, 1, DATE_ADD(CURRENT_DATE, INTERVAL 14 DAY));
```

## Data Integrity Features

- Cascade deletes for book-author relationships
- Automatic timestamp updates
- Status validation using ENUM types
- JSON support for flexible audit logging
- Comprehensive check constraints

## Future Enhancements

- Digital resource management
- Online catalog search
- Email notifications for due dates
- Integration with library card systems
- Reporting and analytics views

## Requirements

- MySQL 5.7 or higher (for JSON support)
- Supports AUTO_INCREMENT and TIMESTAMP features
- Requires proper user permissions for database creation