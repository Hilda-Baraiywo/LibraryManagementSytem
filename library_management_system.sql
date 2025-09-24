-- Create the database
CREATE DATABASE LibraryManagementSystem;
USE LibraryManagementSystem;

-- Authors table
CREATE TABLE Authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    nationality VARCHAR(50),
    biography TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Publishers table
CREATE TABLE Publishers (
    publisher_id INT PRIMARY KEY AUTO_INCREMENT,
    publisher_name VARCHAR(100) NOT NULL UNIQUE,
    address TEXT,
    phone VARCHAR(20),
    email VARCHAR(100),
    website VARCHAR(100),
    established_year YEAR,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Categories table
CREATE TABLE Categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    parent_category_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_category_id) REFERENCES Categories(category_id)
);

-- Books table
CREATE TABLE Books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    isbn VARCHAR(20) UNIQUE,
    title VARCHAR(200) NOT NULL,
    subtitle VARCHAR(200),
    publisher_id INT NOT NULL,
    category_id INT NOT NULL,
    publication_date DATE,
    pages INT CHECK (pages > 0),
    language VARCHAR(30) DEFAULT 'English',
    edition VARCHAR(20),
    description TEXT,
    location_shelf VARCHAR(20),
    total_copies INT NOT NULL DEFAULT 1 CHECK (total_copies > 0),
    available_copies INT NOT NULL DEFAULT 1 CHECK (available_copies >= 0),
    price DECIMAL(8,2) CHECK (price >= 0),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (publisher_id) REFERENCES Publishers(publisher_id),
    FOREIGN KEY (category_id) REFERENCES Categories(category_id),
    CHECK (available_copies <= total_copies)
);

-- BookAuthors junction table
CREATE TABLE BookAuthors (
    book_id INT,
    author_id INT,
    author_role ENUM('Primary Author', 'Co-Author', 'Editor', 'Translator') DEFAULT 'Primary Author',
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id) ON DELETE CASCADE
);

-- Member types
CREATE TABLE MemberTypes (
    type_id INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(30) NOT NULL UNIQUE,
    max_books_allowed INT NOT NULL DEFAULT 3,
    loan_duration_days INT NOT NULL DEFAULT 14,
    fine_per_day DECIMAL(5,2) NOT NULL DEFAULT 1.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Members table
CREATE TABLE Members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    membership_number VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    date_of_birth DATE,
    join_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    membership_expiry DATE NOT NULL,
    type_id INT NOT NULL,
    status ENUM('Active', 'Suspended', 'Expired', 'Canceled') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (type_id) REFERENCES MemberTypes(type_id)
);

-- Staff positions
CREATE TABLE Positions (
    position_id INT PRIMARY KEY AUTO_INCREMENT,
    position_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    salary_range VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Staff table
CREATE TABLE Staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_id VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    hire_date DATE NOT NULL,
    position_id INT NOT NULL,
    salary DECIMAL(10,2),
    status ENUM('Active', 'On Leave', 'Terminated') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (position_id) REFERENCES Positions(position_id)
);

-- Loan transactions
CREATE TABLE Loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    staff_id INT NOT NULL,
    loan_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    due_date DATE NOT NULL,
    return_date DATE NULL,
    renewal_count INT DEFAULT 0 CHECK (renewal_count >= 0),
    status ENUM('Active', 'Returned', 'Overdue', 'Lost') DEFAULT 'Active',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id)
);

-- Fines table
CREATE TABLE Fines (
    fine_id INT PRIMARY KEY AUTO_INCREMENT,
    loan_id INT NOT NULL,
    member_id INT NOT NULL,
    fine_amount DECIMAL(8,2) NOT NULL CHECK (fine_amount >= 0),
    fine_reason VARCHAR(100) NOT NULL,
    fine_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    payment_date DATE NULL,
    payment_amount DECIMAL(8,2) NULL CHECK (payment_amount >= 0),
    status ENUM('Pending', 'Paid', 'Waived', 'Partial') DEFAULT 'Pending',
    staff_id INT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (loan_id) REFERENCES Loans(loan_id),
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id)
);

-- Reservations table
CREATE TABLE Reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    expiry_date DATE NOT NULL,
    status ENUM('Active', 'Fulfilled', 'Expired', 'Canceled') DEFAULT 'Active',
    priority_number INT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES Members(member_id),
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    UNIQUE KEY unique_active_reservation (member_id, book_id, status)
);

-- Activity log
CREATE TABLE ActivityLog (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    activity_type ENUM('Book Added', 'Book Updated', 'Book Removed', 'Member Registered', 
                      'Member Updated', 'Book Borrowed', 'Book Returned', 'Fine Collected', 
                      'Reservation Made', 'Reservation Canceled') NOT NULL,
    entity_type ENUM('Book', 'Member', 'Loan', 'Fine', 'Reservation', 'Staff') NOT NULL,
    entity_id INT NOT NULL,
    staff_id INT,
    activity_description TEXT,
    old_values JSON,
    new_values JSON,
    activity_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id)
);

-- Indexes

-- Books indexes
CREATE INDEX idx_books_title ON Books(title);
CREATE INDEX idx_books_isbn ON Books(isbn);
CREATE INDEX idx_books_category ON Books(category_id);
CREATE INDEX idx_books_publisher ON Books(publisher_id);
CREATE INDEX idx_books_availability ON Books(available_copies);

-- Members indexes
CREATE INDEX idx_members_name ON Members(last_name, first_name);
CREATE INDEX idx_members_email ON Members(email);
CREATE INDEX idx_members_status ON Members(status);
CREATE INDEX idx_members_type ON Members(type_id);

-- Loans indexes
CREATE INDEX idx_loans_member ON Loans(member_id);
CREATE INDEX idx_loans_book ON Loans(book_id);
CREATE INDEX idx_loans_status ON Loans(status);
CREATE INDEX idx_loans_due_date ON Loans(due_date);
CREATE INDEX idx_loans_dates ON Loans(loan_date, return_date);

-- Fines indexes
CREATE INDEX idx_fines_member ON Fines(member_id);
CREATE INDEX idx_fines_status ON Fines(status);
CREATE INDEX idx_fines_date ON Fines(fine_date);

-- Authors indexes
CREATE INDEX idx_authors_name ON Authors(last_name, first_name);

-- ActivityLog indexes
CREATE INDEX idx_activity_type ON ActivityLog(activity_type);
CREATE INDEX idx_activity_entity ON ActivityLog(entity_type, entity_id);
CREATE INDEX idx_activity_timestamp ON ActivityLog(activity_timestamp);

-- Sample data

-- Insert sample member types
INSERT INTO MemberTypes (type_name, max_books_allowed, loan_duration_days, fine_per_day) VALUES
('Student', 5, 14, 0.50),
('Faculty', 10, 30, 1.00),
('Public', 3, 14, 1.00),
('Staff', 7, 21, 0.75);

-- Insert sample positions
INSERT INTO Positions (position_name, description) VALUES
('Head Librarian', 'Manages overall library operations'),
('Assistant Librarian', 'Assists with daily library operations'),
('Library Clerk', 'Handles book checkouts and returns'),
('IT Support', 'Manages library computer systems');

-- Insert sample categories
INSERT INTO Categories (category_name, description) VALUES
('Fiction', 'Fictional literature and novels'),
('Non-Fiction', 'Factual and informational books'),
('Science', 'Scientific texts and research'),
('History', 'Historical books and biographies'),
('Technology', 'Computer science and technology books'),
('Children', 'Books for children and young readers');