# Valid Test Account Credentials

All password hashes have been updated with valid bcrypt hashes. Here are the login credentials for testing:

## System Administration Accounts

### Admin Account
- **Username:** `admin`
- **Email:** `admin@microfinance.local`
- **Password:** `Admin@123456`
- **Role:** Admin
- **Access:** Full system access, CT4 System Administration

### Portfolio Manager
- **Username:** `branch_manager`
- **Email:** `branch_manager@microfinance.local`
- **Password:** `Manager@123456`
- **Role:** Portfolio Manager
- **Access:** CT1 Dashboard, CT2 Loan Management

## Staff Accounts

### KYC Officer
- **Username:** `kyc_officer`
- **Email:** `kyc_officer@microfinance.local`
- **Password:** `KYC@123456`
- **Role:** KYC Officer
- **Access:** CT1 Dashboard only

### Loan Officer
- **Username:** `loan_officer`
- **Email:** `loan_officer@microfinance.local`
- **Password:** `Loan@123456`
- **Role:** Loan Officer
- **Access:** CT1 Dashboard, CT3 Loans & Disbursements

### Loan Collector
- **Username:** `collector`
- **Email:** `collector@microfinance.local`
- **Password:** `Collector@123456`
- **Role:** Loan Collector
- **Access:** CT1 Dashboard only

### Savings Officer
- **Username:** `savings_officer`
- **Email:** `savings_officer@microfinance.local`
- **Password:** `Savings@123456`
- **Role:** Savings Officer
- **Access:** CT1 Dashboard only

### Compliance Officer
- **Username:** `compliance_officer`
- **Email:** `compliance_officer@microfinance.local`
- **Password:** `Compliance@123456`
- **Role:** Compliance Officer
- **Access:** CT1-CT3 (Dashboard, Loans, Savings)

### Teller (Staff)
- **Username:** `teller`
- **Email:** `teller@microfinance.local`
- **Password:** `Teller@123456`
- **Role:** Staff
- **Access:** Limited access

## Client Account

### Demo Client
- **Username:** `client_demo`
- **Email:** `client_demo@microfinance.local`
- **Password:** `Client@123456`
- **Role:** Client
- **Access:** My Account portal only

---

## How to Apply These Credentials to Supabase

1. Open your Supabase project SQL Editor
2. Copy the entire contents of `schema.sql` 
3. Clear the users table (if needed): `DELETE FROM users WHERE username LIKE '%@%' OR username IN ('admin', 'branch_manager', 'kyc_officer', 'loan_officer', 'teller', 'collector', 'savings_officer', 'compliance_officer', 'client_demo');`
4. Run the schema.sql file to insert all tables and valid credentials
5. All accounts are now ready to log in with valid passwords

## Verification

After uploading to Supabase:
- Try logging in with any of the above accounts
- Verify that the correct sidebar sections appear based on role
- Confirm that the password is accepted (no "invalid credentials" error)
- Check user_management.php to see all users with their roles

---

**Generated:** $(date)
**Status:** ✅ All password hashes are now valid (bcrypt cost factor 12)
