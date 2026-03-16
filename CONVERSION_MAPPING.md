# Layout.php Conversion Mapping

## Configuration Object Structure for layout.php

Each staff module should pass a configuration array to layout.php that defines:

### KYC Verification Module Config
```php
$module = [
    'title' => 'KYC Verification',
    'subtitle' => 'KYC Verification Module',
    'requiredRole' => 'KYC Officer',
    
    'stats' => [
        [
            'number' => $total,
            'label' => 'Pending Verifications',
            'class' => 'stat-card'
        ]
    ],
    
    'mainContent' => [
        'type' => 'table',
        'headers' => ['Client Name', 'Email', 'ID Type', 'ID Number', 'Status', 'Actions'],
        'rows' => $verifications,
        'pagination' => [
            'current' => $currentPage,
            'total' => $pages,
            'baseUrl' => 'kyc_verification.php?action=list'
        ],
        'rowActions' => [
            'type' => 'button',
            'label' => 'Review',
            'class' => 'btn btn-success',
            'onclick' => 'openVerifyModal'
        ]
    ],
    
    'modals' => [
        'verify' => [
            'id' => 'verifyModal',
            'title' => 'Review KYC Submission',
            'form' => [
                'fields' => [
                    ['name' => 'status', 'type' => 'select', 'label' => 'Verification Decision *', 
                     'options' => ['verified' => 'Approve KYC', 'rejected' => 'Reject KYC']],
                    ['name' => 'comments', 'type' => 'textarea', 'label' => 'Comments']
                ],
                'submitUrl' => '/clients.php?action=verify_kyc',
                'submitButton' => 'Submit Decision'
            ]
        ]
    ],
    
    'javascript' => [
        'functions' => ['openVerifyModal', 'closeVerifyModal'],
        'events' => [
            'verifyForm.submit' => 'AJAX to /clients.php?action=verify_kyc'
        ]
    ]
];
```

### Loan Approval Module Config
```php
$module = [
    'title' => 'Loan Approval',
    'subtitle' => 'Loan Approval Module',
    'requiredRole' => 'Loan Officer',
    
    'stats' => [
        [
            'number' => $total,
            'label' => 'Pending Applications',
            'class' => 'stat-card'
        ]
    ],
    
    'mainContent' => [
        'type' => 'table',
        'headers' => ['Client Name', 'Email', 'Requested Amount', 'Purpose', 'Application Date', 'Status', 'Actions'],
        'rows' => $applications,
        'pagination' => [
            'current' => $currentPage,
            'total' => $pages,
            'baseUrl' => 'loan_approval.php?action=list'
        ],
        'rowActions' => [
            'type' => 'button',
            'label' => 'Review',
            'class' => 'btn btn-success',
            'onclick' => 'openApprovalModal'
        ]
    ],
    
    'modals' => [
        'approval' => [
            'id' => 'approvalModal',
            'title' => 'Review Loan Application',
            'displayField' => 'requestedAmountLabel',
            'form' => [
                'conditionalField' => 'decisionSelect',
                'branches' => [
                    'approve' => [
                        'fields' => [
                            ['name' => 'loan_amount', 'type' => 'number', 'label' => 'Approved Amount *'],
                            ['name' => 'interest_rate', 'type' => 'number', 'label' => 'Interest Rate (%) *', 'default' => '12.5'],
                            ['name' => 'loan_term_months', 'type' => 'number', 'label' => 'Loan Term (months) *', 'default' => '12']
                        ],
                        'submitUrl' => '/loans.php?action=approve'
                    ],
                    'reject' => [
                        'fields' => [
                            ['name' => 'reason', 'type' => 'textarea', 'label' => 'Rejection Reason *']
                        ],
                        'submitUrl' => '/loans.php?action=reject'
                    ]
                ],
                'commonFields' => [
                    'decision' => 'select with approve/reject options',
                    'comments' => 'textarea optional'
                ]
            ]
        ]
    ]
];
```

