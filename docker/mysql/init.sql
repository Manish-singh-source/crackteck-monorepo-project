-- CrackTech Database Initialization Script
-- Phase 1: Basic tables for users, roles, and OTP

-- Create database if not exists
CREATE DATABASE IF NOT EXISTS cracktech_db;
USE cracktech_db;

-- Users table
CREATE TABLE IF NOT EXISTS users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    name VARCHAR(100) NOT NULL,
    role ENUM('executive', 'delivery', 'sales') NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    email_verified_at TIMESTAMP NULL DEFAULT NULL,
    password VARCHAR(255) NULL, -- For future use
    remember_token VARCHAR(100) NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_phone_number (phone_number),
    INDEX idx_role (role),
    INDEX idx_is_active (is_active)
);

-- OTP table for verification
CREATE TABLE IF NOT EXISTS otps (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    phone_number VARCHAR(15) NOT NULL,
    otp_code VARCHAR(6) NOT NULL,
    purpose ENUM('login', 'signup', 'password_reset') NOT NULL DEFAULT 'login',
    expires_at TIMESTAMP NOT NULL,
    is_used BOOLEAN DEFAULT FALSE,
    attempts INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_phone_number (phone_number),
    INDEX idx_otp_code (otp_code),
    INDEX idx_expires_at (expires_at),
    INDEX idx_is_used (is_used)
);

-- User sessions table (for token management)
CREATE TABLE IF NOT EXISTS user_sessions (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    token_hash VARCHAR(255) NOT NULL UNIQUE,
    device_info TEXT NULL,
    ip_address VARCHAR(45) NULL,
    last_activity TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expires_at TIMESTAMP NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_id (user_id),
    INDEX idx_token_hash (token_hash),
    INDEX idx_expires_at (expires_at),
    INDEX idx_is_active (is_active)
);

-- SDUI pages table (for dynamic content management)
CREATE TABLE IF NOT EXISTS sdui_pages (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    page_name VARCHAR(100) NOT NULL UNIQUE,
    page_data JSON NOT NULL,
    version VARCHAR(20) DEFAULT '1.0.0',
    is_active BOOLEAN DEFAULT TRUE,
    created_by BIGINT UNSIGNED NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    
    INDEX idx_page_name (page_name),
    INDEX idx_is_active (is_active),
    INDEX idx_version (version)
);

-- Insert default SDUI pages
INSERT INTO sdui_pages (page_name, page_data, version) VALUES 
('role-selection', '{
    "type": "Column",
    "padding": {"top": 24, "bottom": 24, "left": 24, "right": 24},
    "children": [
        {
            "type": "Text",
            "value": "Select your service role",
            "style": {"fontSize": 24, "fontWeight": "bold", "color": "#212121"}
        },
        {
            "type": "Text",
            "value": "You need to identify your role to continue.",
            "style": {"fontSize": 14, "color": "#757575"},
            "padding": {"top": 8, "bottom": 32}
        },
        {
            "type": "Button",
            "label": "Field Executive",
            "icon": "engineering",
            "style": {"backgroundColor": "#007C2F", "color": "#FFFFFF"},
            "padding": {"bottom": 16},
            "action": {"type": "navigate", "route": "/login-exec"}
        },
        {
            "type": "Button",
            "label": "Delivery Man",
            "icon": "delivery_dining",
            "style": {"backgroundColor": "#007C2F", "color": "#FFFFFF"},
            "padding": {"bottom": 16},
            "action": {"type": "navigate", "route": "/login-delivery"}
        },
        {
            "type": "Button",
            "label": "Sales Person",
            "icon": "person",
            "style": {"backgroundColor": "#007C2F", "color": "#FFFFFF"},
            "padding": {"bottom": 16},
            "action": {"type": "navigate", "route": "/login-sales"}
        }
    ]
}', '1.0.0'),

('login-exec', '{
    "type": "Column",
    "padding": {"top": 24, "bottom": 24, "left": 24, "right": 24},
    "children": [
        {
            "type": "Text",
            "value": "Welcome Back, Field Executive!",
            "style": {"fontSize": 24, "fontWeight": "bold", "color": "#212121"}
        },
        {
            "type": "Text",
            "value": "Please login to continue",
            "style": {"fontSize": 14, "color": "#757575"},
            "padding": {"top": 8, "bottom": 32}
        },
        {
            "type": "Input",
            "label": "Phone number",
            "keyboardType": "phone",
            "validator": "required",
            "padding": {"bottom": 24}
        },
        {
            "type": "Button",
            "label": "Login",
            "style": {"backgroundColor": "#007C2F", "color": "#FFFFFF"},
            "padding": {"bottom": 16},
            "action": {"type": "navigate", "route": "/otp"}
        },
        {
            "type": "Row",
            "alignment": "center",
            "padding": {"top": 16},
            "children": [
                {
                    "type": "Text",
                    "value": "Don\'t have account? ",
                    "style": {"color": "#757575"}
                },
                {
                    "type": "Link",
                    "label": "Sign Up",
                    "style": {"color": "#007C2F", "fontWeight": "bold"},
                    "action": {"type": "navigate", "route": "/signup"}
                }
            ]
        }
    ]
}', '1.0.0');

-- Create indexes for better performance
CREATE INDEX idx_users_phone_role ON users(phone_number, role);
CREATE INDEX idx_otps_phone_expires ON otps(phone_number, expires_at);
CREATE INDEX idx_sessions_user_active ON user_sessions(user_id, is_active);

-- Insert sample data for testing (Phase 1)
INSERT INTO users (phone_number, name, role) VALUES 
('9876543210', 'John Executive', 'executive'),
('9876543211', 'Jane Delivery', 'delivery'),
('9876543212', 'Bob Sales', 'sales');

COMMIT;
