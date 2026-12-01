import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';

class VehicleManagementScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const VehicleManagementScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<VehicleManagementScreen> createState() => _VehicleManagementScreenState();
}

class _VehicleManagementScreenState extends State<VehicleManagementScreen>
    with TickerProviderStateMixin {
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
            title: 'Vehicle Management',
            subtitle: 'Manage fleet vehicles & assignments',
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
      builder: (ctx, snap) {
        final vehicles = snap.data ?? [];
        final active = vehicles.where((v) => v['status'] == 'active').length;
        final maintenance = vehicles.where((v) => v['status'] == 'maintenance').length;
        final idle = vehicles.where((v) => v['status'] == 'idle').length;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Vehicles',
                        style: AppTheme.headlineSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      Text(
                        '${vehicles.length} in fleet',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  PremiumButtons.primary(
                    label: 'Add Vehicle',
                    icon: Icons.directions_car_filled_rounded,
                    onPressed: _showAddVehicleDialog,
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Status summary cards
              Row(
                children: [
                  Expanded(
                    child: _statusCard('Active', active, Icons.check_circle_rounded, AppTheme.success),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statusCard('Maintenance', maintenance, Icons.build_rounded, AppTheme.warning),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _statusCard('Idle', idle, Icons.pause_circle_rounded, AppTheme.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (snap.connectionState == ConnectionState.waiting && vehicles.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (vehicles.isEmpty)
                PremiumEmptyState(
                  icon: Icons.directions_car_outlined,
                  title: 'No vehicles added yet',
                  message: 'Tap "Add Vehicle" to get started',
                  actionLabel: 'Add Vehicle',
                  onAction: _showAddVehicleDialog,
                )
              else
                ...vehicles.asMap().entries.map((entry) {
                  final index = entry.key;
                  final v = entry.value;
                  return _buildVehicleCard(v, index);
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _statusCard(String label, int count, IconData icon, Color color) {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      blur: 15,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: AppTheme.headlineSmall.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryNavy,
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
        ],
      ),
    );
  }

  Widget _buildVehicleCard(Map<String, dynamic> v, int index) {
    final carName = v['car_name'] ?? 'Unknown';
    final modelNo = v['model_no'] ?? '';
    final numberPlate = v['number_plate'] ?? 'N/A';
    final year = v['year']?.toString() ?? 'N/A';
    final status = v['status'] ?? 'active';
    final assignedDriverId = v['assigned_driver_id']?.toString();
    final totalKm = double.tryParse(v['total_km']?.toString() ?? '0') ?? 0;
    final vehicleId = v['id'] as String;

    final statusColor = _statusColor(status);
    final statusIcon = _statusIcon(status);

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
            // Vehicle icon
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    statusColor.withValues(alpha: 0.2),
                    statusColor.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: statusColor.withValues(alpha: 0.3)),
              ),
              child: Icon(Icons.directions_car_rounded, color: statusColor, size: 28),
            ),
            const SizedBox(width: 16),

            // Vehicle details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '$carName ${modelNo.isNotEmpty ? modelNo : ''}',
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusIcon, size: 12, color: statusColor),
                            const SizedBox(width: 4),
                            Text(
                              status.toUpperCase(),
                              style: AppTheme.labelSmall.copyWith(
                                color: statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    children: [
                      _detailChip(
                        Icons.credit_card_rounded,
                        numberPlate,
                        AppTheme.info,
                      ),
                      _detailChip(
                        Icons.calendar_today_rounded,
                        'Year: $year',
                        AppTheme.accentTeal,
                      ),
                      _detailChip(
                        Icons.straighten_rounded,
                        '${totalKm.toStringAsFixed(0)} km',
                        AppTheme.highlightGold,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Actions
            Column(
              children: [
                _actionButton(
                  icon: Icons.edit_rounded,
                  color: AppTheme.info,
                  onPressed: () => _showEditVehicleDialog(v),
                ),
                const SizedBox(height: 8),
                _actionButton(
                  icon: Icons.person_add_rounded,
                  color: AppTheme.accentTeal,
                  onPressed: () => _assignDriverDialog(v),
                ),
                const SizedBox(height: 8),
                _actionButton(
                  icon: Icons.delete_rounded,
                  color: AppTheme.error,
                  onPressed: () => _confirmDelete(vehicleId, '$carName $numberPlate'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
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
        icon: Icon(icon, color: color, size: 20),
        onPressed: onPressed,
        tooltip: '',
        padding: const EdgeInsets.all(10),
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'active':
        return AppTheme.success;
      case 'maintenance':
        return AppTheme.warning;
      case 'idle':
        return AppTheme.textMuted;
      default:
        return AppTheme.info;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'active':
        return Icons.check_circle_rounded;
      case 'maintenance':
        return Icons.build_rounded;
      case 'idle':
        return Icons.pause_circle_rounded;
      default:
        return Icons.info_rounded;
    }
  }

  void _showAddVehicleDialog() {
    _showVehicleDialog();
  }

  void _showEditVehicleDialog(Map<String, dynamic> vehicle) {
    _showVehicleDialog(existingVehicle: vehicle);
  }

  void _showVehicleDialog({Map<String, dynamic>? existingVehicle}) {
    final isEditing = existingVehicle != null;
    final carNameCtrl = TextEditingController(text: existingVehicle?['car_name']?.toString() ?? '');
    final modelNoCtrl = TextEditingController(text: existingVehicle?['model_no']?.toString() ?? '');
    final numberPlateCtrl = TextEditingController(text: existingVehicle?['number_plate']?.toString() ?? '');
    final yearCtrl = TextEditingController(text: existingVehicle?['year']?.toString() ?? '');
    String selectedStatus = existingVehicle?['status']?.toString() ?? 'active';

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.9,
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
                      isEditing ? 'Edit Vehicle' : 'Add New Vehicle',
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
                        controller: carNameCtrl,
                        label: 'Car Name',
                        hint: 'e.g., Innova, Swift Dzire',
                        prefixIcon: Icons.directions_car_rounded,
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: modelNoCtrl,
                        label: 'Model No.',
                        hint: 'e.g., Crysta, VXI',
                        prefixIcon: Icons.numbers_rounded,
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: numberPlateCtrl,
                        label: 'Number Plate',
                        hint: 'e.g., RJ 14 AB 1234',
                        prefixIcon: Icons.credit_card_rounded,
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: yearCtrl,
                        label: 'Year',
                        hint: '2024',
                        prefixIcon: Icons.calendar_today_rounded,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),

                      // Status selector
                      Text(
                        'Status',
                        style: AppTheme.labelMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: ['active', 'maintenance', 'idle'].map((status) {
                          final color = _statusColor(status);
                          final isSelected = selectedStatus == status;
                          return GestureDetector(
                            onTap: () => setState(() => selectedStatus = status),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? LinearGradient(
                                        colors: [color, color.withValues(alpha: 0.7)],
                                      )
                                    : null,
                                color: isSelected ? null : AppTheme.surfaceVariant,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected ? color : AppTheme.glassBorder,
                                  width: 1.5,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        BoxShadow(
                                          color: color.withValues(alpha: 0.3),
                                          blurRadius: 10,
                                          offset: const Offset(0, 4),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _statusIcon(status),
                                    color: isSelected ? Colors.white : color,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    status[0].toUpperCase() + status.substring(1),
                                    style: AppTheme.labelMedium.copyWith(
                                      color: isSelected ? Colors.white : color,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 32),

                      PremiumButtons.primary(
                        label: isEditing ? 'Update Vehicle' : 'Add Vehicle',
                        icon: isEditing ? Icons.save_rounded : Icons.directions_car_filled_rounded,
                        isFullWidth: true,
                        onPressed: () async {
                          if (carNameCtrl.text.trim().isEmpty ||
                              numberPlateCtrl.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Car name and number plate are required',
                                  style: AppTheme.bodyMedium.copyWith(color: Colors.white),
                                ),
                                backgroundColor: AppTheme.error,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                            return;
                          }

                          try {
                            final vehicleData = {
                              'car_name': carNameCtrl.text.trim(),
                              'model_no': modelNoCtrl.text.trim(),
                              'number_plate': numberPlateCtrl.text.trim(),
                              'year': int.tryParse(yearCtrl.text.trim()),
                              'status': selectedStatus,
                            };

                            if (isEditing) {
                              await widget.firebaseService.updateVehicle(
                                existingVehicle['id'] as String,
                                vehicleData,
                              );
                            } else {
                              await widget.firebaseService.addVehicle(vehicleData);
                            }

                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEditing
                                        ? 'Vehicle updated successfully'
                                        : 'Vehicle added successfully',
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

  void _assignDriverDialog(Map<String, dynamic> vehicle) {
    // Stream drivers for assignment
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        minChildSize: 0.4,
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
                      'Assign Driver',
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
                child: StreamBuilder<List<Map<String, dynamic>>>(
                  stream: widget.firebaseService.profilesStream('driver'),
                  builder: (ctx, snap) {
                    final drivers = snap.data ?? [];
                    return ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: drivers.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          // Unassign option
                          return AppTheme.glassCard(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            borderRadius: 16,
                            blur: 15,
                            child: ListTile(
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.textMuted.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.person_remove_rounded,
                                  color: AppTheme.textMuted,
                                  size: 22,
                                ),
                              ),
                              title: Text(
                                'Unassign Driver',
                                style: AppTheme.titleMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                'Remove current driver assignment',
                                style: AppTheme.bodySmall.copyWith(
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              onTap: () async {
                                await widget.firebaseService.updateVehicle(
                                  vehicle['id'] as String,
                                  {'assigned_driver_id': null},
                                );
                                if (mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Driver unassigned',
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
                          );
                        }
                        final driver = drivers[index - 1];
                        return AppTheme.glassCard(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          borderRadius: 16,
                          blur: 15,
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                (driver['name'] ?? '?')[0].toUpperCase(),
                                style: AppTheme.labelLarge.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            title: Text(
                              driver['name'] ?? 'Unknown',
                              style: AppTheme.titleMedium.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              'Driver No: ${driver['driver_no'] ?? 'N/A'} • ${driver['phone'] ?? 'N/A'}',
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.textMuted,
                              ),
                            ),
                            onTap: () async {
                              await widget.firebaseService.updateVehicle(
                                vehicle['id'] as String,
                                {'assigned_driver_id': driver['id'] as String},
                              );
                              if (mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${driver['name']} assigned to ${vehicle['car_name']}',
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
                        );
                      },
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

  void _confirmDelete(String vehicleId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Remove Vehicle', style: AppTheme.titleLarge.copyWith(color: AppTheme.error)),
        content: Text(
          'Are you sure you want to remove "$name"? This action cannot be undone.',
          style: AppTheme.bodyMedium,
        ),
        actions: [
          PremiumButtons.outlined(
            label: 'Cancel',
            onPressed: () => Navigator.pop(context),
            borderColor: AppTheme.glassBorder,
          ),
          PremiumButtons.destructive(
            label: 'Remove',
            onPressed: () async {
              await widget.firebaseService.deleteVehicle(vehicleId);
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      '$name removed',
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