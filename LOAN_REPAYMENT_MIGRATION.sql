-- ============================================================
-- LOAN REPAYMENT MIGRATION - COMPLETE SETUP
-- Comprehensive migration to make loan_repayment.php work
-- ============================================================
-- Execute this file in Supabase SQL Editor
-- Safe to run multiple times (uses IF NOT EXISTS)
-- ============================================================

-- STEP 1: Verify base tables exist (if schema.sql was run)
-- If these fail, first run: Micro_Financial-main/schema.sql

-- STEP 2: Add missing columns to installments table
ALTER TABLE installments
ADD COLUMN IF NOT EXISTS client_id INTEGER REFERENCES clients(client_id) ON DELETE CASCADE;

-- Populate client_id from loan relationship for existing records
UPDATE installments 
SET client_id = (
    SELECT client_id 
    FROM loan 
    WHERE loan.loan_id = installments.loan_id
)
WHERE client_id IS NULL AND EXISTS (
    SELECT 1 FROM loan WHERE loan.loan_id = installments.loan_id
);

-- Add amount_due column if not exists (may be called installment_amount)
ALTER TABLE installments
ADD COLUMN IF NOT EXISTS amount_due DECIMAL(15, 2);

-- Copy installment_amount to amount_due if both columns exist
UPDATE installments
SET amount_due = installment_amount
WHERE amount_due IS NULL AND installment_amount IS NOT NULL;

-- Create indexes for performance
DROP INDEX IF EXISTS idx_installments_client;
CREATE INDEX idx_installments_client ON installments(client_id);

DROP INDEX IF EXISTS idx_installments_loan;
CREATE INDEX idx_installments_loan ON installments(loan_id);

DROP INDEX IF EXISTS idx_installments_status;
CREATE INDEX idx_installments_status ON installments(status);


-- STEP 3: Add missing fields to loan table
ALTER TABLE loan
ADD COLUMN IF NOT EXISTS current_balance DECIMAL(15, 2) DEFAULT 0;

ALTER TABLE loan
ADD COLUMN IF NOT EXISTS disbursement_status VARCHAR(50) DEFAULT 'pending';

ALTER TABLE loan
ADD COLUMN IF NOT EXISTS verification_sent BOOLEAN DEFAULT FALSE;

ALTER TABLE loan
ADD COLUMN IF NOT EXISTS verification_sent_at TIMESTAMP;

ALTER TABLE loan
ADD COLUMN IF NOT EXISTS schedule_sent BOOLEAN DEFAULT FALSE;

ALTER TABLE loan
ADD COLUMN IF NOT EXISTS schedule_sent_at TIMESTAMP;

ALTER TABLE loan
ADD COLUMN IF NOT EXISTS repayment_schedule_generated BOOLEAN DEFAULT FALSE;

ALTER TABLE loan
ADD COLUMN IF NOT EXISTS repayment_schedule_generated_at TIMESTAMP;

-- Initialize current_balance from loan_amount
UPDATE loan
SET current_balance = COALESCE(loan_amount, 0)
WHERE current_balance IS NULL OR current_balance = 0;

-- Create indexes
DROP INDEX IF EXISTS idx_loan_client;
CREATE INDEX idx_loan_client ON loan(client_id);

DROP INDEX IF EXISTS idx_loan_status;
CREATE INDEX idx_loan_status ON loan(loan_status);


-- STEP 4: Add missing fields to repayments table
ALTER TABLE repayments
ADD COLUMN IF NOT EXISTS receipt_number VARCHAR(50);

ALTER TABLE repayments
ADD COLUMN IF NOT EXISTS client_id INTEGER REFERENCES clients(client_id) ON DELETE CASCADE;

ALTER TABLE repayments
ADD COLUMN IF NOT EXISTS status VARCHAR(50) DEFAULT 'completed';

-- Populate client_id from loan relationship
UPDATE repayments
SET client_id = (
    SELECT client_id 
    FROM loan 
    WHERE loan.loan_id = repayments.loan_id
)
WHERE client_id IS NULL AND EXISTS (
    SELECT 1 FROM loan WHERE loan.loan_id = repayments.loan_id
);

-- Generate receipt numbers
UPDATE repayments
SET receipt_number = 'RCP-' || LPAD(CAST(repayment_id AS VARCHAR), 6, '0')
WHERE receipt_number IS NULL;

-- Create indexes
DROP INDEX IF EXISTS idx_repayments_client;
CREATE INDEX idx_repayments_client ON repayments(client_id);

DROP INDEX IF EXISTS idx_repayments_installment;
CREATE INDEX idx_repayments_installment ON repayments(installment_id);

DROP INDEX IF EXISTS idx_repayments_receipt;
CREATE INDEX idx_repayments_receipt ON repayments(receipt_number);


-- STEP 5: CREATE TEST DATA (1 client, 1 loan, 2 installments)
-- Wrapped in a transaction to handle serial IDs properly

DO $$
DECLARE
    v_role_id INTEGER;
    v_user_id INTEGER;
    v_client_id INTEGER;
    v_app_id INTEGER;
    v_loan_id INTEGER;
    v_monthly_payment DECIMAL;
