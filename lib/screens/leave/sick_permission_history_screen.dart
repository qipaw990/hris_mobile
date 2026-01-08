import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/sick_permission_model.dart';
import '../../services/sick_permission_service.dart';
import '../../theme/app_colors.dart';

class SickPermissionHistoryScreen extends StatefulWidget {
  const SickPermissionHistoryScreen({Key? key}) : super(key: key);

  @override
  State<SickPermissionHistoryScreen> createState() =>
      _SickPermissionHistoryScreenState();
}

class _SickPermissionHistoryScreenState
    extends State<SickPermissionHistoryScreen> {
  final _service = SickPermissionService();
  List<SickPermissionRequest> _requests = [];
  bool _isLoading = false;
  String? _filterType; // "Sakit" or "Izin"
  String? _filterStatus; // "Pending", "Approved", "Rejected"

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);

    try {
      final result = await _service.getRequests(
        leaveType: _filterType,
        status: _filterStatus,
      );

      if (mounted) {
        setState(() {
          _requests = result.requests;
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String? tempType = _filterType;
        String? tempStatus = _filterStatus;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Container(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.filter_list,
                              color: AppColors.primary, size: 24),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Filter Riwayat',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    Text(
                      'Jenis Cuti',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildFilterChip(
                          label: 'Semua',
                          isSelected: tempType == null,
                          onTap: () => setDialogState(() => tempType = null),
                        ),
                        _buildFilterChip(
                          label: 'Sakit',
                          isSelected: tempType == 'Sakit',
                          onTap: () => setDialogState(() =>
                              tempType = tempType == 'Sakit' ? null : 'Sakit'),
                        ),
                        _buildFilterChip(
                          label: 'Izin',
                          isSelected: tempType == 'Izin',
                          onTap: () => setDialogState(() =>
                              tempType = tempType == 'Izin' ? null : 'Izin'),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Text(
                      'Status',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _buildFilterChip(
                          label: 'Semua',
                          isSelected: tempStatus == null,
                          onTap: () => setDialogState(() => tempStatus = null),
                        ),
                        _buildFilterChip(
                          label: 'Pending',
                          isSelected: tempStatus == 'Pending',
                          onTap: () => setDialogState(() => tempStatus =
                              tempStatus == 'Pending' ? null : 'Pending'),
                        ),
                        _buildFilterChip(
                          label: 'Disetujui',
                          isSelected: tempStatus == 'Approved',
                          onTap: () => setDialogState(() => tempStatus =
                              tempStatus == 'Approved' ? null : 'Approved'),
                        ),
                        _buildFilterChip(
                          label: 'Ditolak',
                          isSelected: tempStatus == 'Rejected',
                          onTap: () => setDialogState(() => tempStatus =
                              tempStatus == 'Rejected' ? null : 'Rejected'),
                        ),
                      ],
                    ),
                    SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: 12),
                          ),
                          child: Text(
                            'Batal',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _filterType = tempType;
                              _filterStatus = tempStatus;
                            });
                            Navigator.pop(context);
                            _loadRequests();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                          child: Text(
                            'Terapkan',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.primary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : AppColors.primary.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.primary,
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Color _getStatusTextColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green.shade900;
      case 'rejected':
        return Colors.red.shade900;
      default:
        return Colors.orange.shade900;
    }
  }

  Future<void> _openAttachment(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tidak dapat membuka lampiran')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasActiveFilters = _filterType != null || _filterStatus != null;

    return Scaffold(
      backgroundColor: AppColors.gray50,
      appBar: AppBar(
        title: Text('Riwayat Pengajuan'),
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: _showFilterDialog,
                icon: Icon(Icons.filter_list),
              ),
              if (hasActiveFilters)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Column(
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
                  child: Icon(Icons.history, size: 40, color: Colors.white),
                ),
                SizedBox(height: 12),
                Text(
                  'Riwayat Sakit & Izin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  hasActiveFilters
                      ? 'Filter aktif'
                      : '${_requests.length} pengajuan',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadRequests,
                    child: _requests.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: AppColors.gray50,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(Icons.inbox_outlined,
                                      size: 64, color: AppColors.textSecondary),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Tidak ada riwayat',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  hasActiveFilters
                                      ? 'Coba ubah filter'
                                      : 'Belum ada pengajuan',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(16),
                            itemCount: _requests.length,
                            itemBuilder: (context, index) {
                              final request = _requests[index];
                              return _buildRequestCard(request);
                            },
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(SickPermissionRequest request) {
    final statusColor = _getStatusColor(request.status);

    return Container(
      margin: EdgeInsets.only(bottom: 16),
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
          // Header with badges
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: request.leaveType == 'Sakit'
                        ? [Colors.red.shade50, Colors.red.shade100]
                        : [Colors.blue.shade50, Colors.blue.shade100],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: request.leaveType == 'Sakit'
                        ? Colors.red.shade300
                        : Colors.blue.shade300,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      request.leaveType == 'Sakit'
                          ? Icons.medical_services
                          : Icons.event_available,
                      size: 14,
                      color: request.leaveType == 'Sakit'
                          ? Colors.red.shade700
                          : Colors.blue.shade700,
                    ),
                    SizedBox(width: 4),
                    Text(
                      request.leaveType,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: request.leaveType == 'Sakit'
                            ? Colors.red.shade900
                            : Colors.blue.shade900,
                      ),
                    ),
                  ],
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusColor.withOpacity(0.5)),
                ),
                child: Text(
                  request.status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: _getStatusTextColor(request.status),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),

          // Date Range
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.gray50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today, size: 18, color: AppColors.primary),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.formattedDateRange,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${request.totalDays} ${request.totalDays > 1 ? "hari" : "hari"}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12),

          // Reason
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.description, size: 18, color: AppColors.textSecondary),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  request.reason,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),

          // Attachment
          if (request.hasAttachment && request.attachmentUrl != null) ...[
            SizedBox(height: 12),
            InkWell(
              onTap: () => _openAttachment(request.attachmentUrl!),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue.shade50,
                      Colors.blue.shade50.withOpacity(0.5),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.attach_file, size: 18, color: Colors.blue),
                    SizedBox(width: 8),
                    Text(
                      'Lihat Surat Dokter',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blue.shade900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios, size: 12, color: Colors.blue),
                  ],
                ),
              ),
            ),
          ],

          // Timeline
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.gray50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.access_time,
                        size: 14, color: AppColors.textSecondary),
                    SizedBox(width: 6),
                    Text(
                      'Diajukan: ${_formatDateTime(request.createdAt)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (request.approvedAt != null) ...[
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.check_circle, size: 14, color: statusColor),
                      SizedBox(width: 6),
                      Text(
                        '${request.status}: ${_formatDateTime(request.approvedAt!)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: _getStatusTextColor(request.status),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // Rejection Reason
          if (request.status.toLowerCase() == 'rejected' &&
              request.rejectionReason != null) ...[
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 18, color: Colors.red),
                  SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Alasan Penolakan',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.red.shade900,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          request.rejectionReason!,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.red.shade900,
                          ),
                        ),
                      ],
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

  String _formatDateTime(String dateTimeStr) {
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return DateFormat('dd MMM yyyy, HH:mm').format(dateTime);
    } catch (e) {
      return dateTimeStr;
    }
  }
}
