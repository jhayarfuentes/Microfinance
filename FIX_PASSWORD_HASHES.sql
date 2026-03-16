-- ============================================================
-- UPDATE INVALID PASSWORD HASHES WITH VALID BCRYPT HASHES
-- Run this in Supabase SQL Editor to fix the login credentials
-- ============================================================

UPDATE users SET password_hash = '$2y$12$.CGL1dNdA2yJRRFvK0EMvulGna3B7LW2s9OLh4lIvqL4TGCcXFF4i' WHERE username = 'admin';

UPDATE users SET password_hash = '$2y$12$JB51XaLny2NfEkbNbUzUlOseZzSNkKjB85nPt55r0kIF7rVQTOLcS' WHERE username = 'branch_manager';

UPDATE users SET password_hash = '$2y$12$/QUMAUPKaZXubC6UTJDAoeckNwoGVWeempiAVhJeAVcmz558u8vYi' WHERE username = 'kyc_officer';

UPDATE users SET password_hash = '$2y$12$pqJZYUuWVMAdV3Ns3S2vFOdbJKkQREcAPTOTMiV9rEvdsscEvVmju' WHERE username = 'loan_officer';

UPDATE users SET password_hash = '$2y$12$3YD3.HEWiUcEXSr37LEKJuodApiI20G6NgWynH04Ol1vYWBXsAlDS' WHERE username = 'teller';

UPDATE users SET password_hash = '$2y$12$0nfrhsCO4pFOgeM354p/4ehYZt1EXllCaLJZ6ALJiuCMztCJBAuUG' WHERE username = 'collector';

UPDATE users SET password_hash = '$2y$12$hqCoN0L6fJ9.LCI8lzag4.OFhu1loa479cqtMYYGOnzqJzF5gCIfu' WHERE username = 'savings_officer';

UPDATE users SET password_hash = '$2y$12$ZXoKffl5OoPKOUyvyegSpOSa9jGRUYO0TKWTx3P/FwxuDe7mq3hNS' WHERE username = 'compliance_officer';

UPDATE users SET password_hash = '$2y$12$wHLznq5ju.eG/tMoYiZAI.i5OycGa.fdJRbl1PCSIh1joUcB2oOGa' WHERE username = 'client_demo';

-- Verify the updates
SELECT username, email, LENGTH(password_hash) as hash_length FROM users WHERE username IN ('admin', 'branch_manager', 'kyc_officer', 'loan_officer', 'teller', 'collector', 'savings_officer', 'compliance_officer', 'client_demo') ORDER BY username;
