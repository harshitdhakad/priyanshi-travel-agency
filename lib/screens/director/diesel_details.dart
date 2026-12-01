import 'package:flutter/material.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import '../../models/vehicle_model.dart';
import 'package:intl/intl.dart';

class DieselDetailsScreen extends StatefulWidget {
  final FirebaseService firebaseService;
  const DieselDetailsScreen({super.key, required this.firebaseService});

  @override
  State<DieselDetailsScreen> createState() => _DieselDetailsScreenState();
}

class _DieselDetailsScreenState extends State<DieselDetailsScreen>
    with TickerProviderStateMixin {
  String? _selectedVehicleId;
  late AnimationController _fadeController;
  late AnimationController _pulseController;

  final AppLocalizations _loc = AppLocalizations();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();

    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  static String _dateStr(dynamic val) {
    if (val == null) return '';
    if (val is DateTime) return DateFormat('yyyy-MM-dd').format(val);
    return val.toString();
  }

  static String _displayDate(dynamic val) {
    if (val == null) return 'N/A';
    if (val is DateTime) return DateFormat('dd MMM yyyy').format(val);
    return val.toString();
  }

  void _showAddDiesel({String? preselectVehicleId}) async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    if (vehicles.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_loc.t('no_vehicles_available')),
            backgroundColor: AppTheme.warning,
          ),
        );
      }
      return;
    }

    String selVehicle = preselectVehicleId ?? vehicles.first['id'] as String;
    final amtCtrl = TextEditingController();
    final litersCtrl = TextEditingController();
    final odoCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    bool saving = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Add Diesel Purchase',
            style: AppTheme.headlineSmall.copyWith(
              color: AppTheme.primaryNavy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PremiumSegmentedControl<String>(
                  options: vehicles.map((v) => v['id'] as String).toList(),
                  selected: selVehicle,
                  onChanged: (v) => setS(() => selVehicle = v),
                  labelBuilder: (v) {
                    final vehicle = vehicles.firstWhere((vh) => vh['id'] == v);
                    return '${vehicle['car_name']} ${vehicle['number_plate']}';
                  },
                ),
                const SizedBox(height: 16),
                PremiumTextField(
                  controller: amtCtrl,
                  label: 'Amount (₹)',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.currency_rupee_rounded,
                ),
                const SizedBox(height: 12),
                PremiumTextField(
                  controller: litersCtrl,
                  label: 'Liters',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.opacity_rounded,
                ),
                const SizedBox(height: 12),
                PremiumTextField(
                  controller: odoCtrl,
                  label: 'Odometer Reading (KM)',
                  hint: 'Current odometer KM',
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.speed_rounded,
                ),
                const SizedBox(height: 12),
                PremiumTextField(
                  controller: dateCtrl,
                  label: 'Date',
                  prefixIcon: Icons.calendar_today_rounded,
                  enabled: false,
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
              onPressed: saving ? () {} : () => Navigator.pop(ctx),
            ),
            PremiumButtons.primary(
              label: saving ? 'Saving...' : 'Save',
              icon: Icons.save_rounded,
              isLoading: saving,
              isFullWidth: false,
              onPressed: saving
                  ? () {}
                  : () async {
                      if (selVehicle.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_loc.t('please_select_vehicle')),
                            backgroundColor: AppTheme.warning,
                          ),
                        );
                        return;
                      }
                      if (amtCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(_loc.t('please_enter_amount')),
                            backgroundColor: AppTheme.warning,
                          ),
                        );
                        return;
                      }
                      setS(() => saving = true);
                      try {
                        final vehicle = vehicles.firstWhere(
                          (v) => v['id'] == selVehicle,
                          orElse: () => <String, dynamic>{
                            'id': '',
                            'car_name': '',
                            'model_no': '',
                            'number_plate': '',
                            'year': 0,
                          },
                        );
                        await widget.firebaseService.addDieselPurchase({
                          'vehicle_id': selVehicle,
                          'vehicle_number': vehicle['number_plate'] as String,
                          'amount': double.tryParse(amtCtrl.text) ?? 0,
                          'liters': double.tryParse(litersCtrl.text),
                          'odometer_reading': double.tryParse(odoCtrl.text),
                          'purchase_date': dateCtrl.text,
                        });
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(_loc.t('diesel_purchase_added')),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        }
                      } catch (e) {
                        setS(() => saving = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error: $e'),
                              backgroundColor: AppTheme.error,
                            ),
                          );
                        }
                      }
                    },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: widget.firebaseService.vehiclesStream(),
        builder: (ctx, vSnap) {
          return StreamBuilder<List<Map<String, dynamic>>>(
            stream: widget.firebaseService.dieselPurchasesStream(),
            builder: (ctx, pSnap) {
              final vehicles = vSnap.data ?? [];
              final purchases = pSnap.data ?? [];

              // If a vehicle is selected, show its diesel details
              if (_selectedVehicleId != null) {
                return _buildVehicleDieselDetails(vehicles, purchases);
              }
              // Otherwise show the car list
              return _buildVehicleList(vehicles, purchases);
            },
          );
        },
      ),
    );
  }

  // ════════════════════════════════════════
  //  VEHICLE LIST VIEW
  // ════════════════════════════════════════
  Widget _buildVehicleList(
    List<Map<String, dynamic>> vehicles,
    List<Map<String, dynamic>> purchases,
  ) {
    // Calculate totals
    final totalLitres = purchases.fold(
      0.0,
      (s, r) => s + (double.tryParse(r['liters']?.toString() ?? '0') ?? 0),
    );
    final totalAmount = purchases.fold(
      0.0,
      (s, r) => s + (double.tryParse(r['amount']?.toString() ?? '0') ?? 0),
    );

    return CustomScrollView(
      slivers: [
        PremiumSliverAppBar(
          title: 'Diesel Details',
          subtitle: 'Fleet fuel management & analytics',
          gradient: AppTheme.warningGradient,
          expandedHeight: 140,
          actions: [
            PremiumButtons.gold(
              label: 'Add Purchase',
              icon: Icons.add_rounded,
              onPressed: () => _showAddDiesel(),
              isFullWidth: false,
            ),
            const SizedBox(width: 8),
          ],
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary cards with pulse animation
                    _buildSummaryCards(totalLitres, totalAmount, purchases.length),
                    const SizedBox(height: 24),

                    // Vehicle list
                    Text(
                      'Select Vehicle',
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
                        message: 'Add vehicles to track diesel purchases',
                        actionLabel: 'Add Vehicle',
                        onAction: () {},
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: vehicles.length,
                        itemBuilder: (context, index) {
                          final v = vehicles[index];
                          final vPurchases = purchases
                              .where((p) => p['vehicle_id'] == v['id'])
                              .toList();
                          final vLitres = vPurchases.fold(
                            0.0,
                            (s, r) =>
                                s +
                                (double.tryParse(r['liters']?.toString() ?? '0') ?? 0),
                          );
                          final vAmount = vPurchases.fold(
                            0.0,
                            (s, r) =>
                                s +
                                (double.tryParse(r['amount']?.toString() ?? '0') ?? 0),
                          );
                          // Last purchase date
                          String lastDate = '-';
                          if (vPurchases.isNotEmpty) {
                            lastDate = _displayDate(vPurchases.last['purchase_date']);
                          }
                          // Avg mileage calculation
                          String avgMileage = '-';
                          if (vPurchases.length >= 2) {
                            final sorted = List<Map<String, dynamic>>.from(vPurchases)
                              ..sort(
                                (a, b) => _dateStr(
                                  a['purchase_date'],
                                ).compareTo(_dateStr(b['purchase_date'])),
                              );
                            double totalM = 0;
                            int cnt = 0;
                            for (int i = 1; i < sorted.length; i++) {
                              final prevOdo =
                                  double.tryParse(
                                    sorted[i - 1]['odometer_reading']?.toString() ??
                                        '0',
                                  ) ??
                                  0;
                              final currOdo =
                                  double.tryParse(
                                    sorted[i]['odometer_reading']?.toString() ?? '0',
                                  ) ??
                                  0;
                              final prevL =
                                  double.tryParse(
                                    sorted[i - 1]['liters']?.toString() ?? '0',
                                  ) ??
                                  0;
                              final km = currOdo - prevOdo;
                              if (km > 0 && prevL > 0) {
                                totalM += km / prevL;
                                cnt++;
                              }
                            }
                            if (cnt > 0) {
                              avgMileage = '${(totalM / cnt).toStringAsFixed(1)} KM/L';
                            }
                          }

                          return _buildVehicleCard(
                            vehicle: v,
                            purchaseCount: vPurchases.length,
                            totalLitres: vLitres,
                            totalAmount: vAmount,
                            lastDate: lastDate,
                            avgMileage: avgMileage,
                            onTap: () => setState(() => _selectedVehicleId = v['id'] as String),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards(
    double totalLitres,
    double totalAmount,
    int recordCount,
  ) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Row(
          children: [
            Expanded(
              child: PremiumStatCard(
                label: 'Total Litres',
                value: '${totalLitres.toStringAsFixed(1)} L',
                icon: Icons.local_gas_station_rounded,
                iconColor: AppTheme.warning,
                gradient: AppTheme.warningGradient,
                subtitle: 'Fuel consumed',
                              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PremiumStatCard(
                label: 'Total Spent',
                value: '₹${totalAmount.toStringAsFixed(0)}',
                icon: Icons.currency_rupee_rounded,
                iconColor: AppTheme.primaryNavy,
                gradient: AppTheme.primaryGradient,
                subtitle: 'Fuel cost',
                              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PremiumStatCard(
                label: 'Records',
                value: '$recordCount',
                icon: Icons.receipt_long_rounded,
                iconColor: AppTheme.success,
                gradient: LinearGradient(
                  colors: [AppTheme.success, AppTheme.success],
                ),
                subtitle: 'Entries',
                              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildVehicleCard({
    required Map<String, dynamic> vehicle,
    required int purchaseCount,
    required double totalLitres,
    required double totalAmount,
    required String lastDate,
    required String avgMileage,
    required VoidCallback onTap,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.only(bottom: 12),
      child: AppTheme.glassCard(
        padding: const EdgeInsets.all(18),
        borderRadius: 18,
        blur: 20,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: AppTheme.warningGradient,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.warning.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.local_gas_station_rounded,
                    color: AppTheme.primaryNavy,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${vehicle['car_name']} ${vehicle['number_plate']}',
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$purchaseCount records  •  Last: $lastDate',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _miniStat('${totalLitres.toStringAsFixed(1)}L', AppTheme.warning),
                          const SizedBox(width: 12),
                          _miniStat('₹${totalAmount.toStringAsFixed(0)}', AppTheme.primaryNavy),
                          if (avgMileage != '-') ...[
                            const SizedBox(width: 12),
                            _miniStat(avgMileage, AppTheme.success),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(10),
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
                  child: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.primaryNavy,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _miniStat(String value, Color color) {
    return Text(
      value,
      style: AppTheme.labelMedium.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }

  // ════════════════════════════════════════
  //  VEHICLE DIESEL DETAILS VIEW
  // ════════════════════════════════════════
  Widget _buildVehicleDieselDetails(
    List<Map<String, dynamic>> vehicles,
    List<Map<String, dynamic>> purchases,
  ) {
    final vId = _selectedVehicleId!;
    final vehicle = vehicles.firstWhere(
      (v) => v['id'] == vId,
      orElse: () => <String, dynamic>{
        'id': '',
        'car_name': '',
        'model_no': '',
        'number_plate': '',
        'year': 0,
      },
    );
    final vPurchases = purchases
        .where((p) => p['vehicle_id'] == vId)
        .toList()
        .reversed
        .toList();
    final vLitres = vPurchases.fold(
      0.0,
      (s, r) => s + (double.tryParse(r['liters']?.toString() ?? '0') ?? 0),
    );
    final vAmount = vPurchases.fold(
      0.0,
      (s, r) => s + (double.tryParse(r['amount']?.toString() ?? '0') ?? 0),
    );

    return CustomScrollView(
      slivers: [
        PremiumSliverAppBar(
          title: '${vehicle['car_name']} ${vehicle['number_plate']}',
          subtitle: 'Diesel purchase history & analytics',
          gradient: AppTheme.warningGradient,
          expandedHeight: 120,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () => setState(() => _selectedVehicleId = null),
          ),
          actions: [
            PremiumButtons.gold(
              label: 'Add Purchase',
              icon: Icons.add_rounded,
              onPressed: () => _showAddDiesel(preselectVehicleId: vId),
              isFullWidth: false,
            ),
            const SizedBox(width: 8),
          ],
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
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Summary cards
                    Row(
                      children: [
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Litres',
                            value: '${vLitres.toStringAsFixed(1)} L',
                            icon: Icons.local_gas_station_rounded,
                            iconColor: AppTheme.warning,
                            gradient: AppTheme.warningGradient,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Spent',
                            value: '₹${vAmount.toStringAsFixed(0)}',
                            icon: Icons.currency_rupee_rounded,
                            iconColor: AppTheme.primaryNavy,
                            gradient: AppTheme.primaryGradient,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Records',
                            value: '${vPurchases.length}',
                            icon: Icons.list_alt_rounded,
                            iconColor: AppTheme.success,
                            gradient: LinearGradient(
                              colors: [AppTheme.success, AppTheme.success],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Purchase History
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Purchase History',
                          style: AppTheme.headlineSmall.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.primaryNavy,
                          ),
                        ),
                        Text(
                          '${vPurchases.length} entries',
                          style: AppTheme.bodySmall.copyWith(
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (vPurchases.isEmpty)
                      PremiumEmptyState(
                        icon: Icons.local_gas_station_outlined,
                        title: 'No diesel records',
                        message: 'Add purchases to track fuel for this vehicle',
                        actionLabel: 'Add Purchase',
                        onAction: () => _showAddDiesel(preselectVehicleId: vId),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: vPurchases.length,
                        itemBuilder: (context, index) {
                          final idx = index;
                          final p = vPurchases[index];
                          // Mileage calculation
                          String? mileageStr;
                          if (idx < vPurchases.length - 1) {
                            final next = vPurchases[idx + 1];
                            final currOdo =
                                double.tryParse(
                                  p['odometer_reading']?.toString() ?? '0',
                                ) ??
                                0;
                            final nextOdo =
                                double.tryParse(
                                  next['odometer_reading']?.toString() ?? '0',
                                ) ??
                                0;
                            final liters =
                                double.tryParse(p['liters']?.toString() ?? '0') ?? 0;
                            final km = currOdo - nextOdo;
                            if (km > 0 && liters > 0) {
                              mileageStr =
                                  '${km.toStringAsFixed(0)} KM / ${liters.toStringAsFixed(1)}L = ${(km / liters).toStringAsFixed(1)} KM/L';
                            }
                          }
                          return _buildPurchaseCard(p, mileageStr);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPurchaseCard(Map<String, dynamic> p, String? mileageStr) {
    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      borderRadius: 16,
      blur: 16,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppTheme.warningGradient,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.warning.withValues(alpha: 0.2),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.local_gas_station_rounded,
              color: AppTheme.primaryNavy,
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _displayDate(p['purchase_date']),
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${p['liters'] ?? 0}L  •  Odo: ${p['odometer_reading'] ?? 0} KM',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textMuted,
                  ),
                ),
                if (mileageStr != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.success.withValues(alpha: 0.15),
                              AppTheme.success.withValues(alpha: 0.05),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.speed_rounded,
                              size: 12,
                              color: AppTheme.success,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              mileageStr,
                              style: AppTheme.labelSmall.copyWith(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.success,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          Text(
            '₹${(double.tryParse(p['amount']?.toString() ?? '0') ?? 0).toStringAsFixed(0)}',
            style: AppTheme.titleLarge.copyWith(
              color: AppTheme.primaryNavy,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}