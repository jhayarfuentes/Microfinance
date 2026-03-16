-- ============================================================
-- MICRO_FINANCIAL DATABASE - FRESH START
-- PostgreSQL / Supabase - CLEAN & SIMPLE
-- ============================================================

-- DROP ALL EXISTING TABLES (CLEANS SLATE)
DROP TABLE IF EXISTS payment_reminders CASCADE;
DROP TABLE IF EXISTS receipts CASCADE;
DROP TABLE IF EXISTS repayments CASCADE;
DROP TABLE IF EXISTS installments CASCADE;
DROP TABLE IF EXISTS savings_transactions CASCADE;
DROP TABLE IF EXISTS savings_accounts CASCADE;
DROP TABLE IF EXISTS disbursement_tracker CASCADE;
DROP TABLE IF EXISTS fund_allocation CASCADE;
DROP TABLE IF EXISTS compliance_audit CASCADE;
DROP TABLE IF EXISTS audit_trail CASCADE;
DROP TABLE IF EXISTS performance_dashboards CASCADE;
DROP TABLE IF EXISTS reports CASCADE;
DROP TABLE IF EXISTS savings_collection_monitoring CASCADE;
DROP TABLE IF EXISTS loan_portfolio CASCADE;
DROP TABLE IF EXISTS group_members CASCADE;
DROP TABLE IF EXISTS lending_groups CASCADE;
DROP TABLE IF EXISTS disbursement CASCADE;
DROP TABLE IF EXISTS loan CASCADE;
DROP TABLE IF EXISTS loan_applications CASCADE;
DROP TABLE IF EXISTS kyc_verification CASCADE;
DROP TABLE IF EXISTS clients CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS user_roles CASCADE;

-- ============================================================
-- 1. USER ROLES & USERS
-- ============================================================

