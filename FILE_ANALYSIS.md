# Staff Module Analysis for layout.php Conversion

## 1. KYC_VERIFICATION.PHP

### Authentication & Role Check
```php
if (!isAuthenticated()) {
    header('Location: login.php');
    exit;
}
if (!hasRole('KYC Officer')) {
    die('Access Denied: KYC Officer role required');
}
```
- **Required Role:** KYC Officer
- **Current Auth Method:** Direct PHP redirect/die

### Page Sections
- **Main Section:** "List View" - Pending KYC Verifications table
  - Single action mode: `$action = $_GET['action'] ?? 'list'`
  - Only implements 'list' action in the visible HTML

### Key Page Sections
1. **Navigation Bar**
   - Logo and module title
   - Current user info (name, role, logout link)

2. **Header Section**
   - Title: "Pending KYC Verifications"
   - Refresh button

3. **Stats Section**
   - Single stat card: "Pending Verifications" count

4. **Verifications Table**
   - Columns: Client Name, Email, ID Type, ID Number, Status, Actions
   - Status badges: pending, verified, rejected
   - Pagination support (pages calculated from service)

### Database Queries
```
Method: ClientService->getPendingKYCVerifications($page, 10)
Returns:
  - verifications[] array with keys:
    * kyc_id, first_name, last_name, email, id_type, id_number
    * verification_status
  - total (count)
  - pages (total pages)
  - current_page
```

### JavaScript Functionality
1. **Modal Control**
   - `openVerifyModal(kycId, clientName)` - Opens review modal with client info
   - `closeVerifyModal()` - Closes modal and resets form
   - Click-outside modal close support

2. **Form Submission**
   - Form validation for decision selection
   - AJAX POST to `/clients.php?action=verify_kyc`
   - Error/success handling with page reload

### Button Actions & Forms
| Button | Action | Target | Method |
|--------|--------|--------|--------|
| "Review" | Opens modal with KYC ID and client name | Modal window | onclick JS |
| "Refresh" | Reloads page | URL refresh | Link |
| "Submit Decision" | AJAX form POST | `/clients.php?action=verify_kyc` | POST JSON |
| "Cancel" (modal) | Closes modal | Close modal | onclick JS |

### Form Inputs
- Verification Decision (select): verified, rejected
- Comments (textarea): Optional
- kyc_id (hidden): Form identifier

### Modal Form
```javascript
AJAX Endpoint: /clients.php?action=verify_kyc
POST Data: {
  kyc_id: string,
  status: 'verified' | 'rejected'
}
Response: { status: 200/error, message: string }
```

---

## 2. LOAN_APPROVAL.PHP

### Authentication & Role Check
```php
if (!isAuthenticated()) {
    header('Location: login.php');
    exit;
}
if (!hasRole('Loan Officer')) {
    die('Access Denied: Loan Officer role required');
}
```
- **Required Role:** Loan Officer
- **Current Auth Method:** Direct PHP redirect/die

### Page Sections
- **Main Section:** "List View" - Loan Applications table
  - Single action mode: `$action = $_GET['action'] ?? 'list'`
  - Only implements approval modal in the visible HTML

### Key Page Sections
1. **Navigation Bar**
   - Logo and module title
   - Current user info (name, role, logout link)

2. **Header Section**
   - Title: "Loan Applications - Review & Approval"
   - Refresh button

3. **Stats Section**
   - Single stat card: "Pending Applications" count

4. **Applications Table**
   - Columns: Client Name, Email, Requested Amount, Purpose, Application Date, Status, Actions
   - Status badges: pending, approved, rejected
   - Pagination support

### Database Queries
```
Method: LoanService->getPendingApplications($page, 10)
Returns:
  - applications[] with keys:
    * application_id, first_name, last_name, email
    * loan_amount_requested, loan_purpose
    * application_date, loan_status
  - total, pages, current_page
```

### JavaScript Functionality
1. **Modal Control**
   - `openApprovalModal(appId, clientName, requestedAmount)` - Opens with preloaded data
   - `closeApprovalModal()` - Closes and resets
   - `toggleApprovalFields()` - Shows/hides conditional fields based on decision

2. **Conditional Logic**
   - Decision field controls visibility of approval vs rejection fields
   - Approval: Shows Approved Amount, Interest Rate, Loan Term inputs
   - Rejection: Shows Rejection Reason textarea

