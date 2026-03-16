# Micro_Financial - Database Setup & API Implementation Guide

## Overview
This document provides comprehensive instructions for setting up the Supabase PostgreSQL database and implementing the PHP API layer for the Micro_Financial microfinance management system.

## System Architecture

### Technology Stack
- **Database**: PostgreSQL (Supabase)
- **Server**: PHP 7.4+
- **Authentication**: Session-based with password hashing
- **API**: RESTful endpoints

### Database Structure
The system includes 19 core tables organized into 10 functional modules:

1. **User Management**: `users`, `user_roles`
2. **Client Registration & KYC**: `clients`, `kyc_verification`
3. **Loan Application & Disbursement**: `loan_applications`, `loan`, `disbursement`
4. **Loan Repayment**: `installments`, `repayments`
5. **Savings Management**: `savings_accounts`, `savings_transactions`
6. **Group Lending**: `lending_groups`, `group_members`
7. **Loan Portfolio**: `loan_portfolio`
8. **Savings Monitoring**: `savings_collection_monitoring`
9. **Fund Allocation**: `fund_allocation`, `disbursement_tracker`
10. **Compliance & Audit**: `audit_trail`, `compliance_audit`
11. **Reports**: `reports`, `performance_dashboards`

## Setup Instructions

### Step 1: Database Setup

