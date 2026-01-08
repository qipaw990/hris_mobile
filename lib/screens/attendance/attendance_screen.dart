import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:intl/intl.dart';
import '../../services/attendance_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_alert.dart';
import '../../models/attendance_model.dart';
import '../../models/shift_info_model.dart';
import 'attendance_history_screen.dart';
import 'attendance_correction_request_screen.dart';
import 'attendance_correction_list_screen.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  final _attendanceService = AttendanceService();
  bool _isLoading = false;
  TodayAttendanceResponse? _todayAttendance;
  ShiftInfoModel? _shiftInfo;
  Position? _currentPosition;
  List<dynamic> _offices = [];
  DateTime _currentTime = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadData();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    // Load shift info
    final shiftResult = await _attendanceService.getShiftInfo();
    if (mounted && shiftResult['success']) {
      _shiftInfo = shiftResult['data'];
    }

    // Load offices
    final officesResult = await _attendanceService.getOfficeLocations();
    if (mounted && officesResult['success']) {
      _offices = officesResult['data'];
    }

    // Load today's attendance
    final attendanceResult = await _attendanceService.getTodayAttendance();
    if (mounted && attendanceResult['success']) {
      _todayAttendance = attendanceResult['data'];
    }

    // Get current location
    await _getCurrentLocation();

    if (!mounted) return;
    setState(() => _isLoading = false);
  }

  Future<void> _getCurrentLocation() async {
    try {
      final permission = await Permission.location.request();
      if (permission.isGranted) {
        _currentPosition = await Geolocator.getCurrentPosition();
      }
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _checkIn() async {
    if (_currentPosition == null) {
      CustomAlert.show(
        context: context,
        type: AlertType.error,
        title: 'Error',
        message: 'Lokasi tidak ditemukan. Pastikan GPS aktif.',
      );
      return;
    }

    final result = await _attendanceService.checkIn(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );

    if (mounted) {
      CustomAlert.show(
        context: context,
        type: result['success'] ? AlertType.success : AlertType.error,
        title: result['success'] ? 'Berhasil' : 'Gagal',
        message: result['message'] ??
            (result['success'] ? 'Check-in berhasil' : 'Check-in gagal'),
        onConfirm: result['success'] ? _loadData : null,
      );
    }
  }

  Future<void> _checkOut() async {
    if (_currentPosition == null) {
      CustomAlert.show(
        context: context,
        type: AlertType.error,
        title: 'Error',
        message: 'Lokasi tidak ditemukan. Pastikan GPS aktif.',
      );
      return;
    }

    final result = await _attendanceService.checkOut(
      _currentPosition!.latitude,
      _currentPosition!.longitude,
    );

    if (mounted) {
      CustomAlert.show(
        context: context,
        type: result['success'] ? AlertType.success : AlertType.error,
        title: result['success'] ? 'Berhasil' : 'Gagal',
        message: result['message'] ??
            (result['success'] ? 'Check-out berhasil' : 'Check-out gagal'),
        onConfirm: result['success'] ? _loadData : null,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Absensi'),
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.history),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AttendanceHistoryScreen()),
            ),
          ),
          IconButton(
            icon: Icon(Icons.edit_note),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => AttendanceCorrectionListScreen()),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // Modern Date/Time Header
                    _buildDateTimeHeader(),

                    SizedBox(height: 20),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          // Shift Info Card (if available)
                          if (_shiftInfo != null && _shiftInfo!.hasShift) ...[
                            _buildShiftInfoCard(),
                            SizedBox(height: 16),
                          ],

                          // Today's Status Card
                          _buildTodayStatusCard(),
                          SizedBox(height: 16),

                          // Location Info
                          _buildLocationCard(),
                          SizedBox(height: 24),

                          // Check-In/Out Buttons
                          _buildActionButtons(),
                          SizedBox(height: 24),

                          // Quick Actions
                          _buildQuickActions(),
                          SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildDateTimeHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.gray900,
      ),
      child: Column(
        children: [
          Icon(Icons.calendar_today_rounded, size: 48, color: Colors.white),
          SizedBox(height: 12),
          Text(
            DateFormat('EEEE', 'id_ID').format(_currentTime),
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          Text(
            DateFormat('dd MMMM yyyy', 'id_ID').format(_currentTime),
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 16),
          Text(
            DateFormat('HH:mm:ss').format(_currentTime),
            style: TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftInfoCard() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.gray900,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status Badge
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _getStatusColor(_shiftInfo!.currentStatus.status),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_getStatusIcon(_shiftInfo!.currentStatus.status),
                    size: 18, color: Colors.white),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _shiftInfo!.currentStatus.message,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16),

          // Shift Details
          if (_shiftInfo!.shift != null) ...[
            Row(
              children: [
                Icon(Icons.schedule, color: Colors.white, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _shiftInfo!.shift!.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        _shiftInfo!.display.workHours,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            Divider(color: Colors.white24),
            SizedBox(height: 12),

            // Check-in/out Windows
            Row(
              children: [
                Expanded(
                  child: _buildWindowInfo(
                    'Check-in',
                    _shiftInfo!.checkInWindow.description,
                    Icons.login,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildWindowInfo(
                    'Check-out',
                    _shiftInfo!.checkOutWindow.description,
                    Icons.logout,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWindowInfo(String label, String time, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.white70),
            SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        SizedBox(height: 4),
        Text(
          time,
          style: TextStyle(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildTodayStatusCard() {
    final hasCheckedIn = _todayAttendance?.hasCheckedIn ?? false;
    final attendance = _todayAttendance?.attendance;

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.today, size: 24),
              SizedBox(width: 8),
              Text(
                'Status Hari Ini',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          if (!hasCheckedIn)
            Center(
              child: Column(
                children: [
                  Icon(Icons.pending_actions,
                      size: 48, color: AppColors.gray400),
                  SizedBox(height: 8),
                  Text(
                    'Belum absen masuk',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _buildTimeDisplay(
                    'Masuk',
                    attendance?.checkInTime ?? '-',
                    Icons.login,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: _buildTimeDisplay(
                    'Pulang',
                    attendance?.checkOutTime ?? '-',
                    Icons.logout,
                  ),
                ),
              ],
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.gray100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline, size: 16),
                  SizedBox(width: 6),
                  Text(
                    attendance?.status ?? '-',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeDisplay(String label, String time, IconData icon) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: AppColors.textSecondary),
              SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 4),
          Text(
            time,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.gray50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.gray900,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.location_on, color: Colors.white, size: 24),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Lokasi Anda',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _currentPosition != null
                      ? 'Lat: ${_currentPosition!.latitude.toStringAsFixed(6)}, Lng: ${_currentPosition!.longitude.toStringAsFixed(6)}'
                      : 'Mengambil lokasi...',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    final canCheckIn = _shiftInfo?.currentStatus.canCheckIn ?? true;
    final canCheckOut = _shiftInfo?.currentStatus.canCheckOut ?? true;
    final hasCheckedIn = _todayAttendance?.hasCheckedIn ?? false;

    return Column(
      children: [
        if (!hasCheckedIn)
          CustomButton(
            text: canCheckIn ? 'Check In' : 'Belum Waktunya Check In',
            onPressed: canCheckIn ? _checkIn : null,
            icon: Icons.fingerprint,
          )
        else
          CustomButton(
            text: canCheckOut ? 'Check Out' : 'Belum Waktunya Check Out',
            onPressed: canCheckOut ? _checkOut : null,
            icon: Icons.logout,
            backgroundColor: AppColors.error,
          ),
        if (!canCheckIn && !hasCheckedIn)
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              _shiftInfo?.currentStatus.message ?? '',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Menu Cepat',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildQuickActionCard(
                'Riwayat',
                Icons.history,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AttendanceHistoryScreen()),
                ),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _buildQuickActionCard(
                'Koreksi',
                Icons.edit_note,
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => AttendanceCorrectionRequestScreen()),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
      String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.gray900,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 32),
            SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'TOO_EARLY':
        return AppColors.warning;
      case 'CAN_CHECK_IN_EARLY':
      case 'CAN_CHECK_IN_ON_TIME':
        return AppColors.success;
      case 'LATE':
        return AppColors.error;
      case 'CAN_CHECK_OUT':
        return AppColors.info;
      default:
        return AppColors.gray600;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'TOO_EARLY':
        return Icons.schedule;
      case 'CAN_CHECK_IN_EARLY':
      case 'CAN_CHECK_IN_ON_TIME':
        return Icons.check_circle;
      case 'LATE':
        return Icons.warning;
      case 'CAN_CHECK_OUT':
        return Icons.logout;
      default:
        return Icons.info;
    }
  }
}