3. **Form Submission**
   - Validates based on decision type
   - Sends appropriate AJAX request to different endpoints:
     - `/loans.php?action=approve` (POST approve data)
     - `/loans.php?action=reject` (POST rejection data)

### Button Actions & Forms
| Button | Action | Target | Method |
|--------|--------|--------|--------|
| "Review" | Opens approval modal | Modal window | onclick JS |
| "Refresh" | Reloads page | URL refresh | Link |
| "Submit Decision" | AJAX conditional POST | `/loans.php?action=*` | POST JSON |
| "Cancel" (modal) | Closes modal | Close modal | onclick JS |

### Modal Form - Approval Path
```javascript
AJAX Endpoint: /loans.php?action=approve
POST Data: {
  application_id: string,
  loan_amount: number,
  interest_rate: number,
  loan_term_months: number
}
Response: { status: 201/error, message: string }
```

### Modal Form - Rejection Path
```javascript
AJAX Endpoint: /loans.php?action=reject
POST Data: {
  application_id: string,
  reason: string
}
Response: { status: 200/error, message: string }
```

### Conditional Form Fields
**Approval Fields (hidden by default):**
- Approved Amount (number)
- Interest Rate (%) (number, default 12.5)
- Loan Term (months) (number, default 12)
- Comments (textarea, optional)

**Rejection Fields (hidden by default):**
- Rejection Reason (textarea, required)
- Comments (textarea, optional)

---

## 3. LOAN_COLLECTION.PHP

### Authentication & Role Check
```php
if (!isAuthenticated()) {
    header('Location: login.php');
    exit;
}
if (!hasRole('Loan Collector')) {
    die('Access Denied: Loan Collector role required');
}
```
- **Required Role:** Loan Collector
- **Current Auth Method:** Direct PHP redirect/die

### Page Sections
- **Tab 1:** "Overdue Installments" - Table view of overdue payments
- **Tab 2:** "Record Payment" - Form to record new payment

### Key Page Sections
1. **Navigation Bar**
   - Logo and module title
   - Current user info (name, role, logout link)

2. **Header Section**
   - Title: "Loan Collection & Payment Tracking"
   - Refresh button

3. **Stats Section** (4 cards)
   - Active Loans count
   - Pending Installments count
   - Overdue Installments count (red)
   - Overdue Amount total (red)

4. **Tabs Control**
   - Tab buttons: Overdue Installments, Record Payment
   - `switchTab(tabName)` JS function

5. **Tab 1: Overdue Installments**
   - Table with: Client Name, Email, Due Date, Amount Due, Days Overdue, Status, Action
   - Status badge: "Overdue" (red)
   - "Record Payment" button per row

6. **Tab 2: Record Payment**
   - Quick form with: Client Loan (select), Loan Info (dynamic), Payment Amount, Payment Method

### Database Queries
```
Query 1: Collection Statistics
SELECT COUNT(DISTINCT l.loan_id) as active_loans,
       COUNT(DISTINCT i.installment_id) as pending_installments,
       COUNT(DISTINCT CASE...) as overdue_count,
       SUM(CASE...) as overdue_amount
FROM loan l
LEFT JOIN installments i ON l.loan_id = i.loan_id
WHERE l.loan_status = 'active'

Query 2: Overdue Installments (first 20)
SELECT i.*, l.client_id, c.first_name, c.last_name, c.email, l.outstanding_balance
FROM installments i
JOIN loan l ON i.loan_id = l.loan_id
JOIN clients c ON l.client_id = c.client_id
WHERE i.status = 'pending' AND i.due_date < CURRENT_DATE
LIMIT 20

AJAX Query 1: GET /loans.php?action=list
Expected Response: { data: { items: [...] } }

AJAX Query 2: GET /loans.php?action=get&id=LOAN_ID
Expected Response: { data: { loan: {...} } }
```

### JavaScript Functionality
1. **Tab Switching**
   - `switchTab(tabName)` - Shows/hides tab content

2. **Modal Control (Payment Modal)**
   - `openPaymentModal(loanId, clientName, dueAmount)` - Opens payment modal
   - `closePaymentModal()` - Closes modal and resets form
   - Loads loan details via AJAX on modal open

3. **Loan Loading**
   - `loadActiveLoans()` - Fetches and populates loan select dropdown
   - Calls on page load: `window.addEventListener('load', loadActiveLoans)`

