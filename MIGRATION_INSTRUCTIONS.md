# Loan Repayment Dashboard - Migration Instructions

## Overview
This document provides step-by-step instructions to set up the loan repayment dashboard with proper database schema and test data.

## Prerequisites
- Access to Supabase SQL Editor or PostgreSQL client
- `schema.sql` has already been executed (creates base tables)
- PHP application is configured and running

## Migration Steps

### Step 1: Execute Base Schema (IF NOT ALREADY DONE)
**File:** `Micro_Financial-main/schema.sql`

Copy and paste the entire content into your Supabase SQL Editor and run it. This creates:
- All base tables (users, clients, loans, installments, repayments, etc.)
- 9 user roles
- 9 test user accounts
- Indexes for performance

### Step 2: Execute Schema Fixes and Enhancements
**File:** `REPAYMENT_TABLE_FIXES.sql` (from workspace root)

This migration:
1. **Adds missing columns** to support the loan repayment workflow:
   - `installments.client_id` - Direct reference to client
   - `repayments.receipt_number` - Receipt tracking
   - `repayments.client_id` - Direct client reference
   - `repayments.status` - Payment status
   - `loan` table fields for workflow tracking

2. **Populates foreign keys** from related tables

3. **Creates indexes** for performance

4. **Inserts test data:**
   - 1 test client ("Test Client")
   - 1 test loan (₱50,000 @ 12.5% for 12 months)
   - 2 test installments (₱4,166.67 each)

**To Execute:**
```sql
-- Copy entire REPAYMENT_TABLE_FIXES.sql
-- Paste into Supabase SQL Editor
-- Click "Run"
-- Wait for completion (should show no errors)
```

## Verification

After running both migrations, verify the setup by running these queries in Supabase:

```sql
-- Check table structure
SELECT column_name, data_type 
FROM information_schema.columns 
WHERE table_name IN ('loan', 'installments', 'repayments')
ORDER BY table_name, ordinal_position;

-- Check test data
SELECT COUNT(*) as loan_count FROM loan;
SELECT COUNT(*) as installment_count FROM installments;
SELECT COUNT(*) as client_count FROM clients WHERE first_name = 'Test';

-- Check sample loan details
SELECT l.loan_id, l.loan_amount, l.current_balance, 
       c.first_name, c.last_name, c.client_id
FROM loan l
LEFT JOIN clients c ON l.client_id = c.client_id
LIMIT 1;

-- Check installments for that loan
SELECT i.installment_id, i.installment_number, i.due_date, 
       i.amount_due, i.status, i.client_id
FROM installments i
WHERE i.loan_id = (SELECT loan_id FROM loan LIMIT 1)
ORDER BY i.installment_number;
```

## Dashboard Access

Once migrations are complete:

1. **Log in** to the application with any test user account:
   - Username: `admin` / Password: (check VALID_CREDENTIALS.md)
   - Role: Admin (has access to all pages)

2. **Navigate** to: **Loan Repayment** page
   - From sidebar: **CLIENT SERVICES → Loan Repayment**

3. **Expected Dashboard Display:**
   - **Active Loans:** 1
   - **Paid Installments:** 0
   - **Overdue:** 0
   - **Total Collected:** ₱0.00
   - **Installments Table:** Shows 2 rows with:
     - Loan ID: (numeric)
     - Client: Test Client
     - Amount: ₱50,000.00
     - Balance: ₱50,000.00
     - Installment: #1/12 and #2/12
     - Due Date: (30 and 60 days from now)
     - Amount Due: ₱4,166.67
     - Status: Pending

## Troubleshooting

### Issue: "column does not exist" errors
**Solution:** Run `REPAYMENT_TABLE_FIXES.sql` first. The base schema may be missing required columns.

### Issue: Dashboard shows "N/A" or "Unknown Client"
**Possible Causes:**
1. Test data wasn't inserted (run the full migration)
2. Client JOIN is failing (run verification queries above)
3. Clear browser cache and reload

**Fix:** Check that test data exists:
```sql
SELECT * FROM loan LIMIT 1;
SELECT * FROM installments LIMIT 1;
```

### Issue: "No active installments" message (empty table)
**Possible Cause:** Test data not inserted or installments status not in ('pending', 'overdue')

**Fix:** Verify and update installments status:
```sql
UPDATE installments SET status = 'pending' 
WHERE status NOT IN ('pending', 'overdue', 'paid');

-- Then verify
SELECT COUNT(*) FROM installments WHERE status IN ('pending', 'overdue');
```

### Issue: Table shows "undefined" values for amounts
**Solution:**
1. Ensure `REPAYMENT_TABLE_FIXES.sql` was executed completely
2. Check that `loan.current_balance` and `installments.amount_due` columns exist
3. Clear browser cache and do a hard refresh (Ctrl+Shift+R)

## Next Steps

After successful setup:

1. **Test AJAX endpoints:**
   - Click "Process Payment" button on any installment
   - Try "Generate Repayment Schedule" for a loan
   - Send payment reminders

2. **Create more test data manually** in Supabase if desired

3. **Test different user roles:**
   - Admin: Full access
   - Portfolio Manager: Can view and manage loans
   - Loan Officer: Can process disbursements
   - Loan Collector: Can record repayments

## Files Involved

- `Micro_Financial-main/schema.sql` - Base database schema
- `REPAYMENT_TABLE_FIXES.sql` - Schema enhancements and test data
- `Micro_Financial-main/loan_repayment.php` - Dashboard and workflow implementation
- Database: Supabase PostgreSQL instance

## Support

If migrations fail:
1. Check Supabase error message
2. Verify all previous migrations completed successfully
3. Run verification queries to identify missing tables/columns
4. Re-run `REPAYMENT_TABLE_FIXES.sql` (it uses `IF NOT EXISTS` so it's safe to re-run)
