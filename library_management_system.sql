-- =====================================================
-- LIBRARY MANAGEMENT SYSTEM DATABASE
-- Complete Database Management System Implementation
-- =====================================================

-- Drop database if exists (for clean setup)
DROP DATABASE IF EXISTS library_management_system;

-- Create the main database
CREATE DATABASE library_management_system;
USE library_management_system;

-- =====================================================
-- TABLE CREATION WITH CONSTRAINTS
-- =====================================================

-- 1. PUBLISHERS TABLE
CREATE TABLE publishers (
    publisher_id INT AUTO_INCREMENT PRIMARY KEY,
    publisher_name VARCHAR(100) NOT NULL UNIQUE,
    address TEXT,
    phone VARCHAR(20),
    email VARCHAR(100),
    website VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. CATEGORIES TABLE
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) NOT NULL UNIQUE,
    description TEXT,
    parent_category_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_category_id) REFERENCES categories(category_id) ON DELETE SET NULL
);

-- 3. AUTHORS TABLE
CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    nationality VARCHAR(50),
    biography TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY unique_author (first_name, last_name, birth_date)
);

-- 4. MEMBERS TABLE
CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    member_number VARCHAR(20) NOT NULL UNIQUE,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(20),
    address TEXT,
    date_of_birth DATE,
    membership_type ENUM('Student', 'Faculty', 'Staff', 'Public') NOT NULL DEFAULT 'Public',
    membership_start_date DATE NOT NULL,
    membership_end_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CHECK (membership_end_date IS NULL OR membership_end_date > membership_start_date)
);

-- 5. MEMBER_PROFILES TABLE (One-to-One relationship with Members)
CREATE TABLE member_profiles (
    profile_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL UNIQUE,
    emergency_contact_name VARCHAR(100),
    emergency_contact_phone VARCHAR(20),
    preferred_language VARCHAR(20) DEFAULT 'English',
    reading_preferences TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE
);

-- 6. BOOKS TABLE
CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(20) UNIQUE,
    title VARCHAR(200) NOT NULL,
    publisher_id INT,
    publication_year YEAR,
    edition VARCHAR(20),
    pages INT,
    language VARCHAR(20) DEFAULT 'English',
    description TEXT,
    cover_image_url VARCHAR(500),
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    location VARCHAR(100),
    price DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id) ON DELETE SET NULL,
    CHECK (available_copies >= 0),
    CHECK (available_copies <= total_copies),
    CHECK (publication_year >= 1000 AND publication_year <= YEAR(CURDATE())),
    CHECK (pages > 0)
);

-- 7. BOOK_AUTHORS TABLE (Many-to-Many relationship between Books and Authors)
CREATE TABLE book_authors (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    author_role ENUM('Primary', 'Co-Author', 'Editor', 'Translator') DEFAULT 'Primary',
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
);

-- 8. BOOK_CATEGORIES TABLE (Many-to-Many relationship between Books and Categories)
CREATE TABLE book_categories (
    book_id INT NOT NULL,
    category_id INT NOT NULL,
    PRIMARY KEY (book_id, category_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE CASCADE
);

-- 9. LOANS TABLE
CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE NULL,
    renewal_count INT DEFAULT 0,
    status ENUM('Active', 'Returned', 'Overdue', 'Lost') DEFAULT 'Active',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    CHECK (due_date > loan_date),
    CHECK (return_date IS NULL OR return_date >= loan_date),
    CHECK (renewal_count >= 0 AND renewal_count <= 3)
);

-- 10. RESERVATIONS TABLE
CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    book_id INT NOT NULL,
    reservation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expiry_date TIMESTAMP NOT NULL,
    status ENUM('Active', 'Fulfilled', 'Cancelled', 'Expired') DEFAULT 'Active',
    priority INT DEFAULT 1,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    CHECK (expiry_date > reservation_date),
    CHECK (priority >= 1 AND priority <= 5)
);

