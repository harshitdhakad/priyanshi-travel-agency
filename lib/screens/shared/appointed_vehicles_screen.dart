import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';

class AppointedVehiclesScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final bool isDriverView;
  final String? currentDriverId;
  const AppointedVehiclesScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.isDriverView = false,
    this.currentDriverId,
  });

  @override
  State<AppointedVehiclesScreen> createState() => _AppointedVehiclesScreenState();
}

class _AppointedVehiclesScreenState extends State<AppointedVehiclesScreen>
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
            title: widget.isDriverView ? 'My Appointed Vehicle' : 'Appointed Vehicles',
            subtitle: widget.isDriverView ? 'View your assigned vehicle' : 'Manage vehicle-driver appointments',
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
          if (!widget.isDriverView)
            _buildAppointmentHeader(),
          const SizedBox(height: 24),
          _buildAppointmentsList(),
        ],
      ),
    );
  }

  Widget _buildAppointmentHeader() {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 20,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.directions_car_rounded, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New Appointment',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                Text(
                  'Assign a vehicle to a driver',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          PremiumButtons.primary(
            label: 'Appoint Vehicle',
            icon: Icons.add_rounded,
            onPressed: _showAppointDialog,
          ),
        ],
      ),
    );
  }

  Future<void> _showAppointDialog() async {
    final driversFuture = widget.firebaseService.getProfilesRaw('driver');
    final vehiclesFuture = widget.firebaseService.getVehiclesRaw();
    final results = await Future.wait([driversFuture, vehiclesFuture]);
    final drivers = results[0];
    final vehicles = results[1];

    if (!mounted) return;

    String? selectedDriver;
    String? selectedVehicle;
    bool isTemp = false;
    int durationDays = 1;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppTheme.elevatedShadows,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Appoint Vehicle to Driver',
                        style: AppTheme.titleLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close_rounded, color: AppTheme.textMuted),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Driver selector
                  PremiumTextField(
                    label: 'Select Driver',
                    prefixIcon: Icons.person_outline_rounded,
                    readOnly: true,
                    controller: TextEditingController(
                      text: selectedDriver != null
                          ? drivers.firstWhere((d) => d['id'] == selectedDriver)['name']
                          : '',
                    ),
                    onTap: () async {
                      final picked = await _showPicker(
                        context,
                        'Select Driver',
                        drivers.map((d) => d['name'].toString()).toList(),
                      );
                      if (picked != null) {
                        final match = drivers.firstWhere((d) => d['name'] == picked);
                        setS(() => selectedDriver = match['id'] as String);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Vehicle selector
                  PremiumTextField(
                    label: 'Select Vehicle',
                    prefixIcon: Icons.directions_car_rounded,
                    readOnly: true,
                    controller: TextEditingController(
                      text: selectedVehicle != null
                          ? vehicles.firstWhere((v) => v['id'] == selectedVehicle)['car_name'] +
                              ' - ' +
                              vehicles.firstWhere((v) => v['id'] == selectedVehicle)['number_plate']
                          : '',
                    ),
                    onTap: () async {
                      final picked = await _showPicker(
                        context,
                        'Select Vehicle',
                        vehicles.map((v) => '${v['car_name']} - ${v['number_plate']}').toList(),
                      );
                      if (picked != null) {
                        final match = vehicles.firstWhere((v) => '${v['car_name']} - ${v['number_plate']}' == picked);
                        setS(() => selectedVehicle = match['id'] as String);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Type selector
                  Text('Appointment Type', style: AppTheme.labelMedium.copyWith(color: AppTheme.textPrimary)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _typeChip(
                          label: 'Permanent',
                          icon: Icons.lock_rounded,
                          selected: !isTemp,
                          onTap: () => setS(() => isTemp = false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _typeChip(
                          label: 'Temporary',
                          icon: Icons.schedule_rounded,
                          selected: isTemp,
                          onTap: () => setS(() => isTemp = true),
                        ),
                      ),
                    ],
                  ),

                  if (isTemp) ...[
                    const SizedBox(height: 16),
                    PremiumTextField(
                      label: 'Duration (days)',
                      prefixIcon: Icons.calendar_today_rounded,
                      keyboardType: TextInputType.number,
                      controller: TextEditingController(text: durationDays.toString()),
                      onChanged: (v) => setS(() => durationDays = int.tryParse(v) ?? 1),
                    ),
                  ],

                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: PremiumButtons.ghost(
                          label: 'Cancel',
                          icon: Icons.close_rounded,
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PremiumButtons.primary(
                          label: 'Appoint',
                          icon: Icons.check_rounded,
                          onPressed: () async {
                            if (selectedDriver == null || selectedVehicle == null) return;
                            if (isTemp) {
                              await widget.firebaseService.appointVehicleTemp(
                                driverId: selectedDriver!,
                                vehicleId: selectedVehicle!,
                                durationDays: durationDays,
                              );
                            } else {
                              await widget.firebaseService.appointVehicle(
                                driverId: selectedDriver!,
                                vehicleId: selectedVehicle!,
                              );
                            }
                            if (mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Vehicle appointed successfully',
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
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _typeChip({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.glassBorder,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: selected ? Colors.white : AppTheme.primary),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTheme.labelMedium.copyWith(
                color: selected ? Colors.white : AppTheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _showPicker(BuildContext context, String title, List<String> options) async {
    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        maxChildSize: 0.8,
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
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)),
                    IconButton(icon: Icon(Icons.close_rounded, color: AppTheme.textMuted), onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: options.length,
                  itemBuilder: (context, index) => ListTile(
                    title: Text(options[index], style: AppTheme.bodyMedium),
                    onTap: () => Navigator.pop(context, options[index]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppointmentsList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.appointedVehiclesStream(),
      builder: (context, snap) {
        var appointments = snap.data ?? [];

        if (widget.isDriverView && widget.currentDriverId != null) {
          appointments = appointments
              .where((a) => a['driver_id'] == widget.currentDriverId)
              .toList();
        }

        // Fetch driver and vehicle names
        return FutureBuilder<List<dynamic>>(
          future: Future.wait([
            widget.firebaseService.getProfilesRaw('driver'),
            widget.firebaseService.getVehiclesRaw(),
          ]),
          builder: (context, lookupSnap) {
            final drivers = lookupSnap.hasData ? lookupSnap.data![0] as List<Map<String, dynamic>> : [];
            final vehicles = lookupSnap.hasData ? lookupSnap.data![1] as List<Map<String, dynamic>> : [];

            String driverName(String id) {
              final match = drivers.where((d) => d['id'] == id);
              return match.isNotEmpty ? match.first['name']?.toString() ?? id : id;
            }

            String vehicleName(String id) {
              final match = vehicles.where((v) => v['id'] == id);
              if (match.isNotEmpty) {
                final v = match.first;
                return '${v['car_name'] ?? ''} ${v['number_plate'] ?? ''}'.trim();
              }
              return id;
            }

            if (!lookupSnap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            if (appointments.isEmpty) {
              return PremiumEmptyState(
                icon: Icons.directions_car_outlined,
                title: widget.isDriverView ? 'No vehicle appointed' : 'No appointments',
                message: widget.isDriverView ? 'Your assigned vehicle will appear here' : 'Create appointments to see them listed',
              );
            }

            return Column(
              children: appointments.asMap().entries.map((entry) {
                final index = entry.key;
                final a = entry.value;
                final isActive = a['is_active'] == true;
                final statusColor = isActive ? AppTheme.success : AppTheme.textMuted;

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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                          ),
                          child: Icon(
                            Icons.directions_car_rounded,
                            color: statusColor,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Driver: ${driverName(a['driver_id']?.toString() ?? '')}',
                                      style: AppTheme.bodyMedium.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.textPrimary,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusColor.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      isActive ? 'Active' : 'Inactive',
                                      style: AppTheme.labelSmall.copyWith(
                                        color: statusColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Vehicle: ${vehicleName(a['vehicle_id']?.toString() ?? '')}',
                                style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Appointed: ${a['appointed_date'] ?? 'N/A'}',
                                style: AppTheme.labelSmall.copyWith(color: AppTheme.textMuted),
                              ),
                            ],
                          ),
                        ),
                        if (!widget.isDriverView)
                          IconButton(
                            icon: Icon(Icons.delete_outline_rounded, color: AppTheme.error, size: 22),
                            onPressed: () async {
                              await widget.firebaseService.removeAppointment(a['id']);
                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Appointment removed', style: AppTheme.bodyMedium.copyWith(color: Colors.white)),
                                    backgroundColor: AppTheme.success,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                );
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        );
      },
    );
  }
}