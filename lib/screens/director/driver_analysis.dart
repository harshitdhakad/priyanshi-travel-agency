import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class DriverAnalysisScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const DriverAnalysisScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<DriverAnalysisScreen> createState() => _DriverAnalysisScreenState();
}

class _DriverAnalysisScreenState extends State<DriverAnalysisScreen>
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          PremiumSliverAppBar(
            title: 'Driver Analysis',
            subtitle: 'Performance metrics & salary insights',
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
      stream: widget.firebaseService.profilesStream('driver'),
      builder: (ctx, dSnap) {
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: widget.firebaseService.attendanceStream(),
          builder: (ctx, aSnap) {
            return StreamBuilder<List<Map<String, dynamic>>>(
              stream: widget.firebaseService.salaryAdvancesStream(),
              builder: (ctx, advSnap) {
                final drivers = dSnap.data ?? [];
                final allAtts = aSnap.data ?? [];
                final allAdvances = advSnap.data ?? [];

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMonthSelector(),
                      const SizedBox(height: 24),

                      // All drivers summary pie chart
                      _buildOverallAttendanceChart(allAtts),
                      const SizedBox(height: 24),

                      // Individual drivers
                      Text(
                        'Individual Driver Performance',
                        style: AppTheme.headlineSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (drivers.isEmpty)
                        PremiumEmptyState(
                          icon: Icons.people_outline,
                          title: 'No drivers found',
                          message: 'Add drivers to view performance analytics',
                        )
                      else
                        ...drivers.map((driver) {
                          final driverId = driver['id'] as String;
                          final name = driver['name'] ?? 'Unknown';
                          final baseSalary =
                              double.tryParse(driver['salary']?.toString() ?? '0') ?? 0;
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
                          final total = present + absent + holiday;
                          final monthAdv = allAdvances
                              .where(
                                (a) =>
                                    a['driver_id'] == driverId &&
                                    (a['advance_date'] ?? '').startsWith(_selectedMonth),
                              )
                              .toList();
                          final totalAdv = monthAdv.fold(
                            0.0,
                            (s, a) =>
                                s + (double.tryParse(a['amount']?.toString() ?? '0') ?? 0),
                          );
                          final workingDays = present + holiday;
                          final perDay = baseSalary > 0 ? baseSalary / 30.0 : 0.0;
                          final finalSalary = (perDay * workingDays) - totalAdv;

                          return _buildDriverCard(
                            name: name,
                            driverId: driverId,
                            baseSalary: baseSalary,
                            present: present,
                            absent: absent,
                            holiday: holiday,
                            total: total,
                            totalAdv: totalAdv,
                            workingDays: workingDays,
                            perDay: perDay,
                            finalSalary: finalSalary,
                            monthAdv: monthAdv,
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
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Driver Analysis',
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

  Widget _buildOverallAttendanceChart(List<Map<String, dynamic>> allAtts) {
    final monthAtts = allAtts
        .where((a) => (a['date'] ?? '').startsWith(_selectedMonth))
        .toList();
    final p = monthAtts.where((a) => a['status'] == 'present').length;
    final ab = monthAtts.where((a) => a['status'] == 'absent').length;
    final h = monthAtts.where((a) => a['status'] == 'holiday').length;
    final total = p + ab + h;

    if (total == 0) {
      return PremiumEmptyState(
        icon: Icons.analytics_outlined,
        title: 'No attendance data',
        message: 'No attendance records for $_selectedMonth',
      );
    }

    return AppTheme.glassCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 20,
      blur: 20,
      child: Column(
        children: [
          Text(
            'All Drivers Attendance',
            style: AppTheme.titleLarge.copyWith(
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryNavy,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: Stack(
              children: [
                PieChart(
                  PieChartData(
                    sections: [
                      PieChartSectionData(
                        value: p.toDouble(),
                        color: AppTheme.success,
                        title: '$p',
                        radius: 70,
                        titleStyle: AppTheme.labelMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      PieChartSectionData(
                        value: ab.toDouble(),
                        color: AppTheme.error,
                        title: '$ab',
                        radius: 70,
                        titleStyle: AppTheme.labelMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      PieChartSectionData(
                        value: h.toDouble(),
                        color: AppTheme.info,
                        title: '$h',
                        radius: 70,
                        titleStyle: AppTheme.labelMedium.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                    sectionsSpace: 3,
                    centerSpaceRadius: 50,
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {},
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '$total',
                        style: AppTheme.displayMedium.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      Text(
                        'Total Days',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legend('Present', AppTheme.success, p),
              const SizedBox(width: 24),
              _legend('Absent', AppTheme.error, ab),
              const SizedBox(width: 24),
              _legend('Holiday', AppTheme.info, h),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legend(String label, Color color, int count) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.3),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTheme.labelMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            Text(
              '$count days',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDriverCard({
    required String name,
    required String driverId,
    required double baseSalary,
    required int present,
    required int absent,
    required int holiday,
    required int total,
    required double totalAdv,
    required int workingDays,
    required double perDay,
    required double finalSalary,
    required List<Map<String, dynamic>> monthAdv,
  }) {
    final attendancePercent = total > 0 ? (present + holiday) / total * 100 : 0.0;

    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 20,
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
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
            name[0].toUpperCase(),
            style: AppTheme.labelLarge.copyWith(
              color: AppTheme.primaryNavy,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          name,
          style: AppTheme.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        subtitle: Text(
          'P:$present  A:$absent  H:$holiday  |  Salary: ₹${finalSalary.toStringAsFixed(0)}',
          style: AppTheme.bodySmall.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(top: 8),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Individual pie chart
                if (total > 0)
                  SizedBox(
                    height: 180,
                    child: Stack(
                      children: [
                        PieChart(
                          PieChartData(
                            sections: [
                              PieChartSectionData(
                                value: present.toDouble(),
                                color: AppTheme.success,
                                title: '$present',
                                radius: 55,
                                titleStyle: AppTheme.labelMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              PieChartSectionData(
                                value: absent.toDouble(),
                                color: AppTheme.error,
                                title: '$absent',
                                radius: 55,
                                titleStyle: AppTheme.labelMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              PieChartSectionData(
                                value: holiday.toDouble(),
                                color: AppTheme.info,
                                title: '$holiday',
                                radius: 55,
                                titleStyle: AppTheme.labelMedium.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                            sectionsSpace: 3,
                            centerSpaceRadius: 40,
                          ),
                        ),
                        Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${attendancePercent.toStringAsFixed(0)}%',
                                style: AppTheme.headlineSmall.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryNavy,
                                ),
                              ),
                              Text(
                                'Attendance',
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                      _row('Base Salary', '₹${baseSalary.toStringAsFixed(0)}', AppTheme.textMuted),
                      _row('Working Days', '$workingDays / 30', AppTheme.accentTeal),
                      _row(
                        'After Attendance',
                        '₹${(perDay * workingDays).toStringAsFixed(0)}',
                        AppTheme.info,
                      ),
                      _row(
                        'Advance Taken',
                        '- ₹${totalAdv.toStringAsFixed(0)}',
                        AppTheme.error,
                      ),
                      const Divider(height: 20, color: AppTheme.glassBorder),
                      _row(
                        'Final Salary',
                        '₹${finalSalary.toStringAsFixed(0)}',
                        AppTheme.primaryNavy,
                        bold: true,
                        isLarge: true,
                      ),
                    ],
                  ),
                ),

                // Advances list
                if (monthAdv.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Advances:',
                      style: AppTheme.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...monthAdv.map(
                    (a) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: AppTheme.glassCard(
                        padding: const EdgeInsets.all(12),
                        borderRadius: 12,
                        blur: 10,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '• ${a['reason'] ?? 'N/A'} (${a['advance_date']})',
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            Text(
                              '₹${a['amount']}',
                              style: AppTheme.labelSmall.copyWith(
                                color: AppTheme.error,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(
    String label,
    String value,
    Color color, {
    bool bold = false,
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
              color: AppTheme.textSecondary,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              fontSize: isLarge ? 16 : 14,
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