# Sick Leave & Permission Request API - Backend Setup

## Overview
This directory contains the backend PHP API files for the Sick Leave & Permission Request feature.

## Files
- `sick_permission_schema.sql` - Database schema updates
- `request.php` - Submit sick leave/permission request endpoint
- `requests.php` - Get request history endpoint

## Installation Steps

### 1. Database Setup
Run the SQL schema in phpMyAdmin or MySQL command line:
```bash
mysql -u your_username -p your_database < sick_permission_schema.sql
```

Or manually execute the SQL statements in phpMyAdmin.

### 2. Create Upload Directory
Create the directory for medical certificate uploads:

**Windows (Command Prompt):**
```cmd
cd C:\xampp\htdocs\hrm
mkdir assets\uploads\leave_attachments
```

**Linux/Mac:**
```bash
cd /path/to/hrm
mkdir -p assets/uploads/leave_attachments
chmod 755 assets/uploads/leave_attachments
```

### 3. Copy API Files
Copy the PHP files to your backend directory:

**From:** `mobile_hris/backend_api/`
**To:** `hrm/api/v1/leave/sick-permission/`

Directory structure should be:
```
hrm/
├── api/
│   └── v1/
│       └── leave/
│           └── sick-permission/
│               ├── request.php
│               └── requests.php
├── assets/
│   └── uploads/
│       └── leave_attachments/
└── config/
    └── database.php
```

### 4. Verify Endpoints
Test the endpoints using Postman or cURL:

**Submit Sick Leave (with attachment):**
```bash
curl -X POST http://localhost/hrm/api/v1/leave/sick-permission/request.php \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -F "leave_type=Sakit" \
  -F "start_date=2026-01-07" \
  -F "end_date=2026-01-11" \
  -F "reason=Demam tinggi" \
  -F "attachment=@/path/to/medical_cert.pdf"
```

**Get Requests:**
```bash
curl -X GET "http://localhost/hrm/api/v1/leave/sick-permission/requests.php?leave_type=Sakit" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## API Endpoints

### POST /api/v1/leave/sick-permission/request.php
Submit sick leave or permission request

**Parameters:**
- `leave_type` (required): "Sakit" or "Izin"
- `start_date` (required): YYYY-MM-DD format
- `end_date` (required): YYYY-MM-DD format
- `reason` (required): Reason for leave
- `attachment` (optional): Medical certificate file (required for Sakit >3 days)

**Validation Rules:**
- Sakit: Max 3 days without certificate, >3 days requires attachment
- Izin: Max 1 day per request
- Can only submit for today, yesterday, or 2 days ago
- File formats: JPG, PNG, PDF (max 5MB)

### GET /api/v1/leave/sick-permission/requests.php
Get request history

**Query Parameters:**
- `leave_type` (optional): Filter by "Sakit" or "Izin"
- `status` (optional): Filter by "Pending", "Approved", "Rejected"
- `page` (optional): Page number (default: 1)
- `limit` (optional): Items per page (default: 50)

## Troubleshooting

### File Upload Errors
1. Check PHP upload settings in `php.ini`:
   ```ini
   upload_max_filesize = 5M
   post_max_size = 6M
   ```

2. Verify directory permissions:
   ```bash
   chmod 755 assets/uploads/leave_attachments
   ```

3. Check Apache/Nginx user has write access

### Database Errors
1. Verify `leave_types` table has "Sakit" and "Izin" entries
2. Check `leave_requests` table has `attachment` column
3. Ensure foreign keys are properly set up

### Authentication Errors
1. Verify JWT token is valid
2. Check `middleware/auth.php` is working correctly
3. Ensure Authorization header is being sent

## Security Notes
- All endpoints require authentication
- File uploads are validated for type and size
- SQL injection protection via prepared statements
- Duplicate request detection
- Date range validation

## Support
For issues or questions, check the main API documentation or contact the development team.
