<?php
/**
 * Sick Leave & Permission Requests History API
 * GET /api/v1/leave/sick-permission/requests.php
 * 
 * Retrieves sick leave and permission request history with filtering
 */

header('Content-Type: application/json');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET');
header('Access-Control-Allow-Headers: Content-Type, Authorization');

require_once '../../../config/database.php';
require_once '../../../middleware/auth.php';

// Handle preflight requests
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit();
}

// Only allow GET
if ($_SERVER['REQUEST_METHOD'] !== 'GET') {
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
    
    // Get query parameters
    $leave_type = $_GET['leave_type'] ?? null;
    $status = $_GET['status'] ?? null;
    $page = isset($_GET['page']) ? (int)$_GET['page'] : 1;
    $limit = isset($_GET['limit']) ? (int)$_GET['limit'] : 50;
    $offset = ($page - 1) * $limit;
    
    // Build query
    $where_clauses = ["lr.employee_id = ?"];
    $params = [$employee['employee_id']];
    
    // Filter by leave type
    if ($leave_type && in_array($leave_type, ['Sakit', 'Izin'])) {
        $where_clauses[] = "lt.leave_name = ?";
        $params[] = $leave_type;
    } else if ($leave_type) {
        // If leave_type is provided but invalid, only show Sakit and Izin
        $where_clauses[] = "lt.leave_name IN ('Sakit', 'Izin')";
    } else {
        // Default: only show Sakit and Izin
        $where_clauses[] = "lt.leave_name IN ('Sakit', 'Izin')";
    }
    
    // Filter by status
    if ($status && in_array($status, ['Pending', 'Approved', 'Rejected'])) {
        $where_clauses[] = "lr.status = ?";
        $params[] = $status;
    }
    
    $where_sql = implode(' AND ', $where_clauses);
    
    // Get total count
    $count_query = "
        SELECT COUNT(*) as total
        FROM leave_requests lr
        JOIN leave_types lt ON lr.leave_type_id = lt.leave_type_id
        WHERE $where_sql
    ";
    
    $stmt = $db->prepare($count_query);
    $stmt->execute($params);
    $total_records = $stmt->fetch(PDO::FETCH_ASSOC)['total'];
    
    // Get requests
    $query = "
        SELECT 
            lr.leave_request_id as id,
            lt.leave_name as leave_type,
            lr.start_date,
            lr.end_date,
            lr.days_requested as total_days,
            lr.reason,
            lr.status,
            lr.attachment,
            lr.created_at,
            lr.approved_at,
            lr.rejection_reason,
            CONCAT(u.first_name, ' ', u.last_name) as approved_by
        FROM leave_requests lr
        JOIN leave_types lt ON lr.leave_type_id = lt.leave_type_id
        LEFT JOIN users u ON lr.approved_by = u.user_id
        WHERE $where_sql
        ORDER BY lr.created_at DESC
        LIMIT ? OFFSET ?
    ";
    
    $params[] = $limit;
    $params[] = $offset;
    
    $stmt = $db->prepare($query);
    $stmt->execute($params);
    $requests = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Format requests
    $formatted_requests = array_map(function($request) {
        $has_attachment = !empty($request['attachment']);
        $attachment_url = null;
        
        if ($has_attachment) {
            // Generate full URL for attachment
            $protocol = isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on' ? 'https' : 'http';
            $host = $_SERVER['HTTP_HOST'];
            $base_path = str_replace('/api/v1/leave/sick-permission/requests.php', '', $_SERVER['SCRIPT_NAME']);
            $attachment_url = "$protocol://$host$base_path/assets/uploads/leave_attachments/{$request['attachment']}";
        }
        
        return [
            'id' => (int)$request['id'],
            'leave_type' => $request['leave_type'],
            'start_date' => $request['start_date'],
            'end_date' => $request['end_date'],
            'total_days' => (int)$request['total_days'],
            'reason' => $request['reason'],
            'status' => $request['status'],
            'has_attachment' => $has_attachment,
            'attachment_url' => $attachment_url,
            'created_at' => $request['created_at'],
            'approved_at' => $request['approved_at'],
            'approved_by' => $request['approved_by'],
            'rejection_reason' => $request['rejection_reason']
        ];
    }, $requests);
    
    // Calculate pagination
    $total_pages = ceil($total_records / $limit);
    
    // Return response
    http_response_code(200);
    echo json_encode([
        'success' => true,
        'message' => 'Requests retrieved successfully',
        'data' => [
            'requests' => $formatted_requests,
            'pagination' => [
                'current_page' => $page,
                'total_records' => (int)$total_records,
                'total_pages' => $total_pages,
                'per_page' => $limit
            ]
        ]
    ]);
    
} catch (Exception $e) {
    error_log("Get sick/permission requests error: " . $e->getMessage());
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'Server error: ' . $e->getMessage()
    ]);
}
