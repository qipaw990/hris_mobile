import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/attendance_service.dart';
import '../../services/leave_service.dart';
import '../../services/payroll_service.dart';
import '../../services/dashboard_service.dart';
import '../../services/api_config.dart';
import '../../theme/app_colors.dart';
import '../../models/user_model.dart';
import '../../models/leave_model.dart';
import '../../models/attendance_model.dart';
import '../../models/payroll_model.dart';
import '../../models/dashboard_model.dart';
import '../../models/shift_info_model.dart';
import '../attendance/attendance_screen.dart';
import '../leave/leave_screen.dart';
import '../payroll/payroll_screen.dart';
import '../profile/profile_screen.dart';
import '../auth/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _authService = AuthService();
  final _attendanceService = AttendanceService();
  final _leaveService = LeaveService();
  final _payrollService = PayrollService();
  final _dashboardService = DashboardService();

  UserModel? _user;
  TodayAttendanceResponse? _todayAttendance;
  ShiftInfoModel? _shiftInfo;
  List<LeaveBalanceModel> _leaveBalances = [];
  PayrollSlipModel? _latestPayroll;
  DashboardDataModel? _dashboardData;
  bool _isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    print('=== MEMUAT DATA DASHBOARD ===');

    // Load user data
    print('📱 Mengambil data pengguna...');
    final userResult = await _authService.getCurrentUser();
    print('Respons API Pengguna: $userResult');
    if (userResult['success']) {
      _user = userResult['data'];
      print('✅ Pengguna dimuat: ${_user?.username}');
    } else {
      print('❌ Gagal memuat pengguna: ${userResult['message']}');
    }

    // Load today's attendance
    print('\n⏰ Mengambil absensi hari ini...');
    final attendanceResult = await _attendanceService.getTodayAttendance();
    print('Respons API Absensi: $attendanceResult');
    if (attendanceResult['success']) {
      _todayAttendance = attendanceResult['data'];
      print('✅ Absensi dimuat: ${_todayAttendance?.hasCheckedIn}');
    } else {
      print('❌ Gagal memuat absensi: ${attendanceResult['message']}');
    }

    // Load shift info
    print('\n🕐 Mengambil info shift...');
    final shiftResult = await _attendanceService.getShiftInfo();
    print('Respons API Shift: $shiftResult');
    if (shiftResult['success']) {
      _shiftInfo = shiftResult['data'];
      print('✅ Shift dimuat: ${_shiftInfo?.shift?.name ?? "No shift"}');
    } else {
      print('❌ Gagal memuat shift: ${shiftResult['message']}');
    }

    // Load leave balance
    print('\n📋 Mengambil saldo cuti...');
    final leaveResult = await _leaveService.getLeaveBalance();
    print('Respons API Cuti: $leaveResult');
    if (leaveResult['success']) {
      _leaveBalances =
          (leaveResult['data']['balances'] as List).cast<LeaveBalanceModel>();
      print('✅ Saldo cuti dimuat: ${_leaveBalances.length} jenis');
    } else {
      print('❌ Gagal memuat saldo cuti: ${leaveResult['message']}');
    }

    // Load latest payroll
    print('\n💰 Mengambil gaji terakhir...');
    final payrollResult = await _payrollService.getLatestPayroll();
    print('Respons API Gaji: $payrollResult');
    if (payrollResult['success'] &&
        payrollResult['data']?['has_payroll'] == true) {
      _latestPayroll = payrollResult['data']['slip'] as PayrollSlipModel?;
      print('✅ Gaji dimuat: ${_latestPayroll?.period}');
    } else {
      print('❌ Tidak ada data gaji');
    }

    // Load dashboard data (contract + quick stats)
    print('\n📊 Mengambil data dashboard...');
    final dashboardResult = await _dashboardService.getDashboardData();
    if (mounted && dashboardResult['success']) {
      _dashboardData = dashboardResult['data'];
      print('✅ Data dashboard dimuat');
    }

    print('\n=== PEMUATAN DATA DASHBOARD SELESAI ===\n');

    setState(() => _isLoading = false);
  }

  Future<void> _logout() async {
    final result = await _authService.logout();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    }
  }

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardContent();
      case 1:
        return AttendanceScreen();
      case 2:
        return LeaveScreen();
      case 3:
        return PayrollScreen();
      case 4:
        return ProfileScreen();
      default:
        return _buildDashboardContent();
    }
  }

  Widget _buildDashboardContent() {
    if (_isLoading) {
      return Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _loadDashboardData,
      child: SingleChildScrollView(
        physics: AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Modern Header with Gradient
            _buildModernHeader(),
            SizedBox(height: 20),

            // Shift Info Card (Prominent)
            if (_shiftInfo != null && _shiftInfo!.hasShift) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: _buildShiftInfoCard(),
              ),
              SizedBox(height: 16),
            ],

            // Stats Summary Cards
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _buildStatsSummary(),
            ),
            SizedBox(height: 16),

            // Today's Attendance Card
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: _buildModernAttendanceCard(),
            ),
            SizedBox(height: 16),

            // Contract Information
            if (_dashboardData?.contract != null) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informasi Kontrak',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    _buildContractCard(),
                  ],
                ),
              ),
              SizedBox(height: 20),
            ],

            // Quick Actions
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Menu Cepat',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  _buildModernQuickActions(),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Leave Balance
            if (_leaveBalances.isNotEmpty) ...[
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Saldo Cuti',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 12),
                    _buildLeaveBalance(),
                  ],
                ),
              ),
              SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeCard() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.gray200,
              child: _user?.employee?.photo != null
                  ? ClipOval(
                      child: Image.network(
                        _user!.employee!.photo!,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Icon(Icons.person, size: 30),
                      ),
                    )
                  : Icon(Icons.person, size: 30, color: AppColors.gray600),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat datang,',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    _user?.employee?.fullName ?? _user?.username ?? 'Pengguna',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (_user?.employee?.employeeCode != null)
                    Text(
                      _user!.employee!.employeeCode,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodayAttendanceCard() {
    final hasCheckedIn = _todayAttendance?.hasCheckedIn ?? false;
    final hasCheckedOut = _todayAttendance?.hasCheckedOut ?? false;
    final attendance = _todayAttendance?.attendance;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.access_time, color: AppColors.primary),
                SizedBox(width: 8),
                Text(
                  'Absensi Hari Ini',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            SizedBox(height: 16),
            if (!hasCheckedIn)
              Text(
                'Anda belum absen masuk',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Masuk',
                          style: Theme.of(context).textTheme.bodySmall),
                      SizedBox(height: 4),
                      Text(
                        attendance?.checkInTime ?? '-',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Pulang',
                          style: Theme.of(context).textTheme.bodySmall),
                      SizedBox(height: 4),
                      Text(
                        attendance?.checkOutTime ?? '-',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Status',
                          style: Theme.of(context).textTheme.bodySmall),
                      SizedBox(height: 4),
                      Container(
                        padding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.gray200,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          attendance?.status ?? '-',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              // Shift Info
              if (_shiftInfo != null &&
                  _shiftInfo!.hasShift &&
                  _shiftInfo!.shift != null) ...[
                SizedBox(height: 12),
                Divider(),
                SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Color(int.parse(_shiftInfo!
                            .display.shiftBadgeColor
                            .replaceFirst('#', '0xFF'))),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _shiftInfo!.display.shiftBadge,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _shiftInfo!.shift!.name,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            _shiftInfo!.display.workHours,
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildQuickActionCard(
          icon: Icons.login,
          title: 'Absen Masuk',
          onTap: () => setState(() => _selectedIndex = 1),
        ),
        _buildQuickActionCard(
          icon: Icons.logout,
          title: 'Absen Pulang',
          onTap: () => setState(() => _selectedIndex = 1),
        ),
        _buildQuickActionCard(
          icon: Icons.event_note,
          title: 'Ajukan Cuti',
          onTap: () => setState(() => _selectedIndex = 2),
        ),
        _buildQuickActionCard(
          icon: Icons.receipt_long,
          title: 'Lihat Gaji',
          onTap: () => setState(() => _selectedIndex = 3),
        ),
      ],
    );
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: AppColors.primary),
              SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeaveBalance() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: _leaveBalances.take(2).map((balance) {
          return Padding(
            padding: EdgeInsets.only(bottom: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.event_available,
                        color: Colors.blue,
                        size: 20,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      balance.leaveType,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.shade50,
                        Colors.blue.shade100,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.blue.shade200,
                      width: 1,
                    ),
                  ),
                  child: Text(
                    '${balance.remainingDays} / ${balance.totalDays} hari',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue.shade900,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLatestPayroll() {
    final slip = _latestPayroll;
    if (slip == null) return SizedBox.shrink();

    final formatter =
        NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              slip.period,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Gaji Bersih',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                Text(
                  formatter.format(slip.netSalary),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            SizedBox(height: 4),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.gray200,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                slip.status,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 0
          ? AppBar(
              title: Text('HRIS Mobile'),
              actions: [
                IconButton(
                  icon: Icon(Icons.logout),
                  onPressed: _logout,
                ),
              ],
            )
          : null,
      body: _buildCurrentScreen(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) => setState(() => _selectedIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: Colors.grey.shade600,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
          elevation: 0,
          iconSize: 26,
          items: [
            BottomNavigationBarItem(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: _selectedIndex == 0
                    ? BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(Icons.dashboard_rounded),
              ),
              label: 'Beranda',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: _selectedIndex == 1
                    ? BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(Icons.fingerprint),
              ),
              label: 'Absensi',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: _selectedIndex == 2
                    ? BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(Icons.event_available_rounded),
              ),
              label: 'Cuti',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: _selectedIndex == 3
                    ? BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(Icons.receipt_long_rounded),
              ),
              label: 'Gaji',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: EdgeInsets.all(8),
                decoration: _selectedIndex == 4
                    ? BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      )
                    : null,
                child: Icon(Icons.person_rounded),
              ),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContractCard() {
    final contract = _dashboardData!.contract!;
    final hasWarning = contract.warningMessage != null;
    final isExpired = contract.isExpired;

    // Color based on status
    Color color;
    IconData icon;

    if (hasWarning) {
      if (isExpired) {
        color = Colors.red;
        icon = Icons.error;
      } else {
        color = Colors.orange;
        icon = Icons.warning;
      }
    } else {
      color = Colors.blue;
      icon = Icons.description;
    }

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasWarning
              ? (isExpired ? Colors.red.shade200 : Colors.orange.shade200)
              : AppColors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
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
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      color.withOpacity(0.15),
                      color.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Kontrak ${contract.contractType}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mulai',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      _formatContractDate(contract.startDate),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Berakhir',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      _formatContractDate(contract.endDate),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color.withOpacity(0.1),
                  color.withOpacity(0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.timer_outlined, color: color, size: 20),
                    SizedBox(width: 10),
                    Text(
                      'Sisa Waktu',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${contract.daysRemaining.abs()}',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    SizedBox(width: 4),
                    Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Text(
                        'hari ${contract.daysRemaining < 0 ? 'lewat' : 'lagi'}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (hasWarning) ...[
            SizedBox(height: 14),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isExpired ? Colors.red.shade50 : Colors.orange.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color:
                      isExpired ? Colors.red.shade200 : Colors.orange.shade200,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 18,
                    color: isExpired
                        ? Colors.red.shade700
                        : Colors.orange.shade700,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      contract.warningMessage!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isExpired
                            ? Colors.red.shade900
                            : Colors.orange.shade900,
                      ),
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

  Widget _buildQuickStatsCards() {
    final stats = _dashboardData!.quickStats;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Hadir',
            stats.thisMonthPresent.toString(),
            Icons.check_circle,
            Colors.green,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Terlambat',
            stats.thisMonthLate.toString(),
            Icons.schedule,
            Colors.orange,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Alpha',
            stats.thisMonthAbsent.toString(),
            Icons.cancel,
            Colors.red,
          ),
        ),
      ],
    );
  }

  // Modern UI Components

  Widget _buildModernHeader() {
    final hour = DateTime.now().hour;
    String greeting = 'Selamat Pagi';
    if (hour >= 12 && hour < 15)
      greeting = 'Selamat Siang';
    else if (hour >= 15 && hour < 18)
      greeting = 'Selamat Sore';
    else if (hour >= 18) greeting = 'Selamat Malam';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.gray900,
            AppColors.gray900.withOpacity(0.85),
          ],
        ),
      ),
      padding: EdgeInsets.fromLTRB(16, 48, 16, 24),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 32,
              backgroundColor: Colors.white,
              child: ApiConfig.getPhotoUrl(_user?.employee?.photo) != null
                  ? ClipOval(
                      child: Image.network(
                        ApiConfig.getPhotoUrl(_user!.employee!.photo)!,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => Icon(Icons.person,
                            size: 32, color: AppColors.gray700),
                      ),
                    )
                  : Icon(Icons.person, size: 32, color: AppColors.gray700),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  _user?.employee?.fullName ?? _user?.username ?? 'Pengguna',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (_user?.employee?.employeeCode != null)
                  Text(
                    _user!.employee!.employeeCode,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftInfoCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade600,
            Colors.blue.shade700,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.schedule, color: Colors.white, size: 24),
              ),
              SizedBox(width: 12),
              Text(
                _shiftInfo!.shift!.name,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Jam Kerja',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      _shiftInfo!.display.workHours,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  _shiftInfo!.display.shiftBadge,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Hadir',
            '${_dashboardData?.quickStats.thisMonthPresent ?? 0}',
            Icons.check_circle,
            Colors.green,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Terlambat',
            '${_dashboardData?.quickStats.thisMonthLate ?? 0}',
            Icons.access_time,
            Colors.orange,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Izin',
            '${_dashboardData?.quickStats.pendingLeaveRequests ?? 0}',
            Icons.pending_actions,
            Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernAttendanceCard() {
    final hasCheckedIn = _todayAttendance?.hasCheckedIn ?? false;
    final hasCheckedOut = _todayAttendance?.hasCheckedOut ?? false;
    final attendance = _todayAttendance?.attendance;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.green.shade600,
            Colors.green.shade700,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.today, color: Colors.white, size: 24),
              ),
              SizedBox(width: 12),
              Text(
                'Absensi Hari Ini',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          if (!hasCheckedIn)
            Text(
              'Belum absen masuk',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child:
                      _buildTimeInfo('Masuk', attendance?.checkInTime ?? '-'),
                ),
                Expanded(
                  child:
                      _buildTimeInfo('Pulang', attendance?.checkOutTime ?? '-'),
                ),
              ],
            ),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.info_outline, color: Colors.white, size: 16),
                  SizedBox(width: 8),
                  Text(
                    attendance?.status ?? '-',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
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

  Widget _buildTimeInfo(String label, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 6),
        Text(
          time,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildContractWarning() {
    final contract = _dashboardData!.contract!;
    final isExpired = contract.isExpired;

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isExpired ? Colors.red.shade50 : Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpired ? Colors.red.shade200 : Colors.orange.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isExpired ? Icons.error : Icons.warning,
            color: isExpired ? Colors.red : Colors.orange,
            size: 32,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isExpired ? 'Kontrak Expired' : 'Kontrak Akan Berakhir',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isExpired
                        ? Colors.red.shade900
                        : Colors.orange.shade900,
                  ),
                ),
                if (contract.warningMessage != null)
                  Text(
                    contract.warningMessage!,
                    style: TextStyle(
                      fontSize: 13,
                      color: isExpired
                          ? Colors.red.shade700
                          : Colors.orange.shade700,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernQuickActions() {
    return GridView.count(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _buildActionCard(
          'Absensi',
          Icons.fingerprint,
          Colors.blue,
          () => setState(() => _selectedIndex = 1),
        ),
        _buildActionCard(
          'Cuti & Izin',
          Icons.event_available,
          Colors.green,
          () => setState(() => _selectedIndex = 2),
        ),
        _buildActionCard(
          'Slip Gaji',
          Icons.receipt_long,
          Colors.purple,
          () => setState(() => _selectedIndex = 3),
        ),
        _buildActionCard(
          'Profil',
          Icons.person,
          Colors.orange,
          () => setState(() => _selectedIndex = 4),
        ),
      ],
    );
  }

  Widget _buildActionCard(
      String title, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 6,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 36),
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

  String _formatContractDate(String dateStr) {
    try {
      if (dateStr.isEmpty) return '-';
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (e) {
      print('Error parsing date: $dateStr - $e');
      return dateStr;
    }
  }
}
