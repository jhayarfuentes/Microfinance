# Quick Reference - Staff Module Conversion Summary

## File Authentication Matrix

| File | Role Required | Auth Method | Status Check |
|------|---------------|-------------|--------------|
| kyc_verification.php | KYC Officer | isAuthenticated() + hasRole() | Direct die() |
| loan_approval.php | Loan Officer | isAuthenticated() + hasRole() | Direct die() |
| loan_collection.php | Loan Collector | isAuthenticated() + hasRole() | Direct die() |
| compliance_dashboard.php | Compliance Officer | isAuthenticated() + hasRole() | Direct die() |

## Components Per File

### KYC Verification
- **Sections:** List only (no tabs)
- **Modals:** 1 (Verify Decision)
- **Tables:** 1 (Pending Verifications)
- **Queries:** getPendingKYCVerifications()
- **AJAX Calls:** /clients.php?action=verify_kyc
- **Pagination:** Yes
- **Stat Cards:** 1

### Loan Approval
- **Sections:** List only (no tabs)
- **Modals:** 1 (Approval Decision with conditional fields)
- **Tables:** 1 (Pending Applications)
- **Queries:** getPendingApplications()
- **AJAX Calls:** /loans.php?action=approve, /loans.php?action=reject
- **Pagination:** Yes
- **Stat Cards:** 1

### Loan Collection
- **Sections:** 2 tabs (Overdue Installments, Record Payment)
- **Modals:** 1 (Record Payment)
- **Tables:** 1 (Overdue Installments)
- **Queries:** Direct DB queries + AJAX calls to loans.php
- **AJAX Calls:** /loans.php?action=list, /loans.php?action=get, /loans.php?action=payment
- **Pagination:** No
- **Stat Cards:** 4

### Compliance Dashboard
- **Sections:** 2 tabs (Audit Trail, Compliance Status)
- **Modals:** 2 (Audit Detail, Compliance Detail)
- **Tables:** 2 (Audit Logs, Compliance Records)
- **Queries:** Direct DB queries on audit_trail, kyc_verification
- **Filters:** Action Type, Severity, Date (Audit); Status, Date (Compliance)
- **Pagination:** No
- **Stat Cards:** 4

## Button Action Summary

### Row Action Buttons
- KYC: "Review" → openVerifyModal()
- Loan Approval: "Review" → openApprovalModal()
- Loan Collection: "Record Payment" → openPaymentModal()
- Compliance: "Details" → openAuditDetail() or openComplianceDetail()

### Form Submission Buttons
- All use AJAX with event.preventDefault()
- All send JSON data
- All check response.status codes
- All reload page on success

### Tab Navigation
- Loan Collection & Compliance use switchTab()
- Uses tab-content and tab-btn classes
- Shows/hides divs with .active class

## Modal Pattern

```javascript
// Standard pattern in all files:
function openModal(params) {
    // Set hidden field values
    // Load dynamic content via AJAX if needed
    // Add .active class to modal
}

function closeModal() {
    // Remove .active class
    // Form.reset()
}

// Submission pattern:
form.addEventListener('submit', function(e) {
    e.preventDefault();
    // Validate
    fetch(endpoint, { method: 'POST', ... })
    .then(response => response.json())
    .then(data => {
        if (data.status === 201 or 200) {
            alert('Success!');
            closeModal();
            location.reload();
        } else {
            alert('Error: ' + data.message);
        }
    })
});
```

## Service Dependencies

| Service | Used In | Methods |
|---------|---------|---------|
| ClientService | KYC Verification | getPendingKYCVerifications() |
| LoanService | Loan Approval | getPendingApplications() |
| Database | Loan Collection, Compliance | fetchOne(), fetchAll() |

## Form Fields Across Files

### Simple Single-Decision Forms
- **KYC:** Status (select), Comments (textarea)
- **Payment:** Payment Amount (number), Payment Method (select)

### Complex Conditional Forms
- **Loan Approval:** 
  - Status select triggers field visibility
  - Approval branch: Approved Amount, Interest Rate, Term
  - Rejection branch: Rejection Reason
  - Optional: Comments in both

## Data Display Patterns

### Stat Cards
- Always 4-column grid with auto-fit
- Structure: `<div class="number">` + `<div class="label">`
- Colors: default blue, warning orange, danger red, success green

### Tables
- Standard border-collapse with thead/tbody
- Hover effect on rows
- Status badges with color coding

### Modals
- Fixed position overlay with rgba background
- .active class shows/hides (display: flex/none)
- Click-outside and Escape key close in all files

## Key Differences Between Files

- **KYC:** Simplest - list view only, single simple modal
- **Loan Approval:** More complex conditional logic in form
- **Loan Collection:** Multiple forms + AJAX data loading
- **Compliance:** Most complex - dual tabs, filters, dual modals

## AJAX Response Pattern

All files expect:
```json
{
  "status": 200 | 201 | error_code,
  "message": "Success message or error description"
}
```

Success codes:
- 200: Record updated/reviewed
- 201: Record created

## Variables to Extract for layout.php

- `$currentUser` - from getCurrentUser()
- `$action` - from $_GET['action'] (KYC & Loan Approval only)
- `$page` - from $_GET['page'] (pagination)
- Service instances or direct DB access
- Query results for stats and tables

