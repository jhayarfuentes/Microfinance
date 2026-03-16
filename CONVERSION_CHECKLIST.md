# Staff Module Conversion - Implementation Checklist

## Phase 1: Authentication Abstraction

- [ ] Create `requireRole($role)` helper function in helpers.php
  - Checks isAuthenticated()
  - Checks hasRole($role)
  - Redirects or dies appropriately

- [ ] Create `getCurrentUserInfo()` helper that returns standardized array
  - first_name, last_name, email, role_name

## Phase 2: Create Base Layout Template (layout.php)

### Top-level Navigation Bar
- [ ] Dynamic module title from parameter
- [ ] Current user info section (from getCurrentUserInfo())
- [ ] Logout link

### Main Content Wrapper
- [ ] Container div with max-width
- [ ] Header with title and refresh button
- [ ] Alert message display area

### Stats Grid Component
- [ ] Render variable number of stat cards
- [ ] Support color variants (default, success, warning, danger)
- [ ] Centered layout with auto-fit grid

### Tab Navigation (Conditional)
- [ ] Tab button bar with active state styling
- [ ] Tab content divs with display: none/block toggle
- [ ] JavaScript switchTab() function

### Pagination Component (Conditional)
- [ ] Page links 1 to N
- [ ] Current page highlight
- [ ] Page parameter in URL

### Modal Components (Multiple)
- [ ] Overlay modal structure
- [ ] Modal header with title
- [ ] Modal footer with Cancel/Submit buttons
- [ ] Form content area
- [ ] .active class toggle logic
- [ ] Click-outside close
- [ ] Escape key close

### Filter Section (Conditional)
- [ ] Filter group layout
- [ ] Label + input pairs
- [ ] Support select, date, text inputs
- [ ] onChange handlers

## Phase 3: Create Reusable Components

### Table Component
- [ ] Dynamic column headers
- [ ] Dynamic row data rendering
- [ ] Row action buttons with onclick handlers
- [ ] Status badge styling (color mapping)
- [ ] Pagination integration

### Form Component
- [ ] Input field rendering (text, number, select, textarea)
- [ ] Hidden field support
- [ ] Form submit handler with AJAX
- [ ] Response status code checking
- [ ] Error/success message handling

### Modal Form Component
- [ ] Inherit from Form component
- [ ] Modal open/close functions
- [ ] Pre-fill hidden fields from row data
- [ ] Conditional field visibility (approve/reject pattern)

### Stats Card Component
- [ ] Number display
- [ ] Label display
- [ ] Color class variants

## Phase 4: Module-Specific Conversions

### KYC Verification Module

**File Structure:**
- [ ] Move role check to requireRole('KYC Officer')
- [ ] Extract $currentUser from getCurrentUserInfo()
- [ ] Move stats query result into $module config

**Component Integration:**
- [ ] Pass stats to layout stats component
- [ ] Pass verifications array to table component
- [ ] Pass pagination data to pagination component
- [ ] Pass modal config to modal component

**JavaScript:**
- [ ] Move openVerifyModal() to shared JS
- [ ] Move closeVerifyModal() to shared JS
- [ ] Move form submit handler to shared JS with endpoint parameter
- [ ] Move modal close-on-outside-click to shared JS

**Result File:**
```php
<?php
require_once __DIR__ . '/init.php';
requireRole('KYC Officer');
$currentUser = getCurrentUserInfo();

// Fetch data
$clientService = service('client');
$page = $_GET['page'] ?? 1;
$result = $clientService->getPendingKYCVerifications($page, 10);

$module = [
    'title' => 'KYC Verification',
    'subtitle' => 'KYC Verification Module',
    'stats' => [...],
    'table' => [...],
    'pagination' => [...],
    'modals' => [...]
];

require_once __DIR__ . '/layout.php';
```

### Loan Approval Module

**File Structure:**
- [ ] Move role check to requireRole('Loan Officer')
- [ ] Extract $currentUser from getCurrentUserInfo()
- [ ] Move stats query result into $module config

**Component Integration:**
- [ ] Pass stats to layout stats component
- [ ] Pass applications array to table component
- [ ] Pass pagination data to pagination component
- [ ] Pass conditional modal config (approval/rejection branches)