### Loan Collection Module Config
```php
$module = [
    'title' => 'Loan Collection',
    'subtitle' => 'Loan Collection Module',
    'requiredRole' => 'Loan Collector',
    
    'stats' => [
        ['number' => $stats['active_loans'], 'label' => 'Active Loans'],
        ['number' => $stats['pending_installments'], 'label' => 'Pending Installments'],
        ['number' => $stats['overdue_count'], 'label' => 'Overdue Installments', 'class' => 'stat-card danger'],
        ['number' => '₱ ' . number_format($stats['overdue_amount'], 2), 'label' => 'Overdue Amount', 'class' => 'stat-card danger']
    ],
    
    'tabs' => [
        ['id' => 'overdue', 'label' => 'Overdue Installments'],
        ['id' => 'payment', 'label' => 'Record Payment']
    ],
    
    'tabContent' => [
        'overdue' => [
            'type' => 'table',
            'headers' => ['Client Name', 'Email', 'Due Date', 'Amount Due', 'Days Overdue', 'Status', 'Action'],
            'rows' => $overdue,
            'rowActions' => [
                'type' => 'button',
                'label' => 'Record Payment',
                'class' => 'btn btn-warning',
                'onclick' => 'openPaymentModal'
            ]
        ],
        'payment' => [
            'type' => 'form',
            'formId' => 'quickPaymentForm',
            'fields' => [
                ['name' => 'quickLoanSelect', 'type' => 'select', 'label' => 'Client Loan *', 'ajax' => '/loans.php?action=list'],
                ['name' => 'quickPaymentAmount', 'type' => 'number', 'label' => 'Payment Amount *'],
                ['name' => 'quickPaymentMethod', 'type' => 'select', 'label' => 'Payment Method *',
                 'options' => ['cash' => 'Cash', 'bank_transfer' => 'Bank Transfer', 'cheque' => 'Cheque', 'mobile_money' => 'Mobile Money']]
            ],
            'submitUrl' => '/loans.php?action=payment'
        ]
    ],
    
    'modals' => [
        'payment' => [
            'id' => 'paymentModal',
            'title' => 'Record Payment',
            'form' => [
                'fields' => [
                    ['name' => 'paymentAmount', 'type' => 'number', 'label' => 'Payment Amount *'],
                    ['name' => 'paymentMethod', 'type' => 'select', 'label' => 'Payment Method *',
                     'options' => ['cash', 'bank_transfer', 'cheque', 'mobile_money']]
                ],
                'submitUrl' => '/loans.php?action=payment'
            ]
        ]
    ],
    
    'javascript' => {
        'functions' => ['switchTab', 'openPaymentModal', 'closePaymentModal', 'loadActiveLoans', 'loadLoanDetails'],
        'ajaxCalls' => ['/loans.php?action=list', '/loans.php?action=get']
    }
];
```

### Compliance Dashboard Module Config
```php
$module = [
    'title' => 'Compliance Dashboard',
    'subtitle' => 'Compliance Dashboard',
    'requiredRole' => 'Compliance Officer',
    
    'stats' => [
        ['number' => $stats['total_logs'], 'label' => 'Total Audit Logs'],
        ['number' => $stats['week_logs'], 'label' => 'Last 7 Days', 'class' => 'stat-card success'],
        ['number' => $stats['login_count'], 'label' => 'Login Events'],
        ['number' => $stats['transaction_count'], 'label' => 'Transactions', 'class' => 'stat-card warning']
    ],
    
    'tabs' => [
        ['id' => 'audit-logs', 'label' => 'Audit Trail'],
        ['id' => 'compliance-checks', 'label' => 'Compliance Status']
    ],
    
    'tabContent' => [
        'audit-logs' => [
            'type' => 'filtered-table',
            'filters' => [
                ['id' => 'actionFilter', 'label' => 'Action Type', 'type' => 'select',
                 'options' => ['LOGIN', 'LOGOUT', 'CLIENT_REGISTER', 'KYC_VERIFY', 'LOAN_APPLICATION', 'LOAN_APPROVAL', 'LOAN_REJECTION', 'DISBURSEMENT', 'REPAYMENT']
                ],
                ['id' => 'severityFilter', 'label' => 'Severity', 'type' => 'select',
                 'options' => ['low', 'medium', 'high']
                ],
                ['id' => 'fromDate', 'label' => 'From Date', 'type' => 'date']
            ],
            'headers' => ['Date & Time', 'User', 'Action Type', 'Entity Type', 'Status', 'IP Address', 'Details'],
            'rows' => $auditLogs,
            'rowActions' => [
                'type' => 'button',
                'label' => 'View',
                'class' => 'btn btn-primary',
                'onclick' => 'openAuditDetail'
            ]
        ],
        'compliance-checks' => [
            'type' => 'filtered-table',
            'filters' => [
                ['id' => 'complianceStatusFilter', 'label' => 'Compliance Status', 'type' => 'select',
                 'options' => ['compliant', 'pending', 'non-compliant']
                ],
                ['id' => 'complianceFromDate', 'label' => 'From Date', 'type' => 'date']
            ],
            'headers' => ['Client Name', 'Email', 'KYC Status', 'Verification Date', 'Reviewer', 'Status', 'Action'],
            'rows' => $compliance,
            'rowActions' => [
                'type' => 'button',
                'label' => 'Details',
                'class' => 'btn btn-primary',
                'onclick' => 'openComplianceDetail'
            ]
        ]
    ],
    
    'modals' => [
        'auditDetail' => [
            'id' => 'auditModal',
            'title' => 'Audit Log Details',
            'displayFields' => ['audit_id', 'audit_date', 'user_id', 'action_type', 'entity_type', 'entity_id', 'action_status', 'ip_address', 'user_agent']
        ],
        'complianceDetail' => [
            'id' => 'complianceModal',
            'title' => 'Compliance Verification Details',
            'displayFields' => ['first_name', 'last_name', 'email', 'compliance_status', 'submitted_date', 'document_type', 'reviewer_comments']
        ]
    ],
    
    'javascript' => {
        'functions' => ['switchTab', 'openAuditDetail', 'closeAuditDetail', 'openComplianceDetail', 'closeComplianceDetail', 'filterAuditLogs', 'filterCompliance']
    }
];
```

