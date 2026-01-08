import 'package:flutter/material.dart';
import '../../services/contract_service.dart';
import '../../theme/app_colors.dart';

class ContractScreen extends StatefulWidget {
  const ContractScreen({Key? key}) : super(key: key);

  @override
  State<ContractScreen> createState() => _ContractScreenState();
}

class _ContractScreenState extends State<ContractScreen> {
  final _contractService = ContractService();
  Map<String, dynamic>? _activeContract;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadActiveContract();
  }

  Future<void> _loadActiveContract() async {
    setState(() => _isLoading = true);

    final result = await _contractService.getActiveContract();
    if (result['success']) {
      _activeContract = result['data'];
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Contract'),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadActiveContract,
              child: SingleChildScrollView(
                physics: AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16),
                child: _activeContract?['has_active_contract'] == true
                    ? _buildActiveContract()
                    : Center(
                        child: Text(
                          'No active contract found',
                          style:
                              Theme.of(context).textTheme.bodyLarge?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                        ),
                      ),
              ),
            ),
    );
  }

  Widget _buildActiveContract() {
    final contract = _activeContract?['contract'];
    if (contract == null) return SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Active Contract',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        contract['status'] ?? '',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.secondary,
                            ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
                _buildInfoRow(
                    'Contract Number', contract['contract_number'] ?? '-'),
                _buildInfoRow('Type', contract['contract_type'] ?? '-'),
                _buildInfoRow('Start Date', contract['start_date'] ?? '-'),
                if (contract['end_date'] != null)
                  _buildInfoRow('End Date', contract['end_date']),
                if (contract['remaining_days'] != null)
                  _buildInfoRow(
                      'Remaining Days', '${contract['remaining_days']} days'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
