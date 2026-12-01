import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';

class DriverMyDetailsScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const DriverMyDetailsScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<DriverMyDetailsScreen> createState() => _DriverMyDetailsScreenState();
}

class _DriverMyDetailsScreenState extends State<DriverMyDetailsScreen>
    with TickerProviderStateMixin {
  String _vehicleInfo = 'Loading...';
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
    _fetchAssignedVehicle();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _fetchAssignedVehicle() async {
    final user = widget.authService.currentUser;
    if (user == null) return;
    try {
      // Find Firebase profile matching this user's username
      final profiles = await widget.firebaseService.getProfilesRaw('driver');
      if (!mounted) return;
      final profileMatch = profiles.where(
        (p) => p['username'] == user.username || p['name'] == user.name,
      );
      if (profileMatch.isEmpty) {
        setState(() => _vehicleInfo = 'Not assigned');
        return;
      }
      final firebaseDriverId = profileMatch.first['id'] as String;

      // Find vehicle assigned to this driver
      final vehicles = await widget.firebaseService.getVehiclesRaw();
      if (!mounted) return;
      var match = vehicles.where(
        (v) => v['assigned_driver_id'] == firebaseDriverId,
      );
      // Fallback: check office_vehicle_assignments
      if (match.isEmpty) {
        final assignments = await widget.firebaseService.getOfficeVehicleAssignments();
        if (!mounted) return;
        final driverAssignments = assignments.where(
          (a) => a['driver_id'] == firebaseDriverId,
        );
        if (driverAssignments.isNotEmpty) {
          final vehicleId = driverAssignments.first['vehicle_id'];
          match = vehicles.where((v) => v['id'] == vehicleId);
        }
      }
      if (match.isNotEmpty) {
        final v = match.first;
        setState(() {
          _vehicleInfo = '${v['car_name'] ?? ''} - ${v['number_plate'] ?? ''}';
        });
      } else {
        setState(() => _vehicleInfo = 'Not assigned');
      }
    } catch (_) {
      if (mounted) setState(() => _vehicleInfo = 'Not assigned');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authService.currentUser!;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          PremiumSliverAppBar(
            title: 'My Profile',
            subtitle: 'Personal & work details',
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
                child: _buildContent(user),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(dynamic user) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Profile Header
          _buildProfileHeader(user),
          const SizedBox(height: 24),

          // Personal Details
          _buildSectionCard('Personal Details', Icons.person_outline_rounded, AppTheme.info, [
            _detailRow(Icons.person_outline_rounded, 'Full Name', user.name),
            _detailRow(Icons.account_circle_outlined, 'Username', user.username),
            _detailRow(Icons.phone_outlined, 'Phone', user.phone ?? 'Not provided'),
            _detailRow(Icons.email_outlined, 'Email', user.email ?? 'Not provided'),
            _detailRow(Icons.location_on_outlined, 'Address', user.address ?? 'Not provided'),
          ]),
          const SizedBox(height: 20),

          // Work Details
          _buildSectionCard('Work Details', Icons.work_outline_rounded, AppTheme.success, [
            _detailRow(Icons.badge_outlined, 'License Number', user.licenseNumber ?? 'N/A'),
            _detailRow(Icons.directions_car_outlined, 'Vehicle Assigned', _vehicleInfo),
            _detailRow(
              Icons.payments_outlined,
              'Monthly Salary',
              user.salary != null ? '₹${user.salary!.toStringAsFixed(0)}' : 'N/A',
            ),
            _detailRow(
              Icons.calendar_today_outlined,
              'Joined',
              '${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}',
            ),
          ]),
          const SizedBox(height: 20),

          // Quick Stats
          _buildQuickStats(user),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(dynamic user) {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.driverGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: AppTheme.glassCard(
        padding: const EdgeInsets.all(28),
        borderRadius: 24,
        blur: 20,
        borderColor: Colors.white.withValues(alpha: 0.2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.3),
                    Colors.white.withValues(alpha: 0.1),
                  ],
                ),
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: Text(
                  user.name.isNotEmpty ? user.name[0] : 'D',
                  style: AppTheme.headlineLarge.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              user.name,
              style: AppTheme.headlineMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                user.role.name[0].toUpperCase() + user.role.name.substring(1),
                style: AppTheme.labelLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
    String title,
    IconData icon,
    Color color,
    List<Widget> children,
  ) {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(4),
      borderRadius: 20,
      blur: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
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
                Text(
                  title,
                  style: AppTheme.titleLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.glassBorder),
          ...children,
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTheme.labelSmall.copyWith(
                    color: AppTheme.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(dynamic user) {
    final stats = [
      ('Total Bookings', Icons.book_online_rounded, AppTheme.info),
      ('Total Distance', Icons.straighten_rounded, AppTheme.success),
      ('Active Since', Icons.calendar_today_rounded, AppTheme.warning),
    ];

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
                  color: AppTheme.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.analytics_rounded, color: AppTheme.accent, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                'Quick Stats',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: stats.asMap().entries.map((entry) {
              final index = entry.key;
              final (label, icon, color) = entry.value;
              return Expanded(
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: index > 0 ? 6 : 0),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: color.withValues(alpha: 0.2)),
                  ),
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
                        '—',
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: color,
                          fontFamily: 'Inter',
                        ),
                      ),
                      Text(
                        label,
                        style: AppTheme.labelSmall.copyWith(
                          color: AppTheme.textMuted,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}