-- 11. FINES TABLE
CREATE TABLE fines (
    fine_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_id INT NOT NULL,
    member_id INT NOT NULL,
    fine_amount DECIMAL(10,2) NOT NULL,
    fine_type ENUM('Overdue', 'Lost', 'Damaged', 'Processing') NOT NULL,
    fine_date DATE NOT NULL,
    due_date DATE NOT NULL,
    paid_date DATE NULL,
    status ENUM('Pending', 'Paid', 'Waived', 'Cancelled') DEFAULT 'Pending',
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    CHECK (fine_amount >= 0),
    CHECK (due_date >= fine_date),
    CHECK (paid_date IS NULL OR paid_date >= fine_date)
);

-- =====================================================
-- INDEXES FOR PERFORMANCE OPTIMIZATION
-- =====================================================

-- Indexes for frequently queried columns
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_books_available_copies ON books(available_copies);
CREATE INDEX idx_members_email ON members(email);
CREATE INDEX idx_members_member_number ON members(member_number);
CREATE INDEX idx_loans_member_id ON loans(member_id);
CREATE INDEX idx_loans_book_id ON loans(book_id);
CREATE INDEX idx_loans_status ON loans(status);
CREATE INDEX idx_loans_due_date ON loans(due_date);
CREATE INDEX idx_authors_name ON authors(last_name, first_name);
CREATE INDEX idx_reservations_member_id ON reservations(member_id);
CREATE INDEX idx_reservations_book_id ON reservations(book_id);
CREATE INDEX idx_fines_member_id ON fines(member_id);
CREATE INDEX idx_fines_status ON fines(status);

-- =====================================================
-- TRIGGERS FOR DATA INTEGRITY
-- =====================================================

-- Trigger to update available_copies when a book is loaned
DELIMITER //
CREATE TRIGGER update_available_copies_on_loan
AFTER INSERT ON loans
FOR EACH ROW
BEGIN
    IF NEW.status = 'Active' THEN
        UPDATE books 
        SET available_copies = available_copies - 1 
        WHERE book_id = NEW.book_id;
    END IF;
END//

-- Trigger to update available_copies when a book is returned
CREATE TRIGGER update_available_copies_on_return
AFTER UPDATE ON loans
FOR EACH ROW
BEGIN
    IF OLD.status = 'Active' AND NEW.status = 'Returned' THEN
        UPDATE books 
        SET available_copies = available_copies + 1 
        WHERE book_id = NEW.book_id;
    END IF;
END//

-- Trigger to automatically create member profile when member is created
CREATE TRIGGER create_member_profile
AFTER INSERT ON members
FOR EACH ROW
BEGIN
    INSERT INTO member_profiles (member_id) VALUES (NEW.member_id);
END//

DELIMITER ;

-- =====================================================
-- SAMPLE DATA INSERTION
-- =====================================================

-- Insert Publishers
INSERT INTO publishers (publisher_name, address, phone, email, website) VALUES
('Penguin Random House', '1745 Broadway, New York, NY 10019', '+1-212-782-9000', 'info@penguinrandomhouse.com', 'https://www.penguinrandomhouse.com'),
('HarperCollins', '195 Broadway, New York, NY 10007', '+1-212-207-7000', 'info@harpercollins.com', 'https://www.harpercollins.com'),
('Simon & Schuster', '1230 Avenue of the Americas, New York, NY 10020', '+1-212-698-7000', 'info@simonandschuster.com', 'https://www.simonandschuster.com'),
('Macmillan Publishers', '120 Broadway, New York, NY 10271', '+1-646-307-5151', 'info@macmillan.com', 'https://www.macmillan.com'),
('Oxford University Press', '198 Madison Ave, New York, NY 10016', '+1-212-726-6000', 'info@oup.com', 'https://global.oup.com');

-- Insert Categories
INSERT INTO categories (category_name, description, parent_category_id) VALUES
('Fiction', 'Imaginative literature', NULL),
('Non-Fiction', 'Factual literature', NULL),
('Science Fiction', 'Speculative fiction with scientific elements', 1),
('Fantasy', 'Fiction with magical or supernatural elements', 1),
('Mystery', 'Fiction involving crime or puzzle solving', 1),
('Romance', 'Fiction focusing on romantic relationships', 1),
('Biography', 'Life stories of real people', 2),
('History', 'Study of past events', 2),
('Science', 'Study of natural phenomena', 2),
('Technology', 'Study of applied sciences', 2),
('Philosophy', 'Study of fundamental questions', 2);

