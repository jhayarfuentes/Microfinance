# Quick Reference Guide - Micro_Financial API

## File Structure Created

```
./config/
  └── config.php              # Configuration and database settings

./classes/
  ├── Database.php            # Core database connection class
  ├── ClientService.php       # Client registration & KYC
  ├── LoanService.php         # Loan management
  ├── RepaymentService.php    # Repayment processing
  ├── SavingsService.php      # Savings account management
  ├── GroupLendingService.php # Group lending & solidarity
  ├── UserService.php         # User management & auth
  ├── ComplianceService.php   # Audit & compliance
  └── ReportsService.php      # Reports & analytics

./api/
  ├── helpers.php             # Common API helper functions
  ├── auth.php                # Authentication endpoints
  ├── clients.php             # Client management endpoints
  └── loans.php               # Loan management endpoints

./database/
  └── schema.sql              # Complete PostgreSQL schema

./
  ├── init.php                # Service container & auto-loader
  └── IMPLEMENTATION_GUIDE.md # Full documentation
```

## Quick Start

### 1. Include Init File
```php
<?php
require_once 'init.php';

// Now you have access to all services
$clientService = service('client');
$loanService = service('loan');
```

### 2. Basic Usage Examples

#### Register a Client
```php
$clientService = service('client');
$client = $clientService->registerClient([
    'first_name' => 'John',
    'last_name' => 'Doe',
    'contact_number' => '1234567890',
    'email' => 'john@example.com',
    'address' => '123 Main St',
    'gender' => 'M',
    'birth_date' => '1990-01-01'
]);
echo "Client registered with ID: " . $client['client_id'];
```

#### Submit Loan Application
```php
$loanService = service('loan');
$application = $loanService->submitLoanApplication(1, [
    'loan_amount_requested' => 5000,
    'loan_purpose' => 'Business expansion'
]);
echo "Application ID: " . $application['application_id'];
```

#### Process Loan Repayment
```php
$repaymentService = service('repayment');
$repayment = $repaymentService->processRepayment(1, [
    'payment_amount' => 500,
    'payment_method' => 'cash'
]);
echo "Repayment ID: " . $repayment['repayment_id'];
```

#### Create Savings Account
```php
$savingsService = service('savings');
$account = $savingsService->createSavingsAccount(1, [
    'account_type' => 'savings'
]);
echo "Account: " . $account['account_number'];

// Deposit money
$savingsService->deposit($account['savings_id'], 1000);

// Withdraw money
$savingsService->withdraw($account['savings_id'], 100);
```

#### User Authentication
```php
$userService = service('user');

// Login
try {
    $user = $userService->authenticate('username', 'password');
    $_SESSION['user_id'] = $user['user_id'];
    echo "Login successful: " . $user['username'];
} catch (Exception $e) {
    echo "Login failed: " . $e->getMessage();
}

// Get current user
$currentUser = $userService->getUser($_SESSION['user_id']);
echo "Logged in as: " . $currentUser['first_name'];
```

### 3. API Endpoint Usage

#### cURL Examples

**Register Client:**
```bash
curl -X POST http://localhost/Micro_Financial/api/clients.php?action=register \
  -H "Content-Type: application/json" \
  -d '{
    "first_name": "John",
    "last_name": "Doe",
    "contact_number": "1234567890",
    "email": "john@example.com",
    "address": "123 Main St"
  }'
```

**Login:**
```bash
curl -X POST http://localhost/Micro_Financial/api/auth.php?action=login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "admin",
    "password": "admin123"
  }'
```

**Apply for Loan:**
```bash
curl -X POST http://localhost/Micro_Financial/api/loans.php?action=apply \
  -H "Content-Type: application/json" \
  -d '{
    "loan_amount_requested": 10000,
    "loan_purpose": "Business expansion"
  }'
```

## Service Methods Cheat Sheet

### ClientService
- `registerClient($data)` - Register new client
- `submitKYC($clientId, $data)` - Submit KYC documents
- `verifyKYC($kycId, $status, $verifiedBy)` - Verify KYC
- `getClient($clientId)` - Get client details
- `getClientKYC($clientId)` - Get KYC status
- `getAllClients($page, $perPage)` - List all clients
- `searchClients($searchTerm)` - Search clients
- `updateClient($clientId, $data)` - Update client
- `getPendingKYCVerifications($page, $perPage)` - List pending KYC

### LoanService
- `submitLoanApplication($clientId, $data)` - Submit application
- `approveLoan($applicationId, $data)` - Approve loan
- `rejectLoanApplication($applicationId, $reason)` - Reject application
- `disburseLoan($loanId, $data)` - Disburse loan
- `getLoan($loanId)` - Get loan details
- `getClientLoans($clientId)` - Get client's loans
- `getLoanInstallments($loanId)` - Get installment schedule
- `getPendingApplications($page, $perPage)` - List pending apps

### RepaymentService
- `processRepayment($loanId, $data)` - Process payment
- `getRepaymentHistory($loanId)` - Get payment history
- `getRepaymentStatus($loanId)` - Get status summary
- `getOverdueInstallments($page, $perPage)` - List overdue
- `sendPaymentReminder($loanId)` - Send reminder
- `updateOverdueStatus()` - Update overdue statuses
- `getClientRepaymentStats($clientId)` - Get client stats