**Special Handling:**
- [ ] Implement toggleApprovalFields() for conditional display
- [ ] Separate AJAX endpoints for approve vs reject

**Result File:**
```php
<?php
require_once __DIR__ . '/init.php';
requireRole('Loan Officer');
$currentUser = getCurrentUserInfo();

// Fetch data
$loanService = service('loan');
$page = $_GET['page'] ?? 1;
$result = $loanService->getPendingApplications($page, 10);

$module = [
    'title' => 'Loan Approval',
    'subtitle' => 'Loan Approval Module',
    'stats' => [...],
    'table' => [...],
    'pagination' => [...],
    'modals' => [
        'approval' => [
            'conditionalField' => 'decisionSelect',
            'branches' => [...]
        ]
    ]
];

require_once __DIR__ . '/layout.php';
```

### Loan Collection Module

**File Structure:**
- [ ] Move role check to requireRole('Loan Collector')
- [ ] Extract $currentUser from getCurrentUserInfo()
- [ ] Move all queries into $module config

**Component Integration:**
- [ ] Pass stats (4 cards) to stats component
- [ ] Create tab structure for 2 tabs
- [ ] Tab 1: Overdue table with row action buttons
- [ ] Tab 2: Quick payment form
- [ ] Payment modal for row button clicks

**Special Handling:**
- [ ] AJAX load loans on page init: loadActiveLoans()
- [ ] AJAX load loan details on select change: loadLoanDetails()
- [ ] Two form submit handlers (modal + quick form)

**Result File:**
```php
<?php
require_once __DIR__ . '/init.php';
requireRole('Loan Collector');
$currentUser = getCurrentUserInfo();

// Fetch data
$db = service('database');
$stats = $db->fetchOne("SELECT ...");
$overdue = $db->fetchAll("SELECT ...");

$module = [
    'title' => 'Loan Collection',
    'subtitle' => 'Loan Collection Module',
    'stats' => [...],
    'tabs' => [
        ['id' => 'overdue', 'label' => 'Overdue Installments'],
        ['id' => 'payment', 'label' => 'Record Payment']
    ],
    'tabContent' => [
        'overdue' => [...],
        'payment' => [...]
    ],
    'modals' => [...]
];

require_once __DIR__ . '/layout.php';
```

### Compliance Dashboard Module

**File Structure:**
- [ ] Move role check to requireRole('Compliance Officer')
- [ ] Extract $currentUser from getCurrentUserInfo()
- [ ] Move all queries into $module config

**Component Integration:**
- [ ] Pass stats (4 cards) to stats component
- [ ] Create tab structure for 2 tabs
- [ ] Tab 1: Audit logs with filters and table
- [ ] Tab 2: Compliance records with filters and table
- [ ] Two detail modals (audit detail, compliance detail)

**Special Handling:**
- [ ] Filter controls (3 in audit, 2 in compliance)
- [ ] Two detail modals with different field rendering
- [ ] openAuditDetail(log) and openComplianceDetail(comp)

**Result File:**
```php
<?php
require_once __DIR__ . '/init.php';
requireRole('Compliance Officer');
$currentUser = getCurrentUserInfo();

// Fetch data
$db = service('database');
$stats = $db->fetchOne("SELECT ...");
$auditLogs = $db->fetchAll("SELECT ...");
$compliance = $db->fetchAll("SELECT ...");

$module = [
    'title' => 'Compliance Dashboard',
    'subtitle' => 'Compliance Dashboard',
    'stats' => [...],
    'tabs' => [
        ['id' => 'audit-logs', 'label' => 'Audit Trail'],
        ['id' => 'compliance-checks', 'label' => 'Compliance Status']
    ],
    'tabContent' => [
        'audit-logs' => [...],
        'compliance-checks' => [...]
    ],
    'modals' => [...]
];

require_once __DIR__ . '/layout.php';
```

## Phase 5: Shared CSS

