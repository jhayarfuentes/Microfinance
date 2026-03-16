# BPMN Disbursement & Fund Allocation Workflow Implementation

## Overview
This document describes the implementation of the BPMN workflow for "Disbursement and Fund Allocation Tracker" with multiple roles and approval processes.

## Workflow Roles (Swimlanes)

### 1. **Client**
- Submits loan request through the system
- Receives notifications about loan status

### 2. **Assets Officer**
- Receives and reviews loan applications
- Makes initial approval/rejection decision
- Role: `Assets Officer`
- **Actions:**
  - View pending loan applications
  - Review loan requests with approval/rejection
  - Submit review with optional comments
  - Status: Loan moves to `assets_approved` or `assets_rejected`

### 3. **Finance Officer**
- Conducts final review of approved loan applications
- Generates disbursement documents
- Releases loan allocation to client
- Updates fund balance tracking
- Manages disbursement tracker
- Role: `Finance Officer`
- **Actions:**
  - View loan applications awaiting final review
  - Conduct final review (approve/reject)
  - Generate disbursement documents
  - Release loan allocation to client
  - Update fund balance
  - Update disbursement tracker
  - Status: Loan moves through `finance_approved` → `document_generated` → `released_to_client`

### 4. **Budget Officer**
- Receives fund allocation requests
- Reviews funds request
- Approves or rejects from budget perspective
- Notifies Finance Officer of decision
- Role: `Budget Officer`
- **Actions:**
  - View pending fund requests
  - Review funds request (approve/reject)
  - Notify Finance Officer
  - Status: Disbursement moves to `budget_approved` or `budget_rejected`

### 5. **Cashier**
- Receives funds request
- Reviews fund request
- Reconciles funds (matched/mismatched)
- If mismatched: Reports to Finance Officer
- Performs settlement
- Posts to general ledger
- Role: `Cashier`
- **Actions:**
  - View budgeted fund requests
  - Reconcile funds (matched/mismatched)
  - Report mismatches to Finance
  - Complete settlement
  - Post to general ledger
  - Status: Disbursement moves through `reconciled_matched` → `settled` → `posted_to_ledger`

### 6. **Auditor**
- Generates and reviews audit logs
- Monitors all transactions and approvals
- Role: `Auditor`
- **Actions:**
  - View comprehensive audit trail
  - Generate audit logs
  - Monitor all table activities

## Workflow Process Flow

```
CLIENT
└─ Submit Loan Request
   └→ ASSETS OFFICER
      ├─ Review Application
      └─ [Approved] → Request Forwarded
         └→ FINANCE OFFICER
            ├─ Conduct Final Review
            ├─ Generate Documents
            ├─ Release Allocation
            ├─ Update Fund Balance
            └─ Update Tracker
               └→ BUDGET OFFICER
                  ├─ Review Funds Request
                  └─ [Approved] → Notify Finance
                     └→ CASHIER
                        ├─ Review Request
                        ├─ Reconcile [Matched/Mismatched]
                        │  └─ [Mismatched] → Report to Finance
                        ├─ Settlement
                        └─ Post to General Ledger
                           └→ AUDITOR
                              └─ Log All Activities
```

## Loan Application Status States

- `pending` - Initial submission
- `assets_approved` - Assets Officer approved
- `assets_rejected` - Assets Officer rejected
- `finance_approved` - Finance Officer approved
- `finance_rejected` - Finance Officer rejected

## Disbursement Status States

- `generated` - Disbursement document created
- `released_to_client` - Loan released to client
- `budget_approved` - Budget Officer approved
- `budget_rejected` - Budget Officer rejected
- `reconciled_matched` - Funds reconciled and matched
- `reconciled_mismatched` - Discrepancy identified
- `settled` - Settlement completed
- `posted_to_ledger` - Posted to general ledger

## Database Schema

### Key Tables

#### `loan_applications`
```sql
- application_id: Primary Key
- client_id: Client reference
- loan_amount_requested: Decimal
- loan_purpose: Text
- loan_status: Application status (see states above)
- reviewed_by: Assets Officer ID
- review_comments: Optional comments
- reviewed_at: Review timestamp
- final_reviewed_by: Finance Officer ID
- final_review_comments: Final comments
- final_reviewed_at: Final review timestamp
```

