-- ============================================================
-- LOAN REPAYMENT TABLE SCHEMA FIXES
-- Adds missing fields to make schema compatible with PHP code
-- ============================================================

-- 1. ALTER installments table to add client_id (for direct client lookup)
ALTER TABLE installments
ADD COLUMN IF NOT EXISTS client_id INTEGER REFERENCES clients(client_id) ON DELETE CASCADE;

-- Populate client_id from loan relationship
UPDATE installments 
SET client_id = (
    SELECT client_id 
    FROM loan 
    WHERE loan.loan_id = installments.loan_id
)
WHERE client_id IS NULL;

-- Create index for faster lookups
CREATE INDEX IF NOT EXISTS idx_installments_client ON installments(client_id);
CREATE INDEX IF NOT EXISTS idx_installments_loan ON installments(loan_id);


-- 2. ALTER loan table to add missing fields for accurate balance tracking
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

-- Initialize current_balance from loan_amount where it's null
UPDATE loan
SET current_balance = loan_amount
WHERE current_balance IS NULL OR current_balance = 0;


-- 3. ALTER repayments table to add missing fields for receipt tracking and status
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
WHERE client_id IS NULL;

-- Generate receipt numbers if missing (RCP-{repayment_id})
UPDATE repayments
SET receipt_number = 'RCP-' || LPAD(CAST(repayment_id AS VARCHAR), 6, '0')
WHERE receipt_number IS NULL;

-- Create indexes for faster lookups
CREATE INDEX IF NOT EXISTS idx_repayments_client ON repayments(client_id);
CREATE INDEX IF NOT EXISTS idx_repayments_installment ON repayments(installment_id);
CREATE INDEX IF NOT EXISTS idx_repayments_receipt ON repayments(receipt_number);


-- 4. Ensure installments has amount_due column (may already exist)
-- Note: If using installment_amount, update PHP to use that instead
ALTER TABLE installments
ADD COLUMN IF NOT EXISTS amount_due DECIMAL(15, 2);

-- Copy data from installment_amount to amount_due if both exist
UPDATE installments
SET amount_due = installment_amount
WHERE amount_due IS NULL AND installment_amount IS NOT NULL;


-- 5. INSERT SAMPLE TEST DATA (optional - comment out if not needed)
-- This creates 1 test loan with 2 test installments for testing the dashboard

DO $$
DECLARE
    test_user_id INTEGER;
    test_client_id INTEGER;
    test_loan_id INTEGER;
    test_loan_amount DECIMAL := 50000;
    test_term INTEGER := 12;
BEGIN
    -- Check if test data already exists
    IF (SELECT COUNT(*) FROM clients WHERE first_name = 'Test' AND last_name = 'Client') = 0 THEN
        
        -- Get or create test user
        INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active)
        VALUES ('test_client', 'test_client@test.local', '$2y$12$abcdefghijklmnopqrstuvwxyz123456', 'Test', 'Client', 
                (SELECT role_id FROM user_roles WHERE role_name = 'Client' LIMIT 1), TRUE)
        ON CONFLICT (username) DO UPDATE SET username = EXCLUDED.username
        RETURNING user_id INTO test_user_id;
        
        -- Create test client
        INSERT INTO clients (user_id, first_name, last_name, gender, contact_number, email, client_status, kyc_status)
        VALUES (test_user_id, 'Test', 'Client', 'M', '09123456789', 'test_client@test.local', 'active', 'verified')
        RETURNING client_id INTO test_client_id;
        
        -- Create test loan application
        INSERT INTO loan_applications (client_id, loan_amount_requested, loan_purpose, loan_status)
        VALUES (test_client_id, test_loan_amount, 'Business Expansion', 'approved')
        RETURNING application_id INTO test_loan_id;
        
        -- Create test loan
        INSERT INTO loan (application_id, client_id, loan_amount, interest_rate, loan_term_months, loan_status, current_balance, disbursement_status)
        VALUES (test_loan_id, test_client_id, test_loan_amount, 12.5, test_term, 'active', test_loan_amount, 'completed')
        RETURNING loan_id INTO test_loan_id;
        
        -- Create test installments
        FOR i IN 1..2 LOOP
            INSERT INTO installments (loan_id, client_id, installment_number, due_date, amount_due, status)
            VALUES (
                test_loan_id,
                test_client_id,
                i,
                CURRENT_DATE + (i * 30),
                test_loan_amount / test_term,
                CASE WHEN i = 1 THEN 'pending' ELSE 'pending' END
            );
        END LOOP;
        
    END IF;
END $$;


-- ============================================================
-- VERIFICATION QUERIES (run to verify tables are correct)
-- ============================================================

-- Verify installments table structure
-- SELECT column_name, data_type FROM information_schema.columns 
-- WHERE table_name = 'installments' ORDER BY ordinal_position;

-- Verify repayments table structure
-- SELECT column_name, data_type FROM information_schema.columns 
-- WHERE table_name = 'repayments' ORDER BY ordinal_position;

-- Verify loan table structure
-- SELECT column_name, data_type FROM information_schema.columns 
-- WHERE table_name = 'loan' ORDER BY ordinal_position;

-- Verify sample data exists
-- SELECT COUNT(*) as total_loans FROM loan;
-- SELECT COUNT(*) as total_installments FROM installments;
-- SELECT * FROM installments LIMIT 10;
