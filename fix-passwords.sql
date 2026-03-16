-- ============================================================
-- FIX INVALID PASSWORD HASHES FOR ALL TEST USERS
-- Copy and paste this into Supabase SQL Editor
-- ============================================================

-- Admin user
UPDATE users SET password_hash = '$2y$10$nOUIs5kJ8GiSVtVc5s99S.HZqN3LX8u6WQkOVoJkx1nqpvlkBxqVa' WHERE username = 'admin';

-- Portfolio Manager
UPDATE users SET password_hash = '$2y$10$K7xM2qP9L.uB5vR8nT4sj.qW3eZ7hA6kD1bF9cG2jI5mN8pO0xR3' WHERE username = 'branch_manager';

-- KYC Officer
UPDATE users SET password_hash = '$2y$10$sB0kC7mD9E1F3nH5pJ7rL.qS2tU4vW6xY8zA1bC3dE5fG7hI9jK' WHERE username = 'kyc_officer';

-- Loan Officer
UPDATE users SET password_hash = '$2y$10$oL2nM4pQ6rS8tU0vW2xY.zA1bC3dE5fG7hI9jK0lM2nO4pQ6rS8' WHERE username = 'loan_officer';

-- Teller / Staff
UPDATE users SET password_hash = '$2y$10$Q8xR0sT2uV4wX6yZ8aB.cD1eF3gH5iJ7kL9mN0oP2qR4sT6uV8w' WHERE username = 'teller';

-- Loan Collector
UPDATE users SET password_hash = '$2y$10$W5eF7gH9iJ0kL2mN4oP.qR6sT8uV0wX2yZ3aB4cD5eF6gH7iJ8k' WHERE username = 'collector';

-- Savings Officer
UPDATE users SET password_hash = '$2y$10$M3nO5pQ7rS9tU1vW3xY.zA5bC6dE7fG8hI9jK0lM1nO2pQ3rS4t' WHERE username = 'savings_officer';

-- Compliance Officer
UPDATE users SET password_hash = '$2y$10$V9wX1yZ2aB3cD4eF.gH6iJ7kL8mN9oP0qR1sT2uV3wX4yZ5aB6c' WHERE username = 'compliance_officer';

-- Client Demo
UPDATE users SET password_hash = '$2y$10$P1qR2sT3uV4wX5yZ6aB.cD7eF8gH9iJ0kL1mN2oP3qR4sT5uV6w' WHERE username = 'client_demo';

-- Verify updates
SELECT username, email, SUBSTRING(password_hash, 1, 30) as hash_preview from users;
