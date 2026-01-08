<?php
/**
 * Sick Leave & Permission Request Submission API
 * POST /api/v1/leave/sick-permission/request.php
 * 
 * Handles submission of sick leave (Sakit) and permission (Izin) requests
 * with optional file upload for medical certificates
 */

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

require_once '../../../config/database.php';
require_once '../../../middleware/auth.php';

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Only allow POST
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
    exit();
}

// Authenticate user
$user = authenticate();
if (!$user) {
    http_response_code(401);
    echo json_encode(['success' => false, 'message' => 'Unauthorized']);
    exit();
}

try {
    $database = new Database();
    $db = $database->getConnection();
    
    // Get form data
    $leave_type = $_POST['leave_type'] ?? '';
    $start_date = $_POST['start_date'] ?? '';
    $end_date = $_POST['end_date'] ?? '';
    $reason = $_POST['reason'] ?? '';
    
    // Validate required fields
    if (empty($leave_type) || empty($start_date) || empty($end_date) || empty($reason)) {
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => 'Missing required fields',
            'error_code' => 'VALIDATION_ERROR'
        ]);
        exit();
    }
    
    // Validate leave type
    if (!in_array($leave_type, ['Sakit', 'Izin'])) {
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => 'Invalid leave type. Must be "Sakit" or "Izin"',
            'error_code' => 'INVALID_LEAVE_TYPE'
        ]);
        exit();
    }
    
    // Calculate total days
    $start = new DateTime($start_date);
    $end = new DateTime($end_date);
    $interval = $start->diff($end);
    $total_days = $interval->days + 1;
    
    // Validate date range (can only submit for today, yesterday, or 2 days ago)
    $today = new DateTime();
    $today->setTime(0, 0, 0);
    $two_days_ago = clone $today;
    $two_days_ago->modify('-2 days');
    
    if ($start < $two_days_ago || $start > $today) {
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => 'Can only submit for today, yesterday, or 2 days ago',
            'error_code' => 'INVALID_DATE_RANGE'
        ]);
        exit();
    }
    
    // Validate Izin (max 1 day)
    if ($leave_type === 'Izin' && $total_days > 1) {
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => 'Permission leave (Izin) max 1 day per request',
            'error_code' => 'VALIDATION_ERROR'
        ]);
        exit();
    }
    
    // Handle file upload for Sakit
    $attachment_path = null;
    if ($leave_type === 'Sakit') {
        // Check if attachment is required (>3 days)
        if ($total_days > 3 && !isset($_FILES['attachment'])) {
            http_response_code(400);
            echo json_encode([
                'success' => false,
                'message' => 'Medical certificate required for sick leave more than 3 days',
                'error_code' => 'ATTACHMENT_REQUIRED'
            ]);
            exit();
        }
        
        // Process file upload if provided
        if (isset($_FILES['attachment']) && $_FILES['attachment']['error'] === UPLOAD_ERR_OK) {
            $file = $_FILES['attachment'];
            $file_size = $file['size'];
            $file_tmp = $file['tmp_name'];
            $file_ext = strtolower(pathinfo($file['name'], PATHINFO_EXTENSION));
            
            // Validate file size (max 5MB)
            if ($file_size > 5 * 1024 * 1024) {
                http_response_code(400);
                echo json_encode([
                    'success' => false,
                    'message' => 'File size must be less than 5MB',
                    'error_code' => 'FILE_TOO_LARGE'
                ]);
                exit();
            }
            
            // Validate file type
            $allowed_extensions = ['jpg', 'jpeg', 'png', 'pdf'];
            if (!in_array($file_ext, $allowed_extensions)) {
                http_response_code(400);
                echo json_encode([
                    'success' => false,
                    'message' => 'Invalid file type. Allowed: JPG, PNG, PDF',
                    'error_code' => 'INVALID_FILE_TYPE'
                ]);
                exit();
            }
            
            // Create upload directory if it doesn't exist
            $upload_dir = '../../../assets/uploads/leave_attachments/';
            if (!file_exists($upload_dir)) {
                mkdir($upload_dir, 0755, true);
            }
            
            // Generate unique filename
            $new_filename = 'leave_' . uniqid() . '.' . $file_ext;
            $upload_path = $upload_dir . $new_filename;
            
            // Move uploaded file
            if (move_uploaded_file($file_tmp, $upload_path)) {
                $attachment_path = $new_filename;
            } else {
                http_response_code(500);
                echo json_encode([
                    'success' => false,
                    'message' => 'Failed to upload file',
                    'error_code' => 'UPLOAD_FAILED'
                ]);
                exit();
            }
        }
    }
    
    // Get employee_id from user
    $stmt = $db->prepare("SELECT employee_id FROM users WHERE user_id = ?");
    $stmt->execute([$user['user_id']]);
    $employee = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if (!$employee) {
        http_response_code(404);
        echo json_encode([
            'success' => false,
            'message' => 'Employee not found'
        ]);
        exit();
    }
    
    // Get leave_type_id
    $stmt = $db->prepare("SELECT leave_type_id FROM leave_types WHERE leave_name = ?");
    $stmt->execute([$leave_type]);
    $leave_type_data = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if (!$leave_type_data) {
        http_response_code(404);
        echo json_encode([
            'success' => false,
            'message' => 'Leave type not found'
        ]);
        exit();
    }
    
    // Check for duplicate requests
    $stmt = $db->prepare("
        SELECT COUNT(*) as count 
        FROM leave_requests 
        WHERE employee_id = ? 
        AND ((start_date <= ? AND end_date >= ?) OR (start_date <= ? AND end_date >= ?))
        AND status != 'Rejected'
    ");
    $stmt->execute([
        $employee['employee_id'],
        $end_date, $start_date,
        $start_date, $end_date
    ]);
    $duplicate = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if ($duplicate['count'] > 0) {
        http_response_code(400);
        echo json_encode([
            'success' => false,
            'message' => 'You already have a leave request for this date range',
            'error_code' => 'DUPLICATE_REQUEST'
        ]);
        exit();
    }
    
    // Insert leave request
    $stmt = $db->prepare("
        INSERT INTO leave_requests 
        (employee_id, leave_type_id, start_date, end_date, days_requested, reason, attachment, status, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, 'Pending', NOW())
    ");
    
    $stmt->execute([
        $employee['employee_id'],
        $leave_type_data['leave_type_id'],
        $start_date,
        $end_date,
        $total_days,
        $reason,
        $attachment_path
    ]);
    
    $request_id = $db->lastInsertId();
    
    // Return success response
    http_response_code(201);
    echo json_encode([
        'success' => true,
        'message' => "$leave_type request submitted successfully",
        'data' => [
            'request_id' => $request_id,
            'leave_type' => $leave_type,
            'start_date' => $start_date,
            'end_date' => $end_date,
            'total_days' => $total_days,
            'status' => 'Pending',
            'has_attachment' => !empty($attachment_path),
            'message' => 'Your request is pending approval'
        ]
    ]);
    
} catch (Exception $e) {
    error_log("Sick/Permission request error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Server error: ' . $e->getMessage()
    ]);
}
