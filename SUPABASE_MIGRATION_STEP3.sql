-- ============================================================
-- MICRO_FINANCIAL DATABASE SCHEMA - STEP 3: DATA & TRIGGERS
-- PostgreSQL / Supabase
-- ============================================================

-- ============================================================
-- 12. INITIAL DATA - ROLES
-- ============================================================

INSERT INTO user_roles (role_name, description) VALUES
    ('Admin', 'System administrator with full access'),
    ('Loan Officer', 'Handles loan applications, approvals, and disbursements'),
    ('KYC Officer', 'Manages client registration and KYC verification'),
    ('Loan Collector', 'Processes loan repayments and collections'),
    ('Savings Officer', 'Manages savings accounts and transactions'),
    ('Portfolio Manager', 'Manages loan portfolio and risk assessment'),
    ('Compliance Officer', 'Monitors compliance and audit trails'),
    ('Client', 'Regular client with portal access'),
    ('Staff', 'General staff member'),
    ('Assets Officer', 'Reviews loan applications for compliance'),
    ('Finance Officer', 'Conducts final review and approves disbursements'),
    ('Budget Officer', 'Reviews and approves fund allocations'),
    ('Cashier', 'Processes cash transactions and reconciliations'),
    ('Auditor', 'Monitors and audits all transactions')
ON CONFLICT (role_name) DO NOTHING;

-- ============================================================
-- 13. INITIAL DATA - DEFAULT USERS
-- ============================================================

INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active) 
SELECT 'admin', 'admin@microfinance.local', '$2y$12$.CGL1dNdA2yJRRFvK0EMvulGna3B7LW2s9OLh4lIvqL4TGCcXFF4i', 'Admin', 'User', role_id, TRUE
FROM user_roles WHERE role_name = 'Admin'
ON CONFLICT (username) DO NOTHING;

INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active) 
SELECT 'branch_manager', 'branch_manager@microfinance.local', '$2y$12$JB51XaLny2NfEkbNbUzUlOseZzSNkKjB85nPt55r0kIF7rVQTOLcS', 'Branch', 'Manager', role_id, TRUE
FROM user_roles WHERE role_name = 'Portfolio Manager'
ON CONFLICT (username) DO NOTHING;

INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active) 
SELECT 'kyc_officer', 'kyc_officer@microfinance.local', '$2y$12$/QUMAUPKaZXubC6UTJDAoeckNwoGVWeempiAVhJeAVcmz558u8vYi', 'KYC', 'Officer', role_id, TRUE
FROM user_roles WHERE role_name = 'KYC Officer'
ON CONFLICT (username) DO NOTHING;

INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active) 
SELECT 'loan_officer', 'loan_officer@microfinance.local', '$2y$12$pqJZYUuWVMAdV3Ns3S2vFOdbJKkQREcAPTOTMiV9rEvdsscEvVmju', 'Loan', 'Officer', role_id, TRUE
FROM user_roles WHERE role_name = 'Loan Officer'
ON CONFLICT (username) DO NOTHING;

INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active) 
SELECT 'compliance_officer', 'compliance_officer@microfinance.local', '$2y$12$ZXoKffl5OoPKOUyvyegSpOSa9jGRUYO0TKWTx3P/FwxuDe7mq3hNS', 'Compliance', 'Officer', role_id, TRUE
FROM user_roles WHERE role_name = 'Compliance Officer'
ON CONFLICT (username) DO NOTHING;

INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active) 
SELECT 'collector', 'collector@microfinance.local', '$2y$12$0nfrhsCO4pFOgeM354p/4ehYZt1EXllCaLJZ6ALJiuCMztCJBAuUG', 'Loan', 'Collector', role_id, TRUE
FROM user_roles WHERE role_name = 'Loan Collector'
ON CONFLICT (username) DO NOTHING;

-- ============================================================
-- TRIGGERS FOR TIMESTAMP UPDATES
-- ============================================================

CREATE OR REPLACE FUNCTION update_installment_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_installment_timestamp ON installments;
CREATE TRIGGER trigger_update_installment_timestamp
    BEFORE UPDATE ON installments
    FOR EACH ROW
    EXECUTE FUNCTION update_installment_timestamp();

CREATE OR REPLACE FUNCTION update_repayment_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_repayment_timestamp ON repayments;
CREATE TRIGGER trigger_update_repayment_timestamp
    BEFORE UPDATE ON repayments
    FOR EACH ROW
    EXECUTE FUNCTION update_repayment_timestamp();

-- ============================================================
-- SCHEMA COMPLETE
-- ============================================================
-- All tables created successfully:
-- - User & Role Management ✓
-- - Client Registration & KYC ✓
-- - Loan Applications & Disbursement ✓
-- - Savings Accounts ✓
-- - Repayments & Installments ✓
-- - Group Lending ✓
-- - Portfolio Management ✓
-- - Audit & Compliance ✓
-- - Reports & Dashboards ✓
-- ============================================================
