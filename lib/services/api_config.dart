class ApiConfig {
  // Base URL - Update this with your server IP/domain
  // Examples:
  // - Local development: 'http://localhost/hrm/api/v1'
  // - LAN (same network): 'http://192.168.1.42/hrm/api/v1'
  // - Production: 'https://yourdomain.com/hrm/api/v1'
  //
  // IMPORTANT: Make sure the backend server is running and accessible!
  // Test by opening: http://YOUR_IP/hrm/ in browser
  static const String baseUrl = 'http://192.168.1.42/hrm/api/v1';

  // Authentication Endpoints
  static const String login = '/auth/login.php';
  static const String me = '/auth/me.php';
  static const String logout = '/auth/logout.php';

  // Dashboard Endpoint
  static const String dashboard = '/dashboard.php';

  // Attendance Endpoints
  static const String offices = '/attendance/offices.php';
  static const String shiftInfo = '/attendance/shift-info.php';
  static const String checkIn = '/attendance/check-in.php';
  static const String checkOut = '/attendance/check-out.php';
  static const String todayAttendance = '/attendance/today.php';
  static const String attendanceHistory = '/attendance/history.php';
  static const String correctionRequest = '/attendance/correction/request.php';
  static const String correctionRequests =
      '/attendance/correction/requests.php';

  // Leave Endpoints
  static const String leaveBalance = '/leave/balance.php';
  static const String leaveRequests = '/leave/requests.php';
  static const String submitLeave = '/leave/request.php';
  static const String sickPermissionRequest =
      '/leave/sick-permission/request.php';
  static const String sickPermissionRequests =
      '/leave/sick-permission/requests.php';

  // Payroll Endpoints
  static const String payrollSlips = '/payroll/slips.php';
  static const String payrollSlip = '/payroll/slip.php';
  static const String latestPayroll = '/payroll/latest.php';

  // Contract Endpoints
  static const String contractsList = '/contracts/list.php';
  static const String contractDetail = '/contracts/detail.php';
  static const String activeContract = '/contracts/active.php';

  // Profile Endpoints
  static const String profile = '/profile/index.php';
  static const String completeProfile = '/profile/complete.php';
  static const String updateProfile = '/profile/update.php';
  static const String changePassword = '/profile/change-password.php';

  // Headers
  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  static Map<String, String> authHeaders(String token) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      };

  // Helper to build full photo URL from path
  static String? getPhotoUrl(String? photoPath) {
    if (photoPath == null || photoPath.isEmpty) {
      print('📸 Photo path is null or empty');
      return null;
    }

    print('📸 Original photo path: $photoPath');

    // If already a full URL, return as is
    if (photoPath.startsWith('http://') || photoPath.startsWith('https://')) {
      print('📸 Already full URL: $photoPath');
      return photoPath;
    }

    // Remove leading slash if present
    final path = photoPath.startsWith('/') ? photoPath.substring(1) : photoPath;

    // Get server base URL (without /hrm/api/v1)
    // From: http://192.168.1.42/hrm/api/v1
    // To: http://192.168.1.42
    final serverBase = baseUrl.split('/hrm/').first;
    final fullUrl = '$serverBase/$path';

    print('📸 Server base: $serverBase');
    print('📸 Final photo URL: $fullUrl');

    return fullUrl;
  }
}
