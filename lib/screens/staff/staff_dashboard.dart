import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../models/vehicle_model.dart';
import '../../models/booking_model.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import '../director/salary_management.dart';
import '../director/diesel_details.dart';
import '../director/driver_analysis.dart';
import '../director/vehicle_analysis.dart'
    if (dart.library.html) '../director/vehicle_analysis_web.dart';
import '../director/vehicle_events.dart';
import '../director/driver_management.dart';
import '../director/vehicle_management.dart';
import '../director/logbook_admin_screen.dart';
import '../shared/attendance_screen.dart';
import '../shared/appointed_vehicles_screen.dart';
import '../shared/servicing_screen.dart';
import '../shared/booking_offices_screen.dart';
import '../shared/events_screen.dart';
import '../shared/google_drive_backup_screen.dart';

class StaffDashboard extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const StaffDashboard({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<StaffDashboard> createState() => _StaffDashboardState();
}

class _StaffDashboardState extends State<StaffDashboard>
    with TickerProviderStateMixin {
  int _selectedIndex = 0;
  final AppLocalizations _loc = AppLocalizations();
  late AnimationController _fadeController;

  List<StaffMenuItem> get _menuItems => [
    StaffMenuItem(
      title: _loc.t('dashboard'),
      icon: Icons.dashboard_outlined,
      activeIcon: Icons.dashboard_rounded,
      screen: _buildStaffHome(),
    ),
    StaffMenuItem(
      title: _loc.t('salary_management'),
      icon: Icons.payments_outlined,
      activeIcon: Icons.payments_rounded,
      screen: SalaryManagementScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('diesel_details'),
      icon: Icons.local_gas_station_outlined,
      activeIcon: Icons.local_gas_station_rounded,
      screen: DieselDetailsScreen(firebaseService: widget.firebaseService),
    ),
    StaffMenuItem(
      title: _loc.t('driver_analysis'),
      icon: Icons.analytics_outlined,
      activeIcon: Icons.analytics_rounded,
      screen: DriverAnalysisScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('vehicle_analysis'),
      icon: Icons.directions_car_outlined,
      activeIcon: Icons.directions_car_rounded,
      screen: VehicleAnalysisScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('vehicle_events'),
      icon: Icons.event_outlined,
      activeIcon: Icons.event_rounded,
      screen: VehicleEventsScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('bookings_offices'),
      icon: Icons.book_online_outlined,
      activeIcon: Icons.book_online_rounded,
      screen: BookingOfficesScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('driver_management'),
      icon: Icons.people_outline,
      activeIcon: Icons.people_rounded,
      screen: DriverManagementScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('vehicle_management'),
      icon: Icons.car_repair_outlined,
      activeIcon: Icons.car_repair_rounded,
      screen: VehicleManagementScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('attendance'),
      icon: Icons.fact_check_outlined,
      activeIcon: Icons.fact_check_rounded,
      screen: AttendanceScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('appointed_vehicles'),
      icon: Icons.assignment_outlined,
      activeIcon: Icons.assignment_rounded,
      screen: AppointedVehiclesScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('servicing'),
      icon: Icons.build_outlined,
      activeIcon: Icons.build_rounded,
      screen: ServicingScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('fleet_logbook'),
      icon: Icons.menu_book_outlined,
      activeIcon: Icons.menu_book_rounded,
      screen: LogbookAdminScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('events'),
      icon: Icons.event_note_outlined,
      activeIcon: Icons.event_note_rounded,
      screen: EventsScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
    StaffMenuItem(
      title: _loc.t('cloud_backup'),
      icon: Icons.cloud_upload_outlined,
      activeIcon: Icons.cloud_upload_rounded,
      screen: GoogleDriveBackupScreen(
        authService: widget.authService,
        firebaseService: widget.firebaseService,
      ),
    ),
  ];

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
      drawer: _buildPremiumDrawer(),
      body: CustomScrollView(
        slivers: [
          PremiumSliverAppBar(
            title: _menuItems[_selectedIndex].title,
            subtitle: _selectedIndex == 0
                ? 'Welcome, ${widget.authService.currentUser?.name ?? 'Staff'}'
                : 'Operational control center',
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
                      gradient: AppTheme.goldGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.highlightGold.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.badge_rounded,
                      color: AppTheme.primaryNavy,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    widget.authService.currentUser?.name ?? _loc.t('staff'),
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
                                  ? AppTheme.goldGradient
                                  : null,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  isSelected ? item.activeIcon : item.icon,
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
        switch (index) {
          case 0:
            setState(() => _selectedIndex = 0);
            break;
          case 1:
            setState(() => _selectedIndex = 3); // Driver Analysis
            break;
          case 2:
            setState(() => _selectedIndex = 8); // Vehicle Management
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
                  gradient: AppTheme.goldGradient,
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
                  itemCount: _menuItems.length - 1,
                  itemBuilder: (context, index) {
                    final item = _menuItems[index + 1];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: PremiumActionCard(
                        title: item.title,
                        subtitle: 'Tap to navigate',
                        icon: item.icon,
                        gradient: AppTheme.goldGradient,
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

  Widget _buildStaffHome() {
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
                  widget.authService.currentUser?.name ?? 'Staff',
                  style: AppTheme.displaySmall.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: AppTheme.goldGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Operations Center',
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
              gradient: AppTheme.goldGradient,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppTheme.highlightGold.withValues(alpha: 0.4),
                  blurRadius: 24,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: const Icon(
              Icons.dashboard_rounded,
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
        return StreamBuilder<List<VehicleModel>>(
          stream: widget.firebaseService.vehicleStream(),
          builder: (ctx, vSnap) {
            return StreamBuilder<List<BookingModel>>(
              stream: widget.firebaseService.bookingStream(),
              builder: (ctx, bSnap) {
                final drivers = dSnap.data ?? [];
                final vehicles = vSnap.data ?? [];
                final bookings = bSnap.data ?? [];
                final activeVehicles =
                    vehicles.where((v) => v.status == 'active').length;

                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Total Drivers',
                            value: '${drivers.length}',
                            icon: Icons.drive_eta_rounded,
                            iconColor: AppTheme.accentTeal,
                            subtitle: 'Active crew',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Total Vehicles',
                            value: '${vehicles.length}',
                            icon: Icons.directions_car_rounded,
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
                            label: 'Total Bookings',
                            value: '${bookings.length}',
                            icon: Icons.book_online_rounded,
                            iconColor: AppTheme.info,
                            subtitle: 'All time',
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: PremiumStatCard(
                            label: 'Active Vehicles',
                            value: '$activeVehicles',
                            icon: Icons.check_circle_rounded,
                            iconColor: AppTheme.success,
                            subtitle: 'Ready for duty',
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
              'Driver Mgmt',
              Icons.people_rounded,
              AppTheme.accentGradient,
              () => setState(() => _selectedIndex = 7),
            ),
            _buildQuickActionCard(
              'Vehicle Mgmt',
              Icons.directions_car_rounded,
              AppTheme.goldGradient,
              () => setState(() => _selectedIndex = 8),
            ),
            _buildQuickActionCard(
              'Bookings',
              Icons.book_online_rounded,
              LinearGradient(
                colors: [AppTheme.info, AppTheme.info],
              ),
              () => setState(() => _selectedIndex = 6),
            ),
            _buildQuickActionCard(
              'Diesel',
              Icons.local_gas_station_rounded,
              LinearGradient(
                colors: [AppTheme.warning, AppTheme.warning],
              ),
              () => setState(() => _selectedIndex = 2),
            ),
            _buildQuickActionCard(
              'Salaries',
              Icons.payments_rounded,
              LinearGradient(
                colors: [AppTheme.success, AppTheme.success],
              ),
              () => setState(() => _selectedIndex = 1),
            ),
            _buildQuickActionCard(
              'Events',
              Icons.event_rounded,
              AppTheme.goldGradient,
              () => setState(() => _selectedIndex = 13),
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
}

class StaffMenuItem {
  final String title;
  final IconData icon;
  final IconData activeIcon;
  final Widget screen;

  const StaffMenuItem({
    required this.title,
    required this.icon,
    required this.activeIcon,
    required this.screen,
  });
}