-- Insert Authors
INSERT INTO authors (first_name, last_name, birth_date, nationality, biography) VALUES
('George', 'Orwell', '1903-06-25', 'British', 'Eric Arthur Blair, known by his pen name George Orwell, was an English novelist, essayist, journalist, and critic.'),
('Harper', 'Lee', '1926-04-28', 'American', 'Nelle Harper Lee was an American novelist best known for her 1960 novel To Kill a Mockingbird.'),
('J.K.', 'Rowling', '1965-07-31', 'British', 'Joanne Rowling, known by her pen name J.K. Rowling, is a British author, philanthropist, film producer, television producer, and screenwriter.'),
('Isaac', 'Asimov', '1920-01-02', 'American', 'Isaac Asimov was an American writer and professor of biochemistry at Boston University.'),
('Agatha', 'Christie', '1890-09-15', 'British', 'Dame Agatha Christie was an English writer known for her 66 detective novels and 14 short story collections.'),
('Stephen', 'Hawking', '1942-01-08', 'British', 'Stephen William Hawking was an English theoretical physicist, cosmologist, and author.'),
('Yuval Noah', 'Harari', '1976-02-24', 'Israeli', 'Yuval Noah Harari is an Israeli public intellectual, historian, and professor in the Department of History at the Hebrew University of Jerusalem.');

-- Insert Members
INSERT INTO members (member_number, first_name, last_name, email, phone, address, date_of_birth, membership_type, membership_start_date, membership_end_date) VALUES
('MEM001', 'John', 'Smith', 'john.smith@email.com', '+1-555-0101', '123 Main St, Anytown, USA', '1985-03-15', 'Faculty', '2023-01-15', '2024-01-15'),
('MEM002', 'Sarah', 'Johnson', 'sarah.johnson@email.com', '+1-555-0102', '456 Oak Ave, Anytown, USA', '1992-07-22', 'Student', '2023-09-01', '2024-05-31'),
('MEM003', 'Michael', 'Brown', 'michael.brown@email.com', '+1-555-0103', '789 Pine Rd, Anytown, USA', '1978-11-08', 'Staff', '2023-03-01', '2024-03-01'),
('MEM004', 'Emily', 'Davis', 'emily.davis@email.com', '+1-555-0104', '321 Elm St, Anytown, USA', '1995-05-12', 'Public', '2023-06-15', '2024-06-15'),
('MEM005', 'David', 'Wilson', 'david.wilson@email.com', '+1-555-0105', '654 Maple Dr, Anytown, USA', '1988-12-03', 'Faculty', '2023-01-01', '2024-12-31');

-- Insert Books
INSERT INTO books (isbn, title, publisher_id, publication_year, edition, pages, language, description, total_copies, available_copies, location, price) VALUES
('978-0-452-28423-4', '1984', 1, 1949, '1st', 328, 'English', 'A dystopian social science fiction novel and cautionary tale about the dangers of totalitarianism.', 5, 5, 'Fiction Section A1', 12.99),
('978-0-06-112008-4', 'To Kill a Mockingbird', 2, 1960, '1st', 281, 'English', 'The story of young Scout Finch, whose father defends a black man falsely accused of rape.', 3, 3, 'Fiction Section A2', 14.99),
('978-0-439-13959-5', 'Harry Potter and the Philosopher''s Stone', 1, 1997, '1st', 223, 'English', 'The first novel in the Harry Potter series, following the adventures of a young wizard.', 8, 8, 'Fantasy Section B1', 16.99),
('978-0-553-29335-0', 'Foundation', 1, 1951, '1st', 244, 'English', 'The first novel in Isaac Asimov''s Foundation series, set in a galactic empire.', 4, 4, 'Science Fiction Section C1', 13.99),
('978-0-06-207348-8', 'Murder on the Orient Express', 2, 1934, '1st', 256, 'English', 'A detective novel featuring Hercule Poirot investigating a murder on a train.', 3, 3, 'Mystery Section D1', 11.99),
('978-0-553-21311-2', 'A Brief History of Time', 1, 1988, '1st', 256, 'English', 'A popular-science book on cosmology by Stephen Hawking.', 2, 2, 'Science Section E1', 15.99),
('978-0-06-231609-7', 'Sapiens: A Brief History of Humankind', 2, 2014, '1st', 443, 'English', 'A book by Yuval Noah Harari that explores how Homo sapiens came to dominate the world.', 3, 3, 'History Section F1', 18.99);

