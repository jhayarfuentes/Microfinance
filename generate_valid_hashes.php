<?php
/**
 * Generate Valid Bcrypt Password Hashes
 */

$testUsers = [
    ['username' => 'admin', 'password' => 'Admin@123456'],
    ['username' => 'branch_manager', 'password' => 'Manager@123456'],
    ['username' => 'kyc_officer', 'password' => 'KYC@123456'],
    ['username' => 'loan_officer', 'password' => 'Loan@123456'],
    ['username' => 'teller', 'password' => 'Teller@123456'],
    ['username' => 'collector', 'password' => 'Collector@123456'],
    ['username' => 'savings_officer', 'password' => 'Savings@123456'],
    ['username' => 'compliance_officer', 'password' => 'Compliance@123456'],
    ['username' => 'client_demo', 'password' => 'Client@123456'],
];

echo "=== VALID BCRYPT PASSWORD HASHES ===\n\n";

foreach ($testUsers as $idx => $user) {
    $hash = password_hash($user['password'], PASSWORD_BCRYPT);
    $email = $user['username'] . '@microfinance.local';
    
    echo "User #" . ($idx + 1) . ": " . $user['username'] . "\n";
    echo "Password: " . $user['password'] . "\n";
    echo "Hash: " . $hash . "\n";
    echo "Email: " . $email . "\n";
    echo str_repeat("-", 100) . "\n\n";
}

echo "\n=== SQL INSERT STATEMENTS ===\n\n";

foreach ($testUsers as $user) {
    $hash = password_hash($user['password'], PASSWORD_BCRYPT);
    $email = $user['username'] . '@microfinance.local';
    
    echo "('$user[username]', '$email', '$hash'),\n";
}

echo "\n";
?>