#### `disbursement`
```sql
- disbursement_id: Primary Key
- loan_application_id: Reference to loan application
- loan_id: Reference to loan
- client_id: Client reference
- disbursement_amount: Amount to disburse
- disbursement_status: Current status in workflow
- disbursement_date: Date of disbursement

# Budget Officer tracking
- budget_officer_received: Boolean
- budget_officer_received_by: User ID
- budget_officer_received_at: Timestamp
- budget_officer_reviewed_by: User ID
- budget_officer_review_comments: Comments
- budget_officer_reviewed_at: Timestamp

# Cashier tracking
- cashier_received: Boolean
- cashier_received_by: User ID
- cashier_received_at: Timestamp
- cashier_reviewed_by: User ID
- cashier_review_comments: Comments
- cashier_reviewed_at: Timestamp
- cashier_reconciled_by: User ID
- cashier_reconciled_at: Timestamp
- cashier_settled_by: User ID
- cashier_settled_at: Timestamp
- posted_to_ledger: Boolean
- posted_by: User ID
- posted_at: Timestamp
```

#### `fund_allocation`
```sql
- allocation_id: Primary Key
- loan_id: Reference to loan
- allocated_amount: Amount allocated
- allocation_date: Allocation date
- allocation_status: Status (pending, allocated, disbursed)
- fund_source: Source of funds
- allocated_by: User ID
- updated_by: User ID
- updated_at: Timestamp
- total_amount: Total available
```

## Setup Instructions

### 1. Apply Database Migration
Run the BPMN migration script to update your database schema:

```bash
# Using psql
psql -h {HOST} -U {USER} -d {DATABASE} < BPMN_WORKFLOW_MIGRATION.sql

# Or execute in Supabase SQL Editor
-- Copy and paste the entire BPMN_WORKFLOW_MIGRATION.sql file
```

### 2. Create User Roles
The migration script creates the required roles:
- Assets Officer
- Finance Officer
- Budget Officer
- Cashier
- Auditor

### 3. Create Users with Roles
Create test users for each role:

```php
$userService = new UserService();

// Assets Officer
$userService->createUser([
    'username' => 'assets_officer',
    'email' => 'assets@org.com',
    'password' => 'password',
    'first_name' => 'Assets',
    'last_name' => 'Officer',
    'role_name' => 'Assets Officer'
]);

// Finance Officer
$userService->createUser([
    'username' => 'finance_officer',
    'email' => 'finance@org.com',
    'password' => 'password',
    'first_name' => 'Finance',
    'last_name' => 'Officer',
    'role_name' => 'Finance Officer'
]);

// Budget Officer
$userService->createUser([
    'username' => 'budget_officer',
    'email' => 'budget@org.com',
    'password' => 'password',
    'first_name' => 'Budget',
    'last_name' => 'Officer',
    'role_name' => 'Budget Officer'
]);

// Cashier
$userService->createUser([
    'username' => 'cashier',
    'email' => 'cashier@org.com',
    'password' => 'password',
    'first_name' => 'Cashier',
    'last_name' => 'Staff',
    'role_name' => 'Cashier'
]);

// Auditor
$userService->createUser([
    'username' => 'auditor',
    'email' => 'audit@org.com',
    'password' => 'password',
    'first_name' => 'Audit',
    'last_name' => 'Officer',
    'role_name' => 'Auditor'
]);
```

## API Endpoints

All endpoints are POST requests to `fund_allocation.php` with the following structure:

```bash
POST /fund_allocation.php?action=ACTION_NAME
Content-Type: application/x-www-form-urlencoded
```

### Assets Officer Endpoints

#### Review Loan Request
```
Action: review_loan_request
Parameters:
  - loan_application_id: Integer
  - status: 'approved' or 'rejected'
  - comments: String (optional)
```

### Finance Officer Endpoints

#### Conduct Final Review
```
Action: conduct_final_review
Parameters:
  - loan_application_id: Integer
  - decision: 'approved' or 'rejected'
  - comments: String (optional)
```

#### Generate Disbursement Documents
```
Action: generate_disbursement_documents
Parameters:
  - loan_application_id: Integer
```

#### Release Loan Allocation
```
Action: release_loan_allocation
Parameters:
  - disbursement_id: Integer
```

#### Update Fund Balance
```
Action: update_fund_balance
Parameters:
  - fund_allocation_id: Integer
  - amount: Decimal
```

#### Update Tracker
```
Action: update_tracker
Parameters:
  - disbursement_id: Integer
```

