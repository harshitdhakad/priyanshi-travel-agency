import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class SalaryManagementScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final bool isDriverView;
  final String? currentDriverId;
  const SalaryManagementScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.isDriverView = false,
    this.currentDriverId,
  });

  @override
  State<SalaryManagementScreen> createState() => _SalaryManagementScreenState();
}

class _SalaryManagementScreenState extends State<SalaryManagementScreen>
    with TickerProviderStateMixin {
  String _selectedMonth = DateFormat('yyyy-MM').format(DateTime.now());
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

  void _showAdvanceDialog({String? driverId, String? driverName}) {
    final amtCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          driverName != null ? 'Advance for $driverName' : 'Add Advance',
          style: AppTheme.headlineSmall.copyWith(
            color: AppTheme.primaryNavy,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PremiumTextField(
                controller: amtCtrl,
                label: 'Amount (₹)',
                keyboardType: TextInputType.number,
                prefixIcon: Icons.currency_rupee_rounded,
              ),
              const SizedBox(height: 12),
              PremiumTextField(
                controller: reasonCtrl,
                label: 'Reason (what for?)',
                prefixIcon: Icons.note_alt_outlined,
              ),
              const SizedBox(height: 12),
              PremiumTextField(
                controller: dateCtrl,
                label: 'Date',
                prefixIcon: Icons.calendar_today_rounded,
                readOnly: true,
                onTap: () async {
                  final p = await showDatePicker(
                    context: ctx,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2024),
                    lastDate: DateTime(2030),
                  );
                  if (p != null) {
                    dateCtrl.text = DateFormat('yyyy-MM-dd').format(p);
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          PremiumButtons.ghost(
            label: _loc.t('cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          PremiumButtons.primary(
            label: _loc.t('save'),
            icon: Icons.save_rounded,
            isLoading: false,
            onPressed: () async {
              if (amtCtrl.text.isEmpty || driverId == null) return;
              await widget.firebaseService.addSalaryAdvance({
                'driverId': driverId,
                'amount': double.tryParse(amtCtrl.text) ?? 0,
                'reason': reasonCtrl.text,
                'date': dateCtrl.text,
              });
              if (ctx.mounted) Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          PremiumSliverAppBar(
            title: widget.isDriverView ? _loc.t('my_salary') : _loc.t('salary_management'),
            subtitle: widget.isDriverView
                ? 'Your earnings overview'
                : 'Monthly salary calculations & advances',
            authService: widget.authService,
            gradient: AppTheme.goldGradient,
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
      stream: widget.firebaseService.profilesStream('driver'),
      builder: (ctx, dSnap) {
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: widget.firebaseService.attendanceStream(),
          builder: (ctx, aSnap) {
            return StreamBuilder<List<Map<String, dynamic>>>(
              stream: widget.firebaseService.salaryAdvancesStream(),
              builder: (ctx, advSnap) {
                return StreamBuilder<List<Map<String, dynamic>>>(
                  stream: widget.firebaseService.salariesStream(month: _selectedMonth),
                  builder: (ctx, paySnap) {
                    final drivers = dSnap.data ?? [];
                    final allAtts = aSnap.data ?? [];
                    final allAdvances = advSnap.data ?? [];
                    final allPayments = paySnap.data ?? [];

                    var displayDrivers = drivers;
                    if (widget.isDriverView && widget.currentDriverId != null) {
                      displayDrivers = drivers
                          .where((d) => d['id'] == widget.currentDriverId)
                          .toList();
                    }

                    return SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildMonthSelector(),
                          const SizedBox(height: 24),
                          ...displayDrivers.map((driver) {
                            final driverId = driver['id'];
                            final driverName = driver['name'];
                            final baseSalary = driver['salary'] ?? 0;

                            final monthAtts = allAtts
                                .where(
                                  (a) =>
                                      a['driver_id'] == driverId &&
                                      (a['date'] ?? '').startsWith(_selectedMonth),
                                )
                                .toList();
                            final present = monthAtts
                                .where((a) => a['status'] == 'present')
                                .length;
                            final absent = monthAtts
                                .where((a) => a['status'] == 'absent')
                                .length;
                            final holiday = monthAtts
                                .where((a) => a['status'] == 'holiday')
                                .length;
                            final workingDays = present + holiday;
                            final perDay = baseSalary > 0 ? baseSalary / 30 : 0;
                            final attendanceSalary = perDay * workingDays;

                            final monthAdvances = allAdvances
                                .where(
                                  (a) =>
                                      a['driver_id'] == driverId &&
                                      (a['advance_date'] ?? '').startsWith(_selectedMonth),
                                )
                                .toList();
                            final totalAdvance = monthAdvances.fold(
                              0.0,
                              (s, a) =>
                                  s + (double.tryParse(a['amount']?.toString() ?? '0') ?? 0),
                            );

                            final finalSalary = attendanceSalary - totalAdvance;

                            final payment = allPayments
                                .where(
                                  (p) =>
                                      p['driverId'] == driverId &&
                                      p['month'] == _selectedMonth,
                                )
                                .toList();
                            final isPaid =
                                payment.isNotEmpty && payment.first['isPaid'] == true;
                            final salaryRecordId = payment.isNotEmpty ? payment.first['id'] : null;

                            return _buildDriverSalaryCard(
                              driverId: driverId,
                              driverName: driverName,
                              baseSalary: baseSalary,
                              present: present,
                              absent: absent,
                              holiday: holiday,
                              workingDays: workingDays,
                              attendanceSalary: attendanceSalary,
                              totalAdvance: totalAdvance,
                              finalSalary: finalSalary,
                              isPaid: isPaid,
                              monthAdvances: monthAdvances,
                              salaryRecordId: salaryRecordId,
                            );
                          }),
                        ],
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          widget.isDriverView ? 'My Salary' : 'Salary Management',
          style: AppTheme.headlineSmall.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryNavy,
          ),
        ),
        PremiumButtons.outlined(
          label: _selectedMonth,
          icon: Icons.calendar_month_rounded,
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(2024),
              lastDate: DateTime(2030),
            );
            if (picked != null) {
              setState(
                () => _selectedMonth = DateFormat('yyyy-MM').format(picked),
              );
            }
          },
          borderColor: AppTheme.glassBorder,
        ),
      ],
    );
  }

  Widget _buildDriverSalaryCard({
    required String driverId,
    required String driverName,
    required double baseSalary,
    required int present,
    required int absent,
    required int holiday,
    required int workingDays,
    required double attendanceSalary,
    required double totalAdvance,
    required double finalSalary,
    required bool isPaid,
    required List<Map<String, dynamic>> monthAdvances,
    required String? salaryRecordId,
  }) {
    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Driver header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: AppTheme.goldGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.highlightGold.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Text(
                      driverName[0].toUpperCase(),
                      style: AppTheme.labelLarge.copyWith(
                        color: AppTheme.primaryNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        driverName,
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'Base: ₹${baseSalary.toStringAsFixed(0)}/month',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (!widget.isDriverView)
                Column(
                  children: [
                    if (!isPaid)
                      PremiumButtons.primary(
                        label: 'Mark Paid',
                        icon: Icons.check_circle_rounded,
                        isFullWidth: false,
                        onPressed: salaryRecordId != null
                        ? () async {
                          await widget.firebaseService.markSalaryPaid(salaryRecordId);
                        }
                        : () {},
                      )
                    else
                      PremiumStatusBadge(
                        label: 'PAID',
                        type: StatusType.success,
                      ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Salary breakdown
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.surfaceVariant.withValues(alpha: 0.5),
                  AppTheme.background.withValues(alpha: 0.8),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.glassBorder, width: 1),
            ),
            child: Column(
              children: [
                _salaryRow(
                  'Base Salary',
                  '₹${baseSalary.toStringAsFixed(0)}',
                  AppTheme.textMuted,
                ),
                _salaryRow(
                  'Working Days',
                  '$workingDays / 30',
                  AppTheme.accentTeal,
                ),
                _salaryRow(
                  'Present: $present  |  Absent: $absent  |  Holiday: $holiday',
                  '',
                  AppTheme.textHint,
                  isDetail: true,
                ),
                _salaryRow(
                  'After Attendance',
                  '₹${attendanceSalary.toStringAsFixed(0)}',
                  AppTheme.info,
                ),
                _salaryRow(
                  'Advance Taken',
                  '- ₹${totalAdvance.toStringAsFixed(0)}',
                  AppTheme.error,
                ),
                const Divider(height: 20, color: AppTheme.glassBorder),
                _salaryRow(
                  'Final Salary',
                  '₹${finalSalary.toStringAsFixed(0)}',
                  isPaid ? AppTheme.success : AppTheme.primaryNavy,
                  bold: true,
                  isLarge: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Advances section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Advances This Month',
                style: AppTheme.labelLarge.copyWith(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!widget.isDriverView)
                PremiumButtons.ghost(
                  label: 'Add Advance',
                  icon: Icons.add_rounded,
                  onPressed: () => _showAdvanceDialog(
                    driverId: driverId,
                    driverName: driverName,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (monthAdvances.isEmpty)
            PremiumEmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No advances this month',
              message: 'Advances will appear here when added',
            )
          else
            ...monthAdvances.map(
              (adv) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppTheme.glassCard(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 14,
                  blur: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '• ${adv['reason'] ?? 'No reason'} — ${adv['advance_date']}',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      Text(
                        '₹${adv['amount']}',
                        style: AppTheme.labelMedium.copyWith(
                          color: AppTheme.error,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (!widget.isDriverView)
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppTheme.error,
                          ),
                          onPressed: () async {
                            await widget.firebaseService.deleteSalaryAdvance(
                                adv['id']);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _salaryRow(
    String label,
    String value,
    Color color, {
    bool bold = false,
    bool isDetail = false,
    bool isLarge = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: (isLarge ? AppTheme.titleMedium : AppTheme.bodyMedium).copyWith(
              color: isDetail ? AppTheme.textHint : AppTheme.textSecondary,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              fontSize: isDetail ? 12 : (isLarge ? 16 : 14),
            ),
          ),
          Text(
            value,
            style: (isLarge ? AppTheme.titleLarge : AppTheme.bodyLarge).copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: isLarge ? 20 : 15,
            ),
          ),
        ],
      ),
    );
  }
}