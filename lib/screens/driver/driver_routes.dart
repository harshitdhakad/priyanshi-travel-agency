import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';

class DriverRoutesScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final String? driverId;
  const DriverRoutesScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.driverId,
  });

  @override
  State<DriverRoutesScreen> createState() => _DriverRoutesScreenState();
}

class _DriverRoutesScreenState extends State<DriverRoutesScreen>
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
            title: 'My Routes',
            subtitle: 'Assigned routes & all available',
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
          // My Routes Section
          _buildSectionHeader('My Routes', Icons.route_rounded, AppTheme.info),
          const SizedBox(height: 16),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: widget.firebaseService.carRoutesStream(),
            builder: (context, snap) {
              final allRoutes = snap.data ?? [];
              final myRoutes = widget.driverId != null
                  ? allRoutes.where((r) => r['driver_id'] == widget.driverId).toList()
                  : [];
              final otherRoutes = allRoutes
                  .where((r) => r['driver_id'] != widget.driverId)
                  .toList();

              if (myRoutes.isEmpty) {
                return PremiumEmptyState(
                  icon: Icons.route_outlined,
                  title: 'No routes assigned',
                  message: 'Your assigned routes will appear here',
                );
              }
              return Column(
                children: myRoutes.asMap().entries.map((entry) {
                  return _buildRouteCard(entry.value, true, entry.key);
                }).toList(),
              );
            },
          ),

          const SizedBox(height: 32),

          // All Routes Section
          _buildSectionHeader('All Available Routes', Icons.map_outlined, AppTheme.warning),
          const SizedBox(height: 16),
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: widget.firebaseService.carRoutesStream(),
            builder: (context, snap) {
              final allRoutes = snap.data ?? [];
              final otherRoutes = allRoutes
                  .where((r) => r['driver_id'] != widget.driverId)
                  .toList();

              if (otherRoutes.isEmpty) {
                return PremiumEmptyState(
                  icon: Icons.map_outlined,
                  title: 'No other routes available',
                  message: 'All routes are currently assigned',
                );
              }
              return Column(
                children: otherRoutes.asMap().entries.map((entry) {
                  return _buildRouteCard(entry.value, false, entry.key);
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Row(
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
    );
  }

  Widget _buildRouteCard(Map<String, dynamic> r, bool isMine, int index) {
    final distance = double.tryParse(r['distance_km']?.toString() ?? '0') ?? 0;
    final time = double.tryParse(r['estimated_time']?.toString() ?? '0') ?? 0;
    final name = r['route_name']?.toString() ?? '${r['from'] ?? ''} - ${r['to'] ?? ''}';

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
                  colors: isMine
                      ? [
                          AppTheme.info.withValues(alpha: 0.2),
                          AppTheme.info.withValues(alpha: 0.1),
                        ]
                      : [
                          AppTheme.warning.withValues(alpha: 0.15),
                          AppTheme.warning.withValues(alpha: 0.05),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: (isMine ? AppTheme.info : AppTheme.warning).withValues(alpha: 0.3),
                ),
              ),
              child: Icon(
                Icons.route_rounded,
                color: isMine ? AppTheme.info : AppTheme.warning,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: AppTheme.titleMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isMine ? AppTheme.primaryNavy : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_rounded,
                        size: 14,
                        color: AppTheme.success,
                      ),
                      Text(
                        ' ${r['from'] ?? ''}',
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 12,
                          color: AppTheme.textMuted,
                        ),
                      ),
                      Icon(
                        Icons.flag_rounded,
                        size: 14,
                        color: AppTheme.error,
                      ),
                      Text(
                        ' ${r['to'] ?? ''}',
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.info.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    '${distance.toStringAsFixed(0)} km',
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.info,
                      fontFamily: 'Inter',
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.warning.withValues(alpha: 0.2)),
                  ),
                  child: Text(
                    '${time.toStringAsFixed(1)} hrs',
                    style: AppTheme.bodySmall.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.warning,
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
}