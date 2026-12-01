import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class LogbookAdminScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const LogbookAdminScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<LogbookAdminScreen> createState() => _LogbookAdminScreenState();
}

class _LogbookAdminScreenState extends State<LogbookAdminScreen>
    with TickerProviderStateMixin {
  String _filterMonth = DateFormat('yyyy-MM').format(DateTime.now());
  String? _generatingId;
  bool _generatingMonthlyPdf = false;
  String? _selectedVehicle;
  late AnimationController _fadeController;

  final AppLocalizations _loc = AppLocalizations();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          PremiumSliverAppBar(
            title: 'Fleet Logbook',
            subtitle: 'Trip records & compliance tracking',
            authService: widget.authService,
            gradient: AppTheme.infoGradient,
            expandedHeight: 140,
          ),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeController,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: _fadeController,
                  curve: Curves.easeOutCubic,
                )),
                child: _buildContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.logbooksStream(),
      builder: (ctx, snap) {
        final allLogs = snap.data ?? [];
        final monthLogs = allLogs
            .where((l) => (l['log_date'] ?? '').startsWith(_filterMonth))
            .toList();

        // Extract unique vehicles from all logs
        final vehicleNumbers = allLogs
            .map((l) => l['vehicle_number']?.toString() ?? '')
            .where((v) => v.isNotEmpty)
            .toSet()
            .toList()
          ..sort();

        // If a vehicle is selected, show its logbooks
        if (_selectedVehicle != null) {
          return _buildVehicleLogbooks(_selectedVehicle!, monthLogs);
        }

        // Otherwise show vehicle list
        return _buildVehicleList(vehicleNumbers, allLogs, monthLogs);
      },
    );
  }

  Widget _buildVehicleList(
    List<String> vehicleNumbers,
    List<Map<String, dynamic>> allLogs,
    List<Map<String, dynamic>> monthLogs,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fleet Logbook',
                style: AppTheme.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                ),
              ),
              PremiumButtons.outlined(
                label: _filterMonth,
                icon: Icons.calendar_month_rounded,
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    setState(() => _filterMonth = DateFormat('yyyy-MM').format(picked));
                  }
                },
                borderColor: AppTheme.glassBorder,
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (vehicleNumbers.isEmpty)
            PremiumEmptyState(
              icon: Icons.directions_car_outlined,
              title: 'No vehicles with logbook entries',
              message: 'Drivers will add logbook entries from their dashboard',
            )
          else
            ...vehicleNumbers.asMap().entries.map((entry) {
              final index = entry.key;
              final vNum = entry.value;
              final vLogs = monthLogs
                  .where((l) => l['vehicle_number'] == vNum)
                  .toList();
              final totalCount = vLogs.length;
              final draftCount = vLogs
                  .where((l) => l['bill_status'] == 'draft')
                  .length;
              final submittedCount = vLogs
                  .where((l) => l['bill_status'] == 'submitted')
                  .length;
              final clearedCount = vLogs
                  .where((l) => l['bill_status'] == 'cleared')
                  .length;

              return TweenAnimationBuilder<double>(
                duration: Duration(milliseconds: 300 + (index * 50)),
                tween: Tween(begin: 0, end: 1),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: _buildVehicleSummaryCard(
                  vNum,
                  totalCount,
                  draftCount,
                  submittedCount,
                  clearedCount,
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildVehicleSummaryCard(
    String vehicleNumber,
    int totalCount,
    int draftCount,
    int submittedCount,
    int clearedCount,
  ) {
    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 20,
      child: InkWell(
        onTap: () => setState(() => _selectedVehicle = vehicleNumber),
        borderRadius: BorderRadius.circular(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.info.withValues(alpha: 0.2),
                    AppTheme.info.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.info.withValues(alpha: 0.3)),
              ),
              child: const Icon(Icons.directions_car_rounded, color: AppTheme.info, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicleNumber,
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    children: [
                      _statusChip('$totalCount entries', Icons.book_rounded, AppTheme.textSecondary),
                      if (draftCount > 0)
                        _statusChip('$draftCount draft', Icons.edit_rounded, AppTheme.textMuted),
                      if (submittedCount > 0)
                        _statusChip('$submittedCount submitted', Icons.send_rounded, AppTheme.warning),
                      if (clearedCount > 0)
                        _statusChip('$clearedCount cleared', Icons.check_circle_rounded, AppTheme.success),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted, size: 24),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTheme.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleLogbooks(
    String vehicleNumber,
    List<Map<String, dynamic>> monthLogs,
  ) {
    final logs = monthLogs
        .where((l) => l['vehicle_number'] == vehicleNumber)
        .toList();
    final draftCount = logs.where((l) => l['bill_status'] == 'draft').length;
    final submittedCount = logs.where((l) => l['bill_status'] == 'submitted').length;
    final clearedCount = logs.where((l) => l['bill_status'] == 'cleared').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button + vehicle name + month selector
          Row(
            children: [
              _actionButton(
                icon: Icons.arrow_back_rounded,
                color: AppTheme.info,
                onPressed: () => setState(() => _selectedVehicle = null),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  vehicleNumber,
                  style: AppTheme.headlineSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              PremiumButtons.outlined(
                label: _filterMonth,
                icon: Icons.calendar_month_rounded,
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2030),
                  );
                  if (picked != null) {
                    setState(() => _filterMonth = DateFormat('yyyy-MM').format(picked));
                  }
                },
                borderColor: AppTheme.glassBorder,
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Stats + Monthly PDF
          Row(
            children: [
              Expanded(child: _statCard('Draft', '$draftCount', AppTheme.textMuted, Icons.edit_rounded)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Submitted', '$submittedCount', AppTheme.warning, Icons.send_rounded)),
              const SizedBox(width: 12),
              Expanded(child: _statCard('Cleared', '$clearedCount', AppTheme.success, Icons.check_circle_rounded)),
              const SizedBox(width: 12),
              Expanded(
                child: _generatingMonthlyPdf
                    ? AppTheme.glassCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 16,
                        blur: 15,
                        child: const Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.info,
                            ),
                          ),
                        ),
                      )
                    : AppTheme.glassCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 16,
                        blur: 15,
                        child: InkWell(
                          onTap: () => _generateVehicleMonthlyPdf(vehicleNumber, logs),
                          borderRadius: BorderRadius.circular(16),
                          child: Column(
                            children: [
                              Icon(Icons.picture_as_pdf_rounded, size: 24, color: AppTheme.info),
                              const SizedBox(height: 6),
                              Text(
                                'Monthly PDF',
                                style: AppTheme.labelMedium.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.info,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (logs.isEmpty)
            PremiumEmptyState(
              icon: Icons.book_outlined,
              title: 'No logbook entries for $_filterMonth',
              message: 'Drivers can add entries from their dashboard',
            )
          else
            ...logs.asMap().entries.map((entry) {
              final index = entry.key;
              final l = entry.value;
              return _buildLogCard(l, index);
            }),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, Color color, IconData icon) {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      blur: 15,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: AppTheme.headlineSmall.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: AppTheme.labelSmall.copyWith(
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generateVehicleMonthlyPdf(
    String vehicleNumber,
    List<Map<String, dynamic>> logs,
  ) async {
    setState(() => _generatingMonthlyPdf = true);
    try {
      if (logs.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'No entries for this month',
                style: AppTheme.bodyMedium.copyWith(color: Colors.white),
              ),
              backgroundColor: AppTheme.warning,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
        }
        return;
      }
      // TODO: Implement PDF generation
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'PDF generation coming soon',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white),
            ),
            backgroundColor: AppTheme.info,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: $e',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white),
            ),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _generatingMonthlyPdf = false);
    }
  }

  Widget _buildLogCard(Map<String, dynamic> l, int index) {
    final logId = l['id']?.toString() ?? '';
    final isGenerating = _generatingId == logId;
    final hasPdfUrl = l['pdf_report_url'] != null &&
        l['pdf_report_url'].toString().isNotEmpty;

    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 300 + (index * 50)),
      tween: Tween(begin: 0, end: 1),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: AppTheme.glassCard(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        borderRadius: 20,
        blur: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _statusColor(l['bill_status'] ?? 'draft')
                            .withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.book_rounded,
                        size: 18,
                        color: _statusColor(l['bill_status'] ?? 'draft'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l['vehicle_number'] ?? '',
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          _formatDate(l['log_date'] ?? ''),
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    // PDF button
                    _actionButton(
                      icon: hasPdfUrl ? Icons.cloud_done_rounded : Icons.picture_as_pdf_rounded,
                      color: hasPdfUrl ? AppTheme.success : AppTheme.info,
                      onPressed: isGenerating
                          ? null
                          : () => _generateAndUploadPdf(l),
                      isLoading: isGenerating,
                    ),
                    const SizedBox(width: 8),
                    _actionButton(
                      icon: Icons.edit_rounded,
                      color: AppTheme.warning,
                      onPressed: () => _showEditDialog(l),
                    ),
                    const SizedBox(width: 8),
                    _actionButton(
                      icon: Icons.delete_rounded,
                      color: AppTheme.error,
                      onPressed: () => _confirmDelete(l),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Route
            Text(
              _buildRouteString(l),
              style: AppTheme.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryNavy,
              ),
            ),
            const SizedBox(height: 12),

            // Stats row
            Wrap(
              spacing: 20,
              runSpacing: 12,
              children: [
                _statChip('KM', '${l['total_km'] ?? 0}', Icons.straighten_rounded, AppTheme.info),
                _statChip('Fuel', '₹${l['fuel'] ?? 0}', Icons.local_gas_station_rounded, AppTheme.warning),
                _statChip('Toll', '₹${l['toll'] ?? 0}', Icons.account_balance_rounded, AppTheme.highlightGold),
              ],
            ),

            // Govt metadata
            if (l['govt_metadata'] is Map && (l['govt_metadata'] as Map).isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (l['govt_metadata'] as Map).entries.map((e) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppTheme.accentTeal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.accentTeal.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      '${e.key}: ${e.value}',
                      style: AppTheme.labelSmall.copyWith(
                        color: AppTheme.accentTeal,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 16),

            // Bill status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _statusColor(l['bill_status'] ?? 'draft'),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    (l['bill_status'] ?? 'draft').toUpperCase(),
                    style: AppTheme.labelSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (hasPdfUrl)
                  PremiumButtons.ghost(
                    label: 'Cloud PDF',
                    icon: Icons.cloud_download_rounded,
                    onPressed: () async {
                      final url = l['pdf_report_url'].toString();
                      await Clipboard.setData(ClipboardData(text: url));
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'PDF URL copied to clipboard',
                              style: AppTheme.bodyMedium.copyWith(color: Colors.white),
                            ),
                            backgroundColor: AppTheme.success,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statChip(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            '$label: $value',
            style: AppTheme.bodySmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'cleared':
        return AppTheme.success;
      case 'submitted':
        return AppTheme.warning;
      default:
        return AppTheme.textMuted;
    }
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  String _buildRouteString(Map<String, dynamic> l) {
    final routeStops = l['route_stops'];
    if (routeStops is List && routeStops.isNotEmpty) {
      final cities = routeStops
          .map(
            (s) => s is Map
                ? s['destination']?.toString() ?? ''
                : s.toString(),
          )
          .where((s) => s.isNotEmpty)
          .toList();
      if (cities.isNotEmpty) {
        return cities.join(' → ');
      }
    }
    final dest = l['destination']?.toString() ?? '';
    if (dest.contains(' - ')) {
      return dest
          .split(' - ')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .join(' → ');
    }
    return '${l['source'] ?? ''} → $dest';
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback? onPressed,
    bool isLoading = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: IconButton(
        icon: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: color,
                ),
              )
            : Icon(icon, color: color, size: 20),
        onPressed: onPressed,
        tooltip: '',
        padding: const EdgeInsets.all(10),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      ),
    );
  }

  Future<void> _generateAndUploadPdf(Map<String, dynamic> log) async {
    final logId = log['id']?.toString() ?? '';
    setState(() => _generatingId = logId);
    try {
      // TODO: Implement PDF generation
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'PDF generation coming soon',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white),
            ),
            backgroundColor: AppTheme.info,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: $e',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white),
            ),
            backgroundColor: AppTheme.error,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _generatingId = null);
    }
  }

  void _showEditDialog(Map<String, dynamic> log) {
    final srcCtrl = TextEditingController(text: log['source']?.toString() ?? '');
    final destCtrl = TextEditingController(text: log['destination']?.toString() ?? '');
    final startCtrl = TextEditingController(text: (log['start_odometer'] ?? 0).toString());
    final endCtrl = TextEditingController(text: (log['end_odometer'] ?? 0).toString());
    final fuelCtrl = TextEditingController(text: (log['fuel'] ?? 0).toString());
    final tollCtrl = TextEditingController(text: (log['toll'] ?? 0).toString());
    String status = log['bill_status']?.toString() ?? 'draft';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: AppTheme.elevatedShadows,
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  color: AppTheme.glassBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Edit Logbook Entry',
                      style: AppTheme.titleLarge.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primaryNavy,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close_rounded, color: AppTheme.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PremiumTextField(
                        controller: srcCtrl,
                        label: 'Source',
                        hint: 'Starting location',
                        prefixIcon: Icons.location_on_rounded,
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: destCtrl,
                        label: 'Destination',
                        hint: 'Ending location',
                        prefixIcon: Icons.flag_rounded,
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: PremiumTextField(
                              controller: startCtrl,
                              label: 'Start KM',
                              hint: '0',
                              prefixIcon: Icons.speed_rounded,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PremiumTextField(
                              controller: endCtrl,
                              label: 'End KM',
                              hint: '0',
                              prefixIcon: Icons.flag_circle_rounded,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: PremiumTextField(
                              controller: fuelCtrl,
                              label: 'Fuel (₹)',
                              hint: '0',
                              prefixIcon: Icons.local_gas_station_rounded,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: PremiumTextField(
                              controller: tollCtrl,
                              label: 'Toll (₹)',
                              hint: '0',
                              prefixIcon: Icons.account_balance_rounded,
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      PremiumSegmentedControl<String>(
                        selected: status,
                        options: const [
                          'draft',
                          'submitted',
                          'cleared',
                        ],
                        labelBuilder: (v) => v == 'draft'
                            ? 'Draft'
                            : v == 'submitted'
                                ? 'Submitted'
                                : 'Cleared',
                        iconBuilder: (v) => v == 'draft'
                            ? Icons.edit_rounded
                            : v == 'submitted'
                                ? Icons.send_rounded
                                : Icons.check_circle_rounded,
                        onChanged: (v) => setState(() => status = v),
                      ),
                      const SizedBox(height: 32),

                      PremiumButtons.primary(
                        label: 'Save Changes',
                        icon: Icons.save_rounded,
                        isFullWidth: true,
                        onPressed: () async {
                          await widget.firebaseService.updateLogbook(log['id'] as String, {
                            'source': srcCtrl.text.trim(),
                            'destination': destCtrl.text.trim(),
                            'start_odometer': double.tryParse(startCtrl.text.trim()) ?? 0,
                            'end_odometer': double.tryParse(endCtrl.text.trim()) ?? 0,
                            'fuel': double.tryParse(fuelCtrl.text.trim()) ?? 0,
                            'toll': double.tryParse(tollCtrl.text.trim()) ?? 0,
                            'bill_status': status,
                          });
                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Logbook updated successfully',
                                  style: AppTheme.bodyMedium.copyWith(color: Colors.white),
                                ),
                                backgroundColor: AppTheme.success,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmDelete(Map<String, dynamic> log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Entry', style: AppTheme.titleLarge.copyWith(color: AppTheme.error)),
        content: Text(
          'Are you sure you want to delete this logbook entry? This action cannot be undone.',
          style: AppTheme.bodyMedium,
        ),
        actions: [
          PremiumButtons.outlined(
            label: 'Cancel',
            onPressed: () => Navigator.pop(context),
            borderColor: AppTheme.glassBorder,
          ),
          PremiumButtons.destructive(
            label: 'Delete',
            onPressed: () async {
              await widget.firebaseService.deleteLogbook(log['id'] as String);
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Logbook entry deleted',
                      style: AppTheme.bodyMedium.copyWith(color: Colors.white),
                    ),
                    backgroundColor: AppTheme.success,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}