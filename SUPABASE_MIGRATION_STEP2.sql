-- ============================================================
-- MICRO_FINANCIAL DATABASE SCHEMA - STEP 2: GROUP & PORTFOLIO TABLES
-- PostgreSQL / Supabase
-- ============================================================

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
CREATE INDEX IF NOT EXISTS idx_loan_client ON loan(client_id);
CREATE INDEX IF NOT EXISTS idx_loan_status ON loan(loan_status);
