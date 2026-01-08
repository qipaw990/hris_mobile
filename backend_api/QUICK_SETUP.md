# Backend Deployment Quick Guide

## 📦 Files to Copy

Copy these files from `mobile_hris/backend_api/` to your backend server:

### 1. Database Schema
**File:** `sick_permission_schema.sql`  
**Action:** Run in phpMyAdmin or MySQL

### 2. API Endpoints
**Files:**
- `request.php` → Copy to `/hrm/api/v1/leave/sick-permission/request.php`
- `requests.php` → Copy to `/hrm/api/v1/leave/sick-permission/requests.php`

## 🚀 Quick Setup (3 Steps)

### Step 1: Database
```sql
-- Run in phpMyAdmin
ALTER TABLE leave_requests ADD COLUMN attachment VARCHAR(255) DEFAULT NULL AFTER reason;

INSERT IGNORE INTO leave_types (leave_name, max_days, description, created_at) VALUES
('Sakit', 365, 'Sick leave - requires medical certificate if more than 3 days', NOW()),
('Izin', 12, 'Permission leave - maximum 1 day per request', NOW());
```

### Step 2: Create Upload Directory
**Windows (XAMPP):**
```cmd
cd C:\xampp\htdocs\hrm
mkdir assets\uploads\leave_attachments
```

**Linux/Mac:**
```bash
cd /var/www/html/hrm
mkdir -p assets/uploads/leave_attachments
chmod 755 assets/uploads/leave_attachments
```

### Step 3: Copy API Files
Create directory structure:
```
hrm/
└── api/
    └── v1/
        └── leave/
            └── sick-permission/
                ├── request.php    ← Copy here
                └── requests.php   ← Copy here
```

## ✅ Verify Installation

Test with cURL:
```bash
# Test submit endpoint
curl -X POST http://localhost/hrm/api/v1/leave/sick-permission/request.php \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -F "leave_type=Izin" \
  -F "start_date=2026-01-08" \
  -F "end_date=2026-01-08" \
  -F "reason=Keperluan keluarga"

# Test get requests endpoint
curl -X GET "http://localhost/hrm/api/v1/leave/sick-permission/requests.php" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

## 📱 Mobile App Configuration

The mobile app is already configured! Just make sure your backend is accessible at the IP address in `api_config.dart`:

Current setting: `http://192.168.1.42/hrm/api/v1`

If you need to change it, edit:
```dart
// lib/services/api_config.dart
static const String baseUrl = 'http://YOUR_IP/hrm/api/v1';
```

## 🔧 Troubleshooting

### Upload Errors
Check `php.ini`:
```ini
upload_max_filesize = 5M
post_max_size = 6M
```

Restart Apache after changes.

### Permission Errors
```bash
chmod 755 assets/uploads/leave_attachments
chown www-data:www-data assets/uploads/leave_attachments  # Linux
```

### Database Errors
Verify tables exist:
```sql
SHOW COLUMNS FROM leave_requests LIKE 'attachment';
SELECT * FROM leave_types WHERE leave_name IN ('Sakit', 'Izin');
```

## 📞 Support

See full documentation in `backend_api/README.md`