#### Option A: Using Supabase Dashboard
1. Go to [Supabase Console](https://app.supabase.com)
2. Create a new project or use existing one
3. Copy the provided `schema.sql` file
4. Go to SQL Editor in your Supabase project
5. Create a new query and paste the entire schema
6. Execute the query to create all tables

#### Option B: Using PostgreSQL Client
```bash
psql -h {HOST} -U {USER} -d {DATABASE} < database/schema.sql
```

### Step 2: Configuration Setup

1. Update `config/config.php` with your Supabase credentials:

```php
// Replace these with your Supabase credentials
define('SUPABASE_DB_HOST', 'your-project.db.supabase.co');
define('SUPABASE_DB_PASSWORD', 'your-password');
```

### Step 3: Directory Structure

Ensure the following directory structure exists:

```
Micro_Financial/
├── config/
│   └── config.php
├── classes/
│   ├── Database.php
│   ├── ClientService.php
│   ├── LoanService.php
│   ├── RepaymentService.php
│   ├── SavingsService.php
│   ├── GroupLendingService.php
│   ├── UserService.php
│   ├── ComplianceService.php
│   └── ReportsService.php
├── api/
│   ├── helpers.php
│   ├── auth.php
│   ├── clients.php
│   ├── loans.php
│   ├── savings.php
│   ├── repayments.php
│   ├── groups.php
│   ├── reports.php
│   └── users.php
├── database/
│   └── schema.sql
├── logs/
│   └── (auto-created)
└── init.php
```

## Service Classes Overview

### Database Class
Provides PDO-based database operations with transaction support:

```php
$db = Database::getInstance();

// Fetch operations
$users = $db->fetchAll("SELECT * FROM users WHERE active = ?", [true]);
$user = $db->fetchOne("SELECT * FROM users WHERE id = ?", [1]);

// Insert
$user = $db->insert('users', ['username' => 'john', 'email' => 'john@example.com']);

// Update
$db->update('users', ['username' => 'jane'], 'id = ?', [1]);

// Delete
$db->delete('users', 'id = ?', [1]);

// Transactions
$db->beginTransaction();
try {
    // Multiple operations
    $db->commit();
} catch (Exception $e) {
    $db->rollback();
}
```

### Service Classes

#### ClientService
Manages client registration and KYC verification:

```php
$clientService = service('client');

// Register client
$client = $clientService->registerClient([
    'first_name' => 'John',
    'last_name' => 'Doe',
    'contact_number' => '1234567890',
    'email' => 'john@example.com',
    'address' => '123 Main St'
]);

// Submit KYC
$kyc = $clientService->submitKYC($clientId, [
    'id_type' => 'national_id',
    'id_number' => '1234567890',
    'document_file' => 'path/to/file'
]);

// Verify KYC
$clientService->verifyKYC($kycId, 'verified', $userId);

// Get client
$client = $clientService->getClient($clientId);

// Search
$results = $clientService->searchClients('john');
```

#### LoanService
Handles loan applications and approvals:

```php
$loanService = service('loan');

// Submit application
$application = $loanService->submitLoanApplication($clientId, [
    'loan_amount_requested' => 10000,
    'loan_purpose' => 'Business expansion'
]);

// Approve loan
$loan = $loanService->approveLoan($applicationId, [
    'loan_amount' => 10000,
    'interest_rate' => 12.5,
    'loan_term_months' => 12
]);

// Disburse
$disbursement = $loanService->disburseLoan($loanId, [
    'disbursement_amount' => 10000,
    'disbursement_method' => 'bank_transfer'
]);

// Get loan details
$loan = $loanService->getLoan($loanId);
$installments = $loanService->getLoanInstallments($loanId);
```

#### RepaymentService
Processes loan repayments and tracks installments:

```php
$repaymentService = service('repayment');

// Process repayment
$repayment = $repaymentService->processRepayment($loanId, [
    'payment_amount' => 1000,
    'payment_method' => 'cash'
]);

// Get repayment history
$history = $repaymentService->getRepaymentHistory($loanId);

// Get repayment status
$status = $repaymentService->getRepaymentStatus($loanId);

// Get overdue installments
$overdue = $repaymentService->getOverdueInstallments($page, $perPage);
```

#### SavingsService
Manages savings accounts and transactions:

```php
$savingsService = service('savings');

// Create account
$account = $savingsService->createSavingsAccount($clientId, [
    'account_type' => 'savings'
]);

// Deposit
$transaction = $savingsService->deposit($savingsId, 500, 'Initial deposit');

// Withdraw
$transaction = $savingsService->withdraw($savingsId, 100);

// Credit interest
$savingsService->creditInterest($savingsId, 25, 'Monthly interest');

// Get account statement
$statement = $savingsService->getAccountStatement($savingsId);
```

#### UserService
Manages users and authentication:

```php
$userService = service('user');

// Create user
$user = $userService->createUser([
    'username' => 'john',
    'email' => 'john@example.com',
    'password' => 'securepass123',
    'role_id' => 1
]);

// Authenticate
$user = $userService->authenticate('john', 'securepass123');

// Change password
$userService->changePassword($userId, 'oldpass', 'newpass');

// Get user
$user = $userService->getUser($userId);
```

#### GroupLendingService
Manages group lending and solidarity guarantees:

```php
$groupService = service('group');

// Create group
$group = $groupService->createGroup([
    'group_name' => 'Community Traders',
    'group_leader_id' => 1,
    'description' => 'Local traders group'
]);

// Add member
$member = $groupService->addGroupMember($groupId, $clientId);

// Get group stats
$stats = $groupService->getGroupStats($groupId);

// Get group performance
$metrics = $groupService->getGroupPerformanceMetrics($groupId);
```

#### ComplianceService
Tracks compliance and audit trails:

```php
$complianceService = service('compliance');

// Get audit trail
$trail = $complianceService->getAuditTrail('clients', $clientId);

// Generate compliance report
$report = $complianceService->generateComplianceReport('2024-01-01', '2024-12-31');

// KYC compliance check
$check = $complianceService->performKYCCompliance($clientId);
```

#### ReportsService
Generates various business reports:

```php
$reportsService = service('reports');

// Loan performance report
$report = $reportsService->generateLoanPerformanceReport('2024-01-01', '2024-12-31');

// Financial summary
$summary = $reportsService->generateFinancialSummaryReport();

// Client status report
$status = $reportsService->generateClientStatusReport();

// Portfolio health
$health = $reportsService->generatePortfolioHealthReport();
```

## API Endpoints

### Authentication

#### Login
```http
POST /api/auth.php
Body: {
    "username": "john",
    "password": "securepass123"
}
Response: {
    "status": 200,
    "data": {
        "user": {...},
        "session": {...}
    }
}
```

#### Logout
```http
POST /api/auth.php?action=logout
```

#### Change Password
```http
POST /api/auth.php?action=change_password
Body: {
    "old_password": "oldpass",
    "new_password": "newpass"
}
```

### Clients

#### Register Client
```http
POST /api/clients.php?action=register
Body: {
    "first_name": "John",
    "last_name": "Doe",
    "contact_number": "1234567890",
    "email": "john@example.com",
    "address": "123 Main St"
}
```

#### Get All Clients
```http
GET /api/clients.php?action=list&page=1&per_page=20
```

#### Get Single Client
```http
GET /api/clients.php?action=get&id=1
```

#### Submit KYC
```http
POST /api/clients.php?action=submit_kyc&client_id=1
Body: {
    "id_type": "national_id",
    "id_number": "1234567890",
    "document_file": "path/to/file"
}
```

#### Verify KYC (`KYC Officer` role required)
```http
POST /api/clients.php?action=verify_kyc
Body: {
    "kyc_id": 1,
    "status": "verified"
}
```

### Loans

#### Apply for Loan
```http
POST /api/loans.php?action=apply
Body: {
    "loan_amount_requested": 10000,
    "loan_purpose": "Business expansion"
}
```

#### Get Pending Applications (`Loan Officer` role required)
```http
GET /api/loans.php?action=pending&page=1&per_page=20
```

#### Approve Loan (`Loan Officer` role required)
```http
POST /api/loans.php?action=approve
Body: {
    "application_id": 1,
    "loan_amount": 10000,
    "interest_rate": 12.5,
    "loan_term_months": 12
}
```

#### Disburse Loan (`Loan Officer` role required)
```http
POST /api/loans.php?action=disburse
Body: {
    "loan_id": 1,
    "disbursement_amount": 10000,
    "disbursement_method": "bank_transfer"
}
```

#### Process Repayment (`Loan Collector` role required)
```http
POST /api/loans.php?action=payment
Body: {
    "loan_id": 1,
    "payment_amount": 1000,
    "payment_method": "cash"
}
```

## User Roles

The system includes the following default roles:

1. **Admin**: Full system access
2. **Loan Officer**: Loan application management, approvals, disbursements
3. **KYC Officer**: Client registration and KYC verification
4. **Loan Collector**: Payment processing and collection
5. **Savings Officer**: Savings account management
6. **Portfolio Manager**: Loan portfolio and risk assessment
7. **Compliance Officer**: Audit and compliance monitoring
8. **Client**: Portal access for personal accounts
9. **Staff**: General staff member

## Security Best Practices

1. **Authentication**:
   - Use `password_hash()` for password storage
   - `password_verify()` for authentication
   - Implement session timeouts

2. **Authorization**:
   - Check roles before sensitive operations
   - Use audit logging for all transactions
   - Implement field-level permissions if needed

3. **Data Protection**:
   - Use parameterized queries to prevent SQL injection
   - Validate all input data
   - Sanitize output for XSS prevention
   - Use HTTPS in production

4. **Audit Trail**:
   - All database modifications are logged
   - Track user actions and changes
   - Generate compliance reports

## Common Use Cases

### Complete Loan Workflow
```php
// 1. Client applies for loan
$loanService = service('loan');
$application = $loanService->submitLoanApplication($clientId, [
    'loan_amount_requested' => 10000,
    'loan_purpose' => 'Business expansion'
]);

// 2. Loan Officer approves
$loan = $loanService->approveLoan($application['application_id'], [
    'loan_amount' => 10000,
    'interest_rate' => 12.5,
    'loan_term_months' => 12
]);

// 3. Loan Officer disburses
$loanService->disburseLoan($loan['loan_id'], [
    'disbursement_amount' => 10000,
    'disbursement_method' => 'bank_transfer'
]);

// 4. Client receives notifications and views installment schedule
$installments = $loanService->getLoanInstallments($loan['loan_id']);

// 5. Loan Collector processes repayments
$repaymentService = service('repayment');
$repaymentService->processRepayment($loan['loan_id'], [
    'payment_amount' => 1000,
    'payment_method' => 'cash'
]);

// 6. Reports generated
$reportsService = service('reports');
$report = $reportsService->generateLoanPerformanceReport();
```

## Troubleshooting

### Database Connection Issues
- Verify credentials in `config/config.php`
- Check network connectivity to Supabase
- Ensure database exists and tables are created

### Authentication Errors
- Clear session cache
- Verify user exists in database
- Check password hashing

### Permission Denied
- Verify user role in `user_roles` table
- Check `hasRole()` function permissions
- Review audit trail for debugging

## Support & Documentation

For more information:
- Supabase Documentation: https://supabase.com/docs
- PostgreSQL Documentation: https://www.postgresql.org/docs/

---
Version: 1.0  
Last Updated: March 15, 2026
