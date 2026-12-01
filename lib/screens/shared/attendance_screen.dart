import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class AttendanceScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final bool isDriverView;
  final String? currentDriverId;
  const AttendanceScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.isDriverView = false,
    this.currentDriverId,
  });

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with TickerProviderStateMixin {
  String? _selectedDriverId;
  DateTime _selectedDate = DateTime.now();
  bool _didInitDate = false;
  late AnimationController _fadeController;

  final AppLocalizations _loc = AppLocalizations();

  @override
  void initState() {
    super.initState();
    _selectedDriverId = widget.currentDriverId;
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didInitDate) {
      _selectedDate = DateTime.now();
      _didInitDate = true;
    }
  }

  Future<void> _markAttendance(String driverId, String status) async {
    try {
      await widget.firebaseService.addAttendance({
        'driver_id': driverId,
        'status': status,
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
        'marked_by': widget.isDriverView ? 'self' : 'director',
        'marked_at': DateTime.now().toIso8601String(),
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Marked as $status',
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
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          PremiumSliverAppBar(
            title: widget.isDriverView ? 'My Attendance' : 'Attendance Management',
            subtitle: widget.isDriverView ? 'Track your daily status' : 'Mark & monitor driver attendance',
            authService: widget.authService,
            gradient: widget.isDriverView ? AppTheme.driverGradient : AppTheme.directorGradient,
            expandedHeight: 120,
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Selector
          _buildDateSelector(),
          const SizedBox(height: 24),

          if (!widget.isDriverView) ...[
            // Driver selector for director view
            _buildDriverSelector(),
            const SizedBox(height: 24),
          ] else ...[
            // Quick status for driver
            _buildMyTodaysStatus(),
            const SizedBox(height: 24),
          ],

          // Attendance Overview Chart
          _buildAttendanceChart(),
        ],
      ),
    );
  }

  Widget _buildDateSelector() {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 20,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.info.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.calendar_today_rounded, color: AppTheme.info, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _loc.t('date'),
                  style: AppTheme.labelSmall.copyWith(
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  DateFormat('EEEE, dd MMM yyyy').format(_selectedDate),
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ],
            ),
          ),
          PremiumButtons.outlined(
            label: 'Change Date',
            icon: Icons.edit_calendar_rounded,
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _selectedDate,
                firstDate: DateTime(2024),
                lastDate: DateTime(2030),
              );
              if (picked != null) {
                setState(() => _selectedDate = picked);
              }
            },
            borderColor: AppTheme.glassBorder,
          ),
        ],
      ),
    );
  }

  Widget _buildDriverSelector() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.profileStream('driver'),
      builder: (context, driverSnap) {
        final drivers = driverSnap.data ?? [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.people_rounded, color: AppTheme.primary, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  'Mark Attendance',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: widget.firebaseService.attendanceStream(),
              builder: (context, attSnap) {
                final allAttendance = attSnap.data ?? [];
                final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

                if (drivers.isEmpty) {
                  return PremiumEmptyState(
                    icon: Icons.person_outline_rounded,
                    title: 'No drivers found',
                    message: 'Add drivers from the management screen',
                  );
                }

                return Column(
                  children: drivers.asMap().entries.map((entry) {
                    final index = entry.key;
                    final d = entry.value;
                    final driverAtts = allAttendance
                        .where(
                          (a) =>
                              a['driver_id'] == d['id'] &&
                              a['date'] == dateStr,
                        )
                        .toList();
                    final currentStatus = driverAtts.isNotEmpty
                        ? driverAtts.first['status']
                        : null;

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
                      child: _buildDriverAttendanceCard(d, currentStatus),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildDriverAttendanceCard(
    Map<String, dynamic> driver,
    String? currentStatus,
  ) {
    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      blur: 15,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _statusColor(currentStatus).withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(
                color: _statusColor(currentStatus).withValues(alpha: 0.3),
                width: 2,
              ),
            ),
            child: Icon(
              _statusIcon(currentStatus),
              color: _statusColor(currentStatus),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              driver['name']?.toString() ?? 'Unknown',
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _attButton(
                driver['id'] as String,
                'present',
                'Present',
                AppTheme.success,
                currentStatus == 'present',
              ),
              const SizedBox(width: 8),
              _attButton(
                driver['id'] as String,
                'absent',
                'Absent',
                AppTheme.error,
                currentStatus == 'absent',
              ),
              const SizedBox(width: 8),
              _attButton(
                driver['id'] as String,
                'holiday',
                'Holiday',
                AppTheme.warning,
                currentStatus == 'holiday',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _attButton(
    String driverId,
    String status,
    String label,
    Color color,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () => _markAttendance(driverId, status),
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? color : color.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: AppTheme.labelMedium.copyWith(
            color: isSelected ? Colors.white : color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildMyTodaysStatus() {
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.attendanceStream(),
      builder: (context, snap) {
        final allAttendance = snap.data ?? [];
        final myAtt = allAttendance
            .where(
              (a) =>
                  a['driver_id'] == widget.currentDriverId &&
                  a['date'] == dateStr,
            )
            .toList();
        final currentStatus = myAtt.isNotEmpty ? myAtt.first['status'] : null;

        return AppTheme.glassCard(
          padding: const EdgeInsets.all(24),
          borderRadius: 20,
          blur: 20,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _statusColor(currentStatus).withValues(alpha: 0.2),
                      _statusColor(currentStatus).withValues(alpha: 0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _statusColor(currentStatus).withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  _statusIcon(currentStatus),
                  color: _statusColor(currentStatus),
                  size: 36,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Status",
                      style: AppTheme.labelMedium.copyWith(
                        color: AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      (currentStatus ?? 'not marked').toUpperCase(),
                      style: AppTheme.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _statusColor(currentStatus),
                      ),
                    ),
                    if (currentStatus == 'not marked')
                      PremiumButtons.primary(
                        label: 'Mark Present',
                        icon: Icons.check_rounded,
                        onPressed: () =>
                            _markAttendance(widget.currentDriverId!, 'present'),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAttendanceChart() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.pie_chart_rounded, color: AppTheme.accent, size: 22),
            ),
            const SizedBox(width: 12),
            Text(
              'Attendance Overview',
              style: AppTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryNavy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        if (!widget.isDriverView)
          _buildAllDriversChart()
        else
          _buildSingleDriverChart(),
      ],
    );
  }

  Widget _buildAllDriversChart() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.attendanceStream(),
      builder: (context, snap) {
        final allAttendance = snap.data ?? [];
        final totalPresent =
            allAttendance.where((a) => a['status'] == 'present').length;
        final totalAbsent = allAttendance.where((a) => a['status'] == 'absent').length;
        final totalHoliday =
            allAttendance.where((a) => a['status'] == 'holiday').length;
        final total = totalPresent + totalAbsent + totalHoliday;

        if (total == 0) {
          return PremiumEmptyState(
            icon: Icons.pie_chart_outline_rounded,
            title: 'No attendance records',
            message: 'Mark attendance to see the overview',
          );
        }

        return AppTheme.glassCard(
          padding: const EdgeInsets.all(24),
          borderRadius: 20,
          blur: 20,
          child: Column(
            children: [
              Text(
                'All Drivers',
                style: AppTheme.titleMedium.copyWith(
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
                          if (totalPresent > 0)
                            PieChartSectionData(
                              value: totalPresent.toDouble(),
                              color: AppTheme.success,
                              title: '$totalPresent',
                              radius: 60,
                              titleStyle: AppTheme.labelMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                              badgeWidget: _buildBadge('Present', totalPresent),
                              badgePositionPercentageOffset: 1.3,
                            ),
                          if (totalAbsent > 0)
                            PieChartSectionData(
                              value: totalAbsent.toDouble(),
                              color: AppTheme.error,
                              title: '$totalAbsent',
                              radius: 60,
                              titleStyle: AppTheme.labelMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                              badgeWidget: _buildBadge('Absent', totalAbsent),
                              badgePositionPercentageOffset: 1.3,
                            ),
                          if (totalHoliday > 0)
                            PieChartSectionData(
                              value: totalHoliday.toDouble(),
                              color: AppTheme.warning,
                              title: '$totalHoliday',
                              radius: 60,
                              titleStyle: AppTheme.labelMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                              badgeWidget: _buildBadge('Holiday', totalHoliday),
                              badgePositionPercentageOffset: 1.3,
                            ),
                        ],
                        sectionsSpace: 3,
                        centerSpaceRadius: 50,
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$total',
                            style: AppTheme.headlineMedium.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryNavy,
                              fontFamily: 'Inter',
                            ),
                          ),
                          Text(
                            'Total Records',
                            style: AppTheme.labelSmall.copyWith(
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
                  _legendItem('Present', totalPresent, AppTheme.success),
                  if (totalPresent > 0 && (totalAbsent > 0 || totalHoliday > 0))
                    const SizedBox(width: 20),
                  if (totalAbsent > 0)
                    _legendItem('Absent', totalAbsent, AppTheme.error),
                  if (totalAbsent > 0 && totalHoliday > 0)
                    const SizedBox(width: 20),
                  if (totalHoliday > 0)
                    _legendItem('Holiday', totalHoliday, AppTheme.warning),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSingleDriverChart() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.attendanceStream(),
      builder: (context, snap) {
        final allAttendance = snap.data ?? [];
        final driverAtts = allAttendance
            .where((a) => a['driver_id'] == widget.currentDriverId)
            .toList();
        final present =
            driverAtts.where((a) => a['status'] == 'present').length;
        final absent = driverAtts.where((a) => a['status'] == 'absent').length;
        final holiday =
            driverAtts.where((a) => a['status'] == 'holiday').length;
        final total = present + absent + holiday;

        if (total == 0) {
          return PremiumEmptyState(
            icon: Icons.pie_chart_outline_rounded,
            title: 'No attendance records',
            message: 'Your attendance history will appear here',
          );
        }

        return AppTheme.glassCard(
          padding: const EdgeInsets.all(24),
          borderRadius: 20,
          blur: 20,
          child: Column(
            children: [
              Text(
                'My Attendance',
                style: AppTheme.titleMedium.copyWith(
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
                          if (present > 0)
                            PieChartSectionData(
                              value: present.toDouble(),
                              color: AppTheme.success,
                              title: '$present',
                              radius: 60,
                              titleStyle: AppTheme.labelMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                              badgeWidget: _buildBadge('Present', present),
                              badgePositionPercentageOffset: 1.3,
                            ),
                          if (absent > 0)
                            PieChartSectionData(
                              value: absent.toDouble(),
                              color: AppTheme.error,
                              title: '$absent',
                              radius: 60,
                              titleStyle: AppTheme.labelMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                              badgeWidget: _buildBadge('Absent', absent),
                              badgePositionPercentageOffset: 1.3,
                            ),
                          if (holiday > 0)
                            PieChartSectionData(
                              value: holiday.toDouble(),
                              color: AppTheme.warning,
                              title: '$holiday',
                              radius: 60,
                              titleStyle: AppTheme.labelMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                              badgeWidget: _buildBadge('Holiday', holiday),
                              badgePositionPercentageOffset: 1.3,
                            ),
                        ],
                        sectionsSpace: 3,
                        centerSpaceRadius: 50,
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$total',
                            style: AppTheme.headlineMedium.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryNavy,
                              fontFamily: 'Inter',
                            ),
                          ),
                          Text(
                            'Total Days',
                            style: AppTheme.labelSmall.copyWith(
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
                  _legendItem('Present', present, AppTheme.success),
                  if (present > 0 && (absent > 0 || holiday > 0))
                    const SizedBox(width: 20),
                  if (absent > 0)
                    _legendItem('Absent', absent, AppTheme.error),
                  if (absent > 0 && holiday > 0)
                    const SizedBox(width: 20),
                  if (holiday > 0)
                    _legendItem('Holiday', holiday, AppTheme.warning),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBadge(String label, int value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        boxShadow: AppTheme.cardShadows,
      ),
      child: Text(
        '$label: $value',
        style: AppTheme.labelSmall.copyWith(
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
        ),
      ),
    );
  }

  Widget _legendItem(String label, int count, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          '$label ($count)',
          style: AppTheme.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
      ],
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'present':
        return AppTheme.success;
      case 'absent':
        return AppTheme.error;
      case 'holiday':
        return AppTheme.warning;
      default:
        return AppTheme.textMuted;
    }
  }

  IconData _statusIcon(String? status) {
    switch (status) {
      case 'present':
        return Icons.check_circle_rounded;
      case 'absent':
        return Icons.cancel_rounded;
      case 'holiday':
        return Icons.wb_sunny_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }
}