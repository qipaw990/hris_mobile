-- Sick Leave & Permission Request Database Schema
-- Run this in phpMyAdmin or MySQL command line

-- Add attachment column to leave_requests table if it doesn't exist
ALTER TABLE leave_requests 
ADD COLUMN IF NOT EXISTS attachment VARCHAR(255) DEFAULT NULL AFTER reason;

-- Insert Sakit and Izin leave types if they don't exist
INSERT IGNORE INTO leave_types (leave_name, max_days, description, created_at) VALUES
('Sakit', 365, 'Sick leave - requires medical certificate if more than 3 days', NOW()),
('Izin', 12, 'Permission leave - maximum 1 day per request', NOW());

-- Create upload directory (run this in your terminal/command prompt)
-- mkdir -p assets/uploads/leave_attachments
-- chmod 755 assets/uploads/leave_attachments