- [ ] Move all styling from individual files to shared CSS file
- [ ] Create CSS classes for:
  - `.navbar` - header styling
  - `.container` - content wrapper
  - `.header` - page header
  - `.stats` - stat grid
  - `.stat-card` - individual stat
  - `.stat-card.success/.warning/.danger` - color variants
  - `.table-container` - table wrapper
  - `table` - table styling with thead/tbody
  - `.status` - status badge
  - `.status.pending/.approved/.verified/.rejected/.overdue/.compliant/.warning/.danger` - color variants
  - `.tabs` - tab nav container
  - `.tab-btn/.tab-btn.active` - tab button styling
  - `.tab-content/.tab-content.active` - tab content
  - `.modal/.modal.active` - modal styling
  - `.modal-content` - modal inner
  - `.modal-header` - modal title area
  - `.modal-footer` - modal buttons
  - `.form-group` - form field wrapper
  - `.btn` - button base
  - `.btn-primary/.btn-success/.btn-warning/.btn-secondary/.btn-danger` - button colors
  - `.filters` - filter container
  - `.filter-group` - individual filter
  - `.pagination` - pagination container
  - `.alert` - alert box
  - `.alert.success/.error/.info` - alert colors

- [ ] Link CSS file in layout.php head

## Phase 6: Shared JavaScript

- [ ] Create file: `assets/js/staff-modules.js`
- [ ] Move to shared JS:
  - `switchTab(tabName)` - tab switching
  - `openModal(modalId, ...params)` - generic modal opener
  - `closeModal(modalId)` - generic modal closer
  - `submitForm(formId, endpoint)` - generic AJAX form submit
  - `filterTable(filterId, callback)` - generic filter handler
  - `openDetailModal(modalId, dataObject)` - generic detail modal

- [ ] Module-specific JS stays in module file:
  - `openVerifyModal()`, `closeVerifyModal()` → use shared openModal/closeModal
  - `openApprovalModal()`, `closeApprovalModal()` → use shared openModal/closeModal
  - `toggleApprovalFields()` → stays module-specific
  - `openPaymentModal()`, `closePaymentModal()` → use shared openModal/closeModal
  - `loadActiveLoans()`, `loadLoanDetails()` → stays module-specific
  - `switchTab()` → use shared function
  - `openAuditDetail()`, `openComplianceDetail()` → use shared openDetailModal

## Phase 7: Validation & Testing

- [ ] Test KYC module with layout.php
  - [ ] Auth redirect works
  - [ ] Stats display correctly
  - [ ] Table renders with data
  - [ ] Pagination works
  - [ ] Modal opens/closes
  - [ ] Form submit works
  - [ ] Response handling works

- [ ] Test Loan Approval module with layout.php
  - [ ] Auth redirect works
  - [ ] Stats display correctly
  - [ ] Table renders with data
  - [ ] Pagination works
  - [ ] Modal opens/closes with preloaded data
  - [ ] Conditional fields toggle correctly
  - [ ] Both form paths submit correctly

- [ ] Test Loan Collection module with layout.php
  - [ ] Auth redirect works
  - [ ] Stats display correctly (4 cards)
  - [ ] Tabs switch correctly
  - [ ] Overdue table renders
  - [ ] Row action button opens modal
  - [ ] Quick payment form works
  - [ ] AJAX loan loading works
  - [ ] Both form submissions work

- [ ] Test Compliance module with layout.php
  - [ ] Auth redirect works
  - [ ] Stats display correctly (4 cards)
  - [ ] Tabs switch correctly
  - [ ] Filters render
  - [ ] Tables render
  - [ ] Detail modals open/close
  - [ ] Data displays correctly in modals

## Phase 8: Documentation

- [ ] Document module config structure in README
- [ ] Document layout.php parameters
- [ ] Document component APIs
- [ ] Document shared JS function signatures
- [ ] Document CSS class names and variants

## File Dependencies Summary

### Files to Create/Modify:
1. `layout.php` - New master layout template
2. `assets/js/staff-modules.js` - New shared JavaScript
3. `assets/css/staff-modules.css` - New shared CSS (or add to existing)
4. `kyc_verification.php` - Refactor to use layout.php
5. `loan_approval.php` - Refactor to use layout.php
6. `loan_collection.php` - Refactor to use layout.php
7. `compliance_dashboard.php` - Refactor to use layout.php
8. `helpers.php` - Add requireRole() function

### Service Classes to Verify/Enhance:
1. `ClientService.php` - getPendingKYCVerifications() exists?
2. `LoanService.php` - getPendingApplications() exists?
3. `Database.php` - fetchOne() and fetchAll() methods available?

