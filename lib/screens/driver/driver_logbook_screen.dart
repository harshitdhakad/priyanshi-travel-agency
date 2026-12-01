import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class DriverLogbookScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final String? driverId;
  const DriverLogbookScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.driverId,
  });

  @override
  State<DriverLogbookScreen> createState() => _DriverLogbookScreenState();
}

class _DriverLogbookScreenState extends State<DriverLogbookScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final vehicleCtrl = TextEditingController();
  final fuelCtrl = TextEditingController();
  final tollCtrl = TextEditingController();
  final startKmCtrl = TextEditingController();
  final endKmCtrl = TextEditingController();
  final officerCtrl = TextEditingController();
  final dateCtrl = TextEditingController(
    text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
  );
  final List<TextEditingController> _cityStops = [];
  final List<Map<String, TextEditingController>> _dynamicFields = [];
  bool _saving = false;
  bool _notWentAnywhere = false;
  late AnimationController _fadeController;

  final AppLocalizations _loc = AppLocalizations();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
    _autoFillVehicle();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    vehicleCtrl.dispose();
    fuelCtrl.dispose();
    tollCtrl.dispose();
    startKmCtrl.dispose();
    endKmCtrl.dispose();
    dateCtrl.dispose();
    officerCtrl.dispose();
    for (final c in _cityStops) {
      c.dispose();
    }
    for (final f in _dynamicFields) {
      f['key']?.dispose();
      f['value']?.dispose();
    }
    super.dispose();
  }

  Future<void> _autoFillVehicle() async {
    if (widget.driverId == null) return;
    try {
      final vehicles = await widget.firebaseService.getVehiclesRaw();
      if (!mounted) return;
      var match = vehicles.where(
        (v) => v['assigned_driver_id'] == widget.driverId,
      );
      if (match.isEmpty) {
        final assignments = await widget.firebaseService.getOfficeVehicleAssignments();
        if (!mounted) return;
        final driverAssignments = assignments.where(
          (a) => a['driver_id'] == widget.driverId,
        );
        if (driverAssignments.isNotEmpty) {
          final vehicleId = driverAssignments.first['vehicle_id'];
          match = vehicles.where((v) => v['id'] == vehicleId);
        }
      }
      if (match.isNotEmpty && vehicleCtrl.text.isEmpty) {
        vehicleCtrl.text = match.first['number_plate']?.toString() ?? '';
      }
    } catch (_) {}
  }

  void _addCityStop() {
    setState(() {
      _cityStops.add(TextEditingController());
    });
  }

  void _removeCityStop(int idx) {
    setState(() {
      _cityStops[idx].dispose();
      _cityStops.removeAt(idx);
    });
  }

  void _addDynamicField() {
    setState(() {
      _dynamicFields.add({
        'key': TextEditingController(),
        'value': TextEditingController(),
      });
    });
  }

  void _removeDynamicField(int idx) {
    setState(() => _dynamicFields.removeAt(idx));
  }

  String _buildRouteString() {
    final cities = _cityStops
        .where((c) => c.text.trim().isNotEmpty)
        .map((c) => c.text.trim())
        .toList();
    return cities.join(' → ');
  }

  Future<void> _saveLogbook(String status) async {
    if (!_formKey.currentState!.validate()) return;
    if (!_notWentAnywhere &&
        _cityStops.where((c) => c.text.trim().isNotEmpty).isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Add at least one city stop or mark "Didn\'t go anywhere"',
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
      return;
    }
    setState(() => _saving = true);
    try {
      final metadata = <String, dynamic>{};
      if (officerCtrl.text.trim().isNotEmpty) {
        metadata['officer'] = officerCtrl.text.trim();
      }
      for (final field in _dynamicFields) {
        final key = field['key']!.text.trim();
        final val = field['value']!.text.trim();
        if (key.isNotEmpty && val.isNotEmpty) metadata[key] = val;
      }

      final cities = _cityStops
          .where((c) => c.text.trim().isNotEmpty)
          .map((c) => c.text.trim())
          .toList();

      final stops = <Map<String, dynamic>>[];
      for (int i = 0; i < cities.length; i++) {
        stops.add({
          'source': i == 0 ? cities[0] : cities[i - 1],
          'destination': cities[i],
          'start_km': 0,
          'end_km': 0,
        });
      }

      String mainSource = cities.isNotEmpty ? cities.first : '';
      String mainDest = cities.isNotEmpty ? cities.last : '';
      double mainStart = double.tryParse(startKmCtrl.text) ?? 0;
      double mainEnd = double.tryParse(endKmCtrl.text) ?? 0;

      if (_notWentAnywhere) {
        mainSource = 'Station';
        mainDest = 'No trip';
        mainStart = 0;
        mainEnd = 0;
      }

      await widget.firebaseService.addLogbook({
        'driver_id': widget.driverId,
        'vehicle_number': vehicleCtrl.text,
        'start_odometer': mainStart,
        'end_odometer': mainEnd,
        'source': mainSource,
        'destination': mainDest,
        'fuel': double.tryParse(fuelCtrl.text) ?? 0,
        'toll': double.tryParse(tollCtrl.text) ?? 0,
        'govt_metadata': metadata,
        'log_date': dateCtrl.text,
        'bill_status': _notWentAnywhere ? 'submitted' : status,
        'route_stops': stops,
        'not_went_anywhere': _notWentAnywhere,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _notWentAnywhere
                  ? 'Marked as no trip today'
                  : status == 'draft'
                      ? 'Saved as draft'
                      : 'Logbook submitted',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white),
            ),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
        _clearForm();
        _autoFillVehicle();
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
    if (mounted) setState(() => _saving = false);
  }

  Future<void> _markNotWentAnywhere() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Confirm', style: AppTheme.titleLarge.copyWith(color: AppTheme.error)),
        content: Text(
          "Mark today as 'Didn't go anywhere'?\nThis will submit that you were present but had no trip.",
          style: AppTheme.bodyMedium,
        ),
        actions: [
          PremiumButtons.outlined(
            label: _loc.t('cancel'),
            onPressed: () => Navigator.pop(ctx, false),
            borderColor: AppTheme.glassBorder,
          ),
          PremiumButtons.destructive(
            label: 'Confirm',
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    if (confirm == true) {
      setState(() => _notWentAnywhere = true);
      if (vehicleCtrl.text.isEmpty) {
        await _autoFillVehicle();
      }
      await _saveLogbook('submitted');
    }
  }

  void _clearForm() {
    vehicleCtrl.clear();
    fuelCtrl.clear();
    tollCtrl.clear();
    startKmCtrl.clear();
    endKmCtrl.clear();
    officerCtrl.clear();
    for (final c in _cityStops) {
      c.dispose();
    }
    _cityStops.clear();
    for (final field in _dynamicFields) {
      field['key']?.dispose();
      field['value']?.dispose();
    }
    _dynamicFields.clear();
    _notWentAnywhere = false;
    dateCtrl.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          PremiumSliverAppBar(
            title: 'Daily Logbook',
            subtitle: 'Trip entry & history',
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Not went anywhere button
            _buildNotWentButton(),
            const SizedBox(height: 20),

            // Basic info card
            _buildBasicInfoCard(),
            const SizedBox(height: 24),

            // Route Stops section
            _buildRouteSection(),
            const SizedBox(height: 24),

            // Dynamic fields
            _buildDynamicFieldsSection(),
            const SizedBox(height: 24),

            // Action buttons
            _buildActionButtons(),
            const SizedBox(height: 32),

            // My logbook entries
            _buildLogbookHistory(),
          ],
        ),
      ),
    );
  }

  Widget _buildNotWentButton() {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      blur: 15,
      borderColor: AppTheme.warning.withValues(alpha: 0.3),
      child: PremiumButtons.outlined(
        label: _loc.t('didnt_go_anywhere'),
        icon: Icons.beach_access_rounded,
        isFullWidth: true,
        onPressed: _saving ? () {} : _markNotWentAnywhere,
        borderColor: AppTheme.warning,
      ),
    );
  }

  Widget _buildBasicInfoCard() {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.info.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.edit_rounded, color: AppTheme.info, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                'Trip Details',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Date
          PremiumTextField(
            controller: dateCtrl,
            label: _loc.t('date'),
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
                dateCtrl.text = DateFormat('yyyy-MM-dd').format(p);
              }
            },
          ),
          const SizedBox(height: 16),

          // Vehicle Number
          PremiumTextField(
            controller: vehicleCtrl,
            label: _loc.t('vehicle_number'),
            prefixIcon: Icons.directions_car_rounded,
            validator: (v) => v!.isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 16),

          // Fuel & Toll Row
          Row(
            children: [
              Expanded(
                child: PremiumTextField(
                  controller: fuelCtrl,
                  label: '${_loc.t('fuel')} (₹)',
                  prefixIcon: Icons.local_gas_station_rounded,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PremiumTextField(
                  controller: tollCtrl,
                  label: '${_loc.t('toll')} (₹)',
                  prefixIcon: Icons.account_balance_rounded,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Officer
          PremiumTextField(
            controller: officerCtrl,
            label: 'Officer / Government Official',
            hint: 'Name of officer visited',
            prefixIcon: Icons.person_outline_rounded,
          ),
          const SizedBox(height: 16),

          // Day-level KM fields
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.info.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.info.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.speed_rounded, size: 16, color: AppTheme.info),
                    const SizedBox(width: 8),
                    Text(
                      'Odometer Reading (Day)',
                      style: AppTheme.labelMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: PremiumTextField(
                        controller: startKmCtrl,
                        label: 'Start KM',
                        prefixIcon: Icons.play_arrow_rounded,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: PremiumTextField(
                        controller: endKmCtrl,
                        label: 'End KM',
                        prefixIcon: Icons.stop_rounded,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
                if (startKmCtrl.text.isNotEmpty && endKmCtrl.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.success.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppTheme.success.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.straighten_rounded, size: 16, color: AppTheme.success),
                          const SizedBox(width: 6),
                          Text(
                            'Total: ${((double.tryParse(endKmCtrl.text) ?? 0) - (double.tryParse(startKmCtrl.text) ?? 0)).abs().toStringAsFixed(0)} KM',
                            style: AppTheme.bodyMedium.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteSection() {
    return Column(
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
                    color: AppTheme.success.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.route_rounded, color: AppTheme.success, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  'Route (Cities)',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _actionChip(
                  label: 'Local Vidisha',
                  icon: Icons.location_city_rounded,
                  color: AppTheme.accent,
                  onPressed: () {
                    setState(() {
                      if (_cityStops.isEmpty) {
                        _cityStops.add(TextEditingController(text: 'Local (Vidisha)'));
                      } else {
                        _cityStops[0].text = 'Local (Vidisha)';
                      }
                    });
                  },
                ),
                const SizedBox(width: 8),
                PremiumButtons.ghost(
                  label: 'Add City',
                  icon: Icons.add_location_rounded,
                  onPressed: _addCityStop,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Route preview
        if (_cityStops.isNotEmpty && _buildRouteString().isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppTheme.success.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.success.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.route_rounded, color: AppTheme.success, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _buildRouteString(),
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.success,
                    ),
                  ),
                ),
              ],
            ),
          ),

        // City stops list
        ..._cityStops.asMap().entries.map((entry) {
          final idx = entry.key;
          final ctrl = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppTheme.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.3),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    '${idx + 1}',
                    style: AppTheme.labelMedium.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PremiumTextField(
                    controller: ctrl,
                    label: 'City / Stop Name',
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                _actionButton(
                  icon: Icons.close_rounded,
                  color: AppTheme.error,
                  onPressed: () => _removeCityStop(idx),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildDynamicFieldsSection() {
    return Column(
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
                    color: AppTheme.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.add_box_rounded, color: AppTheme.warning, size: 22),
                ),
                const SizedBox(width: 12),
                Text(
                  'Extra Fields (Optional)',
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ],
            ),
            PremiumButtons.ghost(
              label: 'Add Field',
              icon: Icons.add_rounded,
              onPressed: _addDynamicField,
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._dynamicFields.asMap().entries.map((entry) {
          final idx = entry.key;
          final field = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                Expanded(
                  child: PremiumTextField(
                    controller: field['key'] as TextEditingController,
                    label: 'Field Name',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PremiumTextField(
                    controller: field['value'] as TextEditingController,
                    label: 'Value',
                  ),
                ),
                const SizedBox(width: 8),
                _actionButton(
                  icon: Icons.close_rounded,
                  color: AppTheme.error,
                  onPressed: () => _removeDynamicField(idx),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: PremiumButtons.outlined(
            label: _loc.t('save_as_draft'),
            icon: Icons.save_rounded,
            isFullWidth: true,
            onPressed: _saving ? () {} : () => _saveLogbook('draft'),
            borderColor: AppTheme.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: PremiumButtons.primary(
            label: _loc.t('submit'),
            icon: Icons.send_rounded,
            isFullWidth: true,
            isLoading: _saving,
            onPressed: _saving ? () {} : () => _saveLogbook('submitted'),
          ),
        ),
      ],
    );
  }

  Widget _buildLogbookHistory() {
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
              child: Icon(Icons.history_rounded, color: AppTheme.accent, size: 22),
            ),
            const SizedBox(width: 12),
            Text(
              _loc.t('my_logbook_entries'),
              style: AppTheme.titleLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryNavy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: widget.firebaseService.logbooksStreamRaw(),
          builder: (context, snap) {
            var logs = snap.data ?? [];
            if (widget.driverId != null) {
              logs = logs.where((l) => l['driver_id'] == widget.driverId).toList();
            }
            if (logs.isEmpty) {
              return PremiumEmptyState(
                icon: Icons.book_outlined,
                title: _loc.t('no_entries'),
                message: 'Your logbook entries will appear here',
              );
            }
            return Column(
              children: logs.take(10).toList().asMap().entries.map((entry) {
                final index = entry.key;
                final l = entry.value;
                return _buildLogCard(l, index);
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLogCard(Map<String, dynamic> l, int index) {
    final isNoTrip = l['not_went_anywhere'] == true;
    final status = l['bill_status']?.toString() ?? 'draft';
    final statusColor = status == 'cleared'
        ? AppTheme.success
        : status == 'submitted'
            ? AppTheme.warning
            : AppTheme.textMuted;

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
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        borderRadius: 16,
        blur: 15,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isNoTrip ? Icons.beach_access_rounded : Icons.book_rounded,
                color: statusColor,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isNoTrip
                        ? '${l['log_date'] ?? ''} - No trip'
                        : '${l['source'] ?? ''} → ${l['destination'] ?? ''}',
                    style: AppTheme.titleSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isNoTrip
                        ? 'Station duty'
                        : '${l['log_date'] ?? ''} | ${l['total_km'] ?? 0} KM | ₹${l['fuel'] ?? 0} fuel',
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                status.toUpperCase(),
                style: AppTheme.labelSmall.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionChip({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTheme.labelSmall.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: IconButton(
        icon: Icon(icon, color: color, size: 18),
        onPressed: onPressed,
        tooltip: '',
        padding: const EdgeInsets.all(10),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      ),
    );
  }
}