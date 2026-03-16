-- ============================================================
-- MICRO_FINANCIAL DATABASE SCHEMA - STEP 1: CORE TABLES
-- PostgreSQL / Supabase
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

-- ============================================================
-- DISBURSEMENT TABLE (Full Specification)
-- ============================================================

DROP TABLE IF EXISTS disbursement CASCADE;

CREATE TABLE disbursement (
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
    posted_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_disbursement_loan ON disbursement(loan_id);
CREATE INDEX IF NOT EXISTS idx_disbursement_status ON disbursement(disbursement_status);
CREATE INDEX IF NOT EXISTS idx_disbursement_client ON disbursement(client_id);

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