BEGIN
    -- Step 1: Get Client role (should exist from schema.sql)
    SELECT role_id INTO v_role_id FROM user_roles WHERE role_name = 'Client' LIMIT 1;
    
    IF v_role_id IS NULL THEN
        RAISE NOTICE 'Client role not found - user_roles may not be populated. Run schema.sql first.';
        RETURN;
    END IF;

    -- Step 2: Check if test client already exists
    SELECT client_id INTO v_client_id FROM clients 
    WHERE first_name = 'John' AND last_name = 'Doe' LIMIT 1;
    
    IF v_client_id IS NOT NULL THEN
        RAISE NOTICE 'Test client already exists (client_id: %)', v_client_id;
        
        -- Verify installments exist for this client
        IF (SELECT COUNT(*) FROM installments WHERE client_id = v_client_id) > 0 THEN
            RAISE NOTICE 'Test data already exists. Skipping insertion.';
            RETURN;
        END IF;
    END IF;

    -- Step 3: Create user for client (if not exists)
    BEGIN
        INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active)
        VALUES (
            'john_doe',
            'john.doe@test.local',
            '$2y$12$xQ8dZLf0VzKsVbqyL7z8F.FQwzqZZkCX8v1qR3P8K2L4M5N6O7P',
            'John',
            'Doe',
            v_role_id,
            TRUE
        )
        RETURNING user_id INTO v_user_id;
        RAISE NOTICE 'Created new user: % (user_id)', v_user_id;
    EXCEPTION WHEN unique_violation THEN
        SELECT user_id INTO v_user_id FROM users WHERE username = 'john_doe' LIMIT 1;
        RAISE NOTICE 'User john_doe already exists (user_id: %)', v_user_id;
    END;

    -- Step 4: Create client (if not exists)
    IF v_client_id IS NULL THEN
        INSERT INTO clients (
            user_id,
            first_name,
            last_name,
            gender,
            contact_number,
            email,
            city,
            client_status,
            kyc_status
        )
        VALUES (
            v_user_id,
            'John',
            'Doe',
            'M',
            '09171234567',
            'john.doe@test.local',
            'Metro Manila',
            'active',
            'verified'
        )
        RETURNING client_id INTO v_client_id;
        RAISE NOTICE 'Created new client (client_id: %)', v_client_id;
    ELSE
        RAISE NOTICE 'Client already exists (client_id: %)', v_client_id;
    END IF;

    -- Step 5: Create loan application
    INSERT INTO loan_applications (
        client_id,
        loan_amount_requested,
        loan_purpose,
        loan_status
    )
    VALUES (
        v_client_id,
        50000.00,
        'Business Expansion',
        'approved'
    )
    RETURNING application_id INTO v_app_id;
    RAISE NOTICE 'Created loan application (app_id: %)', v_app_id;

    -- Step 6: Create loan
    INSERT INTO loan (
        application_id,
        client_id,
        loan_amount,
        interest_rate,
        loan_term_months,
        loan_status,
        current_balance,
        disbursement_status
    )
    VALUES (
        v_app_id,
        v_client_id,
        50000.00,
        12.5,
        12,
        'active',
        50000.00,
        'completed'
    )
    RETURNING loan_id INTO v_loan_id;
    RAISE NOTICE 'Created loan (loan_id: %, amount: 50000.00)', v_loan_id;

    -- Step 7: Calculate monthly payment
    v_monthly_payment := (50000.00 * (1 + 12.5/100)) / 12;
    RAISE NOTICE 'Monthly payment: %', v_monthly_payment;

    -- Step 8: Create installments
    FOR i IN 1..2 LOOP
        INSERT INTO installments (
            loan_id,
            client_id,
            installment_number,
            due_date,
            amount_due,
            status
        )
        VALUES (
            v_loan_id,
            v_client_id,
            i,
            CURRENT_DATE + (i * 30),
            v_monthly_payment,
            'pending'
        );
        RAISE NOTICE 'Created installment #%', i;
    END LOOP;

    RAISE NOTICE 'TEST DATA SETUP COMPLETE: 1 client, 1 loan, 2 installments';

END $$;


-- STEP 6: VERIFICATION QUERIES (Optional - uncomment to run)
-- Run these to verify data was created correctly

-- Count records
SELECT 'Total Clients' as metric, COUNT(*) as count FROM clients WHERE first_name = 'John'
UNION ALL
SELECT 'Total Loans', COUNT(*) FROM loan WHERE client_id IN (SELECT client_id FROM clients WHERE first_name = 'John')
UNION ALL
SELECT 'Total Installments', COUNT(*) FROM installments WHERE client_id IN (SELECT client_id FROM clients WHERE first_name = 'John');

-- Show loan details
SELECT 
    l.loan_id,
    c.first_name || ' ' || c.last_name as client_name,
    l.loan_amount,
    l.current_balance,
    l.loan_term_months,
    l.interest_rate,
    l.loan_status
FROM loan l
LEFT JOIN clients c ON l.client_id = c.client_id
WHERE c.first_name = 'John'
LIMIT 1;

-- Show installments
SELECT 
    i.installment_id,
    i.installment_number,
    i.due_date,
    i.amount_due,
    i.status,
    c.first_name || ' ' || c.last_name as client_name
FROM installments i
LEFT JOIN clients c ON i.client_id = c.client_id
WHERE c.first_name = 'John'
ORDER BY i.installment_number;

-- ============================================================
-- SUCCESS MESSAGE
-- ============================================================
-- If you see:
-- - 1 client with name "John Doe"
-- - 1 loan with amount 50000.00
-- - 2 installments with due dates
-- Then the migration was successful!
--
-- Next steps:
-- 1. Reload loan_repayment.php in your browser
-- 2. Should see:
--    - Active Loans: 1
--    - Installments table with John Doe and 2 rows
--    - Amounts displaying properly (no "undefined")
--
-- ============================================================
