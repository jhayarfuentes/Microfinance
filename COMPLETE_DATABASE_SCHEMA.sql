-- ============================================================
-- MICRO_FINANCIAL COMPLETE DATABASE SCHEMA
-- PostgreSQL / Supabase - Ready to Paste
-- Created: March 16, 2026
-- ============================================================

-- ============================================================
-- 1. USER MANAGEMENT & ROLE-BASED ACCESS
-- ============================================================

CREATE TABLE IF NOT EXISTS user_roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(100) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    role_id INTEGER NOT NULL REFERENCES user_roles(role_id),
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- 2. CLIENT REGISTRATION & KYC
-- ============================================================

CREATE TABLE IF NOT EXISTS clients (
    client_id SERIAL PRIMARY KEY,
    user_id INTEGER UNIQUE REFERENCES users(user_id) ON DELETE CASCADE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    gender VARCHAR(20),
    date_of_birth DATE,
    contact_number VARCHAR(20) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    street_address TEXT,
    city VARCHAR(100),
    province VARCHAR(100),
    zip_code VARCHAR(20),
    phone_number VARCHAR(20),
    email_address VARCHAR(100),
    preferred_notification VARCHAR(20) DEFAULT 'sms',
    client_status VARCHAR(50) DEFAULT 'pending',
    kyc_status VARCHAR(50) DEFAULT 'pending',
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS kyc_verification (
    kyc_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    id_type VARCHAR(50) NOT NULL,
    id_number VARCHAR(100) NOT NULL,
    document_file VARCHAR(255),
    verification_status VARCHAR(50) DEFAULT 'pending'
);

CREATE INDEX IF NOT EXISTS idx_kyc_client ON kyc_verification(client_id);
CREATE INDEX IF NOT EXISTS idx_kyc_status ON kyc_verification(verification_status);

-- ============================================================
-- 3. LOAN APPLICATION & DISBURSEMENT
-- ============================================================

CREATE TABLE IF NOT EXISTS loan_applications (
    application_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    loan_amount_requested DECIMAL(15, 2) NOT NULL,
    loan_purpose TEXT,
    application_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    loan_status VARCHAR(50) DEFAULT 'pending',
    reviewed_by INTEGER REFERENCES users(user_id),
    review_comments TEXT,
    reviewed_at TIMESTAMP,
    final_reviewed_by INTEGER REFERENCES users(user_id),
    final_review_comments TEXT,
    final_reviewed_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS loan (
    loan_id SERIAL PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES loan_applications(application_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    loan_amount DECIMAL(15, 2) NOT NULL,
    original_amount DECIMAL(15, 2),
    interest_rate DECIMAL(5, 2) NOT NULL,
    loan_term_months INTEGER NOT NULL,
    approval_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    loan_status VARCHAR(50) DEFAULT 'active',
    status VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    identity_verified BOOLEAN DEFAULT FALSE,
    verification_method VARCHAR(50),
    identity_verified_at TIMESTAMP,
    verification_sent BOOLEAN DEFAULT FALSE,
    verification_sent_at TIMESTAMP,
    schedule_sent BOOLEAN DEFAULT FALSE,
    schedule_sent_at TIMESTAMP,
    current_balance DECIMAL(15, 2)
);

CREATE TABLE IF NOT EXISTS disbursement (
    disbursement_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    loan_application_id INTEGER REFERENCES loan_applications(application_id) ON DELETE CASCADE,
    client_id INTEGER REFERENCES clients(client_id) ON DELETE CASCADE,
    disbursement_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    disbursement_amount DECIMAL(15, 2) NOT NULL,
    disbursement_method VARCHAR(50),
    processed_by INTEGER REFERENCES users(user_id),
    disbursement_status VARCHAR(50) DEFAULT 'generated',
    generated_by INTEGER REFERENCES users(user_id),
    released_by INTEGER REFERENCES users(user_id),
    released_at TIMESTAMP,
    budget_officer_received BOOLEAN DEFAULT FALSE,
    budget_officer_received_by INTEGER REFERENCES users(user_id),
    budget_officer_received_at TIMESTAMP,
    budget_officer_reviewed_by INTEGER REFERENCES users(user_id),
    budget_officer_review_comments TEXT,
    budget_officer_reviewed_at TIMESTAMP,
    cashier_received BOOLEAN DEFAULT FALSE,
    cashier_received_by INTEGER REFERENCES users(user_id),
    cashier_received_at TIMESTAMP,
    cashier_reviewed_by INTEGER REFERENCES users(user_id),
    cashier_review_comments TEXT,
    cashier_reviewed_at TIMESTAMP,
    cashier_reconciled_by INTEGER REFERENCES users(user_id),
    cashier_reconciled_at TIMESTAMP,
    cashier_settled_by INTEGER REFERENCES users(user_id),
    cashier_settled_at TIMESTAMP,
    posted_to_ledger BOOLEAN DEFAULT FALSE,
    posted_by INTEGER REFERENCES users(user_id),
    posted_at TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_loan_client ON loan(client_id);
CREATE INDEX IF NOT EXISTS idx_loan_status ON loan(loan_status);
CREATE INDEX IF NOT EXISTS idx_disbursement_loan ON disbursement(loan_id);
CREATE INDEX IF NOT EXISTS idx_disbursement_status ON disbursement(disbursement_status);

-- ============================================================
-- 4. SAVINGS ACCOUNT MANAGEMENT
-- ============================================================

CREATE TABLE IF NOT EXISTS savings_accounts (
    savings_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    account_number VARCHAR(50) UNIQUE NOT NULL,
    account_type VARCHAR(50),
    balance DECIMAL(15, 2) DEFAULT 0,
    opening_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    account_status VARCHAR(50) DEFAULT 'active'
);

CREATE TABLE IF NOT EXISTS savings_transactions (
    transaction_id SERIAL PRIMARY KEY,
    savings_id INTEGER NOT NULL REFERENCES savings_accounts(savings_id) ON DELETE CASCADE,
    transaction_type VARCHAR(50) NOT NULL,
    transaction_amount DECIMAL(15, 2) NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_by INTEGER REFERENCES users(user_id),
    description TEXT
);

CREATE INDEX IF NOT EXISTS idx_savings_client ON savings_accounts(client_id);
CREATE INDEX IF NOT EXISTS idx_transaction_savings ON savings_transactions(savings_id);
CREATE INDEX IF NOT EXISTS idx_transaction_date ON savings_transactions(transaction_date);

-- ============================================================
-- 5. LOAN REPAYMENT & INSTALLMENTS
-- ============================================================

CREATE TABLE IF NOT EXISTS installments (
    installment_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    installment_number INTEGER NOT NULL,
    due_date DATE NOT NULL,
    installment_amount DECIMAL(15, 2),
    amount_due DECIMAL(15, 2) NOT NULL,
    status VARCHAR(50) DEFAULT 'pending',
    paid_date TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(loan_id, installment_number)
);

CREATE TABLE IF NOT EXISTS repayments (
    repayment_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    installment_id INTEGER REFERENCES installments(installment_id) ON DELETE SET NULL,
    repayment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_amount DECIMAL(15, 2),
    amount_paid DECIMAL(15, 2) NOT NULL,
    payment_method VARCHAR(50),
    reference_number VARCHAR(100),
    received_by INTEGER REFERENCES users(user_id),
    processed_by INTEGER REFERENCES users(user_id) ON DELETE SET NULL,
    status VARCHAR(50) DEFAULT 'completed',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS receipts (
    receipt_id SERIAL PRIMARY KEY,
    receipt_number VARCHAR(50) UNIQUE NOT NULL,
    repayment_id INTEGER NOT NULL REFERENCES repayments(repayment_id) ON DELETE CASCADE,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    amount DECIMAL(15, 2) NOT NULL,
    receipt_date TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    issued_by INTEGER REFERENCES users(user_id) ON DELETE SET NULL,
    file_path VARCHAR(255),
    status VARCHAR(20) DEFAULT 'issued',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(repayment_id)
);

CREATE TABLE IF NOT EXISTS payment_reminders (
    reminder_id SERIAL PRIMARY KEY,
    installment_id INTEGER NOT NULL REFERENCES installments(installment_id) ON DELETE CASCADE,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    reminder_type VARCHAR(50),
    scheduled_date DATE NOT NULL,
    sent_date TIMESTAMP,
    status VARCHAR(20) DEFAULT 'pending',
    message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_installment_loan ON installments(loan_id);
CREATE INDEX IF NOT EXISTS idx_installment_client ON installments(client_id);
CREATE INDEX IF NOT EXISTS idx_installment_status ON installments(status);
CREATE INDEX IF NOT EXISTS idx_installment_due_date ON installments(due_date);
CREATE INDEX IF NOT EXISTS idx_repayment_loan ON repayments(loan_id);
CREATE INDEX IF NOT EXISTS idx_repayment_client ON repayments(client_id);
CREATE INDEX IF NOT EXISTS idx_repayment_date ON repayments(repayment_date);
CREATE INDEX IF NOT EXISTS idx_repayment_status ON repayments(status);
CREATE INDEX IF NOT EXISTS idx_receipts_receipt_number ON receipts(receipt_number);
CREATE INDEX IF NOT EXISTS idx_receipts_loan_id ON receipts(loan_id);
CREATE INDEX IF NOT EXISTS idx_receipts_client_id ON receipts(client_id);
CREATE INDEX IF NOT EXISTS idx_receipts_receipt_date ON receipts(receipt_date);
CREATE INDEX IF NOT EXISTS idx_reminders_installment_id ON payment_reminders(installment_id);
CREATE INDEX IF NOT EXISTS idx_reminders_scheduled_date ON payment_reminders(scheduled_date);
CREATE INDEX IF NOT EXISTS idx_reminders_status ON payment_reminders(status);

-- ============================================================
-- 6. GROUP LENDING & SOLIDARITY MECHANISM
-- ============================================================

CREATE TABLE IF NOT EXISTS lending_groups (
    group_id SERIAL PRIMARY KEY,
    group_name VARCHAR(100) NOT NULL,
    group_leader_id INTEGER NOT NULL REFERENCES clients(client_id),
    description TEXT,
    group_status VARCHAR(50) DEFAULT 'active'
);

CREATE TABLE IF NOT EXISTS group_members (
    member_id SERIAL PRIMARY KEY,
    group_id INTEGER NOT NULL REFERENCES lending_groups(group_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    join_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    member_status VARCHAR(50) DEFAULT 'active',
    UNIQUE(group_id, client_id)
);

CREATE INDEX IF NOT EXISTS idx_group_members ON group_members(group_id);
CREATE INDEX IF NOT EXISTS idx_client_groups ON group_members(client_id);

-- ============================================================
-- 7. LOAN PORTFOLIO & RISK MANAGEMENT
-- ============================================================

CREATE TABLE IF NOT EXISTS loan_portfolio (
    portfolio_id SERIAL PRIMARY KEY,
    total_loans_issued DECIMAL(15, 2) DEFAULT 0,
    total_outstanding_balance DECIMAL(15, 2) DEFAULT 0,
    total_repayments_received DECIMAL(15, 2) DEFAULT 0,
    portfolio_at_risk_percentage DECIMAL(5, 2) DEFAULT 0,
    default_loans_count INTEGER DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================
-- 8. SAVINGS & COLLECTION MONITORING
-- ============================================================

CREATE TABLE IF NOT EXISTS savings_collection_monitoring (
    monitoring_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    current_balance DECIMAL(15, 2) NOT NULL,
    collection_status VARCHAR(50) DEFAULT 'active',
    last_collection_date TIMESTAMP,
    payment_reminder_sent TIMESTAMP,
    monitoring_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_monitoring_client ON savings_collection_monitoring(client_id);
CREATE INDEX IF NOT EXISTS idx_monitoring_status ON savings_collection_monitoring(collection_status);

-- ============================================================
-- 9. DISBURSEMENT & FUND ALLOCATION TRACKER
-- ============================================================

CREATE TABLE IF NOT EXISTS fund_allocation (
    allocation_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    allocated_amount DECIMAL(15, 2) NOT NULL,
    allocation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    allocation_status VARCHAR(50) DEFAULT 'pending',
    fund_source VARCHAR(100),
    allocated_by INTEGER REFERENCES users(user_id),
    updated_by INTEGER REFERENCES users(user_id),
    updated_at TIMESTAMP,
    total_amount DECIMAL(15, 2)
);

CREATE TABLE IF NOT EXISTS disbursement_tracker (
    tracker_id SERIAL PRIMARY KEY,
    disbursement_id INTEGER NOT NULL REFERENCES disbursement(disbursement_id) ON DELETE CASCADE,
    tracking_status VARCHAR(50) DEFAULT 'initiated',
    tracking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT,
    created_by INTEGER REFERENCES users(user_id),
    updated_by INTEGER REFERENCES users(user_id),
    updated_at TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_fund_allocation_loan ON fund_allocation(loan_id);
CREATE INDEX IF NOT EXISTS idx_disbursement_tracker ON disbursement_tracker(disbursement_id);

-- ============================================================
-- 10. COMPLIANCE & AUDIT TRAIL SYSTEM
-- ============================================================

CREATE TABLE IF NOT EXISTS audit_trail (
    audit_id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(user_id),
    action_type VARCHAR(100) NOT NULL,
    table_name VARCHAR(100) NOT NULL,
    record_id INTEGER,
    old_values JSONB,
    new_values JSONB,
    action_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ip_address VARCHAR(45)
);

CREATE TABLE IF NOT EXISTS compliance_audit (
    compliance_id SERIAL PRIMARY KEY,
    audit_id INTEGER NOT NULL REFERENCES audit_trail(audit_id) ON DELETE CASCADE,
    compliance_check_type VARCHAR(100),
    compliance_status VARCHAR(50) DEFAULT 'pending',
    notes TEXT,
    check_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_audit_user ON audit_trail(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_timestamp ON audit_trail(action_timestamp);
CREATE INDEX IF NOT EXISTS idx_compliance_status ON compliance_audit(compliance_status);

-- ============================================================
-- 11. REPORTS & PERFORMANCE DASHBOARDS
-- ============================================================

CREATE TABLE IF NOT EXISTS reports (
    report_id SERIAL PRIMARY KEY,
    report_type VARCHAR(100) NOT NULL,
    report_name VARCHAR(255) NOT NULL,
    generated_by INTEGER REFERENCES users(user_id),
    report_data JSONB,
    generated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    report_period VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS performance_dashboards (
    dashboard_id SERIAL PRIMARY KEY,
    dashboard_name VARCHAR(100) NOT NULL,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    dashboard_config JSONB,
    is_default BOOLEAN DEFAULT FALSE,
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_reports_type ON reports(report_type);
CREATE INDEX IF NOT EXISTS idx_reports_date ON reports(generated_date);
CREATE INDEX IF NOT EXISTS idx_dashboard_user ON performance_dashboards(user_id);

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
-- Ready to use! All tables for:
-- - User & Role Management
-- - Client Registration & KYC
-- - Loan Applications & Disbursement
-- - Savings Accounts
-- - Repayments & Installments
-- - Group Lending
-- - Portfolio Management
-- - Audit & Compliance
-- - Reports & Dashboards
-- ============================================================