4. **Dynamic Loan Details**
   - `loadLoanDetails()` - Called on select change
   - Displays: Approved Amount, Interest Rate, Outstanding Balance
   - Updates payment amount field

5. **Form Submission (2 forms)**
   - "paymentForm" (modal): Records single payment
   - "quickPaymentForm" (tab): Records payment with loan selection
   - Both POST to `/loans.php?action=payment`

### Button Actions & Forms
| Button | Action | Target | Method |
|--------|--------|--------|--------|
| "Refresh" | Reloads page | URL refresh | Link |
| "Record Payment" (row) | Opens payment modal | Modal window | onclick JS |
| "Record Payment" (form) | AJAX form POST | `/loans.php?action=payment` | POST JSON |
| "Cancel" (modal) | Closes modal | Close modal | onclick JS |

### Modal Form - Payment Recording
```javascript
AJAX Endpoint: /loans.php?action=payment
POST Data: {
  loan_id: string,
  payment_amount: number,
  payment_method: 'cash' | 'bank_transfer' | 'cheque' | 'mobile_money'
}
Response: { status: 201/error, message: string }
```

### Form Fields (Both Forms)
- Loan Selection (select, AJAX-loaded)
- Loan Info Display (dynamic HTML, read-only)
- Payment Amount (number)
- Payment Method (select: cash, bank_transfer, cheque, mobile_money)

---

## 4. COMPLIANCE_DASHBOARD.PHP

### Authentication & Role Check
```php
if (!isAuthenticated()) {
    header('Location: login.php');
    exit;
}
if (!hasRole('Compliance Officer')) {
    die('Access Denied: Compliance Officer role required');
}
```
- **Required Role:** Compliance Officer
- **Current Auth Method:** Direct PHP redirect/die

### Page Sections
- **Tab 1:** "Audit Trail" - Audit logs with filters
- **Tab 2:** "Compliance Status" - Compliance checks with filters

### Key Page Sections
1. **Navigation Bar**
   - Logo and module title
   - Current user info (name, role, logout link)

2. **Header Section**
   - Title: "Compliance & Audit Trail Monitoring"
   - Refresh button

3. **Stats Section** (4 cards)
   - Total Audit Logs count
   - Last 7 Days count (green)
   - Login Events count
   - Transactions count (orange)

4. **Tabs Control**
   - Tab buttons: Audit Trail, Compliance Status
   - `switchTab(tabName)` JS function

5. **Tab 1: Audit Trail**
   - Filter controls: Action Type, Severity, From Date
   - Table with: Date & Time, User, Action Type, Entity Type, Status, IP Address, Details button
   - Modal for detailed log view

6. **Tab 2: Compliance Status**
   - Filter controls: Compliance Status, From Date
   - Table with: Client Name, Email, KYC Status, Verification Date, Reviewer, Status badge, Details button
   - Modal for detailed compliance view

### Database Queries
```
Query 1: Compliance Statistics
SELECT COUNT(DISTINCT at.audit_id) as total_logs,
       COUNT(DISTINCT CASE WHEN at.audit_date >= CURRENT_DATE - INTERVAL '7 days'...) as week_logs,
       COUNT(DISTINCT CASE WHEN at.action_type = 'LOGIN'...) as login_count,
       COUNT(DISTINCT CASE WHEN at.action_type IN ('LOAN_APPROVAL'...)) as transaction_count
FROM audit_trail at

Query 2: Recent Audit Logs (last 30)
SELECT * FROM audit_trail
ORDER BY audit_date DESC
LIMIT 30

Query 3: Compliance Status Check (last 30)
SELECT kv.*, c.first_name, c.last_name, c.email,
       CASE WHEN kv.verification_status = 'approved' THEN 'compliant'
            WHEN kv.verification_status = 'rejected' THEN 'non-compliant'
            WHEN kv.verification_status = 'pending' THEN 'pending'
            ELSE 'warning'
       END as compliance_status
FROM kyc_verification kv
JOIN clients c ON kv.client_id = c.client_id
ORDER BY kv.submitted_date DESC
LIMIT 30
```

### JavaScript Functionality
1. **Tab Switching**
   - `switchTab(tabName)` - Shows/hides tab content

