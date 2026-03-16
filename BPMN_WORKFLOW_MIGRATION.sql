-- BPMN Disbursement & Fund Allocation Workflow Migration
-- Updates database schema to support workflow with roles:
-- Assets Officer, Finance Officer, Budget Officer, Cashier, Auditor

-- ============================================
-- UPDATE LOAN_APPLICATIONS TABLE
-- ============================================
-- Add columns for Assets Officer review tracking

ALTER TABLE loan_applications ADD COLUMN IF NOT EXISTS reviewed_by INTEGER REFERENCES users(user_id);
ALTER TABLE loan_applications ADD COLUMN IF NOT EXISTS review_comments TEXT;
ALTER TABLE loan_applications ADD COLUMN IF NOT EXISTS reviewed_at TIMESTAMP;
ALTER TABLE loan_applications ADD COLUMN IF NOT EXISTS final_reviewed_by INTEGER REFERENCES users(user_id);
ALTER TABLE loan_applications ADD COLUMN IF NOT EXISTS final_review_comments TEXT;
ALTER TABLE loan_applications ADD COLUMN IF NOT EXISTS final_reviewed_at TIMESTAMP;

-- ============================================
-- UPDATE DISBURSEMENT TABLE
-- ============================================
-- Add comprehensive workflow tracking columns

ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS loan_application_id INTEGER REFERENCES loan_applications(application_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS client_id INTEGER REFERENCES clients(client_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS disbursement_status VARCHAR(50) DEFAULT 'generated';
    -- States: generated, released_to_client, 
    -- budget_approved, budget_rejected,
    -- reconciled_matched, reconciled_mismatched, 
    -- settled, posted_to_ledger
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS generated_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS released_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS released_at TIMESTAMP;

-- Budget Officer fields
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS budget_officer_received BOOLEAN DEFAULT FALSE;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS budget_officer_received_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS budget_officer_received_at TIMESTAMP;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS budget_officer_reviewed_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS budget_officer_review_comments TEXT;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS budget_officer_reviewed_at TIMESTAMP;

-- Cashier fields
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_received BOOLEAN DEFAULT FALSE;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_received_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_received_at TIMESTAMP;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_reviewed_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_review_comments TEXT;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_reviewed_at TIMESTAMP;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_reconciled_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_reconciled_at TIMESTAMP;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_settled_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS cashier_settled_at TIMESTAMP;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS posted_to_ledger BOOLEAN DEFAULT FALSE;
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS posted_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement ADD COLUMN IF NOT EXISTS posted_at TIMESTAMP;

-- ============================================
-- UPDATE FUND_ALLOCATION TABLE
-- ============================================
-- Enhance fund allocation tracking

ALTER TABLE fund_allocation ADD COLUMN IF NOT EXISTS allocated_by INTEGER REFERENCES users(user_id);
ALTER TABLE fund_allocation ADD COLUMN IF NOT EXISTS updated_by INTEGER REFERENCES users(user_id);
ALTER TABLE fund_allocation ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP;
ALTER TABLE fund_allocation ADD COLUMN IF NOT EXISTS total_amount DECIMAL(15, 2);

-- ============================================
-- UPDATE DISBURSEMENT_TRACKER TABLE
-- ============================================
-- Add more detailed tracking

ALTER TABLE disbursement_tracker ADD COLUMN IF NOT EXISTS created_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement_tracker ADD COLUMN IF NOT EXISTS updated_by INTEGER REFERENCES users(user_id);
ALTER TABLE disbursement_tracker ADD COLUMN IF NOT EXISTS updated_at TIMESTAMP;

-- ============================================
-- ADD USER ROLES FOR BPMN WORKFLOW
-- ============================================
-- Insert missing roles if they don't exist

INSERT INTO user_roles (role_name, description) 
VALUES 
    ('Assets Officer', 'Reviews loan applications for compliance and approves for finance review'),
    ('Finance Officer', 'Conducts final review, approves disbursements, and manages fund allocation'),
    ('Budget Officer', 'Reviews and approves fund allocations from budget perspective'),
    ('Cashier', 'Processes cash transactions, reconciles funds, and posts to ledger'),
    ('Auditor', 'Monitors and audits all transactions')
ON CONFLICT (role_name) DO NOTHING;

-- ============================================
-- CREATE INDEXES FOR PERFORMANCE
-- ============================================

CREATE INDEX IF NOT EXISTS idx_loan_app_status ON loan_applications(loan_status);
CREATE INDEX IF NOT EXISTS idx_loan_app_reviewed_by ON loan_applications(reviewed_by);
CREATE INDEX IF NOT EXISTS idx_disbursement_status ON disbursement(disbursement_status);
CREATE INDEX IF NOT EXISTS idx_disbursement_budget_officer ON disbursement(budget_officer_received);
CREATE INDEX IF NOT EXISTS idx_disbursement_cashier ON disbursement(cashier_received);
CREATE INDEX IF NOT EXISTS idx_disbursement_posted ON disbursement(posted_to_ledger);
