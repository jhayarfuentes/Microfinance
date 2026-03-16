# Quick Setup Checklist - Loan Repayment Dashboard

## Current Status: 🔴 NEEDS MIGRATION

The dashboard code is **complete and validated**, but requires database setup to display data.

---

## ✅ COMPLETED
- [x] PHP file created: `loan_repayment.php`
- [x] PHP syntax validated (no errors)
- [x] JavaScript rendering fixed (no "undefined" values)
- [x] Data type handling improved
- [x] Schema fixes prepared: `REPAYMENT_TABLE_FIXES.sql`
- [x] Migration instructions documented: `MIGRATION_INSTRUCTIONS.md`

## 🔴 NEEDS YOUR ACTION

### 1. Execute Base Schema (If Not Done)
```
File: Micro_Financial-main/schema.sql
Where: Supabase SQL Editor
What: Copy entire file → Paste → Click "Run"
Status: ⏳ NEEDS TO RUN
```

### 2. Execute Schema Fixes & Test Data
```
File: REPAYMENT_TABLE_FIXES.sql
Where: Supabase SQL Editor
What: Copy entire file → Paste → Click "Run"
Status: ⏳ NEEDS TO RUN
Time: ~2-5 seconds
```

### 3. Reload Dashboard
```
URL: http://localhost/Micro_Financial/Micro_Financial-main/loan_repayment.php
Expected: 
  ✓ Active Loans: 1
  ✓ Installment table shows 2 rows with Test Client
  ✓ No "undefined" values
  ✓ Amounts show properly (₱50,000.00, ₱4,166.67, etc.)
```

---

## Execution Steps

### Step 1: Open Supabase SQL Editor
- Go to: https://supabase.com → Your Project → SQL Editor
- Or use Tools → PostgreSQL Client

### Step 2: Run Base Schema (ONCE ONLY)
```sql
-- Copy all content from: Micro_Financial-main/schema.sql
-- Paste into SQL Editor
-- Click "Run"
```

### Step 3: Run Schema Fixes (CAN BE RUN MULTIPLE TIMES)
```sql
-- Copy all content from: REPAYMENT_TABLE_FIXES.sql (workspace root)
-- Paste into SQL Editor
-- Click "Run"
```

### Step 4: Test Dashboard
```
1. Open browser
2. Go to: localhost/Micro_Financial/Micro_Financial-main/loan_repayment.php
3. Should see:
   - Active Loans: 1
   - Dashboard with stats
   - Table showing Test Client's installments
```

---

## Expected Output After Migration

### Stat Cards
```
Active Loans        → 1
Paid Installments   → 0
Overdue             → 0
Total Collected     → ₱0.00
```

### Loan Repayment Table
| Loan ID | Client | Amount | Balance | Inst # | Due Date | Amount Due | Status |
|---------|--------|--------|---------|--------|----------|------------|--------|
| 1 | Test Client | ₱50,000.00 | ₱50,000.00 | #1/12 | ~30 days | ₱4,166.67 | Pending |
| 1 | Test Client | ₱50,000.00 | ₱50,000.00 | #2/12 | ~60 days | ₱4,166.67 | Pending |

---

## Troubleshooting

### If Dashboard Shows "N/A" or "Unknown Client"
- [ ] Did you run BOTH migration files?
- [ ] Check Supabase console for error messages
- [ ] Run verification queries (see MIGRATION_INSTRUCTIONS.md)
- [ ] Clear browser cache and reload

### If SQL Errors Occur
- [ ] Check error message
- [ ] Common errors are listed in MIGRATION_INSTRUCTIONS.md
- [ ] Fixes use `IF NOT EXISTS` so safe to re-run

### If Still Seeing "undefined"
- [ ] Verify test data was inserted: `SELECT * FROM loan;`
- [ ] Check that installments exist: `SELECT * FROM installments;`
- [ ] Reload page with hard refresh (Ctrl+Shift+R)

---

## Files Ready to Deploy

| File | Purpose | Status |
|------|---------|--------|
| `Micro_Financial-main/loan_repayment.php` | Dashboard implementation | ✅ Ready |
| `Micro_Financial-main/schema.sql` | Base schema | ✅ Ready |
| `REPAYMENT_TABLE_FIXES.sql` | Schema enhancements + test data | ✅ Ready |
| `MIGRATION_INSTRUCTIONS.md` | Detailed setup guide | ✅ Ready |

---

## Next Steps (After Migration)

1. ✅ Run migration files (above)
2. ✅ Verify dashboard displays correctly
3. 🔄 Test AJAX endpoints (Process Payment, Generate Schedule, etc.)
4. 🔄 Create additional test loans/clients
5. 🔄 Test with different user roles (Admin, Portfolio Manager, Loan Officer)
6. 🔄 Implement remaining pages (fund_allocation.php, loan_application.php integration)

---

## Questions?

- Detailed SQL instructions: See `MIGRATION_INSTRUCTIONS.md`
- Dashboard code structure: See `loan_repayment.php` comments
- Database schema: See `schema.sql`

Last Updated: March 16, 2026
