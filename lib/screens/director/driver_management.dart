import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';

class DriverManagementScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const DriverManagementScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<DriverManagementScreen> createState() => _DriverManagementScreenState();
}

class _DriverManagementScreenState extends State<DriverManagementScreen>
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
            title: 'Driver Management',
            subtitle: 'Manage driver profiles & assignments',
            authService: widget.authService,
            gradient: AppTheme.primaryGradient,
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
      builder: (ctx, snap) {
        final drivers = snap.data ?? [];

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
                        'Drivers',
                        style: AppTheme.headlineSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      Text(
                        '${drivers.length} total drivers',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  PremiumButtons.primary(
                    label: 'Add Driver',
                    icon: Icons.person_add_rounded,
                    onPressed: _showAddDriverDialog,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (snap.connectionState == ConnectionState.waiting && drivers.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (drivers.isEmpty)
                PremiumEmptyState(
                  icon: Icons.people_outline_rounded,
                  title: 'No drivers added yet',
                  message: 'Tap "Add Driver" to get started',
                  actionLabel: 'Add Driver',
                  onAction: _showAddDriverDialog,
                )
              else
                ...drivers.asMap().entries.map((entry) {
                  final index = entry.key;
                  final d = entry.value;
                  return _buildDriverCard(d, index);
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDriverCard(Map<String, dynamic> d, int index) {
    final name = d['name'] ?? 'Unknown';
    final phone = d['phone'] ?? 'N/A';
    final driverNo = d['driver_no'] ?? 'N/A';
    final salary = double.tryParse(d['salary']?.toString() ?? '0') ?? 0;
    final joiningDate = d['joining_date']?.toString() ?? '';
    final username = d['username'] ?? '';
    final isActive = d['is_active'] ?? true;
    final driverId = d['id'] as String;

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
            // Avatar
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                gradient: isActive
                    ? AppTheme.primaryGradient
                    : LinearGradient(
                        colors: [
                          AppTheme.textMuted,
                          AppTheme.textMuted.withValues(alpha: 0.7),
                        ],
                      ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (isActive ? AppTheme.primary : AppTheme.textMuted)
                        .withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  name[0].toUpperCase(),
                  style: AppTheme.headlineSmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Driver details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        name,
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppTheme.success.withValues(alpha: 0.1)
                              : AppTheme.textMuted.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isActive
                                ? AppTheme.success.withValues(alpha: 0.3)
                                : AppTheme.textMuted.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          isActive ? 'ACTIVE' : 'INACTIVE',
                          style: AppTheme.labelSmall.copyWith(
                            color: isActive ? AppTheme.success : AppTheme.textMuted,
                            fontWeight: FontWeight.w700,
                          ),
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
                        Icons.phone_rounded,
                        phone,
                        AppTheme.info,
                      ),
                      _detailChip(
                        Icons.badge_rounded,
                        driverNo,
                        AppTheme.accentTeal,
                      ),
                      _detailChip(
                        Icons.currency_rupee_rounded,
                        '₹${salary.toStringAsFixed(0)}/month',
                        AppTheme.highlightGold,
                      ),
                      if (joiningDate.isNotEmpty)
                        _detailChip(
                          Icons.calendar_today_rounded,
                          'Joined: ${_formatDate(joiningDate)}',
                          AppTheme.textMuted,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (username.isNotEmpty)
                    _detailChip(
                      Icons.account_circle_rounded,
                      username,
                      AppTheme.primary,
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
                  onPressed: () => _showEditDriverDialog(d),
                ),
                const SizedBox(height: 8),
                _actionButton(
                  icon: isActive ? Icons.block_rounded : Icons.check_circle_rounded,
                  color: isActive ? AppTheme.warning : AppTheme.success,
                  onPressed: () => _toggleActive(driverId, isActive),
                ),
                const SizedBox(height: 8),
                _actionButton(
                  icon: Icons.delete_rounded,
                  color: AppTheme.error,
                  onPressed: () => _confirmDelete(driverId, name),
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

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  void _showAddDriverDialog() {
    _showDriverDialog();
  }

  void _showEditDriverDialog(Map<String, dynamic> driver) {
    _showDriverDialog(existingDriver: driver);
  }

  void _showDriverDialog({Map<String, dynamic>? existingDriver}) {
    final isEditing = existingDriver != null;
    final nameCtrl = TextEditingController(text: existingDriver?['name']?.toString() ?? '');
    final driverNoCtrl = TextEditingController(text: existingDriver?['driver_no']?.toString() ?? '');
    final mobileCtrl = TextEditingController(text: existingDriver?['phone']?.toString() ?? '');
    final salaryCtrl = TextEditingController(text: existingDriver?['salary']?.toString() ?? '');
    final usernameCtrl = TextEditingController(text: existingDriver?['username']?.toString() ?? '');
    final passwordCtrl = TextEditingController();
    DateTime joiningDate = existingDriver?['joining_date'] != null
        ? DateTime.parse(existingDriver!['joining_date'].toString())
        : DateTime.now();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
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
                      isEditing ? 'Edit Driver' : 'Add New Driver',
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
                        controller: nameCtrl,
                        label: 'Full Name',
                        hint: 'Enter driver name',
                        prefixIcon: Icons.person_rounded,
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: driverNoCtrl,
                        label: 'Driver No.',
                        hint: 'e.g., DRV001',
                        prefixIcon: Icons.badge_rounded,
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: mobileCtrl,
                        label: 'Mobile No.',
                        hint: 'Enter 10-digit number',
                        prefixIcon: Icons.phone_rounded,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: salaryCtrl,
                        label: 'Salary (₹/month)',
                        hint: '0',
                        prefixIcon: Icons.payments_rounded,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),

                      // Joining Date
                      PremiumTextField(
                        label: 'Joining Date',
                        hint: DateFormat('dd/MM/yyyy').format(joiningDate),
                        prefixIcon: Icons.calendar_today_rounded,
                        readOnly: true,
                        controller: TextEditingController(
                          text: DateFormat('dd/MM/yyyy').format(joiningDate),
                        ),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: joiningDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            joiningDate = picked;
                            setState(() {});
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: usernameCtrl,
                        label: 'Username (for login)',
                        hint: 'Enter username',
                        prefixIcon: Icons.account_circle_rounded,
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: passwordCtrl,
                        label: isEditing ? 'New Password (leave blank to keep)' : 'Password (for login)',
                        hint: isEditing ? 'Optional' : 'Enter password',
                        prefixIcon: Icons.lock_rounded,
                        obscureText: true,
                      ),
                      const SizedBox(height: 32),

                      PremiumButtons.primary(
                        label: isEditing ? 'Update Driver' : 'Add Driver',
                        icon: isEditing ? Icons.save_rounded : Icons.person_add_rounded,
                        isFullWidth: true,
                        onPressed: () async {
                          if (nameCtrl.text.trim().isEmpty ||
                              usernameCtrl.text.trim().isEmpty ||
                              (!isEditing && passwordCtrl.text.trim().isEmpty)) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Name, Username, and Password are required',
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
                            final driverData = {
                              'name': nameCtrl.text.trim(),
                              'driver_no': driverNoCtrl.text.trim(),
                              'phone': mobileCtrl.text.trim(),
                              'salary': double.tryParse(salaryCtrl.text.trim()) ?? 0,
                              'joining_date': DateFormat('yyyy-MM-dd').format(joiningDate),
                              'username': usernameCtrl.text.trim(),
                              'role': 'driver',
                              'is_active': true,
                            };

                            if (!isEditing || passwordCtrl.text.trim().isNotEmpty) {
                              driverData['password'] = passwordCtrl.text.trim();
                            }

                            if (isEditing) {
                              await widget.firebaseService.updateProfile(
                                existingDriver['id'] as String,
                                driverData,
                              );
                            } else {
                              await widget.firebaseService.addDriver(driverData);
                            }

                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEditing
                                        ? 'Driver updated successfully'
                                        : 'Driver added successfully',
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

  void _toggleActive(String driverId, bool isActive) async {
    await widget.firebaseService.updateProfile(driverId, {'is_active': !isActive});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isActive ? 'Driver deactivated' : 'Driver activated',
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
  }

  void _confirmDelete(String driverId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Remove Driver', style: AppTheme.titleLarge.copyWith(color: AppTheme.error)),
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
              await widget.firebaseService.deleteProfile(driverId);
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