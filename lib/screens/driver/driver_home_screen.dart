import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class DriverHomeScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final String? driverId;
  final double monthlySalary;

  const DriverHomeScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.driverId,
    this.monthlySalary = 0,
  });

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;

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
            title: 'My Dashboard',
            subtitle: 'Welcome back, Driver',
            authService: widget.authService,
            gradient: AppTheme.driverGradient,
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
          // Today's Attendance Card
          _buildTodaysAttendance(),
          const SizedBox(height: 20),

          // Monthly Salary Card
          _buildMonthlySalary(),
          const SizedBox(height: 24),

          // Attendance Overview Chart
          _buildAttendanceChart(),
          const SizedBox(height: 24),

          // My Bookings
          _buildMyBookings(),
          const SizedBox(height: 24),

          // Office Assignments
          _buildOfficeAssignments(),
        ],
      ),
    );
  }

  Widget _buildTodaysAttendance() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.attendanceStream(),
      builder: (context, snap) {
        final allAtts = snap.data ?? [];
        final myAtts = widget.driverId != null
            ? allAtts.where((a) => a['driver_id'] == widget.driverId).toList()
            : [];
        final todayAtt = myAtts.where((a) => a['date'] == today).toList();
        final todayStatus = todayAtt.isNotEmpty ? todayAtt.first['status'] : 'not marked';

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
                      _statusColor(todayStatus).withValues(alpha: 0.2),
                      _statusColor(todayStatus).withValues(alpha: 0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: _statusColor(todayStatus).withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  _statusIcon(todayStatus),
                  color: _statusColor(todayStatus),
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
                      todayStatus.toUpperCase(),
                      style: AppTheme.headlineSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: _statusColor(todayStatus),
                      ),
                    ),
                    Text(
                      DateFormat('EEEE, MMM d, yyyy').format(DateTime.now()),
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (todayStatus == 'not marked')
                PremiumButtons.primary(
                  label: 'Mark Present',
                  icon: Icons.check_rounded,
                  onPressed: () async {
                    await widget.firebaseService.addAttendance({
                      'driver_id': widget.driverId!,
                      'date': today,
                      'status': 'present',
                      'marked_at': DateTime.now().toIso8601String(),
                    });
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Attendance marked successfully',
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
      },
    );
  }

  Widget _buildMonthlySalary() {
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.attendanceStream(),
      builder: (context, snap) {
        final allAtts = snap.data ?? [];
        final myAtts = widget.driverId != null
            ? allAtts.where((a) => a['driver_id'] == widget.driverId).toList()
            : [];
        final monthAtts = myAtts
            .where((a) => (a['date'] ?? '').startsWith(currentMonth))
            .toList();
        final present = monthAtts.where((a) => a['status'] == 'present').length;
        final absent = monthAtts.where((a) => a['status'] == 'absent').length;
        final holiday = monthAtts.where((a) => a['status'] == 'holiday').length;
        final total = present + absent + holiday;
        final workingDays = present + holiday;
        final salaryPerDay = widget.monthlySalary > 0 ? widget.monthlySalary / 30 : 0;
        final earnedSalary = salaryPerDay * workingDays;

        return AppTheme.glassCard(
          padding: const EdgeInsets.all(24),
          borderRadius: 20,
          blur: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monthly Salary',
                style: AppTheme.labelMedium.copyWith(
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '₹${earnedSalary.toStringAsFixed(0)}',
                style: AppTheme.headlineMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryNavy,
                  fontFamily: 'Inter',
                ),
              ),
              Text(
                'of ₹${widget.monthlySalary.toStringAsFixed(0)} (Base)',
                style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: _salaryStat('Present', '$present', AppTheme.success, Icons.check_circle_rounded)),
                  Expanded(child: _salaryStat('Absent', '$absent', AppTheme.error, Icons.cancel_rounded)),
                  Expanded(child: _salaryStat('Holiday', '$holiday', AppTheme.warning, Icons.wb_sunny_rounded)),
                ],
              ),
              if (workingDays > 0) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppTheme.success.withValues(alpha: 0.1),
                        AppTheme.success.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.success.withValues(alpha: 0.2)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.account_balance_wallet_rounded, color: AppTheme.success, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estimated This Month',
                              style: AppTheme.labelSmall.copyWith(color: AppTheme.textMuted),
                            ),
                            Text(
                              '₹${earnedSalary.toStringAsFixed(0)}',
                              style: AppTheme.titleMedium.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.success,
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
      },
    );
  }

  Widget _salaryStat(String label, String value, Color color, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTheme.titleMedium.copyWith(
            fontWeight: FontWeight.w700,
            color: color,
            fontFamily: 'Inter',
          ),
        ),
        Text(label, style: AppTheme.labelSmall.copyWith(color: AppTheme.textMuted)),
      ],
    );
  }

  Widget _buildAttendanceChart() {
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.attendanceStream(),
      builder: (context, snap) {
        final allAtts = snap.data ?? [];
        final myAtts = widget.driverId != null
            ? allAtts.where((a) => a['driver_id'] == widget.driverId).toList()
            : [];
        final monthAtts = myAtts
            .where((a) => (a['date'] ?? '').startsWith(currentMonth))
            .toList();
        final present = monthAtts.where((a) => a['status'] == 'present').length;
        final absent = monthAtts.where((a) => a['status'] == 'absent').length;
        final holiday = monthAtts.where((a) => a['status'] == 'holiday').length;
        final total = present + absent + holiday;

        return AppTheme.glassCard(
          padding: const EdgeInsets.all(24),
          borderRadius: 20,
          blur: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Attendance Overview',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                ),
              ),
              const SizedBox(height: 20),
              if (total > 0)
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
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.glassBorder),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.pie_chart_outline_rounded,
                        size: 48,
                        color: AppTheme.textMuted,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'No attendance data this month',
                        style: AppTheme.bodyLarge.copyWith(color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),
              // Legend
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (present > 0) _legendItem('Present', AppTheme.success),
                  if (present > 0 && (absent > 0 || holiday > 0)) const SizedBox(width: 16),
                  if (absent > 0) _legendItem('Absent', AppTheme.error),
                  if (absent > 0 && holiday > 0) const SizedBox(width: 16),
                  if (holiday > 0) _legendItem('Holiday', AppTheme.warning),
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

  Widget _legendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTheme.bodySmall.copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildMyBookings() {
    if (widget.driverId == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Bookings',
              style: AppTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryNavy,
              ),
            ),
            PremiumButtons.ghost(
              label: 'View All',
              icon: Icons.arrow_forward_rounded,
              onPressed: () {
                // Navigate to all bookings
              },
            ),
          ],
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: widget.firebaseService.driverBookingsStream(widget.driverId!),
          builder: (context, snap) {
            final bookings = snap.data ?? [];
            if (bookings.isEmpty) {
              return PremiumEmptyState(
                icon: Icons.book_online_outlined,
                title: 'No bookings assigned',
                message: 'New bookings will appear here',
              );
            }
            return Column(
              children: bookings.take(5).map((b) {
                final status = b['payment_status']?.toString() ?? 'pending';
                return _buildBookingCard(b, status);
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> b, String status) {
    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      blur: 15,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.info.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.directions_car_rounded, color: AppTheme.info, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  b['customer_name']?.toString() ?? 'Unknown',
                  style: AppTheme.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${b['destination'] ?? 'No destination'}',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                ),
                Text(
                  b['trip_date']?.toString() ?? '',
                  style: AppTheme.labelSmall.copyWith(color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: (status == 'paid' ? AppTheme.success : AppTheme.warning).withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              status.toUpperCase(),
              style: AppTheme.labelSmall.copyWith(
                color: status == 'paid' ? AppTheme.success : AppTheme.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfficeAssignments() {
    if (widget.driverId == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Office Assignments',
          style: AppTheme.titleLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.primaryNavy,
          ),
        ),
        const SizedBox(height: 12),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: widget.firebaseService.driverAssignmentsStream(widget.driverId!),
          builder: (context, snap) {
            final assignments = snap.data ?? [];
            if (assignments.isEmpty) {
              return PremiumEmptyState(
                icon: Icons.assignment_outlined,
                title: 'No office assignments',
                message: 'Vehicle assignments from office will appear here',
              );
            }
            return Column(
              children: assignments.take(5).map((a) {
                return AppTheme.glassCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  borderRadius: 16,
                  blur: 15,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.warning.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.assignment_rounded, color: AppTheme.warning, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              a['vehicle_number']?.toString() ?? 'Vehicle',
                              style: AppTheme.titleSmall.copyWith(
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            Text(
                              'Assigned: ${a['assigned_date'] ?? 'N/A'}',
                              style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          },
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