2. **Audit Trail Modal**
   - `openAuditDetail(log)` - Opens modal with audit log details
   - `closeAuditModal()` - Closes audit modal
   - Displays: Audit ID, Date & Time, User ID, Action Type, Entity Type, Entity ID, Status, IP Address, User Agent

3. **Compliance Modal**
   - `openComplianceDetail(comp)` - Opens modal with compliance details
   - `closeComplianceModal()` - Closes compliance modal
   - Displays: Client Name, Email, Verification Status (with badge), Submitted Date, Document Type, Reviewer Comments

4. **Filter Functions**
   - `filterAuditLogs()` - Currently shows placeholder alert
   - `filterCompliance()` - Currently shows placeholder alert
   - Both need API implementation for actual filtering

5. **Modal Controls**
   - Click-outside modal close for both modals
   - Escape key close support for both modals

### Button Actions & Forms
| Button | Action | Target | Method |
|--------|--------|--------|--------|
| "Refresh" | Reloads page | URL refresh | Link |
| "View" (audit row) | Opens audit detail modal | Modal window | onclick JS |
| "Details" (compliance row) | Opens compliance detail modal | Modal window | onclick JS |
| "Close" (modal) | Closes modal | Close modal | onclick JS |

### Filter Controls (Not Implemented)
**Audit Trail Tab:**
- Action Type (select): LOGIN, LOGOUT, CLIENT_REGISTER, KYC_VERIFY, LOAN_APPLICATION, LOAN_APPROVAL, LOAN_REJECTION, DISBURSEMENT, REPAYMENT
- Severity (select): low, medium, high
- From Date (date picker)

**Compliance Tab:**
- Compliance Status (select): compliant, pending, non-compliant
- From Date (date picker)

---

## CONVERSION REQUIREMENTS FOR layout.php

### Common Authentication Pattern
All four files require:
- `isAuthenticated()` check with redirect to login.php
- `hasRole()` check with AccessDenied die message
- `getCurrentUser()` call to get user info for navbar

**Create reusable pattern:**
```php
function requireRole($role) {
    if (!isAuthenticated()) {
        header('Location: login.php');
        exit;
    }
    if (!hasRole($role)) {
        die('Access Denied: ' . htmlspecialchars($role) . ' role required');
    }
}
```

### Common UI Components
1. **Navigation Bar** (identical structure)
2. **Stats Cards** (varying structure)
3. **Tables** (similar styling, different columns)
4. **Modals** (different purposes, similar structure)
5. **Tabs** (KYC: no tabs, Loan Collection & Compliance: tabs used)
6. **Filters** (Compliance: implemented)

### Common JavaScript Functions
- Modal open/close pattern
- Form submission with AJAX
- Tab switching
- Click-outside modal close
- Escape key close handling

### Service Calls Dependency
- `service('client')` - ClientService
- `service('loan')` - LoanService
- `service('database')` - Database service

### Pagination Pattern
- Used in: kyc_verification.php (tables)
- All use standard `$_GET['page']` parameter
- Implement: loop through pages 1 to $pages

### Status Badge Styling
**KYC:**
- pending (orange: #f39c12)
- verified (green: #27ae60)
- rejected (red: #e74c3c)

**Loans:**
- pending (orange: #f39c12)
- approved (green: #27ae60)
- rejected (red: #e74c3c)

**Loan Collection:**
- pending (orange: #f39c12)
- overdue (red: #e74c3c)
- paid (green: #27ae60)

**Compliance:**
- compliant (green: #27ae60)
- warning (orange: #f39c12)
- non-compliant (red: #e74c3c)
- pending (gray: #95a5a6)

### AJAX Endpoints Used
- `/clients.php?action=verify_kyc` - POST KYC decision
- `/loans.php?action=approve` - POST loan approval
- `/loans.php?action=reject` - POST loan rejection
- `/loans.php?action=payment` - POST payment recording
- `/loans.php?action=list` - GET active loans list
- `/loans.php?action=get&id=LOAN_ID` - GET loan details

### Key Differences
| File | Tabs | Filters | Modals | Forms | Pagination |
|------|------|---------|--------|-------|------------|
| KYC | No | No | 1 (Verify) | 1 | Yes |
| Loan Approval | No | No | 1 (Approval) | 1 | Yes |
| Loan Collection | 2 | No | 1 (Payment) | 2 | No |
| Compliance | 2 | Yes | 2 (Audit, Compliance) | 0 | No |

