import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class DieselPurchaseScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final String? driverId;
  const DieselPurchaseScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.driverId,
  });

  @override
  State<DieselPurchaseScreen> createState() => _DieselPurchaseScreenState();
}

class _DieselPurchaseScreenState extends State<DieselPurchaseScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  String _filterMonth = DateFormat('yyyy-MM').format(DateTime.now());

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
            title: 'Diesel Purchases',
            subtitle: 'Fuel tracking & mileage',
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
          // Header with month filter and add button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppTheme.warning.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.local_gas_station_rounded, color: AppTheme.warning, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Diesel Purchases',
                    style: AppTheme.titleLarge.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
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
                  const SizedBox(width: 12),
                  PremiumButtons.primary(
                    label: 'Add Purchase',
                    icon: Icons.add_rounded,
                    onPressed: _showAddDiesel,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Diesel purchases list with live stream
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: widget.firebaseService.dieselPurchasesStream(),
            builder: (context, snap) {
              var purchases = snap.data ?? [];
              if (widget.driverId != null) {
                purchases = purchases
                    .where((p) => p['driver_id'] == widget.driverId)
                    .toList();
              }
              // Filter by month
              purchases = purchases
                  .where((p) => (p['purchase_date'] ?? '').startsWith(_filterMonth))
                  .toList();
              // Sort by date descending
              purchases.sort((a, b) => (b['purchase_date'] ?? '').compareTo(a['purchase_date'] ?? ''));

              // Warning for no recent purchases
              String? warningMsg;
              if (purchases.isNotEmpty) {
                try {
                  final lastDateStr = purchases.first['purchase_date']?.toString() ?? '';
                  if (lastDateStr.isNotEmpty) {
                    final lastDate = DateTime.parse(lastDateStr);
                    final daysSince = DateTime.now().difference(lastDate).inDays;
                    if (daysSince >= 3) {
                      warningMsg = 'No diesel purchase in last $daysSince days!';
                    }
                  }
                } catch (_) {}
              } else {
                warningMsg = 'No diesel purchases recorded for this month!';
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (warningMsg != null)
                    AppTheme.glassCard(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      borderRadius: 14,
                      blur: 15,
                      borderColor: AppTheme.warning.withValues(alpha: 0.3),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppTheme.warning.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(Icons.warning_amber_rounded, color: AppTheme.warning, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              warningMsg,
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.warning,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (purchases.isEmpty)
                    PremiumEmptyState(
                      icon: Icons.local_gas_station_outlined,
                      title: 'No diesel purchases',
                      message: 'Add your first diesel purchase to track fuel expenses',
                    )
                  else
                    ...purchases.asMap().entries.map((entry) {
                      final index = entry.key;
                      final p = entry.value;
                      return _buildPurchaseCard(p, purchases, index);
                    }),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPurchaseCard(
    Map<String, dynamic> p,
    List<Map<String, dynamic>> allPurchases,
    int index,
  ) {
    // Find previous purchase for same vehicle to calculate mileage
    final pDateStr = p['purchase_date']?.toString() ?? '';
    String? mileageStr;
    Color mileageColor = AppTheme.success;

    final prevPurchases = allPurchases
        .where((x) =>
            x['vehicle_id'] == p['vehicle_id'] &&
            (x['purchase_date'] ?? '').compareTo(pDateStr) < 0)
        .toList();

    if (prevPurchases.isNotEmpty) {
      final prev = prevPurchases.last;
      final prevOdo = double.tryParse(prev['odometer_reading']?.toString() ?? '0') ?? 0;
      final currOdo = double.tryParse(p['odometer_reading']?.toString() ?? '0') ?? 0;
      final prevLiters = double.tryParse(prev['liters']?.toString() ?? '0') ?? 0;
      final kmTravelled = currOdo - prevOdo;
      if (prevLiters > 0 && kmTravelled > 0) {
        final mileage = kmTravelled / prevLiters;
        mileageStr = '${kmTravelled.toStringAsFixed(0)} KM / ${prevLiters.toStringAsFixed(1)}L = ${mileage.toStringAsFixed(1)} KM/L';
        mileageColor = mileage > 12 ? AppTheme.success : (mileage > 8 ? AppTheme.warning : AppTheme.error);
      }
    }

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
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.warning.withValues(alpha: 0.2),
                    AppTheme.warning.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
              ),
              child: Icon(Icons.local_gas_station_rounded, color: AppTheme.warning, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p['vehicle_number'] ?? 'Unknown Vehicle',
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded, size: 13, color: AppTheme.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(pDateStr),
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.local_gas_station_rounded, size: 13, color: AppTheme.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        '${p['liters'] ?? 0}L',
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.speed_rounded, size: 13, color: AppTheme.textMuted),
                      const SizedBox(width: 4),
                      Text(
                        'Odo: ${p['odometer_reading'] ?? 0} KM',
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                  if (mileageStr != null) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: mileageColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: mileageColor.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.trending_up_rounded, size: 14, color: mileageColor),
                          const SizedBox(width: 6),
                          Text(
                            'Mileage: $mileageStr',
                            style: AppTheme.bodySmall.copyWith(
                              fontWeight: FontWeight.w700,
                              color: mileageColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '₹${p['amount'] ?? 0}',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Liters: ${p['liters'] ?? 0}',
                    style: AppTheme.labelSmall.copyWith(
                      color: AppTheme.info,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddDiesel() async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    if (!mounted) return;

    String? selVehicle;
    if (widget.driverId != null && vehicles.isNotEmpty) {
      final match = vehicles.where(
        (v) => v['assigned_driver_id'] == widget.driverId,
      );
      if (match.isNotEmpty) {
        selVehicle = match.first['id'] as String;
      }
    }

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.75,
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
                      'Add Diesel Purchase',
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
                child: _AddDieselForm(
                  firebaseService: widget.firebaseService,
                  driverId: widget.driverId,
                  vehicles: vehicles,
                  initialVehicleId: selVehicle,
                  onSaved: () {
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }
}

class _AddDieselForm extends StatefulWidget {
  final FirebaseService firebaseService;
  final String? driverId;
  final List<Map<String, dynamic>> vehicles;
  final String? initialVehicleId;
  final VoidCallback onSaved;

  const _AddDieselForm({
    required this.firebaseService,
    required this.driverId,
    required this.vehicles,
    this.initialVehicleId,
    required this.onSaved,
  });

  @override
  State<_AddDieselForm> createState() => _AddDieselFormState();
}

class _AddDieselFormState extends State<_AddDieselForm> {
  final _formKey = GlobalKey<FormState>();
  String? _selVehicle;
  final _amtCtrl = TextEditingController();
  final _litersCtrl = TextEditingController();
  final _odoCtrl = TextEditingController();
  final _dateCtrl = TextEditingController(
    text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
  );
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selVehicle = widget.initialVehicleId;
  }

  @override
  void dispose() {
    _amtCtrl.dispose();
    _litersCtrl.dispose();
    _odoCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: ScrollController(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vehicle Selector
            PremiumTextField(
              label: 'Select Vehicle',
              prefixIcon: Icons.directions_car_rounded,
              readOnly: true,
              controller: TextEditingController(
                text: _selVehicle != null
                    ? widget.vehicles
                        .where((v) => v['id'] == _selVehicle)
                        .map((v) => '${v['car_name'] ?? ''} - ${v['number_plate'] ?? ''}')
                        .first
                    : '',
              ),
              onTap: () async {
                final selected = await showModalBottomSheet<String>(
                  context: context,
                  backgroundColor: Colors.transparent,
                  builder: (ctx) => _VehicleSelectorSheet(
                    vehicles: widget.vehicles,
                    currentSelection: _selVehicle,
                  ),
                );
                if (selected != null && mounted) {
                  setState(() => _selVehicle = selected);
                }
              },
              validator: (v) => _selVehicle == null ? 'Please select a vehicle' : null,
            ),
            const SizedBox(height: 16),

            // Date
            PremiumTextField(
              controller: _dateCtrl,
              label: 'Date',
              prefixIcon: Icons.calendar_today_rounded,
              readOnly: true,
              onTap: () async {
                final p = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2024),
                  lastDate: DateTime(2030),
                );
                if (p != null) {
                  _dateCtrl.text = DateFormat('yyyy-MM-dd').format(p);
                }
              },
            ),
            const SizedBox(height: 16),

            // Amount & Liters Row
            Row(
              children: [
                Expanded(
                  child: PremiumTextField(
                    controller: _amtCtrl,
                    label: 'Amount (₹)',
                    prefixIcon: Icons.currency_rupee_rounded,
                    keyboardType: TextInputType.number,
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PremiumTextField(
                    controller: _litersCtrl,
                    label: 'Liters',
                    prefixIcon: Icons.local_gas_station_rounded,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Odometer
            PremiumTextField(
              controller: _odoCtrl,
              label: 'Odometer Reading (KM)',
              hint: 'Current odometer KM',
              prefixIcon: Icons.speed_rounded,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 32),

            // Save button
            PremiumButtons.primary(
              label: 'Save Purchase',
              icon: Icons.save_rounded,
              isFullWidth: true,
              isLoading: _saving,
              onPressed: _saving ? () {} : _save,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selVehicle == null) return;

    setState(() => _saving = true);
    try {
      final vehicle = widget.vehicles.firstWhere(
        (v) => v['id'] == _selVehicle,
        orElse: () => <String, dynamic>{},
      );
      await widget.firebaseService.addDieselPurchase({
        'driver_id': widget.driverId,
        'vehicle_id': _selVehicle,
        'vehicle_number': vehicle['number_plate'] as String?,
        'amount': double.tryParse(_amtCtrl.text) ?? 0,
        'liters': double.tryParse(_litersCtrl.text),
        'odometer_reading': double.tryParse(_odoCtrl.text),
        'purchase_date': _dateCtrl.text,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Diesel purchase added',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white),
            ),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        widget.onSaved();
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
      if (mounted) setState(() => _saving = false);
    }
  }
}

class _VehicleSelectorSheet extends StatelessWidget {
  final List<Map<String, dynamic>> vehicles;
  final String? currentSelection;

  const _VehicleSelectorSheet({
    required this.vehicles,
    this.currentSelection,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: AppTheme.elevatedShadows,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: vehicles.length,
              itemBuilder: (context, index) {
                final v = vehicles[index];
                final isSelected = v['id'] == currentSelection;
                return AppTheme.glassCard(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(16),
                  borderRadius: 16,
                  blur: 15,
                  borderColor: isSelected ? AppTheme.primary : AppTheme.glassBorder,
                  child: InkWell(
                    onTap: () => Navigator.pop(context, v['id'] as String),
                    borderRadius: BorderRadius.circular(16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: (isSelected ? AppTheme.primary : AppTheme.info)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.directions_car_rounded,
                            color: isSelected ? AppTheme.primary : AppTheme.info,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${v['car_name'] ?? ''} - ${v['number_plate'] ?? ''}',
                                style: AppTheme.titleSmall.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              if (v['assigned_driver_id'] != null)
                                Text(
                                  'Assigned to driver',
                                  style: AppTheme.labelSmall.copyWith(
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(Icons.check_circle_rounded, color: AppTheme.primary, size: 24),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}