-- Insert Book-Author relationships
INSERT INTO book_authors (book_id, author_id, author_role) VALUES
(1, 1, 'Primary'),
(2, 2, 'Primary'),
(3, 3, 'Primary'),
(4, 4, 'Primary'),
(5, 5, 'Primary'),
(6, 6, 'Primary'),
(7, 7, 'Primary');

-- Insert Book-Category relationships
INSERT INTO book_categories (book_id, category_id) VALUES
(1, 3), -- 1984 - Science Fiction
(2, 1), -- To Kill a Mockingbird - Fiction
(3, 4), -- Harry Potter - Fantasy
(4, 3), -- Foundation - Science Fiction
(5, 5), -- Murder on the Orient Express - Mystery
(6, 9), -- A Brief History of Time - Science
(7, 8); -- Sapiens - History

-- Insert some loans
INSERT INTO loans (member_id, book_id, loan_date, due_date, return_date, status) VALUES
(1, 1, '2023-10-01', '2023-10-15', '2023-10-14', 'Returned'),
(2, 3, '2023-10-05', '2023-10-19', NULL, 'Active'),
(3, 6, '2023-09-20', '2023-10-04', NULL, 'Overdue'),
(4, 2, '2023-10-10', '2023-10-24', NULL, 'Active');

-- Insert some reservations
INSERT INTO reservations (member_id, book_id, expiry_date, status, priority) VALUES
(5, 1, '2023-11-01', 'Active', 1),
(2, 4, '2023-11-05', 'Active', 2);

-- Insert some fines
INSERT INTO fines (loan_id, member_id, fine_amount, fine_type, fine_date, due_date, status, description) VALUES
(3, 3, 5.00, 'Overdue', '2023-10-05', '2023-10-19', 'Pending', 'Overdue fine for A Brief History of Time');

-- =====================================================
-- USEFUL VIEWS FOR COMMON QUERIES
-- =====================================================

-- View for active loans with member and book details
CREATE VIEW active_loans_view AS
SELECT 
    l.loan_id,
    l.loan_date,
    l.due_date,
    l.renewal_count,
    m.member_number,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.email AS member_email,
    b.title AS book_title,
    b.isbn,
    DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN books b ON l.book_id = b.book_id
WHERE l.status = 'Active';

-- View for book availability
CREATE VIEW book_availability_view AS
SELECT 
    b.book_id,
    b.title,
    b.isbn,
    b.total_copies,
    b.available_copies,
    (b.total_copies - b.available_copies) AS borrowed_copies,
    p.publisher_name,
    GROUP_CONCAT(DISTINCT CONCAT(a.first_name, ' ', a.last_name) SEPARATOR ', ') AS authors,
    GROUP_CONCAT(DISTINCT c.category_name SEPARATOR ', ') AS categories
FROM books b
LEFT JOIN publishers p ON b.publisher_id = p.publisher_id
LEFT JOIN book_authors ba ON b.book_id = ba.book_id
LEFT JOIN authors a ON ba.author_id = a.author_id
LEFT JOIN book_categories bc ON b.book_id = bc.book_id
LEFT JOIN categories c ON bc.category_id = c.category_id
GROUP BY b.book_id, b.title, b.isbn, b.total_copies, b.available_copies, p.publisher_name;

-- View for member loan history
CREATE VIEW member_loan_history_view AS
SELECT 
    m.member_id,
    m.member_number,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    l.loan_id,
    b.title AS book_title,
    l.loan_date,
    l.due_date,
    l.return_date,
    l.status,
    CASE 
        WHEN l.status = 'Overdue' THEN DATEDIFF(CURDATE(), l.due_date)
        ELSE NULL
    END AS days_overdue
