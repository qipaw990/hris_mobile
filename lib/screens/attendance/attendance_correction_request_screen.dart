import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/attendance_correction_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_alert.dart';

class AttendanceCorrectionRequestScreen extends StatefulWidget {
  const AttendanceCorrectionRequestScreen({Key? key}) : super(key: key);

  @override
  State<AttendanceCorrectionRequestScreen> createState() =>
      _AttendanceCorrectionRequestScreenState();
}

class _AttendanceCorrectionRequestScreenState
    extends State<AttendanceCorrectionRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correctionService = AttendanceCorrectionService();
  final _reasonController = TextEditingController();

  DateTime? _selectedDate;
  TimeOfDay? _checkInTime;
  TimeOfDay? _checkOutTime;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final firstDate = now.subtract(Duration(days: 7));
    final lastDate = now.subtract(Duration(days: 1));

    final picked = await showDatePicker(
      context: context,
      initialDate: lastDate,
      firstDate: firstDate,
      lastDate: lastDate,
      selectableDayPredicate: (date) {
        // Disable weekends
        return date.weekday < 6;
      },
      helpText: 'Pilih Tanggal Koreksi',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectCheckInTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: 8, minute: 0),
      helpText: 'Pilih Waktu Check-In',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && mounted) {
      setState(() {
        _checkInTime = picked;
      });
    }
  }

  Future<void> _selectCheckOutTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: 17, minute: 0),
      helpText: 'Pilih Waktu Check-Out',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );

    if (picked != null && mounted) {
      setState(() {
        _checkOutTime = picked;
      });
    }
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute:00';
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedDate == null) {
      CustomAlert.show(
        context: context,
        type: AlertType.warning,
        title: 'Tanggal Diperlukan',
        message: 'Pilih tanggal terlebih dahulu',
      );
      return;
    }

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate!);
    final checkInStr =
        _checkInTime != null ? _formatTimeOfDay(_checkInTime!) : null;
    final checkOutStr =
        _checkOutTime != null ? _formatTimeOfDay(_checkOutTime!) : null;
    final reason = _reasonController.text.trim();

    // Client-side validation
    final validationError =
        AttendanceCorrectionService.validateCorrectionRequest(
      requestDate: dateStr,
      reason: reason,
      checkInTime: checkInStr,
      checkOutTime: checkOutStr,
    );

    if (validationError != null) {
      if (mounted) {
        CustomAlert.show(
          context: context,
          type: AlertType.error,
          title: 'Validasi Gagal',
          message: validationError,
        );
      }
      return;
    }

    if (!mounted) return;
    setState(() => _isSubmitting = true);

    final result = await _correctionService.submitCorrectionRequest(
      requestDate: dateStr,
      checkInTime: checkInStr,
      checkOutTime: checkOutStr,
      reason: reason,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result['success']) {
      CustomAlert.show(
        context: context,
        type: AlertType.success,
        title: 'Berhasil!',
        message: 'Request koreksi berhasil disubmit',
        onConfirm: () {
          Navigator.pop(context, true);
        },
      );
    } else {
      CustomAlert.show(
        context: context,
        type: AlertType.error,
        title: 'Gagal!',
        message: result['message'] ?? 'Gagal submit request',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Request Koreksi Kehadiran'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info Card
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[700]),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Request koreksi untuk hari yang terlewat (max 7 hari, tidak termasuk weekend)',
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Date Selection
              Text(
                'Tanggal',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8),
              InkWell(
                onTap: _selectDate,
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _selectedDate != null
                            ? DateFormat('EEEE, dd MMMM yyyy', 'id_ID')
                                .format(_selectedDate!)
                            : 'Pilih tanggal',
                        style: TextStyle(
                          color: _selectedDate != null
                              ? Colors.black
                              : Colors.grey,
                        ),
                      ),
                      Icon(Icons.calendar_today, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Check-In Time
              Text(
                'Waktu Check-In (Opsional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8),
              InkWell(
                onTap: _selectCheckInTime,
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _checkInTime != null
                            ? _checkInTime!.format(context)
                            : 'Pilih waktu check-in',
                        style: TextStyle(
                          color:
                              _checkInTime != null ? Colors.black : Colors.grey,
                        ),
                      ),
                      Icon(Icons.access_time, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Check-Out Time
              Text(
                'Waktu Check-Out (Opsional)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8),
              InkWell(
                onTap: _selectCheckOutTime,
                child: Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _checkOutTime != null
                            ? _checkOutTime!.format(context)
                            : 'Pilih waktu check-out',
                        style: TextStyle(
                          color: _checkOutTime != null
                              ? Colors.black
                              : Colors.grey,
                        ),
                      ),
                      Icon(Icons.access_time, color: AppColors.primary),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20),

              // Reason
              Text(
                'Alasan',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: _reasonController,
                maxLines: 4,
                maxLength: 500,
                decoration: InputDecoration(
                  hintText:
                      'Jelaskan alasan koreksi kehadiran (min 20 karakter)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Alasan harus diisi';
                  }
                  if (value.trim().length < 20) {
                    return 'Alasan minimal 20 karakter';
                  }
                  return null;
                },
              ),
              SizedBox(height: 24),

              // Submit Button
              CustomButton(
                text: 'Submit Request',
                onPressed: _isSubmitting ? null : _submitRequest,
                isLoading: _isSubmitting,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
