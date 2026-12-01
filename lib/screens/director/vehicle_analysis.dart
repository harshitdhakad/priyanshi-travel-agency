import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class VehicleAnalysisScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const VehicleAnalysisScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<VehicleAnalysisScreen> createState() => _VehicleAnalysisScreenState();
}

class _VehicleAnalysisScreenState extends State<VehicleAnalysisScreen>
    with TickerProviderStateMixin {
  String _selectedMonth = DateFormat('yyyy-MM').format(DateTime.now());
  late AnimationController _fadeController;
  String? _mileageVehicleId;
  DateTime _mileageFrom = DateTime.now().subtract(const Duration(days: 30));
  DateTime _mileageTo = DateTime.now();
  bool _generatingMileagePdf = false;

  static String _dateStr(dynamic val) {
    if (val == null) return '';
    if (val is DateTime) return DateFormat('yyyy-MM-dd').format(val);
    return val.toString();
  }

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
            title: 'Vehicle Analysis',
            subtitle: 'Fuel efficiency & maintenance insights',
            authService: widget.authService,
            gradient: AppTheme.warningGradient,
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
      stream: widget.firebaseService.vehiclesStream(),
      builder: (ctx, vSnap) {
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: widget.firebaseService.dieselPurchasesStream(),
          builder: (ctx, dSnap) {
            return StreamBuilder<List<Map<String, dynamic>>>(
              stream: widget.firebaseService.servicingStream(),
              builder: (ctx, sSnap) {
                final vehicles = vSnap.data ?? [];
                final dieselPurchases = dSnap.data ?? [];
                final servicing = sSnap.data ?? [];

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildMonthSelector(),
                      const SizedBox(height: 24),

                      // Fleet overview
                      _buildFleetOverview(vehicles, dieselPurchases, servicing),
                      const SizedBox(height: 24),

                      // Overall P&L
                      _buildOverallPL(vehicles, dieselPurchases, servicing),
                      const SizedBox(height: 24),

                      // Individual vehicles
                      Text(
                        'Individual Vehicle Performance',
                        style: AppTheme.headlineSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 16),

                      if (vehicles.isEmpty)
                        PremiumEmptyState(
                          icon: Icons.directions_car_outlined,
                          title: 'No vehicles found',
                          message: 'Add vehicles to view performance analytics',
                        )
                      else
                        ...vehicles.map((vehicle) {
                          final vehicleId = vehicle['id'] as String;
                          final name = vehicle['car_name'] ?? 'Unknown';
                          final modelNo = vehicle['model_no'] ?? 'N/A';
                          final numberPlate = vehicle['number_plate'] ?? 'N/A';
                          final year = vehicle['year'] ?? '';
                          final status = vehicle['status'] ?? 'active';
                          final totalKm = double.tryParse(vehicle['total_km']?.toString() ?? '0') ?? 0;

                          final monthPurchases = dieselPurchases
                              .where(
                                (d) =>
                                    d['vehicle_id'] == vehicleId &&
                                    (d['purchase_date'] ?? '').startsWith(_selectedMonth),
                              )
                              .toList();

                          final monthServicing = servicing
                              .where(
                                (s) =>
                                    s['vehicle_id'] == vehicleId &&
                                    (s['servicing_date'] ?? '').startsWith(_selectedMonth),
                              )
                              .toList();

                          final totalDiesel = monthPurchases.fold(
                            0.0,
                            (s, d) =>
                                s + (double.tryParse(d['liters']?.toString() ?? '0') ?? 0),
                          );
                          final totalDieselCost = monthPurchases.fold(
                            0.0,
                            (s, d) =>
                                s + (double.tryParse(d['amount']?.toString() ?? '0') ?? 0),
                          );
                          final totalServiceCost = monthServicing.fold(
                            0.0,
                            (s, d) =>
                                s + (double.tryParse(d['cost']?.toString() ?? '0') ?? 0),
                          );
                          final avgPrice = totalDiesel > 0 ? totalDieselCost / totalDiesel : 0.0;
                          final estimatedKm = totalDiesel * 4;
                          final efficiency = estimatedKm > 0
                              ? (estimatedKm / totalDiesel).toStringAsFixed(1)
                              : '0.0';
                          final profit = -totalDieselCost - totalServiceCost;

                          return _buildVehicleCard(
                            name: name,
                            modelNo: modelNo,
                            numberPlate: numberPlate,
                            year: year,
                            status: status,
                            totalKm: totalKm,
                            totalDiesel: totalDiesel,
                            totalDieselCost: totalDieselCost,
                            totalServiceCost: totalServiceCost,
                            avgPrice: avgPrice,
                            efficiency: efficiency,
                            profit: profit,
                            monthPurchases: monthPurchases,
                            monthServicing: monthServicing,
                          );
                        }),

                      // Diesel Mileage Analysis Section
                      const SizedBox(height: 24),
                      _buildMileageSection(vehicles, dieselPurchases),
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
          'Vehicle Analysis',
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

  Widget _buildFleetOverview(
    List<Map<String, dynamic>> vehicles,
    List<Map<String, dynamic>> dieselPurchases,
    List<Map<String, dynamic>> servicing,
  ) {
    final monthPurchases = dieselPurchases
        .where((d) => (d['purchase_date'] ?? '').startsWith(_selectedMonth))
        .toList();
    final monthServicing = servicing
        .where((s) => (s['servicing_date'] ?? '').startsWith(_selectedMonth))
        .toList();

    final totalDiesel = monthPurchases.fold(
      0.0,
      (s, d) => s + (double.tryParse(d['liters']?.toString() ?? '0') ?? 0),
    );
    final totalDieselCost = monthPurchases.fold(
      0.0,
      (s, d) => s + (double.tryParse(d['amount']?.toString() ?? '0') ?? 0),
    );
    final totalServiceCost = monthServicing.fold(
      0.0,
      (s, d) => s + (double.tryParse(d['cost']?.toString() ?? '0') ?? 0),
    );
    final activeVehicles = vehicles.where((v) => v['status'] == 'active').length;
    final avgCostPerVehicle = activeVehicles > 0
        ? (totalDieselCost + totalServiceCost) / activeVehicles
        : 0;

    return Row(
      children: [
        Expanded(
          child: _overviewCard(
            'Active Vehicles',
            '$activeVehicles',
            Icons.directions_car_filled_rounded,
            AppTheme.info,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _overviewCard(
            'Diesel Used',
            '${totalDiesel.toStringAsFixed(0)}L',
            Icons.local_gas_station_rounded,
            AppTheme.warning,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _overviewCard(
            'Fuel Cost',
            '₹${totalDieselCost.toStringAsFixed(0)}',
            Icons.currency_rupee_rounded,
            AppTheme.accentTeal,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _overviewCard(
            'Service Cost',
            '₹${totalServiceCost.toStringAsFixed(0)}',
            Icons.build_rounded,
            AppTheme.highlightGold,
          ),
        ),
      ],
    );
  }

  Widget _overviewCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      blur: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTheme.headlineSmall.copyWith(
              fontWeight: FontWeight.w800,
              color: AppTheme.primaryNavy,
            ),
          ),
          Text(
            title,
            style: AppTheme.labelSmall.copyWith(
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallPL(
    List<Map<String, dynamic>> vehicles,
    List<Map<String, dynamic>> dieselPurchases,
    List<Map<String, dynamic>> servicing,
  ) {
    final monthPurchases = dieselPurchases
        .where((d) => (d['purchase_date'] ?? '').startsWith(_selectedMonth))
        .toList();
    final monthServicing = servicing
        .where((s) => (s['servicing_date'] ?? '').startsWith(_selectedMonth))
        .toList();

    final totalDieselCost = monthPurchases.fold(
      0.0,
      (s, d) => s + (double.tryParse(d['amount']?.toString() ?? '0') ?? 0),
    );
    final totalServiceCost = monthServicing.fold(
      0.0,
      (s, d) => s + (double.tryParse(d['cost']?.toString() ?? '0') ?? 0),
    );
    final totalExpense = totalDieselCost + totalServiceCost;
    final netPL = -totalExpense;

    return AppTheme.glassCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 20,
      blur: 20,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _plCard(
                  'Total Diesel',
                  '₹${totalDieselCost.toStringAsFixed(0)}',
                  Icons.local_gas_station_rounded,
                  AppTheme.warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _plCard(
                  'Total Service',
                  '₹${totalServiceCost.toStringAsFixed(0)}',
                  Icons.build_rounded,
                  AppTheme.highlightGold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _plCard(
                  'Total Expense',
                  '₹${totalExpense.toStringAsFixed(0)}',
                  Icons.receipt_long_rounded,
                  AppTheme.error,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _plCard(
                  'Net P&L',
                  '₹${netPL.toStringAsFixed(0)}',
                  Icons.analytics_rounded,
                  netPL >= 0 ? AppTheme.success : AppTheme.error,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Pie chart
          if (totalExpense > 0)
            SizedBox(
              height: 180,
              child: Stack(
                children: [
                  PieChart(
                    PieChartData(
                      sections: [
                        PieChartSectionData(
                          value: totalDieselCost,
                          color: AppTheme.warning,
                          title: 'Diesel\n${((totalDieselCost / totalExpense) * 100).toStringAsFixed(0)}%',
                          radius: 70,
                          titleStyle: AppTheme.labelMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        PieChartSectionData(
                          value: totalServiceCost,
                          color: AppTheme.highlightGold,
                          title: 'Service\n${((totalServiceCost / totalExpense) * 100).toStringAsFixed(0)}%',
                          radius: 70,
                          titleStyle: AppTheme.labelMedium.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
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
                          '₹${totalExpense.toStringAsFixed(0)}',
                          style: AppTheme.displayMedium.copyWith(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                        Text(
                          'Total Expense',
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
        ],
      ),
    );
  }

  Widget _plCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      blur: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTheme.headlineSmall.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            title,
            style: AppTheme.labelSmall.copyWith(
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard({
    required String name,
    required String modelNo,
    required String numberPlate,
    required String year,
    required String status,
    required double totalKm,
    required double totalDiesel,
    required double totalDieselCost,
    required double totalServiceCost,
    required double avgPrice,
    required String efficiency,
    required double profit,
    required List<Map<String, dynamic>> monthPurchases,
    required List<Map<String, dynamic>> monthServicing,
  }) {
    final statusColor = status == 'active' ? AppTheme.success : AppTheme.error;

    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 20,
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.warning, AppTheme.warning.withValues(alpha: 0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.warning.withValues(alpha: 0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.local_gas_station_rounded,
            color: Colors.white,
            size: 22,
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
          '$modelNo • $numberPlate • ${efficiency} km/L',
          style: AppTheme.bodySmall.copyWith(
            color: AppTheme.textSecondary,
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: statusColor.withValues(alpha: 0.3)),
          ),
          child: Text(
            status.toUpperCase(),
            style: AppTheme.labelSmall.copyWith(
              color: statusColor,
              fontWeight: FontWeight.w700,
            ),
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
                // Diesel purchase bar chart
                if (monthPurchases.isNotEmpty)
                  SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (monthPurchases
                                    .map((d) => double.tryParse(d['liters']?.toString() ?? '0') ?? 0)
                                    .reduce((a, b) => a > b ? a : b) *
                                1.5),
                        barTouchData: BarTouchData(enabled: true),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, TitleMeta meta) {
                                if (value.toInt() < monthPurchases.length) {
                                  final date = monthPurchases[value.toInt()]['purchase_date'] ?? '';
                                  final day = date.split('-').last;
                                  return Padding(
                                    padding: const EdgeInsets.only(left: 0),
                                    child: Text(
                                      day,
                                      style: AppTheme.labelSmall.copyWith(
                                        color: AppTheme.textMuted,
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox();
                              },
                              reservedSize: 28,
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 36,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '${value.toInt()}L',
                                  style: AppTheme.labelSmall.copyWith(
                                    color: AppTheme.textMuted,
                                  ),
                                );
                              },
                            ),
                          ),
                          topTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 10,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: AppTheme.glassBorder,
                            strokeWidth: 1,
                            dashArray: [4, 4],
                          ),
                        ),
                        barGroups: monthPurchases.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final purchase = entry.value;
                          final liters = double.tryParse(purchase['liters']?.toString() ?? '0') ?? 0;
                          return BarChartGroupData(
                            x: idx,
                            barRods: [
                              BarChartRodData(
                                toY: liters,
                                color: AppTheme.warning,
                                width: 16,
                                borderRadius: BorderRadius.circular(4),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: (monthPurchases
                                              .map((d) =>
                                                  double.tryParse(d['liters']?.toString() ?? '0') ?? 0)
                                              .reduce((a, b) => a > b ? a : b) *
                                          1.5),
                                  color: AppTheme.warning.withValues(alpha: 0.1),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),

                // Fuel summary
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
                      _fuelRow('Total Diesel', '${totalDiesel.toStringAsFixed(1)} L', Icons.local_gas_station_rounded, AppTheme.warning),
                      _fuelRow('Diesel Cost', '₹${totalDieselCost.toStringAsFixed(0)}', Icons.currency_rupee_rounded, AppTheme.accentTeal),
                      _fuelRow('Service Cost', '₹${totalServiceCost.toStringAsFixed(0)}', Icons.build_rounded, AppTheme.highlightGold),
                      _fuelRow('Avg Price/L', '₹${avgPrice.toStringAsFixed(2)}', Icons.attach_money_rounded, AppTheme.highlightGold),
                      _fuelRow('Efficiency', '$efficiency km/L', Icons.speed_rounded, AppTheme.success),
                      _fuelRow('Total Odometer', '${totalKm.toStringAsFixed(0)} km', Icons.straighten_rounded, AppTheme.info),
                      const Divider(height: 20, color: AppTheme.glassBorder),
                      _fuelRow(
                        'Net Expense',
                        '₹${(totalDieselCost + totalServiceCost).toStringAsFixed(0)}',
                        Icons.receipt_long_rounded,
                        AppTheme.error,
                        isLarge: true,
                      ),
                    ],
                  ),
                ),

                // Purchase history
                if (monthPurchases.isNotEmpty || monthServicing.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Transaction History:',
                      style: AppTheme.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...monthPurchases.map(
                    (p) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: AppTheme.glassCard(
                        padding: const EdgeInsets.all(12),
                        borderRadius: 12,
                        blur: 10,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: AppTheme.warning.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Icon(
                                        Icons.local_gas_station_rounded,
                                        size: 12,
                                        color: AppTheme.warning,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${p['purchase_date']} • ${p['liters']} L',
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                if ((p['notes'] ?? '').isNotEmpty)
                                  Text(
                                    p['notes'],
                                    style: AppTheme.labelSmall.copyWith(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              '₹${p['amount']}',
                              style: AppTheme.labelSmall.copyWith(
                                color: AppTheme.warning,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  ...monthServicing.map(
                    (s) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: AppTheme.glassCard(
                        padding: const EdgeInsets.all(12),
                        borderRadius: 12,
                        blur: 10,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        color: AppTheme.highlightGold.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Icon(
                                        Icons.build_rounded,
                                        size: 12,
                                        color: AppTheme.highlightGold,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      '${s['servicing_date']} • ${s['service_type'] ?? 'Service'}',
                                      style: AppTheme.bodySmall.copyWith(
                                        color: AppTheme.textSecondary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                if ((s['notes'] ?? '').isNotEmpty)
                                  Text(
                                    s['notes'],
                                    style: AppTheme.labelSmall.copyWith(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                              ],
                            ),
                            Text(
                              '₹${s['cost']}',
                              style: AppTheme.labelSmall.copyWith(
                                color: AppTheme.highlightGold,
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

  Widget _fuelRow(String label, String value, IconData icon, Color color, {bool isLarge = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTheme.labelSmall.copyWith(
                    color: AppTheme.textMuted,
                  ),
                ),
                Text(
                  value,
                  style: (isLarge ? AppTheme.titleMedium : AppTheme.bodyMedium).copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMileageSection(
    List<Map<String, dynamic>> vehicles,
    List<Map<String, dynamic>> dieselPurchases,
  ) {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(24),
      borderRadius: 20,
      blur: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Diesel & Mileage Analysis',
                style: AppTheme.headlineSmall.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                ),
              ),
              if (_mileageVehicleId != null)
                PremiumButtons.primary(
                  label: _generatingMileagePdf ? 'Generating...' : 'Generate PDF',
                  icon: Icons.picture_as_pdf_rounded,
                  onPressed: _generatingMileagePdf
                      ? () {}
                      : () => _generateMileagePdf(vehicles, dieselPurchases),
                  isLoading: _generatingMileagePdf,
                ),
            ],
          ),
          const SizedBox(height: 20),

          // Vehicle selector
          PremiumButtons.outlined(
            label: _mileageVehicleId != null
                ? vehicles
                    .firstWhere((v) => v['id'] == _mileageVehicleId, orElse: () => <String, dynamic>{})
                    ['car_name'] ??
                    'Select Vehicle'
                : 'Select Vehicle',
            icon: Icons.directions_car_rounded,
            onPressed: () => _showVehicleSelector(vehicles),
            borderColor: AppTheme.glassBorder,
            isFullWidth: true,
          ),
          const SizedBox(height: 16),

          // Date range
          Row(
            children: [
              Expanded(
                child: PremiumButtons.outlined(
                  label: DateFormat('dd MMM yyyy').format(_mileageFrom),
                  icon: Icons.date_range_rounded,
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _mileageFrom,
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => _mileageFrom = picked);
                  },
                  borderColor: AppTheme.glassBorder,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'to',
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textMuted,
                  ),
                ),
              ),
              Expanded(
                child: PremiumButtons.outlined(
                  label: DateFormat('dd MMM yyyy').format(_mileageTo),
                  icon: Icons.date_range_rounded,
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _mileageTo,
                      firstDate: DateTime(2024),
                      lastDate: DateTime(2030),
                    );
                    if (picked != null) setState(() => _mileageTo = picked);
                  },
                  borderColor: AppTheme.glassBorder,
                ),
              ),
            ],
          ),

          // Mileage stats
          if (_mileageVehicleId != null) ...[
            const SizedBox(height: 20),
            _buildMileageStats(vehicles, dieselPurchases),
          ],
        ],
      ),
    );
  }

  void _showVehicleSelector(List<Map<String, dynamic>> vehicles) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        maxChildSize: 0.9,
        minChildSize: 0.3,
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
                child: Text(
                  'Select Vehicle',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: vehicles.length,
                  itemBuilder: (context, index) {
                    final vehicle = vehicles[index];
                    final isSelected = vehicle['id'] == _mileageVehicleId;
                    return AppTheme.glassCard(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      borderRadius: 16,
                      blur: 15,
                      child: ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? AppTheme.goldGradient
                                : LinearGradient(
                                    colors: [
                                      AppTheme.warning,
                                      AppTheme.warning.withValues(alpha: 0.7),
                                    ],
                                  ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.directions_car_rounded,
                            color: isSelected ? AppTheme.primaryNavy : Colors.white,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          vehicle['car_name'] ?? 'Unknown',
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          '${vehicle['number_plate']} • ${vehicle['model_no']}',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle_rounded,
                                color: AppTheme.highlightGold,
                                size: 24,
                              )
                            : null,
                        onTap: () {
                          setState(() => _mileageVehicleId = vehicle['id'] as String);
                          Navigator.pop(context);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMileageStats(
    List<Map<String, dynamic>> vehicles,
    List<Map<String, dynamic>> dieselPurchases,
  ) {
    final vId = _mileageVehicleId!;
    final vehicle = vehicles.firstWhere(
      (v) => v['id'] == vId,
      orElse: () => <String, dynamic>{},
    );
    final fromDate = DateFormat('yyyy-MM-dd').format(_mileageFrom);
    final toDate = DateFormat('yyyy-MM-dd').format(_mileageTo);
    final vDiesel = dieselPurchases
        .where(
          (d) =>
              d['vehicle_id'] == vId &&
              _dateStr(d['purchase_date']).compareTo(fromDate) >= 0 &&
              _dateStr(d['purchase_date']).compareTo(toDate) <= 0,
        )
        .toList()
      ..sort(
        (a, b) => _dateStr(
          a['purchase_date'],
        ).compareTo(_dateStr(b['purchase_date'])),
      );

    double totalLiters = 0;
    double totalAmount = 0;
    double totalKm = 0;
    int mileageCount = 0;
    double totalMileage = 0;

    for (final p in vDiesel) {
      totalLiters += (double.tryParse(p['liters']?.toString() ?? '0') ?? 0);
      totalAmount += (double.tryParse(p['amount']?.toString() ?? '0') ?? 0);
    }
    for (int i = 1; i < vDiesel.length; i++) {
      final prevOdo =
          double.tryParse(
            vDiesel[i - 1]['odometer_reading']?.toString() ?? '0',
          ) ??
          0;
      final currOdo =
          double.tryParse(vDiesel[i]['odometer_reading']?.toString() ?? '0') ??
          0;
      final prevLiters =
          double.tryParse(vDiesel[i - 1]['liters']?.toString() ?? '0') ?? 0;
      final km = currOdo - prevOdo;
      if (km > 0 && prevLiters > 0) {
        totalKm += km;
        totalMileage += km / prevLiters;
        mileageCount++;
      }
    }
    final avgMileage = mileageCount > 0
        ? (totalMileage / mileageCount).toStringAsFixed(1)
        : '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Mileage Summary',
          style: AppTheme.labelLarge.copyWith(
            fontWeight: FontWeight.w700,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _mileageStat(
              'Diesel',
              '${totalLiters.toStringAsFixed(1)} L',
              Icons.local_gas_station_rounded,
              AppTheme.warning,
            ),
            const SizedBox(width: 12),
            _mileageStat(
              'Amount',
              '₹${totalAmount.toStringAsFixed(0)}',
              Icons.currency_rupee_rounded,
              AppTheme.accentTeal,
            ),
            const SizedBox(width: 12),
            _mileageStat(
              'Distance',
              '${totalKm.toStringAsFixed(0)} km',
              Icons.straighten_rounded,
              AppTheme.success,
            ),
            const SizedBox(width: 12),
            _mileageStat(
              'Avg Mileage',
              '$avgMileage km/L',
              Icons.speed_rounded,
              AppTheme.highlightGold,
            ),
          ],
        ),
        if (vDiesel.length < 2)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: PremiumEmptyState(
              icon: Icons.info_outline_rounded,
              title: 'Insufficient Data',
              message: 'Need at least 2 diesel purchases to calculate mileage',
            ),
          ),
      ],
    );
  }

  Widget _mileageStat(String label, String value, IconData icon, Color color) {
    return Expanded(
      child: AppTheme.glassCard(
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
              style: AppTheme.titleMedium.copyWith(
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
      ),
    );
  }

  Future<void> _generateMileagePdf(
    List<Map<String, dynamic>> vehicles,
    List<Map<String, dynamic>> dieselPurchases,
  ) async {
    if (_mileageVehicleId == null) return;
    setState(() => _generatingMileagePdf = true);
    try {
      final vId = _mileageVehicleId!;
      final vehicle = vehicles.firstWhere(
        (v) => v['id'] == vId,
        orElse: () => <String, dynamic>{},
      );
      final fromDate = DateFormat('yyyy-MM-dd').format(_mileageFrom);
      final toDate = DateFormat('yyyy-MM-dd').format(_mileageTo);
      final vDiesel = dieselPurchases
          .where(
            (d) =>
                d['vehicle_id'] == vId &&
                _dateStr(d['purchase_date']).compareTo(fromDate) >= 0 &&
                _dateStr(d['purchase_date']).compareTo(toDate) <= 0,
          )
          .toList();

      if (vDiesel.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'No diesel purchases in this date range',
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

      // TODO: Implement PDF generation using Firebase data
      // For now, show a placeholder
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'PDF generation feature coming soon',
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
              'Error generating PDF: $e',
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
    if (mounted) setState(() => _generatingMileagePdf = false);
  }
}