### Budget Officer Endpoints

#### Receive Funds Request
```
Action: receive_funds_request
Parameters:
  - disbursement_id: Integer
```

#### Review Funds Request
```
Action: review_funds_request
Parameters:
  - disbursement_id: Integer
  - decision: 'approved' or 'rejected'
  - comments: String (optional)
```

#### Notify Finance Officer
```
Action: notify_finance_officer
Parameters:
  - disbursement_id: Integer
  - message: String
```

### Cashier Endpoints

#### Receive Funds Request (Cashier)
```
Action: receive_funds_request_cashier
Parameters:
  - disbursement_id: Integer
```

#### Review Funds Request (Cashier)
```
Action: review_funds_request_cashier
Parameters:
  - disbursement_id: Integer
  - comments: String (optional)
```

#### Reconcile Funds
```
Action: reconcile_funds
Parameters:
  - disbursement_id: Integer
  - reconcile_status: 'matched' or 'mismatched'
  - comments: String (optional)
```

#### Report to Finance
```
Action: report_to_finance
Parameters:
  - disbursement_id: Integer
  - discrepancy_details: String
```

#### Settlement
```
Action: settlement
Parameters:
  - disbursement_id: Integer
```

#### Post to General Ledger
```
Action: post_to_general_ledger
Parameters:
  - disbursement_id: Integer
```

### Auditor Endpoints

#### Generate Audit Logs
```
Action: generate_audit_logs
Returns: Array of audit log entries
```

## Frontend Features

### Role-Specific Dashboards
Each role sees only relevant information:

- **Assets Officer**: Pending loan applications with review form
- **Finance Officer**: Loan applications and disbursements with approval forms
- **Budget Officer**: Fund requests with budget decision form
- **Cashier**: Cash processing with reconciliation form
- **Auditor**: Comprehensive audit trail

### Modal Forms
Interactive modal forms for each workflow action with:
- Form validation
- AJAX submission
- Error/success messages
- Auto-refresh on success

### Status Tracking
Real-time status display with color-coded badges for each state in the workflow

## Testing the Workflow

### Test Scenario
1. **Client** submits a loan application via `client_portal.php`
2. **Assets Officer** logs in to `fund_allocation.php`
   - Reviews the pending loan application
   - Approves or rejects it
3. **Finance Officer** logs in to `fund_allocation.php`
   - Sees approved applications
   - Conducts final review
   - Generates disbursement documents
   - Releases funds to client
4. **Budget Officer** logs in
   - Reviews fund allocations
   - Approves or rejects from budget perspective
5. **Cashier** logs in
   - Receives fund request
   - Reconciles funds (tests both matched and mismatched scenarios)
   - Completes settlement
   - Posts to general ledger
6. **Auditor** logs in
   - Reviews complete audit trail of all above activities

## Audit Logging

All actions are automatically logged in the `audit_trail` table:
- User ID
- Action type (REVIEW, APPROVE, RECONCILE, POST, etc.)
- Table modified
- Record ID
- Timestamp
- Changes made (old→new values)

Auditor can access this information via the audit_logs endpoint.

## Error Handling

All endpoints return JSON responses:

**Success Response:**
```json
{
  "status": 200,
  "message": "Action completed successfully"
}
```

**Error Response:**
```json
{
  "status": 400,
  "message": "Error description"
}
```

## Security Considerations

1. **Role-Based Access Control**: Each endpoint checks the user's role
2. **Authorization**: Only authorized roles can perform specific actions
3. **Audit Trail**: All actions are logged for compliance
4. **Input Validation**: All inputs are validated before processing
5. **SQL Injection Prevention**: Parameterized queries used throughout

## Notifications

Currently, notifications are logged in the audit trail. To implement email notifications:

1. Add SMTP configuration to `config.php`
2. Create a notification service
3. Call notification service after key actions (approvals, rejections, completions)
4. Example triggers:
   - Client notified when loan is approved by finance
   - Assets Officer notified of rejected applications
   - Finance notified of budget decisions
   - Manager notified of completed transactions

## Future Enhancements

1. Email notifications for key workflow events
2. SMS alerts for critical approvals
3. Dashboard analytics and reporting
4. Workflow automation based on preset rules
5. Multiple approval levels
6. Appeal process for rejections
7. Fund source tracking and allocation
8. Performance metrics and KPIs
