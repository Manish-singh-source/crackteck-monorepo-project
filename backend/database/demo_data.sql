-- CrackTech Service Management Platform - Demo Data SQL Dump
-- This file contains the complete database schema and demo data for immediate testing

-- Create roles table
CREATE TABLE IF NOT EXISTS roles (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) UNIQUE NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Insert roles data
INSERT INTO roles (name, display_name, description, is_active) VALUES
('exec', 'Field Executive', 'Field executive responsible for on-site operations', TRUE),
('delivery', 'Delivery Man', 'Delivery personnel for product transportation', TRUE),
('sales', 'Sales Person', 'Sales representative for customer relations', TRUE);

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(15) UNIQUE NOT NULL,
    role_id INT NOT NULL,
    address TEXT,
    aadhaar VARCHAR(12),
    pan VARCHAR(10),
    otp_code VARCHAR(6),
    otp_expiry TIMESTAMP NULL,
    documents JSON,
    is_verified BOOLEAN DEFAULT FALSE,
    is_active BOOLEAN DEFAULT TRUE,
    password VARCHAR(255),
    password VARCHAR(255),
    email_verified_at TIMESTAMP NULL,
    remember_token VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE
);

-- Insert demo users for testing
-- Password for all demo users: 'password123' (hashed)
INSERT INTO users (name, phone, role_id, email, address, aadhaar, pan, is_verified, is_active, password) VALUES
(
    'John Doe', 
    '9876543210', 
    1, 
    'john@demo.com', 
    '123 Main Street, Mumbai, Maharashtra', 
    '123456789012', 
    'ABCDE1234F', 
    TRUE, 
    TRUE, 
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'
),
(
    'Jane Smith', 
    '9876500000', 
    2, 
    'jane@demo.com', 
    '456 Park Avenue, Delhi, Delhi', 
    '234567890123', 
    'PQRST6789K', 
    TRUE, 
    TRUE, 
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'
),
(
    'Ramesh Iyer', 
    '9876511111', 
    3, 
    'ramesh@demo.com', 
    '789 Business District, Bangalore, Karnataka', 
    '345678901234', 
    'LMNOP5432H', 
    TRUE, 
    TRUE, 
    '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi'
);

-- Create indexes for better performance
CREATE INDEX idx_users_phone ON users(phone);
CREATE INDEX idx_users_role_id ON users(role_id);
CREATE INDEX idx_users_is_active ON users(is_active);
CREATE INDEX idx_roles_name ON roles(name);

-- Demo Data Summary:
-- 
-- ROLES:
-- 1. exec (Field Executive)
-- 2. delivery (Delivery Man)  
-- 3. sales (Sales Person)
--
-- DEMO USERS:
-- Field Executive: 9876543210 (John Doe)
-- Delivery Man: 9876500000 (Jane Smith)
-- Sales Person: 9876511111 (Ramesh Iyer)
--
-- DEMO CREDENTIALS:
-- OTP for all users: 123456
-- Password for all users: password123
--
-- USAGE:
-- 1. Import this SQL file into your MySQL database
-- 2. Update Laravel .env file with database credentials
-- 3. Test login flow with demo phone numbers
-- 4. Use OTP 123456 for verification
--
-- API ENDPOINTS:
-- POST /api/v1/auth/login - Login with phone + role
-- POST /api/v1/auth/verify-otp - Verify OTP (use 123456)
-- POST /api/v1/auth/signup - Register new user
-- GET /api/v1/auth/demo-users - Get all demo users