## HTML Structure Components to Standardize

### Navbar Component
```html
<div class="navbar">
    <div>
        <h1>Micro_Financial</h1>
        <p class="subtitle">{$module['subtitle']}</p>
    </div>
    <div class="user-info">
        <p><strong>{$currentUser['first_name']} {$currentUser['last_name']}</strong></p>
        <p>{$currentUser['role_name']}</p>
        <a href="logout.php">Logout</a>
    </div>
</div>
```

### Header with Refresh
```html
<div class="header">
    <h2>{$module['title']}</h2>
    <a href="{$currentPage}" class="btn btn-primary">Refresh</a>
</div>
```

### Stats Grid
```html
<div class="stats">
    <?php foreach($module['stats'] as $stat): ?>
        <div class="stat-card <?php echo $stat['class'] ?? ''; ?>">
            <div class="number"><?php echo $stat['number']; ?></div>
            <div class="label"><?php echo $stat['label']; ?></div>
        </div>
    <?php endforeach; ?>
</div>
```

### Tab Navigation
```html
<div class="tabs">
    <?php foreach($module['tabs'] as $tab): ?>
        <button class="tab-btn <?php echo $tab['id'] === 'tab-1' ? 'active' : ''; ?>" 
                onclick="switchTab('<?php echo $tab['id']; ?>')">
            <?php echo $tab['label']; ?>
        </button>
    <?php endforeach; ?>
</div>
```

### Table with Pagination
```html
<div class="table-container">
    <table>
        <thead>
            <tr>
                <?php foreach($headers as $header): ?>
                    <th><?php echo $header; ?></th>
                <?php endforeach; ?>
            </tr>
        </thead>
        <tbody>
            <?php foreach($rows as $row): ?>
                <tr>
                    <!-- Cell rendering -->
                    <td>
                        <button class="btn btn-success" 
                                onclick="openModal(<?php echo $row['id']; ?>, ...)">
                            <?php echo $rowAction['label']; ?>
                        </button>
                    </td>
                </tr>
            <?php endforeach; ?>
        </tbody>
    </table>
    
    <?php if($pagination['total'] > 1): ?>
        <div class="pagination">
            <!-- Pagination links -->
        </div>
    <?php endif; ?>
</div>
```

### Modal Structure
```html
<div class="modal" id="<?php echo $modal['id']; ?>">
    <div class="modal-content">
        <div class="modal-header">
            <h3><?php echo $modal['title']; ?></h3>
        </div>
        
        <form id="<?php echo $modal['formId']; ?>">
            <?php foreach($modal['fields'] as $field): ?>
                <div class="form-group">
                    <label><?php echo $field['label']; ?></label>
                    <!-- Field rendering based on type -->
                </div>
            <?php endforeach; ?>
            
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" onclick="closeModal()">Cancel</button>
                <button type="submit" class="btn btn-success"><?php echo $modal['submitButton']; ?></button>
            </div>
        </form>
    </div>
</div>
```

## Database Query Abstraction

Instead of raw queries, create methods in Service classes:

### ClientService methods needed:
- `getPendingKYCVerifications($page, $perPage)`
- `submitKYCDecision($kycId, $status, $comments)`

### LoanService methods needed:
- `getPendingApplications($page, $perPage)`
- `approveLoan($applicationId, $amount, $rate, $term)`
- `rejectLoan($applicationId, $reason)`
- `recordPayment($loanId, $amount, $method)`
- `getActiveLoans()`
- `getLoanDetails($loanId)`

### Database service methods needed:
- `getComplianceStats()`
- `getAuditLogs($limit, $filters)`
- `getComplianceStatus($filters)`