CREATE TABLE user_roles (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE users (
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
-- 2. CLIENTS & KYC
-- ============================================================

CREATE TABLE clients (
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

CREATE TABLE kyc_verification (
    kyc_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    id_type VARCHAR(50) NOT NULL,
    id_number VARCHAR(100) NOT NULL,
    document_file VARCHAR(255),
    verification_status VARCHAR(50) DEFAULT 'pending'
);

CREATE INDEX idx_kyc_client ON kyc_verification(client_id);

-- ============================================================
-- 3. LOAN APPLICATIONS
-- ============================================================

CREATE TABLE loan_applications (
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

-- ============================================================
-- 4. LOANS
-- ============================================================

CREATE TABLE loan (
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

CREATE INDEX idx_loan_client ON loan(client_id);
CREATE INDEX idx_loan_status ON loan(loan_status);

-- ============================================================
-- 5. DISBURSEMENT (SIMPLE VERSION)
-- ============================================================

CREATE TABLE disbursement (
    disbursement_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    client_id INTEGER REFERENCES clients(client_id) ON DELETE CASCADE,
    disbursement_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    disbursement_amount DECIMAL(15, 2) NOT NULL,
    disbursement_method VARCHAR(50),
    processed_by INTEGER REFERENCES users(user_id),
    disbursement_status VARCHAR(50) DEFAULT 'generated',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_disbursement_loan ON disbursement(loan_id);
CREATE INDEX idx_disbursement_status ON disbursement(disbursement_status);

-- ============================================================
-- 6. SAVINGS
-- ============================================================

CREATE TABLE savings_accounts (
    savings_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    account_number VARCHAR(50) UNIQUE NOT NULL,
    account_type VARCHAR(50),
    balance DECIMAL(15, 2) DEFAULT 0,
    opening_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    account_status VARCHAR(50) DEFAULT 'active'
);

CREATE TABLE savings_transactions (
    transaction_id SERIAL PRIMARY KEY,
    savings_id INTEGER NOT NULL REFERENCES savings_accounts(savings_id) ON DELETE CASCADE,
    transaction_type VARCHAR(50) NOT NULL,
    transaction_amount DECIMAL(15, 2) NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_by INTEGER REFERENCES users(user_id),
    description TEXT
);

CREATE INDEX idx_savings_client ON savings_accounts(client_id);
CREATE INDEX idx_transaction_savings ON savings_transactions(savings_id);

-- ============================================================
-- 7. INSTALLMENTS & REPAYMENTS
-- ============================================================

CREATE TABLE installments (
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

CREATE TABLE repayments (
    repayment_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    installment_id INTEGER REFERENCES installments(installment_id) ON DELETE SET NULL,
    repayment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_amount DECIMAL(15, 2),
    amount_paid DECIMAL(15, 2) NOT NULL,
    payment_method VARCHAR(50),
    reference_number VARCHAR(100),
    processed_by INTEGER REFERENCES users(user_id) ON DELETE SET NULL,
    status VARCHAR(50) DEFAULT 'completed',
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE receipts (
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

CREATE TABLE payment_reminders (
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

CREATE INDEX idx_installment_loan ON installments(loan_id);
CREATE INDEX idx_installment_status ON installments(status);
CREATE INDEX idx_repayment_loan ON repayments(loan_id);
CREATE INDEX idx_repayment_date ON repayments(repayment_date);
CREATE INDEX idx_receipts_receipt_number ON receipts(receipt_number);

-- ============================================================
-- 8. ADDITIONAL TABLES
-- ============================================================

CREATE TABLE lending_groups (
    group_id SERIAL PRIMARY KEY,
    group_name VARCHAR(100) NOT NULL,
    group_leader_id INTEGER NOT NULL REFERENCES clients(client_id),
    description TEXT,
    group_status VARCHAR(50) DEFAULT 'active'
);

CREATE TABLE group_members (
    member_id SERIAL PRIMARY KEY,
    group_id INTEGER NOT NULL REFERENCES lending_groups(group_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    join_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    member_status VARCHAR(50) DEFAULT 'active',
    UNIQUE(group_id, client_id)
);

CREATE TABLE loan_portfolio (
    portfolio_id SERIAL PRIMARY KEY,
    total_loans_issued DECIMAL(15, 2) DEFAULT 0,
    total_outstanding_balance DECIMAL(15, 2) DEFAULT 0,
    total_repayments_received DECIMAL(15, 2) DEFAULT 0,
    portfolio_at_risk_percentage DECIMAL(5, 2) DEFAULT 0,
    default_loans_count INTEGER DEFAULT 0,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE savings_collection_monitoring (
    monitoring_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    current_balance DECIMAL(15, 2) NOT NULL,
    collection_status VARCHAR(50) DEFAULT 'active',
    last_collection_date TIMESTAMP,
    payment_reminder_sent TIMESTAMP,
    monitoring_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE fund_allocation (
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

CREATE TABLE disbursement_tracker (
    tracker_id SERIAL PRIMARY KEY,
    disbursement_id INTEGER NOT NULL REFERENCES disbursement(disbursement_id) ON DELETE CASCADE,
    tracking_status VARCHAR(50) DEFAULT 'initiated',
    tracking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
);

CREATE INDEX idx_fund_allocation_loan ON fund_allocation(loan_id);
CREATE INDEX idx_disbursement_tracker ON disbursement_tracker(disbursement_id);

-- ============================================================
-- 9. AUDIT & COMPLIANCE
-- ============================================================

CREATE TABLE audit_trail (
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

CREATE TABLE compliance_audit (
    compliance_id SERIAL PRIMARY KEY,
    audit_id INTEGER NOT NULL REFERENCES audit_trail(audit_id) ON DELETE CASCADE,
    compliance_check_type VARCHAR(100),
    compliance_status VARCHAR(50) DEFAULT 'pending',
    notes TEXT,
    check_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_timestamp ON audit_trail(action_timestamp);
CREATE INDEX idx_compliance_status ON compliance_audit(compliance_status);

-- ============================================================
-- 10. REPORTS & DASHBOARDS
-- ============================================================

CREATE TABLE reports (
    report_id SERIAL PRIMARY KEY,
    report_type VARCHAR(100) NOT NULL,
    report_name VARCHAR(255) NOT NULL,
    generated_by INTEGER REFERENCES users(user_id),
    report_data JSONB,
    generated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    report_period VARCHAR(50)
);

CREATE TABLE performance_dashboards (
    dashboard_id SERIAL PRIMARY KEY,
    dashboard_name VARCHAR(100) NOT NULL,
    user_id INTEGER NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    dashboard_config JSONB,
    is_default BOOLEAN DEFAULT FALSE,
    created_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_reports_type ON reports(report_type);
CREATE INDEX idx_dashboard_user ON performance_dashboards(user_id);

-- ============================================================
-- INITIAL DATA
-- ============================================================

INSERT INTO user_roles (role_name, description) VALUES
    ('Admin', 'System administrator with full access'),
    ('Portfolio Manager', 'Manages loan portfolio and risk assessment'),
    ('Compliance Officer', 'Monitors compliance and audit trails'),
    ('Loan Officer', 'Handles loan applications and disbursements'),
    ('KYC Officer', 'Manages client registration and KYC verification'),
    ('Loan Collector', 'Processes loan repayments and collections'),
    ('Savings Officer', 'Manages savings accounts and transactions'),
    ('Client', 'Regular client with portal access'),
    ('Staff', 'General staff member'),
    ('Assets Officer', 'Reviews loan applications for compliance'),
    ('Finance Officer', 'Conducts final review and approves disbursements'),
    ('Budget Officer', 'Reviews and approves fund allocations'),
    ('Cashier', 'Processes cash transactions and reconciliations'),
    ('Auditor', 'Monitors and audits all transactions')
ON CONFLICT (role_name) DO NOTHING;

-- Insert default admin user
INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active)
SELECT 'admin', 'admin@microfinance.local', '$2y$12$.CGL1dNdA2yJRRFvK0EMvulGna3B7LW2s9OLh4lIvqL4TGCcXFF4i', 'Admin', 'User', role_id, TRUE
FROM user_roles WHERE role_name = 'Admin'
ON CONFLICT (username) DO NOTHING;

-- Insert more default users
INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active)
SELECT 'portfolio_manager', 'pm@microfinance.local', '$2y$12$JB51XaLny2NfEkbNbUzUlOseZzSNkKjB85nPt55r0kIF7rVQTOLcS', 'Portfolio', 'Manager', role_id, TRUE
FROM user_roles WHERE role_name = 'Portfolio Manager'
ON CONFLICT (username) DO NOTHING;

INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active)
SELECT 'compliance', 'compliance@microfinance.local', '$2y$12$ZXoKffl5OoPKOUyvyegSpOSa9jGRUYO0TKWTx3P/FwxuDe7mq3hNS', 'Compliance', 'Officer', role_id, TRUE
FROM user_roles WHERE role_name = 'Compliance Officer'
ON CONFLICT (username) DO NOTHING;

-- ============================================================
-- SAMPLE TEST DATA (Optional - for testing)
-- ============================================================

-- Create test client (linked to admin user for testing)
INSERT INTO clients (user_id, first_name, last_name, contact_number, email, client_status, kyc_status)
SELECT user_id, 'John', 'Doe', '555-0001', 'john.doe@test.local', 'active', 'verified'
FROM users WHERE username = 'admin'
ON CONFLICT (email) DO NOTHING;

-- Create test loan application
INSERT INTO loan_applications (client_id, loan_amount_requested, loan_purpose, loan_status, reviewed_by, reviewed_at)
SELECT c.client_id, 50000.00, 'Business Expansion', 'approved', u.user_id, NOW()
FROM clients c, users u
WHERE c.email = 'john.doe@test.local' AND u.username = 'portfolio_manager'
LIMIT 1;

-- Create test loan
INSERT INTO loan (application_id, client_id, loan_amount, interest_rate, loan_term_months, loan_status, current_balance)
SELECT la.application_id, la.client_id, 50000.00, 8.5, 12, 'active', 50000.00
FROM loan_applications la
WHERE la.loan_purpose = 'Business Expansion'
LIMIT 1;

-- Create test installments
INSERT INTO installments (loan_id, client_id, installment_number, due_date, amount_due, status)
SELECT l.loan_id, l.client_id, 1, CURRENT_DATE + interval '30 days', 4541.67, 'pending'
FROM loan l
WHERE l.current_balance = 50000.00
LIMIT 1;

INSERT INTO installments (loan_id, client_id, installment_number, due_date, amount_due, status)
SELECT l.loan_id, l.client_id, 2, CURRENT_DATE + interval '60 days', 4541.67, 'pending'
FROM loan l
WHERE l.current_balance = 50000.00
LIMIT 1;

-- ============================================================
-- TRIGGERS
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
-- SCHEMA COMPLETE ✓
-- All tables created successfully!
-- Ready for loan_repayment.php
-- ============================================================