### SavingsService
- `createSavingsAccount($clientId, $data)` - Create account
- `deposit($savingsId, $amount, $description)` - Deposit
- `withdraw($savingsId, $amount, $description)` - Withdraw
- `creditInterest($savingsId, $interestAmount, $description)` - Credit interest
- `getSavingsAccount($savingsId)` - Get account details
- `getClientSavingsAccounts($clientId)` - List client accounts
- `getTransactionHistory($savingsId, $page, $perPage)` - Get history
- `getAccountStatement($savingsId, $startDate, $endDate)` - Get statement
- `closeSavingsAccount($savingsId, $reason)` - Close account

### GroupLendingService
- `createGroup($data)` - Create group
- `addGroupMember($groupId, $clientId)` - Add member
- `removeGroupMember($memberId)` - Remove member
- `getGroup($groupId)` - Get group details
- `getAllGroups($page, $perPage)` - List groups
- `getGroupMembers($groupId)` - List members
- `getClientGroups($clientId)` - Get client's groups
- `getGroupStats($groupId)` - Get group statistics
- `getGroupPerformanceMetrics($groupId)` - Get metrics

### UserService
- `createUser($data)` - Create user
- `authenticate($username, $password)` - Login
- `getUser($userId)` - Get user details
- `getAllUsers($page, $perPage)` - List users
- `updateUser($userId, $data)` - Update user
- `changePassword($userId, $oldPassword, $newPassword)` - Change password
- `deactivateUser($userId)` - Deactivate
- `activateUser($userId)` - Activate
- `hasPermission($userId, $action, $resource)` - Check permission
- `getAllRoles()` - List roles
- `getUsersByRole($roleId, $page, $perPage)` - Users by role

### ComplianceService
- `getAuditTrail($tableName, $recordId, $limit)` - Get audit trail
- `getAuditTrailByUser($userId, $page, $perPage)` - Trail by user
- `getAuditTrailByDateRange($startDate, $endDate, $page, $perPage)` - Trail by date
- `performKYCCompliance($clientId)` - KYC check
- `performAMLCompliance($clientId)` - AML check
- `performLoanPolicyCompliance($loanId)` - Loan policy check
- `generateComplianceReport($startDate, $endDate)` - Generate report
- `getComplianceAuditLogs($page, $perPage)` - Get logs
- `getActionSummaryByUser($userId)` - Action summary

### ReportsService
- `generateLoanPerformanceReport($startDate, $endDate)` - Loan report
- `generateFinancialSummaryReport()` - Financial summary
- `generateClientStatusReport()` - Client status
- `generatePortfolioHealthReport()` - Portfolio health
- `saveReport($reportType, $reportName, $reportData)` - Save report
- `getSavedReports($reportType, $page, $perPage)` - List reports
- `getReport($reportId)` - Get report details
- `saveDashboardConfig($name, $userId, $config, $isDefault)` - Save dashboard
- `getUserDashboards($userId)` - User dashboards
- `getDefaultDashboard($userId)` - Default dashboard

## Database Helper Functions

```php
$db = service('database');

// Fetch operations
$result = $db->fetchAll($query, $params);
$row = $db->fetchOne($query, $params);

// CRUD operations
$record = $db->insert($table, $data);
$updated = $db->update($table, $data, $where, $whereParams);
$deleted = $db->delete($table, $where, $params);

// Utility functions
$record = $db->getById($table, $id);
$all = $db->getAll($table, $limit, $offset);
$count = $db->count($table, $where, $params);

// Transactions
$db->beginTransaction();
// ... operations ...
$db->commit(); // or $db->rollback();

// Audit logging
$db->auditLog($userId, $actionType, $tableName, $recordId, $oldValues, $newValues);
```

## Helper Functions

```php
// Return JSON response
send_response($statusCode, $data, $message);

// Authentication
isAuthenticated() // Returns boolean
getCurrentUser() // Returns user array
hasRole($roleName) // Returns boolean
hasAnyRole(['role1', 'role2']) // Returns boolean

// Service access
service('client') // Get ClientService instance
service('loan') // Get LoanService instance
service('database') // Get Database instance
```

## Error Handling

All API endpoints return JSON responses with consistent structure:

```json
{
  "status": 200,
  "message": "Operation successful",
  "data": { ... },
  "timestamp": "2024-03-15 10:30:45"
}
```

Error responses:
- `400` - Bad Request (validation errors)
- `401` - Unauthorized (not logged in)
- `403` - Forbidden (insufficient permissions)
- `404` - Not Found (resource doesn't exist)
- `500` - Internal Server Error

## Default User Roles

1. Admin - Full access
2. Loan Officer - Loan management
3. KYC Officer - Client & KYC verification
4. Loan Collector - Payment processing
5. Savings Officer - Savings management
6. Portfolio Manager - Portfolio analysis
7. Compliance Officer - Compliance & audit
8. Client - Portal access
9. Staff - General staff access

## Configuration Notes

- Session timeout: Configurable in `config.php`
- Debug mode: Set `DEBUG_MODE = true` for development
- Logging: Automatic to `logs/app.log` and `logs/error.log`
- Timezone: UTC (configurable in `config.php`)

## Next Steps

1. Run the SQL schema in Supabase
2. Update credentials in `config/config.php`
3. Create initial admin user via database or API
4. Test authentication with admin credentials
5. Start building frontend interfaces

---
**Version**: 1.0  
**Last Updated**: March 15, 2026
