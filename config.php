<?php
/**
 * Supabase Database Configuration
 * Micro_Financial Application
 */

// Supabase Connection Settings
define('SUPABASE_HOST', 'https://lvvfsgkxpulbpwrpyhuf.supabase.co');
define('SUPABASE_DB_HOST', 'db.lvvfsgkxpulbpwrpyhuf.supabase.co');
define('SUPABASE_DB_PORT', 5432);
define('SUPABASE_DB_NAME', 'postgres');
define('SUPABASE_DB_USER', 'postgres');
define('SUPABASE_DB_PASSWORD', 'Root@040_103');

// API Keys
define('SUPABASE_PUBLISHABLE_KEY', 'sb_publishable_Iw2hqiH9ARplKqsW0ojTbA_o6MXUZAc');
define('SUPABASE_SECRET_KEY', 'sb_secret_xW9b0PxZFaF1Ab7oAu_c7Q_kBjTsf4K');

// Application Settings
define('APP_NAME', 'Micro_Financial');
define('APP_ENV', 'development'); // development, production
define('DEBUG_MODE', true);

// Timezone
date_default_timezone_set('UTC');

// Error logging
if (APP_ENV === 'production') {
    error_reporting(E_ALL & ~E_NOTICE & ~E_DEPRECATED);
    ini_set('display_errors', 0);
    ini_set('log_errors', 1);
    ini_set('error_log', __DIR__ . '/../logs/error.log');
} else {
    error_reporting(E_ALL);
    ini_set('display_errors', 0);  // Prevent HTML errors from breaking JSON response
    ini_set('log_errors', 1);
    ini_set('error_log', __DIR__ . '/../logs/error.log');
}

// Custom error handler to return JSON for API errors
set_error_handler(function($errno, $errstr, $errfile, $errline) {
    log_message('ERROR', "[$errno] $errstr in $errfile:$errline");
    if (php_sapi_name() !== 'cli' && strpos($_SERVER['REQUEST_URI'] ?? '', '.php') !== false) {
        header('Content-Type: application/json; charset=utf-8');
        http_response_code(500);
        echo json_encode([
            'status' => 500,
            'success' => false,
            'message' => APP_ENV === 'development' ? "[$errno] $errstr" : 'An error occurred',
            'data' => null
        ]);
        exit;
    }
    return false;
});

// Custom exception handler to return JSON
set_exception_handler(function($exception) {
    log_message('ERROR', 'Uncaught exception: ' . $exception->getMessage());
    if (php_sapi_name() !== 'cli') {
        header('Content-Type: application/json; charset=utf-8');
        http_response_code(500);
        echo json_encode([
            'status' => 500,
            'success' => false,
            'message' => APP_ENV === 'development' ? $exception->getMessage() : 'An error occurred',
            'data' => null
        ]);
        exit;
    }
});

// Handle fatal errors
register_shutdown_function(function() {
    $error = error_get_last();
    if ($error && in_array($error['type'], [E_ERROR, E_CORE_ERROR, E_COMPILE_ERROR, E_PARSE])) {
        log_message('ERROR', "Fatal error [{$error['type']}]: {$error['message']} in {$error['file']}:{$error['line']}");
        if (php_sapi_name() !== 'cli' && !headers_sent()) {
            header('Content-Type: application/json; charset=utf-8');
            http_response_code(500);
            echo json_encode([
                'status' => 500,
                'success' => false,
                'message' => APP_ENV === 'development' ? $error['message'] : 'A fatal error occurred',
                'data' => null
            ]);
        }
    }
});

// Session configuration
session_start();
if (!isset($_SESSION['user_id'])) {
    $_SESSION['user_id'] = null;
}

// CORS Headers
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, PUT, DELETE, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type, Authorization');
header('Content-Type: application/json; charset=utf-8');

// Helper function to log messages
function log_message($level, $message) {
    $log_file = __DIR__ . '/../logs/app.log';
    if (!file_exists(dirname($log_file))) {
        mkdir(dirname($log_file), 0755, true);
    }
    $timestamp = date('Y-m-d H:i:s');
    $log_entry = "[$timestamp] [$level] $message" . PHP_EOL;
    file_put_contents($log_file, $log_entry, FILE_APPEND);
}

// Helper function for response formatting
function send_response($statusCode, $data = null, $message = '') {
    header('Content-Type: application/json; charset=utf-8');
    http_response_code($statusCode);
    
    $response = [
        'status' => $statusCode,
        'success' => ($statusCode >= 200 && $statusCode < 300),
        'message' => $message,
        'data' => $data
    ];
    
    echo json_encode($response, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE);
    exit;
}

// Helper function for error handling
function handle_error($code, $message, $file = '', $line = '') {
    log_message('ERROR', "Code: $code | Message: $message | File: $file | Line: $line");
    if (DEBUG_MODE) {
        send_response(500, null, $message);
    } else {
        send_response(500, null, 'An error occurred. Please try again later.');
    }
}

// Note: Error handlers are set above via set_error_handler(), set_exception_handler(), and register_shutdown_function()
