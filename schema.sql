-- Micro_Financial Database Schema (PostgreSQL - Supabase)
-- Created: March 15, 2026

-- ============================================================
-- USER MANAGEMENT & ROLE-BASED ACCESS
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
-- CLIENT REGISTRATION & KYC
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
    client_status VARCHAR(50) DEFAULT 'pending', -- pending, active, inactive, suspended
    kyc_status VARCHAR(50) DEFAULT 'pending', -- pending, submitted, verified, rejected
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS kyc_verification (
    kyc_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    id_type VARCHAR(50) NOT NULL, -- passport, national_id, driver_license, etc.
    id_number VARCHAR(100) NOT NULL,
    document_file VARCHAR(255),
    verification_status VARCHAR(50) DEFAULT 'pending' -- pending, verified, rejected
);

CREATE INDEX IF NOT EXISTS idx_kyc_client ON kyc_verification(client_id);
CREATE INDEX IF NOT EXISTS idx_kyc_status ON kyc_verification(verification_status);

-- ============================================================
-- LOAN APPLICATION & DISBURSEMENT
-- ============================================================

CREATE TABLE IF NOT EXISTS loan_applications (
    application_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    loan_amount_requested DECIMAL(15, 2) NOT NULL,
    loan_purpose TEXT,
    loan_term_months INTEGER DEFAULT 12,
    application_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    loan_status VARCHAR(50) DEFAULT 'pending', -- pending, approved, rejected, withdrawn
    documents_uploaded BOOLEAN DEFAULT FALSE,
    documents_uploaded_at TIMESTAMP,
    los_logged BOOLEAN DEFAULT FALSE,
    los_logged_at TIMESTAMP,
    eligibility_checked BOOLEAN DEFAULT FALSE,
    eligibility_status VARCHAR(50),
    profile_checked BOOLEAN DEFAULT FALSE,
    profile_exists BOOLEAN DEFAULT FALSE,
    profile_fetched BOOLEAN DEFAULT FALSE,
    profile_fetched_at TIMESTAMP,
    data_extracted BOOLEAN DEFAULT FALSE,
    data_extracted_at TIMESTAMP,
    kyc_checked BOOLEAN DEFAULT FALSE,
    kyc_status VARCHAR(50),
    risk_score INTEGER DEFAULT 0,
    capacity_analyzed BOOLEAN DEFAULT FALSE,
    repayment_capacity DECIMAL(15,2) DEFAULT 0,
    capacity_analyzed_at TIMESTAMP,
    risk_report_generated BOOLEAN DEFAULT FALSE,
    risk_level VARCHAR(50),
    contract_generated BOOLEAN DEFAULT FALSE,
    contract_generated_at TIMESTAMP,
    contract_signed BOOLEAN DEFAULT FALSE,
    contract_signed_at TIMESTAMP,
    loan_account_created BOOLEAN DEFAULT FALSE,
    loan_account_created_at TIMESTAMP,
    approval_record_generated BOOLEAN DEFAULT FALSE,
    approval_record_generated_at TIMESTAMP,
    interview_conducted BOOLEAN DEFAULT FALSE,
    interview_notes TEXT,
    interview_conducted_at TIMESTAMP,
    interview_conducted_by INTEGER REFERENCES users(user_id),
    officer_reviewed BOOLEAN DEFAULT FALSE,
    officer_recommendation VARCHAR(50),
    officer_reviewed_at TIMESTAMP,
    officer_reviewed_by INTEGER REFERENCES users(user_id),
    aml_checked BOOLEAN DEFAULT FALSE,
    aml_checked_at TIMESTAMP,
    compliance_issues VARCHAR(50),
    escalated BOOLEAN DEFAULT FALSE,
    escalated_at TIMESTAMP,
    approval_decision VARCHAR(50) DEFAULT 'pending',
    approval_decision_at TIMESTAMP,
    rejection_notice_sent BOOLEAN DEFAULT FALSE,
    rejection_notice_sent_at TIMESTAMP
);

