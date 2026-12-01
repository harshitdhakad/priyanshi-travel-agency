import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';

class StaffManagementScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const StaffManagementScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<StaffManagementScreen> createState() => _StaffManagementScreenState();
}

class _StaffManagementScreenState extends State<StaffManagementScreen>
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
            title: 'Staff Management',
            subtitle: 'Manage staff profiles & assignments',
            authService: widget.authService,
            gradient: AppTheme.accentGradient,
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
      stream: widget.firebaseService.profilesStream('staff'),
      builder: (ctx, snap) {
        final staffList = snap.data ?? [];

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
                        'Staff Members',
                        style: AppTheme.headlineSmall.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primaryNavy,
                        ),
                      ),
                      Text(
                        '${staffList.length} total staff',
                        style: AppTheme.bodySmall.copyWith(
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  PremiumButtons.primary(
                    label: 'Add Staff',
                    icon: Icons.person_add_rounded,
                    onPressed: _showAddStaffDialog,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              if (snap.connectionState == ConnectionState.waiting && staffList.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (staffList.isEmpty)
                PremiumEmptyState(
                  icon: Icons.badge_outlined,
                  title: 'No staff members yet',
                  message: 'Tap "Add Staff" to get started',
                  actionLabel: 'Add Staff',
                  onAction: _showAddStaffDialog,
                )
              else
                ...staffList.asMap().entries.map((entry) {
                  final index = entry.key;
                  final s = entry.value;
                  return _buildStaffCard(s, index);
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStaffCard(Map<String, dynamic> s, int index) {
    final name = s['name'] ?? 'Unknown';
    final phone = s['phone'] ?? 'N/A';
    final salary = double.tryParse(s['salary']?.toString() ?? '0') ?? 0;
    final username = s['username'] ?? '';
    final isActive = s['is_active'] ?? true;
    final staffId = s['id'] as String;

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
                    ? AppTheme.accentGradient
                    : LinearGradient(
                        colors: [
                          AppTheme.textMuted,
                          AppTheme.textMuted.withValues(alpha: 0.7),
                        ],
                      ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: (isActive ? AppTheme.accentTeal : AppTheme.textMuted)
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

            // Staff details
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
                        Icons.currency_rupee_rounded,
                        '₹${salary.toStringAsFixed(0)}/month',
                        AppTheme.highlightGold,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (username.isNotEmpty)
                    _detailChip(
                      Icons.account_circle_rounded,
                      username,
                      AppTheme.accentTeal,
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
                  onPressed: () => _showEditStaffDialog(s),
                ),
                const SizedBox(height: 8),
                _actionButton(
                  icon: isActive ? Icons.block_rounded : Icons.check_circle_rounded,
                  color: isActive ? AppTheme.warning : AppTheme.success,
                  onPressed: () => _toggleActive(staffId, isActive),
                ),
                const SizedBox(height: 8),
                _actionButton(
                  icon: Icons.delete_rounded,
                  color: AppTheme.error,
                  onPressed: () => _confirmDelete(staffId, name),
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

  void _showAddStaffDialog() {
    _showStaffDialog();
  }

  void _showEditStaffDialog(Map<String, dynamic> staff) {
    _showStaffDialog(existingStaff: staff);
  }

  void _showStaffDialog({Map<String, dynamic>? existingStaff}) {
    final isEditing = existingStaff != null;
    final nameCtrl = TextEditingController(text: existingStaff?['name']?.toString() ?? '');
    final mobileCtrl = TextEditingController(text: existingStaff?['phone']?.toString() ?? '');
    final salaryCtrl = TextEditingController(text: existingStaff?['salary']?.toString() ?? '');
    final usernameCtrl = TextEditingController(text: existingStaff?['username']?.toString() ?? '');
    final passwordCtrl = TextEditingController();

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
                      isEditing ? 'Edit Staff' : 'Add New Staff',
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
                        hint: 'Enter staff name',
                        prefixIcon: Icons.person_rounded,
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
                        label: isEditing ? 'Update Staff' : 'Add Staff',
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
                            final staffData = {
                              'name': nameCtrl.text.trim(),
                              'phone': mobileCtrl.text.trim(),
                              'salary': double.tryParse(salaryCtrl.text.trim()) ?? 0,
                              'username': usernameCtrl.text.trim(),
                              'role': 'staff',
                              'is_active': true,
                            };

                            if (!isEditing || passwordCtrl.text.trim().isNotEmpty) {
                              staffData['password'] = passwordCtrl.text.trim();
                            }

                            if (isEditing) {
                              await widget.firebaseService.updateProfile(
                                existingStaff['id'] as String,
                                staffData,
                              );
                            } else {
                              await widget.firebaseService.addStaff(staffData);
                            }

                            if (mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    isEditing
                                        ? 'Staff updated successfully'
                                        : 'Staff added successfully',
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

  void _toggleActive(String staffId, bool isActive) async {
    await widget.firebaseService.updateProfile(staffId, {'is_active': !isActive});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isActive ? 'Staff deactivated' : 'Staff activated',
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

  void _confirmDelete(String staffId, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Remove Staff', style: AppTheme.titleLarge.copyWith(color: AppTheme.error)),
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
              await widget.firebaseService.deleteProfile(staffId);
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