FROM members m
JOIN loans l ON m.member_id = l.member_id
JOIN books b ON l.book_id = b.book_id
ORDER BY m.member_id, l.loan_date DESC;

-- =====================================================
-- STORED PROCEDURES FOR COMMON OPERATIONS
-- =====================================================

DELIMITER //

-- Procedure to borrow a book
CREATE PROCEDURE BorrowBook(
    IN p_member_id INT,
    IN p_book_id INT,
    OUT p_result VARCHAR(255)
)
BEGIN
    DECLARE v_available_copies INT;
    DECLARE v_member_active BOOLEAN;
    DECLARE v_existing_loans INT;
    
    -- Check if member is active
    SELECT is_active INTO v_member_active FROM members WHERE member_id = p_member_id;
    
    IF v_member_active = FALSE THEN
        SET p_result = 'Member account is not active';
    ELSE
        -- Check available copies
        SELECT available_copies INTO v_available_copies FROM books WHERE book_id = p_book_id;
        
        -- Check if member has too many active loans (limit to 5)
        SELECT COUNT(*) INTO v_existing_loans FROM loans WHERE member_id = p_member_id AND status = 'Active';
        
        IF v_available_copies <= 0 THEN
            SET p_result = 'No copies available';
        ELSEIF v_existing_loans >= 5 THEN
            SET p_result = 'Member has reached maximum loan limit';
        ELSE
            -- Create the loan
            INSERT INTO loans (member_id, book_id, loan_date, due_date, status)
            VALUES (p_member_id, p_book_id, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 14 DAY), 'Active');
            
            SET p_result = 'Book borrowed successfully';
        END IF;
    END IF;
END//

-- Procedure to return a book
CREATE PROCEDURE ReturnBook(
    IN p_loan_id INT,
    OUT p_result VARCHAR(255)
)
BEGIN
    DECLARE v_loan_status VARCHAR(20);
    DECLARE v_due_date DATE;
    DECLARE v_days_overdue INT;
    
    -- Get loan details
    SELECT status, due_date INTO v_loan_status, v_due_date FROM loans WHERE loan_id = p_loan_id;
    
    IF v_loan_status != 'Active' THEN
        SET p_result = 'Loan is not active';
    ELSE
        -- Update loan status
        UPDATE loans SET return_date = CURDATE(), status = 'Returned' WHERE loan_id = p_loan_id;
        
        -- Check if overdue and create fine if necessary
        SET v_days_overdue = DATEDIFF(CURDATE(), v_due_date);
        IF v_days_overdue > 0 THEN
            INSERT INTO fines (loan_id, member_id, fine_amount, fine_type, fine_date, due_date, status, description)
            SELECT l.loan_id, l.member_id, v_days_overdue * 0.50, 'Overdue', CURDATE(), DATE_ADD(CURDATE(), INTERVAL 30 DAY), 'Pending', 
                   CONCAT('Overdue fine for ', v_days_overdue, ' days')
            FROM loans l WHERE l.loan_id = p_loan_id;
        END IF;
        
        SET p_result = 'Book returned successfully';
    END IF;
END//

DELIMITER ;

-- =====================================================
-- DATABASE COMPLETION MESSAGE
-- =====================================================

SELECT 'Library Management System Database Created Successfully!' AS Status;
SELECT 'Database includes:' AS Features;
SELECT '- 11 tables with proper constraints and relationships' AS Tables;
SELECT '- One-to-One, One-to-Many, and Many-to-Many relationships' AS Relationships;
SELECT '- Comprehensive constraints (PK, FK, NOT NULL, UNIQUE, CHECK)' AS Constraints;
SELECT '- Triggers for data integrity' AS Triggers;
SELECT '- Indexes for performance optimization' AS Indexes;
SELECT '- Views for common queries' AS Views;
SELECT '- Stored procedures for operations' AS Procedures;
SELECT '- Sample data for testing' AS SampleData;
