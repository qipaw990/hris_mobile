import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/leave_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_alert.dart';
import '../../widgets/custom_button.dart';
import '../../models/leave_model.dart';

class LeaveRequestScreen extends StatefulWidget {
  const LeaveRequestScreen({Key? key}) : super(key: key);

  @override
  State<LeaveRequestScreen> createState() => _LeaveRequestScreenState();
}

class _LeaveRequestScreenState extends State<LeaveRequestScreen> {
  final _leaveService = LeaveService();
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();

  List<LeaveBalanceModel> _leaveTypes = [];
  LeaveBalanceModel? _selectedLeaveType;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;
  bool _isLoadingTypes = true;

  @override
  void initState() {
    super.initState();
    _loadLeaveTypes();
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _loadLeaveTypes() async {
    setState(() => _isLoadingTypes = true);

    print('📋 Mengambil jenis cuti...');
    final result = await _leaveService.getLeaveBalance();
    print('Respons Jenis Cuti: $result');

    if (mounted && result['success']) {
      setState(() {
        _leaveTypes =
            (result['data']['balances'] as List).cast<LeaveBalanceModel>();
        _isLoadingTypes = false;
      });
      print('✅ Jenis cuti dimuat: ${_leaveTypes.length} jenis');
    } else {
      if (mounted) {
        setState(() => _isLoadingTypes = false);
        CustomAlert.show(
          context: context,
          type: AlertType.error,
          title: 'Gagal!',
          message: result['message'] ?? 'Gagal memuat jenis cuti',
        );
      }
      print('❌ Gagal memuat jenis cuti: ${result['message']}');
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (_startDate ?? DateTime.now())
          : (_endDate ?? _startDate ?? DateTime.now()),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(Duration(days: 365)),
    );

    if (picked != null && mounted) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // Reset end date if it's before start date
          if (_endDate != null && _endDate!.isBefore(picked)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  int _calculateDays() {
    if (_startDate == null || _endDate == null) return 0;
    return _endDate!.difference(_startDate!).inDays + 1;
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedLeaveType == null) {
      CustomAlert.show(
        context: context,
        type: AlertType.warning,
        title: 'Jenis Cuti Diperlukan',
        message: 'Harap pilih jenis cuti',
      );
      return;
    }

    if (_startDate == null || _endDate == null) {
      CustomAlert.show(
        context: context,
        type: AlertType.warning,
        title: 'Tanggal Diperlukan',
        message: 'Harap pilih tanggal mulai dan selesai',
      );
      return;
    }

    setState(() => _isLoading = true);

    print('=== MENGAJUKAN PERMINTAAN CUTI ===');
    print('ID Jenis Cuti: ${_selectedLeaveType!.leaveTypeId}');
    print('Tanggal Mulai: ${DateFormat('yyyy-MM-dd').format(_startDate!)}');
    print('Tanggal Selesai: ${DateFormat('yyyy-MM-dd').format(_endDate!)}');
    print('Alasan: ${_reasonController.text}');

    final result = await _leaveService.submitLeaveRequest(
      leaveTypeId: _selectedLeaveType!.leaveTypeId,
      startDate: DateFormat('yyyy-MM-dd').format(_startDate!),
      endDate: DateFormat('yyyy-MM-dd').format(_endDate!),
      reason: _reasonController.text.trim(),
    );

    print('Respons Pengajuan: $result');

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['success']) {
      print('✅ Pengajuan cuti berhasil');
      CustomAlert.show(
        context: context,
        type: AlertType.success,
        title: 'Berhasil!',
        message: result['message'] ?? 'Pengajuan cuti berhasil',
        onConfirm: () {
          Navigator.pop(context, true);
        },
      );
    } else {
      print('❌ Pengajuan cuti gagal: ${result['message']}');
      CustomAlert.show(
        context: context,
        type: AlertType.error,
        title: 'Gagal!',
        message: result['message'] ?? 'Gagal mengajukan cuti',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: AppBar(
        title: Text('Ajukan Cuti'),
        elevation: 0,
      ),
      body: _isLoadingTypes
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Modern Gradient Header
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 28),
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
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.event_note,
                            size: 40, color: Colors.white),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Formulir Pengajuan Cuti',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Lengkapi data di bawah ini',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                // Form Content
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Leave Type Selection
                          Container(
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color:
                                            AppColors.primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(Icons.category,
                                          size: 20, color: AppColors.primary),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Jenis Cuti',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16),
                                DropdownButtonFormField<LeaveBalanceModel>(
                                  value: _selectedLeaveType,
                                  isDense: true,
                                  decoration: InputDecoration(
                                    hintText: 'Pilih jenis cuti',
                                    filled: true,
                                    fillColor: AppColors.gray50,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide:
                                          BorderSide(color: AppColors.border),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide:
                                          BorderSide(color: AppColors.border),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                          color: AppColors.primary, width: 2),
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 14),
                                  ),
                                  items: _leaveTypes.map((type) {
                                    return DropdownMenuItem(
                                      value: type,
                                      child: Text(
                                        '${type.leaveType} (Sisa: ${type.remainingDays} hari)',
                                        style: TextStyle(fontSize: 14),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() => _selectedLeaveType = value);
                                  },
                                  validator: (value) {
                                    if (value == null) {
                                      return 'Harap pilih jenis cuti';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16),

                          // Date Selection
                          Container(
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color:
                                            AppColors.primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(Icons.date_range,
                                          size: 20, color: AppColors.primary),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Periode Cuti',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Tanggal Mulai',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          InkWell(
                                            onTap: () =>
                                                _selectDate(context, true),
                                            child: Container(
                                              padding: EdgeInsets.all(14),
                                              decoration: BoxDecoration(
                                                color: AppColors.gray50,
                                                border: Border.all(
                                                    color: AppColors.border),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(Icons.calendar_today,
                                                      size: 18,
                                                      color: AppColors.primary),
                                                  SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      _startDate != null
                                                          ? DateFormat(
                                                                  'dd MMM yyyy')
                                                              .format(
                                                                  _startDate!)
                                                          : 'Pilih',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color: _startDate !=
                                                                null
                                                            ? AppColors
                                                                .textPrimary
                                                            : AppColors
                                                                .textSecondary,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Tanggal Selesai',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          InkWell(
                                            onTap: () =>
                                                _selectDate(context, false),
                                            child: Container(
                                              padding: EdgeInsets.all(14),
                                              decoration: BoxDecoration(
                                                color: AppColors.gray50,
                                                border: Border.all(
                                                    color: AppColors.border),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Row(
                                                children: [
                                                  Icon(Icons.calendar_today,
                                                      size: 18,
                                                      color: AppColors.primary),
                                                  SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      _endDate != null
                                                          ? DateFormat(
                                                                  'dd MMM yyyy')
                                                              .format(_endDate!)
                                                          : 'Pilih',
                                                      style: TextStyle(
                                                        fontSize: 13,
                                                        color: _endDate != null
                                                            ? AppColors
                                                                .textPrimary
                                                            : AppColors
                                                                .textSecondary,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                if (_startDate != null && _endDate != null) ...[
                                  SizedBox(height: 16),
                                  Container(
                                    padding: EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.primary.withOpacity(0.1),
                                          AppColors.primary.withOpacity(0.05),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color:
                                            AppColors.primary.withOpacity(0.3),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: AppColors.primary,
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Icon(Icons.event,
                                                  size: 20,
                                                  color: Colors.white),
                                            ),
                                            SizedBox(width: 12),
                                            Text(
                                              'Total Hari',
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Text(
                                          '${_calculateDays()} hari',
                                          style: TextStyle(
                                            fontSize: 24,
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          SizedBox(height: 16),

                          // Reason
                          Container(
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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color:
                                            AppColors.primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(Icons.description,
                                          size: 20, color: AppColors.primary),
                                    ),
                                    SizedBox(width: 12),
                                    Text(
                                      'Alasan',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 16),
                                TextFormField(
                                  controller: _reasonController,
                                  maxLines: 4,
                                  decoration: InputDecoration(
                                    hintText:
                                        'Masukkan alasan pengajuan cuti...',
                                    filled: true,
                                    fillColor: AppColors.gray50,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide:
                                          BorderSide(color: AppColors.border),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide:
                                          BorderSide(color: AppColors.border),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                          color: AppColors.primary, width: 2),
                                    ),
                                    contentPadding: EdgeInsets.all(14),
                                  ),
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return 'Harap masukkan alasan';
                                    }
                                    if (value.trim().length < 10) {
                                      return 'Alasan minimal 10 karakter';
                                    }
                                    return null;
                                  },
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 24),

                          // Submit Button
                          CustomButton(
                            text: 'Kirim Pengajuan',
                            icon: Icons.send,
                            onPressed: _submitRequest,
                            isLoading: _isLoading,
                          ),
                          SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
