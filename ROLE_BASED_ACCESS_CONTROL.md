# Role-Based Page Access Control Matrix

## Status: COMPLETE ✅

All pages now have role-based access restrictions enforced.

---

## Access Matrix by Page

### CLIENT PAGES (Client role only)
| Page | File | Status |
|------|------|--------|
| Client Self-Service Portal | client_portal.php | ✅ Restricted to Client |
| My Loans | portal_loans.php | ✅ Restricted to Client |
| My Repayments | portal_repayments.php | ✅ Restricted to Client |
| My Savings | portal_savings.php | ✅ Restricted to Client |
| My KYC Status | portal_kyc.php | ✅ Restricted to Client |

### ADMIN-ONLY PAGES
| Page | File | Status |
|------|------|--------|
| User Management & RBAC | user_management.php | ✅ Restricted to Admin |

### CT1 · CLIENT SERVICES (Staff only - no Client role)
| Page | File | Status |
|------|------|--------|
| Dashboard | dashboard.php | ✅ Restricted (no Client) |
| Client Registration & KYC | client_registration.php | ✅ Restricted (no Client) |
| Loan Application & Disbursement | loan_application.php | ✅ Restricted (no Client) |
| Loan Repayment & Installments | loan_repayment.php | ✅ Restricted (no Client) |
| Savings Account Management | savings_account.php | ✅ Restricted (no Client) |
| Group Lending & Solidarity | group_lending.php | ✅ Restricted (no Client) |

### CT2 · INSTITUTIONAL OVERSIGHT (Admin, Portfolio Manager, Compliance Officer)
| Page | File | Allowed Roles | Status |
|------|------|---|---------|
| Loan Portfolio & Risk | loan_portfolio.php | Admin, Portfolio Manager, Compliance Officer | ✅ Restricted |
| Savings & Collection Monitoring | savings_monitoring.php | Admin, Portfolio Manager, Compliance Officer | ✅ Restricted |
| Disbursement & Fund Tracker | fund_allocation.php | Admin, Portfolio Manager, Compliance Officer | ✅ Restricted |
| Compliance & Audit Trail | compliance.php | Admin, Portfolio Manager, Compliance Officer | ✅ Restricted |
| Reports & Performance | reports.php | Admin, Portfolio Manager, Compliance Officer | ✅ Restricted |

### CT3 · STAFF OPERATIONS (Specific roles only)
| Page | File | Allowed Role | Status |
|------|------|-----|---------|
| KYC Verification | kyc_verification.php | KYC Officer | ✅ Restricted |
| Loan Approval Review | loan_approval.php | Loan Officer | ✅ Restricted |
| Loan Collection | loan_collection.php | Loan Collector | ✅ Restricted |
| Savings Management | savings_management.php | Savings Officer | ✅ Restricted |
| Compliance Dashboard | compliance_dashboard.php | Compliance Officer | ✅ Restricted |

---

## Role Navigation Summary

### Admin
- **Can Access:** All pages including CT1, CT2, CT3, and User Management
- **Restricted From:** Client portal pages

### Client
- **Can Access:** Client portal pages only (My Loans, My Repayments, My Savings, My KYC)
- **Restricted From:** All staff and admin pages

### Portfolio Manager
- **Can Access:** CT1 + CT2 pages
- **Restricted From:** CT3, Admin, Client portals

### Compliance Officer
- **Can Access:** CT1 + CT2 + CT3 pages
- **Restricted From:** Admin, Client portals

### Loan Officer
- **Can Access:** CT1 + Loan Approval (CT3)
- **Restricted From:** Other CT3 pages, CT2, Admin, Client portals

### KYC Officer
- **Can Access:** CT1 + KYC Verification (CT3)
- **Restricted From:** Other CT3 pages, CT2, Admin, Client portals

### Loan Collector
- **Can Access:** CT1 + Loan Collection (CT3)
- **Restricted From:** Other CT3 pages, CT2, Admin, Client portals

### Savings Officer
- **Can Access:** CT1 + Savings Management (CT3)
- **Restricted From:** Other CT3 pages, CT2, Admin, Client portals

### Staff
- **Can Access:** CT1 pages only
- **Restricted From:** CT2, CT3, Admin, Client portals

---

## Implementation Details

**Protection Methods:**
1. **Page-level checks** - Each page verifies the user's role in `$_SESSION['role']`
2. **hasRole()** function - Checks session role with fallback to database query
3. **hasAnyRole()** function - Checks if user has any of multiple specified roles
4. **Client portal pages** - Restricted to Client role only
5. **CT2 pages** - Restricted to Admin + Portfolio Manager + Compliance Officer
6. **CT3 pages** - Each requires specific role (Loan Officer, KYC Officer, etc.)

**Enforcement Order:**
1. Authentication check (`isAuthenticated()`)
2. Session role verification
3. Specific role requirement per page
4. Access denied message if role doesn't match

---

## Verification Checklist

- ✅ Client pages restricted to Client role
- ✅ Admin pages restricted to Admin role
- ✅ CT1 pages restrict Client role
- ✅ CT2 pages restrict to Admin + Portfolio Manager + Compliance Officer
- ✅ CT3 pages restrict to specific roles
- ✅ hasRole() uses session role (fast path)
- ✅ All 22 navigation links have pages
- ✅ Role checks on all restricted pages

**Last Updated:** March 15, 2026
