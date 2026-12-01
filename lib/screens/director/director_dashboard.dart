import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'salary_management.dart';
import 'diesel_details.dart';
import 'driver_analysis.dart';
import 'vehicle_analysis.dart';
import 'vehicle_events.dart';
import 'driver_management.dart'
    if (dart.library.html) 'driver_management_web.dart';
import 'vehicle_management.dart';
import 'staff_management.dart';
import 'logbook_admin_screen.dart';
import '../shared/attendance_screen.dart';
import '../shared/appointed_vehicles_screen.dart';
import '../shared/servicing_screen.dart';
import '../shared/booking_offices_screen.dart';
import '../shared/events_screen.dart';
import '../shared/google_drive_backup_screen.dart';

class DirectorDashboard extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const DirectorDashboard({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<DirectorDashboard> createState() => _DirectorDashboardState();
}

class _DirectorDashboardState extends State<DirectorDashboard>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;
  final AppLocalizations _loc = AppLocalizations();
  late AnimationController _fadeController;
  late AnimationController _staggerController;

  List<DashboardMenuItem> get _menuItems => [
    DashboardMenuItem(
      title: _loc.t('dashboard'),
      icon: Icons.dashboard_rounded,
      activeIcon: Icons.dashboard_rounded,
      screen: _buildHomeDashboard(),
    ),
    DashboardMenuItem(
      title: _loc.t('salary_management'),
      icon: Icons.payments_outlined,
      activeIcon: Icons.payments_rounded,
      screen: SalaryManagementScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('diesel_details'),
      icon: Icons.local_gas_station_outlined,
      activeIcon: Icons.local_gas_station_rounded,
      screen: DieselDetailsScreen(firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('driver_analysis'),
      icon: Icons.analytics_outlined,
      activeIcon: Icons.analytics_rounded,
      screen: DriverAnalysisScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    DashboardMenuItem(
      title: _loc.t('vehicle_analysis'),
      icon: Icons.directions_car_outlined,
      activeIcon: Icons.directions_car_rounded,
      screen: VehicleAnalysisScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('vehicle_events'),
      icon: Icons.event_outlined,
      activeIcon: Icons.event_rounded,
      screen: VehicleEventsScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('bookings_offices'),
      icon: Icons.book_online_outlined,
      activeIcon: Icons.book_online_rounded,
      screen: BookingOfficesScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('driver_management'),
      icon: Icons.people_outline,
      activeIcon: Icons.people_rounded,
      screen: DriverManagementScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('staff_management'),
      icon: Icons.badge_outlined,
      activeIcon: Icons.badge_rounded,
      screen: StaffManagementScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('vehicle_management'),
      icon: Icons.car_repair_outlined,
      activeIcon: Icons.car_repair_rounded,
      screen: VehicleManagementScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('attendance'),
      icon: Icons.fact_check_outlined,
      activeIcon: Icons.fact_check_rounded,
      screen: AttendanceScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('appointed_vehicles'),
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment_rounded,
      screen: AppointedVehiclesScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('servicing'),
      icon: Icons.build_outlined,
      activeIcon: Icons.build_rounded,
      screen: ServicingScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('fleet_logbook'),
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
      screen: LogbookAdminScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('events'),
      icon: Icons.event_note_outlined,
      activeIcon: Icons.event_note_rounded,
      screen: EventsScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
    DashboardMenuItem(
      title: _loc.t('cloud_backup'),
      icon: Icons.cloud_upload_outlined,
      activeIcon: Icons.cloud_upload_rounded,
      screen: GoogleDriveBackupScreen(authService: widget.authService, firebaseService: widget.firebaseService),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      drawer: _buildPremiumDrawer(),
      body: CustomScrollView(
        slivers: [
          PremiumSliverAppBar(
            title: _menuItems[_selectedIndex].title,
            subtitle: _selectedIndex == 0
                ? 'Welcome back, ${widget.authService.currentUser?.name ?? 'Director'}'
                : 'Manage your fleet with precision',
            authService: widget.authService,
            gradient: AppTheme.heroGradient,
            expandedHeight: _selectedIndex == 0 ? 160 : 120,
            actions: [
              PremiumButtons.ghost(
                label: _loc.t('logout'),
                icon: Icons.logout_rounded,
                onPressed: () => widget.authService.logout(),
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
                child: _menuItems[_selectedIndex].screen,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildPremiumBottomNav(),
    );
  }

  Widget _buildPremiumDrawer() {
    return Drawer(
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      elevation: 16,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.heroGradient,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: AppTheme.accentGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentTeal.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.business_center_rounded,
                      color: AppTheme.primaryNavy,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.authService.currentUser?.name ?? _loc.t('director'),
                    style: AppTheme.headlineMedium.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _loc.t('app_name'),
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            // Menu items
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                itemCount: _menuItems.length,
                itemBuilder: (context, index) {
                  final item = _menuItems[index];
                  final isSelected = _selectedIndex == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: AppTheme.glassCard(
                      padding: EdgeInsets.zero,
                      borderRadius: 16,
                      blur: 20,
                      borderColor: isSelected
                          ? AppTheme.accentTeal.withValues(alpha: 0.3)
                          : AppTheme.glassBorder.withValues(alpha: 0.3),
                      shadows: isSelected
                          ? [
                              BoxShadow(
                                color: AppTheme.accentTeal.withValues(alpha: 0.15),
                                blurRadius: 16,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : [
                              BoxShadow(
                                color: AppTheme.primaryNavy.withValues(alpha: 0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 1),
                              ),
                            ],
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setState(() => _selectedIndex = index);
                            Navigator.pop(context);
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              gradient: isSelected
                                  ? AppTheme.accentGradient
                                  : null,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected
                                      ? item.activeIcon
                                      : item.icon,
                                  size: 24,
                                  color: isSelected
                                      ? AppTheme.primaryNavy
                                      : AppTheme.textMuted,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: AppTheme.labelMedium.copyWith(
                                      color: isSelected
                                          ? AppTheme.primaryNavy
                                          : AppTheme.textSecondary,
                                      fontWeight:
                                          isSelected ? FontWeight.w700 : FontWeight.w500,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primaryNavy.withValues(alpha: 0.15),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.chevron_right_rounded,
                                      size: 18,
                                      color: AppTheme.primaryNavy,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Logout
            Padding(
              padding: const EdgeInsets.all(16),
              child: PremiumButtons.outlined(
                label: _loc.t('logout'),
                icon: Icons.logout_rounded,
                onPressed: () {
                  Navigator.pop(context);
                  widget.authService.logout();
                },
                borderColor: AppTheme.error,
                isFullWidth: true,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPremiumBottomNav() {
    final items = [
      PremiumNavItem(
        label: _loc.t('dashboard'),
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard_rounded,
      ),
      PremiumNavItem(
        label: _loc.t('analytics'),
        icon: Icons.analytics_outlined,
        activeIcon: Icons.analytics_rounded,
      ),
      PremiumNavItem(
        label: _loc.t('fleet'),
        icon: Icons.directions_car_outlined,
        activeIcon: Icons.directions_car_rounded,
      ),
      PremiumNavItem(
        label: _loc.t('team'),
        icon: Icons.people_outline,
        activeIcon: Icons.people_rounded,
      ),
      PremiumNavItem(
        label: _loc.t('more'),
        icon: Icons.more_horiz_rounded,
        activeIcon: Icons.more_horiz_rounded,
      ),
    ];

    return PremiumBottomNavBar(
      currentIndex: _selectedIndex.clamp(0, 4),
      onTap: (index) {
        // Map bottom nav to main sections
        switch (index) {
          case 0:
            setState(() => _selectedIndex = 0);
            break;
          case 1:
            setState(() => _selectedIndex = 3); // Driver Analysis
            break;
          case 2:
            setState(() => _selectedIndex = 9); // Vehicle Management
            break;
          case 3:
            setState(() => _selectedIndex = 7); // Driver Management
            break;
          case 4:
            _showMoreMenu();
            break;
        }
      },
      items: items,
    );
  }

  void _showMoreMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.9,
        minChildSize: 0.5,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            gradient: AppTheme.surfaceGradient,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border.all(color: AppTheme.glassBorder, width: 1),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'More Options',
                  style: AppTheme.headlineMedium.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _menuItems.length - 1, // Exclude dashboard
                  itemBuilder: (context, index) {
                    final item = _menuItems[index + 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: PremiumActionCard(
                        title: item.title,
                        subtitle: 'Tap to navigate',
                        icon: item.icon,
                        gradient: AppTheme.accentGradient,
                        onTap: () {
                          Navigator.pop(context);
                          setState(() => _selectedIndex = index + 1);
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

  Widget _buildHomeDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome header
          _buildWelcomeHeader(),
          const SizedBox(height: 24),

          // Live stat cards
          _buildStatCards(),
          const SizedBox(height: 24),

          // Quick actions
          _buildQuickActions(),
          const SizedBox(height: 24),

          // Recent activity
          _buildRecentActivity(),
        ],
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return AppTheme.gradientHeader(
      gradient: AppTheme.heroGradient,
      padding: const EdgeInsets.all(24),
      height: 140,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'Good ${_getTimeOfDay()},',
                  style: AppTheme.bodyLarge.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.authService.currentUser?.name ?? 'Director',
                  style: AppTheme.displaySmall.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Fleet Command Center',
                    style: AppTheme.labelSmall.copyWith(
                      color: AppTheme.primaryNavy,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Live indicator
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accentTeal.withValues(alpha: 0.4),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: const Icon(
              Icons.wifi_rounded,
              color: AppTheme.primaryNavy,
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeOfDay() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  Widget _buildStatCards() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.profilesStream('driver'),
      builder: (ctx, dSnap) {
        return StreamBuilder<List<Map<String, dynamic>>>(
          stream: widget.firebaseService.vehiclesStream(),
          builder: (ctx, vSnap) {
            return StreamBuilder<List<Map<String, dynamic>>>(
              stream: widget.firebaseService.bookingsStream(),
              builder: (ctx, bSnap) {
                final drivers = dSnap.data ?? [];
                final vehicles = vSnap.data ?? [];
                final bookings = bSnap.data ?? [];
                final activeVehicles =
                    vehicles.where((v) => (v['status'] as String) == 'active').length;
                final totalRevenue = bookings.fold<double>(
                  0,
                  (sum, b) => sum + ((b['amount'] as num?)?.toDouble() ?? 0),
                );

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Total Drivers',
                            value: '${drivers.length}',
                            icon: Icons.drive_eta_rounded,
                            gradient: LinearGradient(
                              colors: [AppTheme.accentTeal, AppTheme.accentTeal],
                            ),
                            iconColor: AppTheme.accentTeal,
                            subtitle: '+2 this month',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Total Vehicles',
                            value: '${vehicles.length}',
                            icon: Icons.directions_car_rounded,
                            gradient: LinearGradient(
                              colors: [AppTheme.highlightGold, AppTheme.highlightGold],
                            ),
                            iconColor: AppTheme.highlightGold,
                            subtitle: '$activeVehicles active',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Active Vehicles',
                            value: '$activeVehicles',
                            icon: Icons.check_circle_rounded,
                            gradient: LinearGradient(
                              colors: [AppTheme.success, AppTheme.success],
                            ),
                            iconColor: AppTheme.success,
                            subtitle: 'Ready for duty',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Total Bookings',
                            value: '${bookings.length}',
                            icon: Icons.book_online_rounded,
                            gradient: LinearGradient(
                              colors: [AppTheme.info, AppTheme.info],
                            ),
                            iconColor: AppTheme.info,
                            subtitle: '₹${totalRevenue.toStringAsFixed(0)} revenue',
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Quick Actions',
              style: AppTheme.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            Text(
              'Shortcuts',
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textMuted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildQuickActionCard(
              'Add Driver',
              Icons.person_add_rounded,
              AppTheme.accentGradient,
              () => setState(() => _selectedIndex = 7),
            ),
            _buildQuickActionCard(
              'Add Vehicle',
              Icons.directions_car_rounded,
              AppTheme.goldGradient,
              () => setState(() => _selectedIndex = 9),
            ),
            _buildQuickActionCard(
              'New Booking',
              Icons.book_online_rounded,
              LinearGradient(
                colors: [AppTheme.info, AppTheme.info],
              ),
              () => setState(() => _selectedIndex = 6),
            ),
            _buildQuickActionCard(
              'Diesel Entry',
              Icons.local_gas_station_rounded,
              LinearGradient(
                colors: [AppTheme.warning, AppTheme.warning],
              ),
              () => setState(() => _selectedIndex = 2),
            ),
            _buildQuickActionCard(
              'Salary Mgmt',
              Icons.payments_rounded,
              LinearGradient(
                colors: [AppTheme.success, AppTheme.success],
              ),
              () => setState(() => _selectedIndex = 1),
            ),
            _buildQuickActionCard(
              'Vehicle Events',
              Icons.event_rounded,
              AppTheme.accentGradient,
              () => setState(() => _selectedIndex = 5),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    String label,
    IconData icon,
    LinearGradient gradient,
    VoidCallback onTap,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            gradient: AppTheme.cardGradient,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.glassBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryNavy.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: gradient.colors.first.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: AppTheme.primaryNavy, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: AppTheme.labelMedium.copyWith(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Recent Bookings',
              style: AppTheme.headlineSmall.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            PremiumButtons.ghost(
              label: 'View All',
              icon: Icons.arrow_forward_rounded,
              onPressed: () => setState(() => _selectedIndex = 6),
            ),
          ],
        ),
        const SizedBox(height: 16),
        StreamBuilder<List<Map<String, dynamic>>>(
          stream: widget.firebaseService.bookingsStream(),
          builder: (ctx, snap) {
            final bookings = snap.data ?? [];
            if (bookings.isEmpty) {
              return PremiumInfoCard(
                padding: const EdgeInsets.all(40),
                child: PremiumEmptyState(
                  icon: Icons.book_online_rounded,
                  title: 'No Bookings Yet',
                  message: 'Bookings will appear here once created',
                  actionLabel: 'Create Booking',
                  onAction: () => setState(() => _selectedIndex = 6),
                  iconGradient: AppTheme.accentGradient,
                ),
              );
            }

            return Column(
              children: bookings.take(5).map((booking) {
                final status = booking['status'] as String? ?? 'pending';
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: PremiumListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: _getBookingStatusGradient(status),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _getBookingStatusIcon(status),
                        color: AppTheme.primaryNavy,
                        size: 22,
                      ),
                    ),
                    title: booking['customerName'] as String? ?? '—',
                    subtitle:
                        '${booking['pickupLocation'] as String? ?? '—'} → ${booking['dropLocation'] as String? ?? '—'}',
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '₹${((booking['amount'] as num?)?.toDouble())?.toStringAsFixed(0) ?? '0'}',
                          style: AppTheme.numberMedium.copyWith(
                            color: AppTheme.accentTeal,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        PremiumStatusBadge(
                          label: _getBookingStatusLabel(status),
                          type: _getBookingStatusType(status),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  LinearGradient _getBookingStatusGradient(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return LinearGradient(
          colors: [AppTheme.success, AppTheme.success],
        );
      case 'pending':
        return LinearGradient(
          colors: [AppTheme.warning, AppTheme.warning],
        );
      case 'completed':
        return LinearGradient(
          colors: [AppTheme.info, AppTheme.info],
        );
      case 'cancelled':
        return LinearGradient(
          colors: [AppTheme.error, AppTheme.error],
        );
      default:
        return LinearGradient(
          colors: [AppTheme.textMuted, AppTheme.textMuted],
        );
    }
  }

  IconData _getBookingStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Icons.check_rounded;
      case 'pending':
        return Icons.hourglass_top_rounded;
      case 'completed':
        return Icons.done_all_rounded;
      case 'cancelled':
        return Icons.close_rounded;
      default:
        return Icons.help_rounded;
    }
  }

  String _getBookingStatusLabel(String status) {
    return status[0].toUpperCase() + status.substring(1).toLowerCase();
  }

  StatusType _getBookingStatusType(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return StatusType.success;
      case 'pending':
        return StatusType.warning;
      case 'completed':
        return StatusType.info;
      case 'cancelled':
        return StatusType.error;
      default:
        return StatusType.info;
    }
  }
}

class DashboardMenuItem {
  final String title;
  final IconData icon;
  final IconData activeIcon;
  final Widget screen;

  const DashboardMenuItem({
    required this.title,
    required this.icon,
    required this.activeIcon,
    required this.screen,
  });
}