CREATE TABLE IF NOT EXISTS loan (
    loan_id SERIAL PRIMARY KEY,
    application_id INTEGER NOT NULL REFERENCES loan_applications(application_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    loan_amount DECIMAL(15, 2) NOT NULL,
    current_balance DECIMAL(15, 2) DEFAULT 0,
    interest_rate DECIMAL(5, 2) NOT NULL,
    loan_term_months INTEGER NOT NULL,
    approval_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    loan_status VARCHAR(50) DEFAULT 'active', -- active, completed, defaulted, suspended
    verification_sent BOOLEAN DEFAULT FALSE,
    verification_sent_at TIMESTAMP,
    schedule_sent BOOLEAN DEFAULT FALSE,
    schedule_sent_at TIMESTAMP,
    repayment_schedule_generated BOOLEAN DEFAULT FALSE,
    repayment_schedule_generated_at TIMESTAMP,
    last_payment_date TIMESTAMP
);

CREATE TABLE IF NOT EXISTS disbursement (
    disbursement_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    disbursement_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    disbursement_amount DECIMAL(15, 2) NOT NULL,
    disbursement_method VARCHAR(50), -- bank_transfer, cash, cheque
    processed_by INTEGER REFERENCES users(user_id)
);

CREATE INDEX IF NOT EXISTS idx_loan_client ON loan(client_id);
CREATE INDEX IF NOT EXISTS idx_loan_status ON loan(loan_status);
CREATE INDEX IF NOT EXISTS idx_disbursement_loan ON disbursement(loan_id);

-- ============================================================
-- SAVINGS ACCOUNT MANAGEMENT
-- ============================================================

CREATE TABLE IF NOT EXISTS savings_accounts (
    savings_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    account_number VARCHAR(50) UNIQUE NOT NULL,
    account_type VARCHAR(50), -- savings, fixed_deposit, money_market
    balance DECIMAL(15, 2) DEFAULT 0,
    opening_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    account_status VARCHAR(50) DEFAULT 'active' -- active, dormant, closed
);

CREATE TABLE IF NOT EXISTS savings_transactions (
    transaction_id SERIAL PRIMARY KEY,
    savings_id INTEGER NOT NULL REFERENCES savings_accounts(savings_id) ON DELETE CASCADE,
    transaction_type VARCHAR(50) NOT NULL, -- deposit, withdrawal, interest, fee
    transaction_amount DECIMAL(15, 2) NOT NULL,
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processed_by INTEGER REFERENCES users(user_id),
    description TEXT
);

CREATE INDEX IF NOT EXISTS idx_savings_client ON savings_accounts(client_id);
CREATE INDEX IF NOT EXISTS idx_transaction_savings ON savings_transactions(savings_id);
CREATE INDEX IF NOT EXISTS idx_transaction_date ON savings_transactions(transaction_date);

-- ============================================================
-- LOAN REPAYMENT & INSTALLMENTS
-- ============================================================

CREATE TABLE IF NOT EXISTS installments (
    installment_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    client_id INTEGER REFERENCES clients(client_id) ON DELETE SET NULL,
    installment_number INTEGER NOT NULL,
    due_date DATE NOT NULL,
    installment_amount DECIMAL(15, 2) NOT NULL,
    amount_due DECIMAL(15, 2) DEFAULT NULL,
    amount_paid DECIMAL(15, 2) DEFAULT 0,
    status VARCHAR(50) DEFAULT 'pending', -- pending, paid, overdue, waived
    reminder_sent BOOLEAN DEFAULT FALSE,
    reminder_sent_at TIMESTAMP,
    payment_attempted BOOLEAN DEFAULT FALSE,
    payment_status VARCHAR(50) DEFAULT 'pending',
    last_rejection_reason TEXT,
    last_rejection_at TIMESTAMP,
    payment_date TIMESTAMP
);

CREATE TABLE IF NOT EXISTS repayments (
    repayment_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    installment_id INTEGER REFERENCES installments(installment_id) ON DELETE SET NULL,
    repayment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_amount DECIMAL(15, 2) NOT NULL,
    payment_method VARCHAR(50), -- bank_transfer, cash, cheque, mobile_money
    received_by INTEGER REFERENCES users(user_id),
    status VARCHAR(50) DEFAULT 'completed'
);

CREATE TABLE IF NOT EXISTS receipts (
    receipt_id SERIAL PRIMARY KEY,
    repayment_id INTEGER NOT NULL REFERENCES repayments(repayment_id) ON DELETE CASCADE,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    amount DECIMAL(15,2) NOT NULL,
    receipt_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    receipt_number VARCHAR(100) UNIQUE NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_installment_loan ON installments(loan_id);
CREATE INDEX IF NOT EXISTS idx_installment_status ON installments(status);
CREATE INDEX IF NOT EXISTS idx_repayment_loan ON repayments(loan_id);
CREATE INDEX IF NOT EXISTS idx_repayment_date ON repayments(repayment_date);

-- ============================================================
-- GROUP LENDING & SOLIDARITY MECHANISM
-- ============================================================

CREATE TABLE IF NOT EXISTS lending_groups (
    group_id SERIAL PRIMARY KEY,
    group_name VARCHAR(100) NOT NULL,
    group_leader_id INTEGER NOT NULL REFERENCES clients(client_id),
    description TEXT,
    group_status VARCHAR(50) DEFAULT 'active' -- active, inactive, dissolved
);

CREATE TABLE IF NOT EXISTS group_members (
    member_id SERIAL PRIMARY KEY,
    group_id INTEGER NOT NULL REFERENCES lending_groups(group_id) ON DELETE CASCADE,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    join_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    member_status VARCHAR(50) DEFAULT 'active', -- active, inactive, removed
    UNIQUE(group_id, client_id)
);

CREATE INDEX IF NOT EXISTS idx_group_members ON group_members(group_id);
CREATE INDEX IF NOT EXISTS idx_client_groups ON group_members(client_id);

-- ============================================================
-- LOAN PORTFOLIO & RISK MANAGEMENT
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
-- SAVINGS & COLLECTION MONITORING
-- ============================================================

CREATE TABLE IF NOT EXISTS savings_collection_monitoring (
    monitoring_id SERIAL PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES clients(client_id) ON DELETE CASCADE,
    current_balance DECIMAL(15, 2) NOT NULL,
    collection_status VARCHAR(50) DEFAULT 'active', -- active, at_risk, inactive
    last_collection_date TIMESTAMP,
    payment_reminder_sent TIMESTAMP,
    monitoring_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_monitoring_client ON savings_collection_monitoring(client_id);
CREATE INDEX IF NOT EXISTS idx_monitoring_status ON savings_collection_monitoring(collection_status);

-- ============================================================
-- DISBURSEMENT & FUND ALLOCATION TRACKER
-- ============================================================

CREATE TABLE IF NOT EXISTS fund_allocation (
    allocation_id SERIAL PRIMARY KEY,
    loan_id INTEGER NOT NULL REFERENCES loan(loan_id) ON DELETE CASCADE,
    allocated_amount DECIMAL(15, 2) NOT NULL,
    allocation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    allocation_status VARCHAR(50) DEFAULT 'pending', -- pending, allocated, disbursed
    fund_source VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS disbursement_tracker (
    tracker_id SERIAL PRIMARY KEY,
    disbursement_id INTEGER NOT NULL REFERENCES disbursement(disbursement_id) ON DELETE CASCADE,
    tracking_status VARCHAR(50) DEFAULT 'initiated', -- initiated, processed, completed, failed
    tracking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
);

CREATE INDEX IF NOT EXISTS idx_fund_allocation_loan ON fund_allocation(loan_id);
CREATE INDEX IF NOT EXISTS idx_disbursement_tracker ON disbursement_tracker(disbursement_id);

-- ============================================================
-- COMPLIANCE & AUDIT TRAIL SYSTEM
-- ============================================================

CREATE TABLE IF NOT EXISTS audit_trail (
    audit_id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(user_id),
    action_type VARCHAR(100) NOT NULL, -- CREATE, UPDATE, DELETE, VIEW, APPROVE, REJECT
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
    compliance_check_type VARCHAR(100), -- KYC, AML, Loan_Policy, Savings_Policy
    compliance_status VARCHAR(50) DEFAULT 'pending', -- pending, compliant, non_compliant
    notes TEXT,
    check_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_audit_user ON audit_trail(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_timestamp ON audit_trail(action_timestamp);
CREATE INDEX IF NOT EXISTS idx_compliance_status ON compliance_audit(compliance_status);

-- ============================================================
-- REPORTS & PERFORMANCE DASHBOARDS
-- ============================================================

CREATE TABLE IF NOT EXISTS reports (
    report_id SERIAL PRIMARY KEY,
    report_type VARCHAR(100) NOT NULL, -- loan_performance, financial_summary, client_status, portfolio_health
    report_name VARCHAR(255) NOT NULL,
    generated_by INTEGER REFERENCES users(user_id),
    report_data JSONB,
    generated_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    report_period VARCHAR(50) -- daily, weekly, monthly, quarterly, annual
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
-- INITIAL ROLE DATA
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
    ('Staff', 'General staff member')
ON CONFLICT DO NOTHING;

-- ============================================================
-- INSERT DEFAULT USER ACCOUNTS
-- ============================================================

INSERT INTO users (username, email, password_hash, first_name, last_name, role_id, is_active) VALUES
    ('admin', 'admin@microfinance.local', '$2y$12$.CGL1dNdA2yJRRFvK0EMvulGna3B7LW2s9OLh4lIvqL4TGCcXFF4i', 'Admin', 'User', (SELECT role_id FROM user_roles WHERE role_name = 'Admin'), TRUE),
    ('branch_manager', 'branch_manager@microfinance.local', '$2y$12$JB51XaLny2NfEkbNbUzUlOseZzSNkKjB85nPt55r0kIF7rVQTOLcS', 'Branch', 'Manager', (SELECT role_id FROM user_roles WHERE role_name = 'Portfolio Manager'), TRUE),
    ('kyc_officer', 'kyc_officer@microfinance.local', '$2y$12$/QUMAUPKaZXubC6UTJDAoeckNwoGVWeempiAVhJeAVcmz558u8vYi', 'KYC', 'Officer', (SELECT role_id FROM user_roles WHERE role_name = 'KYC Officer'), TRUE),
    ('loan_officer', 'loan_officer@microfinance.local', '$2y$12$pqJZYUuWVMAdV3Ns3S2vFOdbJKkQREcAPTOTMiV9rEvdsscEvVmju', 'Loan', 'Officer', (SELECT role_id FROM user_roles WHERE role_name = 'Loan Officer'), TRUE),
    ('teller', 'teller@microfinance.local', '$2y$12$3YD3.HEWiUcEXSr37LEKJuodApiI20G6NgWynH04Ol1vYWBXsAlDS', 'Teller', 'Staff', (SELECT role_id FROM user_roles WHERE role_name = 'Staff'), TRUE),
    ('collector', 'collector@microfinance.local', '$2y$12$0nfrhsCO4pFOgeM354p/4ehYZt1EXllCaLJZ6ALJiuCMztCJBAuUG', 'Loan', 'Collector', (SELECT role_id FROM user_roles WHERE role_name = 'Loan Collector'), TRUE),
    ('savings_officer', 'savings_officer@microfinance.local', '$2y$12$hqCoN0L6fJ9.LCI8lzag4.OFhu1loa479cqtMYYGOnzqJzF5gCIfu', 'Savings', 'Officer', (SELECT role_id FROM user_roles WHERE role_name = 'Savings Officer'), TRUE),
    ('compliance_officer', 'compliance_officer@microfinance.local', '$2y$12$ZXoKffl5OoPKOUyvyegSpOSa9jGRUYO0TKWTx3P/FwxuDe7mq3hNS', 'Compliance', 'Officer', (SELECT role_id FROM user_roles WHERE role_name = 'Compliance Officer'), TRUE),
    ('client_demo', 'client_demo@microfinance.local', '$2y$12$wHLznq5ju.eG/tMoYiZAI.i5OycGa.fdJRbl1PCSIh1joUcB2oOGa', 'Demo', 'Client', (SELECT role_id FROM user_roles WHERE role_name = 'Client'), TRUE)
ON CONFLICT (username) DO NOTHING;

-- ============================================================
-- GRANT PERMISSIONS (adjust as needed)
-- ============================================================

-- Note: Adjust these based on your Supabase authentication setup
-- GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO authenticated;
