import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class BookingOfficesScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final bool isDriverView;
  final String? currentDriverId;
  const BookingOfficesScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.isDriverView = false,
    this.currentDriverId,
  });

  @override
  State<BookingOfficesScreen> createState() => _BookingOfficesScreenState();
}

class _BookingOfficesScreenState extends State<BookingOfficesScreen>
    with TickerProviderStateMixin {
  late TabController _tabCtrl;
  late AnimationController _fadeController;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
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
            title: 'Booking Offices',
            subtitle: 'Government offices & booking trips',
            authService: widget.authService,
            gradient: AppTheme.directorGradient,
            expandedHeight: 120,
            actions: [
              if (!widget.isDriverView)
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  child: PremiumButtons.primary(
                    label: 'Add Office',
                    icon: Icons.add_rounded,
                    isFullWidth: false,
                    onPressed: _showAddOffice,
                  ),
                ),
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
        children: [
          // Custom Tab Bar
          Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: TabBar(
              controller: _tabCtrl,
              indicator: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppTheme.textSecondary,
              labelStyle: AppTheme.labelLarge.copyWith(fontWeight: FontWeight.w700),
              unselectedLabelStyle: AppTheme.labelLarge.copyWith(fontWeight: FontWeight.w500),
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: const [
                Tab(text: 'Govt Offices'),
                Tab(text: 'Booking Trips'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 600, // Fixed height for TabBarView
            child: TabBarView(
              controller: _tabCtrl,
              children: [_buildOfficesTab(), _buildBookingsTab()],
            ),
          ),
        ],
      ),
    );
  }

  // ========== OFFICES TAB ==========

  Widget _buildOfficesTab() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.govtOfficesStream(),
      builder: (context, snap) {
        final offices = snap.data ?? [];

        if (offices.isEmpty) {
          return PremiumEmptyState(
            icon: Icons.business_outlined,
            title: 'No government offices added',
            message: 'Add offices to track income & vehicle assignments',
            actionLabel: 'Add Office',
            onAction: _showAddOffice,
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: offices.length,
          itemBuilder: (context, index) {
            final o = offices[index];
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
              child: _buildOfficeCard(o),
            );
          },
        );
      },
    );
  }

  Widget _buildOfficeCard(Map<String, dynamic> o) {
    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.accent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.business_rounded, color: AppTheme.accent, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      o['office_name']?.toString() ?? 'Unnamed Office',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Joined: ${o['joining_date'] ?? 'N/A'} • Income: ₹${o['monthly_income'] ?? 0}/mo',
                      style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                    ),
                  ],
                ),
              ),
              if (!widget.isDriverView)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.settings_rounded, color: AppTheme.primary, size: 22),
                      onPressed: () => _showManageVehicles(o['id'] as String, o['office_name']?.toString() ?? ''),
                      tooltip: 'Manage Vehicles',
                    ),
                    IconButton(
                      icon: Icon(Icons.edit_rounded, color: AppTheme.info, size: 22),
                      onPressed: () => _showEditOffice(o['id'] as String, o),
                      tooltip: 'Edit Office',
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded, color: AppTheme.error, size: 22),
                      onPressed: () => _confirmDeleteOffice(o['id'] as String),
                      tooltip: 'Delete Office',
                    ),
                  ],
                ),
            ],
          ),

          // Vehicle Assignments
          _buildOfficeVehicleAssignments(o['id'] as String),

          // Payment Status
          if (!widget.isDriverView) _buildOfficePaymentStatus(o),
        ],
      ),
    );
  }

  Widget _buildOfficeVehicleAssignments(String officeId) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.officeVehicleAssignmentsStream(),
      builder: (context, assignSnap) {
        final allAssign = assignSnap.data ?? [];
        final officeAssignments = allAssign
            .where((a) => a['office_id'] == officeId && a['is_active'] == true)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (officeAssignments.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.directions_car_rounded, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Text(
                    '${officeAssignments.length} vehicle(s) assigned',
                    style: AppTheme.labelSmall.copyWith(color: AppTheme.textSecondary),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              StreamBuilder<List<Map<String, dynamic>>>(
                stream: widget.firebaseService.vehiclesStream(),
                builder: (context, vSnap) {
                  final allVehicles = vSnap.data ?? [];
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: officeAssignments.map((a) {
                      final vMatch = allVehicles.where((v) => v['id'] == a['vehicle_id']);
                      final label = vMatch.isNotEmpty
                          ? '${vMatch.first['car_name']} ${vMatch.first['number_plate']}'
                          : 'Vehicle';
                      return PremiumChip(
                        label: label,
                        icon: Icons.directions_car_rounded,
                        selectedColor: AppTheme.primary,
                        isSelected: false,
                        onTap: !widget.isDriverView
                            ? () async {
                                await widget.firebaseService.deleteOfficeVehicleAssignment(a['id']);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Vehicle unassigned', style: AppTheme.bodyMedium.copyWith(color: Colors.white)),
                                      backgroundColor: AppTheme.success,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    ),
                                  );
                                }
                              }
                            : null,
                      );
                    }).toList(),
                  );
                },
              ),
            ] else ...[
              const SizedBox(height: 16),
              PremiumButtons.outlined(
                label: 'Assign Vehicles',
                icon: Icons.add_rounded,
                isFullWidth: false,
                onPressed: () => _showManageVehicles(officeId, ''),
                borderColor: AppTheme.primary,
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildOfficePaymentStatus(Map<String, dynamic> o) {
    final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.officePaymentsStream(),
      builder: (context, paySnap) {
        final payments = paySnap.data ?? [];
        final officePayment = payments
            .where((p) => p['office_id'] == o['id'] && p['month'] == currentMonth)
            .toList();
        final isPaid = officePayment.isNotEmpty && officePayment.first['is_paid'] == true;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            const Divider(color: AppTheme.glassBorder, height: 1),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'This month payment:',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                ),
                PremiumButtons.primary(
                  label: isPaid ? 'PAID ✓' : 'Mark Paid',
                  icon: isPaid ? Icons.check_circle_rounded : Icons.payment_rounded,
                  isFullWidth: false,
                  onPressed: () async {
                    try {
                      await widget.firebaseService.markOfficePayment(
                        officeId: o['id'] as String,
                        month: currentMonth,
                        isPaid: !isPaid,
                        amount: double.tryParse(o['monthly_income']?.toString() ?? '0') ?? 0,
                      );
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              !isPaid ? 'Marked as Paid' : 'Marked as Unpaid',
                              style: AppTheme.bodyMedium.copyWith(color: Colors.white),
                            ),
                            backgroundColor: AppTheme.success,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Error: $e', style: AppTheme.bodyMedium.copyWith(color: Colors.white)),
                            backgroundColor: AppTheme.error,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  // ========== BOOKINGS TAB ==========

  Widget _buildBookingsTab() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.bookingTripsStream(),
      builder: (context, snap) {
        var trips = snap.data ?? [];

        if (widget.isDriverView && widget.currentDriverId != null) {
          trips = trips
              .where((t) => t['driver_id'] == widget.currentDriverId)
              .toList();
        }

        // Sort by trip_date descending
        trips.sort((a, b) => (b['trip_date'] ?? '').compareTo(a['trip_date'] ?? ''));

        if (trips.isEmpty) {
          return PremiumEmptyState(
            icon: Icons.bookmark_outline_rounded,
            title: widget.isDriverView ? 'No bookings assigned' : 'No booking trips created',
            message: widget.isDriverView
                ? 'Your assigned booking trips will appear here'
                : 'Create booking trips to track customer assignments',
            actionLabel: !widget.isDriverView ? 'Add Booking' : null,
            onAction: !widget.isDriverView ? _showAddBooking : null,
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: trips.length,
          itemBuilder: (context, index) {
            final t = trips[index];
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
              child: _buildBookingCard(t),
            );
          },
        );
      },
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> t) {
    final paymentStatus = t['payment_status']?.toString() ?? 'pending';
    final statusColor = paymentStatus == 'paid' ? AppTheme.success : AppTheme.warning;

    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.bookmark_rounded, color: statusColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t['customer_name']?.toString() ?? 'Unknown Customer',
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      Text(
                        'To: ${t['destination'] ?? 'N/A'}',
                        style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  paymentStatus.toUpperCase(),
                  style: AppTheme.labelSmall.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Details
          Row(
            children: [
              Expanded(
                child: _bookingDetail(
                  Icons.currency_rupee_rounded,
                  'Amount',
                  '₹${t['amount'] ?? 0}',
                  AppTheme.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _bookingDetail(
                  Icons.calendar_today_rounded,
                  'Trip Date',
                  t['trip_date']?.toString() ?? 'N/A',
                  AppTheme.info,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Actions
          if (!widget.isDriverView)
            Row(
              children: [
                Expanded(
                  child: PremiumButtons.outlined(
                    label: 'Edit',
                    icon: Icons.edit_rounded,
                    isFullWidth: true,
                    onPressed: () => _showEditBooking(t),
                    borderColor: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PremiumButtons.destructive(
                    label: 'Delete',
                    icon: Icons.delete_rounded,
                    isFullWidth: true,
                    onPressed: () => _confirmDeleteBooking(t['id'] as String),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _bookingDetail(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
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
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTheme.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ========== DIALOGS ==========

  Future<void> _showAddOffice() async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    final drivers = await widget.firebaseService.getProfilesRaw('driver');
    if (!mounted) return;

    final nameCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final incomeCtrl = TextEditingController();
    List<String> selectedVehicleIds = [];
    String? selDriver;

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
                        'Add Government Office',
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

                  PremiumTextField(
                    controller: nameCtrl,
                    label: 'Office Name *',
                    prefixIcon: Icons.business_rounded,
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    controller: dateCtrl,
                    label: 'Joining Date',
                    prefixIcon: Icons.calendar_today_rounded,
                    readOnly: true,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(2024),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null && mounted) {
                        dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  Text('Assign Vehicles (multi-select)', style: AppTheme.labelMedium.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 10),

                  if (vehicles.isEmpty)
                    PremiumTextField(
                      controller: TextEditingController(),
                      label: 'No vehicles available',
                      prefixIcon: Icons.info_outline_rounded,
                      readOnly: true,
                      enabled: false,
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: vehicles.map((v) {
                        final vId = v['id'] as String;
                        final isSelected = selectedVehicleIds.contains(vId);
                        return FilterChip(
                          label: Text(
                            '${v['car_name']} ${v['number_plate']}',
                            style: AppTheme.labelSmall.copyWith(
                              color: isSelected ? Colors.white : AppTheme.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (sel) {
                            setS(() {
                              if (sel) selectedVehicleIds.add(vId);
                              else selectedVehicleIds.remove(vId);
                            });
                          },
                          selectedColor: AppTheme.primary,
                          backgroundColor: AppTheme.surface,
                          side: BorderSide(color: AppTheme.glassBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 16),

                  PremiumTextField(
                    label: 'Primary Driver (optional)',
                    prefixIcon: Icons.person_outline_rounded,
                    readOnly: true,
                    controller: TextEditingController(
                      text: selDriver != null
                          ? drivers.firstWhere((d) => d['id'] == selDriver)['name']
                          : '',
                    ),
                    onTap: () async {
                      final picked = await _showPicker(
                        context,
                        'Select Primary Driver',
                        drivers.map((d) => d['name'].toString()).toList(),
                      );
                      if (picked != null) {
                        final match = drivers.firstWhere((d) => d['name'] == picked);
                        setS(() => selDriver = match['id'] as String);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    controller: incomeCtrl,
                    label: 'Monthly Income (₹)',
                    prefixIcon: Icons.attach_money_rounded,
                    keyboardType: TextInputType.number,
                  ),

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
                          label: 'Save Office',
                          icon: Icons.save_rounded,
                          onPressed: () async {
                            if (nameCtrl.text.trim().isEmpty) return;
                            await widget.firebaseService.addGovtOffice({
                              'office_name': nameCtrl.text.trim(),
                              'joining_date': dateCtrl.text.trim(),
                              'vehicle_id': selectedVehicleIds.isNotEmpty ? selectedVehicleIds.first : null,
                              'driver_id': selDriver,
                              'monthly_income': double.tryParse(incomeCtrl.text.trim()) ?? 0,
                              'created_at': DateTime.now().toIso8601String(),
                            });
                            // Add multi-vehicle assignments
                            final offices = await widget.firebaseService.getGovtOffices();
                            final match = offices.where((o) => o['office_name'] == nameCtrl.text.trim());
                            if (match.isNotEmpty) {
                              for (final vId in selectedVehicleIds) {
                                await widget.firebaseService.addOfficeVehicleAssignment(
                                  officeId: match.first['id'],
                                  vehicleId: vId,
                                  driverId: selDriver,
                                );
                              }
                            }
                            if (mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Office added with ${selectedVehicleIds.length} vehicle(s)',
                                    style: AppTheme.bodyMedium.copyWith(color: Colors.white),
                                  ),
                                  backgroundColor: AppTheme.success,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Future<void> _showEditOffice(String id, Map<String, dynamic> current) async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    final drivers = await widget.firebaseService.getProfilesRaw('driver');
    if (!mounted) return;

    String? selVehicle = current['vehicle_id'];
    String? selDriver = current['driver_id'];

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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Update Office', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)),
                    IconButton(icon: Icon(Icons.close_rounded, color: AppTheme.textMuted), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 20),

                PremiumTextField(
                  label: 'Vehicle',
                  prefixIcon: Icons.directions_car_rounded,
                  readOnly: true,
                  controller: TextEditingController(
                    text: selVehicle != null
                        ? vehicles.firstWhere((v) => v['id'] == selVehicle)['car_name'] +
                            ' - ' +
                            vehicles.firstWhere((v) => v['id'] == selVehicle)['number_plate']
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
                      setS(() => selVehicle = match['id'] as String);
                    }
                  },
                ),
                const SizedBox(height: 16),

                PremiumTextField(
                  label: 'Driver (optional)',
                  prefixIcon: Icons.person_outline_rounded,
                  readOnly: true,
                  controller: TextEditingController(
                    text: selDriver != null
                        ? drivers.firstWhere((d) => d['id'] == selDriver)['name']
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
                      setS(() => selDriver = match['id'] as String);
                    }
                  },
                ),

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
                        label: 'Update',
                        icon: Icons.save_rounded,
                        onPressed: () async {
                          await widget.firebaseService.updateGovtOffice(id, {
                            'vehicle_id': selVehicle,
                            'driver_id': selDriver,
                          });
                          if (mounted) Navigator.pop(ctx);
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
    );
  }

  Future<void> _showManageVehicles(String officeId, String officeName) async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    final drivers = await widget.firebaseService.getProfilesRaw('driver');
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400, maxHeight: 500),
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: AppTheme.elevatedShadows,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Vehicles: ${officeName.isNotEmpty ? officeName : 'Office'}',
                      style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy),
                    ),
                    IconButton(icon: Icon(Icons.close_rounded, color: AppTheme.textMuted), onPressed: () => Navigator.pop(ctx)),
                  ],
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: StreamBuilder<List<Map<String, dynamic>>>(
                    stream: widget.firebaseService.officeVehicleAssignmentsStream(),
                    builder: (context, snap) {
                      final allAssignments = snap.data ?? [];
                      final assignments = allAssignments
                          .where((a) => a['office_id'] == officeId && a['is_active'] == true)
                          .toList();

                      return Column(
                        children: [
                          if (assignments.isEmpty)
                            Expanded(
                              child: PremiumEmptyState(
                                icon: Icons.directions_car_outlined,
                                title: 'No vehicles assigned',
                                message: 'Add vehicle assignments below',
                              ),
                            )
                          else
                            Flexible(
                              child: ListView.builder(
                                itemCount: assignments.length,
                                itemBuilder: (context, index) {
                                  final a = assignments[index];
                                  final vMatch = vehicles.where((v) => v['id'] == a['vehicle_id']);
                                  final dMatch = drivers.where((d) => d['id'] == a['driver_id']);
                                  final vLabel = vMatch.isNotEmpty
                                      ? '${vMatch.first['car_name']} ${vMatch.first['number_plate']}'
                                      : 'Unknown Vehicle';
                                  final dLabel = dMatch.isNotEmpty
                                      ? dMatch.first['name'] ?? ''
                                      : 'No Driver';

                                  return AppTheme.glassCard(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    padding: const EdgeInsets.all(12),
                                    borderRadius: 12,
                                    blur: 10,
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: AppTheme.primary.withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Icon(Icons.directions_car_rounded, color: AppTheme.primary, size: 20),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(vLabel, style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
                                              Text(dLabel, style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted)),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.remove_circle_outline_rounded, color: AppTheme.error, size: 20),
                                          onPressed: () async {
                                            await widget.firebaseService.deleteOfficeVehicleAssignment(a['id']);
                                            if (mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('Vehicle unassigned', style: AppTheme.bodyMedium.copyWith(color: Colors.white)),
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
                                  );
                                },
                              ),
                            ),

                          if (!widget.isDriverView) ...[
                            const Divider(color: AppTheme.glassBorder, height: 24),
                            _AddAssignmentRow(
                              vehicles: vehicles,
                              drivers: drivers,
                              onAdd: (vId, dId) async {
                                await widget.firebaseService.addOfficeVehicleAssignment(
                                  officeId: officeId,
                                  vehicleId: vId,
                                  driverId: dId,
                                );
                              },
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),
                PremiumButtons.primary(
                  label: 'Done',
                  icon: Icons.check_rounded,
                  isFullWidth: true,
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddBooking() async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    final drivers = await widget.firebaseService.getProfilesRaw('driver');
    if (!mounted) return;

    final nameCtrl = TextEditingController();
    final destCtrl = TextEditingController();
    final amtCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    String? selVehicle;
    String? selDriver;
    String payStatus = 'pending';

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
                      Text('Add Booking Trip', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)),
                      IconButton(icon: Icon(Icons.close_rounded, color: AppTheme.textMuted), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  PremiumTextField(controller: nameCtrl, label: 'Customer Name *', prefixIcon: Icons.person_outline_rounded),
                  const SizedBox(height: 16),
                  PremiumTextField(controller: destCtrl, label: 'Destination', prefixIcon: Icons.flag_rounded),
                  const SizedBox(height: 16),
                  PremiumTextField(controller: amtCtrl, label: 'Amount (₹)', prefixIcon: Icons.currency_rupee_rounded, keyboardType: TextInputType.number),
                  const SizedBox(height: 16),
                  PremiumTextField(
                    controller: dateCtrl,
                    label: 'Trip Date',
                    prefixIcon: Icons.calendar_today_rounded,
                    readOnly: true,
                    onTap: () async {
                      final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime(2030));
                      if (picked != null && mounted) dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
                    },
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    label: 'Vehicle',
                    prefixIcon: Icons.directions_car_rounded,
                    readOnly: true,
                    controller: TextEditingController(
                      text: selVehicle != null
                          ? vehicles.firstWhere((v) => v['id'] == selVehicle)['car_name'] + ' - ' + vehicles.firstWhere((v) => v['id'] == selVehicle)['number_plate']
                          : '',
                    ),
                    onTap: () async {
                      final picked = await _showPicker(context, 'Select Vehicle', vehicles.map((v) => '${v['car_name']} - ${v['number_plate']}').toList());
                      if (picked != null) {
                        final match = vehicles.firstWhere((v) => '${v['car_name']} - ${v['number_plate']}' == picked);
                        setS(() => selVehicle = match['id'] as String);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    label: 'Driver (optional)',
                    prefixIcon: Icons.person_outline_rounded,
                    readOnly: true,
                    controller: TextEditingController(
                      text: selDriver != null
                          ? drivers.firstWhere((d) => d['id'] == selDriver)['name']
                          : '',
                    ),
                    onTap: () async {
                      final picked = await _showPicker(context, 'Select Driver', drivers.map((d) => d['name'].toString()).toList());
                      if (picked != null) {
                        final match = drivers.firstWhere((d) => d['name'] == picked);
                        setS(() => selDriver = match['id'] as String);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  PremiumSegmentedControl<String>(
                    selected: payStatus,
                    options: const [
                      'pending',
                      'paid',
                    ],
                    labelBuilder: (v) => v == 'pending' ? 'Pending' : 'Paid',
                    iconBuilder: (v) => v == 'pending'
                        ? Icons.hourglass_empty_rounded
                        : Icons.check_circle_rounded,
                    onChanged: (v) => setS(() => payStatus = v),
                  ),

                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: PremiumButtons.ghost(label: 'Cancel', icon: Icons.close_rounded, onPressed: () => Navigator.pop(ctx))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PremiumButtons.primary(
                          label: 'Save Booking',
                          icon: Icons.save_rounded,
                          onPressed: () async {
                            if (nameCtrl.text.trim().isEmpty) return;
                            await widget.firebaseService.addBookingTrip({
                              'customer_name': nameCtrl.text.trim(),
                              'destination': destCtrl.text.trim(),
                              'vehicle_id': selVehicle,
                              'driver_id': selDriver,
                              'amount': double.tryParse(amtCtrl.text.trim()) ?? 0,
                              'payment_status': payStatus,
                              'trip_date': dateCtrl.text.trim(),
                              'created_at': DateTime.now().toIso8601String(),
                            });
                            if (mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Booking added successfully', style: AppTheme.bodyMedium.copyWith(color: Colors.white)),
                                  backgroundColor: AppTheme.success,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  Future<void> _showEditBooking(Map<String, dynamic> trip) async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    final drivers = await widget.firebaseService.getProfilesRaw('driver');
    if (!mounted) return;

    final nameCtrl = TextEditingController(text: trip['customer_name'] ?? '');
    final destCtrl = TextEditingController(text: trip['destination'] ?? '');
    final amtCtrl = TextEditingController(text: (trip['amount'] ?? 0).toString());
    final dateCtrl = TextEditingController(text: trip['trip_date'] ?? '');
    String? selVehicle = trip['vehicle_id'];
    String? selDriver = trip['driver_id'];
    String payStatus = trip['payment_status'] ?? 'pending';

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
                      Text('Edit Booking', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)),
                      IconButton(icon: Icon(Icons.close_rounded, color: AppTheme.textMuted), onPressed: () => Navigator.pop(ctx)),
                    ],
                  ),
                  const SizedBox(height: 20),

                  PremiumTextField(controller: nameCtrl, label: 'Customer Name', prefixIcon: Icons.person_outline_rounded),
                  const SizedBox(height: 16),
                  PremiumTextField(controller: destCtrl, label: 'Destination', prefixIcon: Icons.flag_rounded),
                  const SizedBox(height: 16),
                  PremiumTextField(controller: amtCtrl, label: 'Amount (₹)', prefixIcon: Icons.currency_rupee_rounded, keyboardType: TextInputType.number),
                  const SizedBox(height: 16),
                  PremiumTextField(
                    controller: dateCtrl,
                    label: 'Trip Date',
                    prefixIcon: Icons.calendar_today_rounded,
                    readOnly: true,
                    onTap: () async {
                      final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime(2030));
                      if (picked != null && mounted) dateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
                    },
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    label: 'Vehicle',
                    prefixIcon: Icons.directions_car_rounded,
                    readOnly: true,
                    controller: TextEditingController(
                      text: selVehicle != null
                          ? vehicles.firstWhere((v) => v['id'] == selVehicle)['car_name'] + ' - ' + vehicles.firstWhere((v) => v['id'] == selVehicle)['number_plate']
                          : '',
                    ),
                    onTap: () async {
                      final picked = await _showPicker(context, 'Select Vehicle', vehicles.map((v) => '${v['car_name']} - ${v['number_plate']}').toList());
                      if (picked != null) {
                        final match = vehicles.firstWhere((v) => '${v['car_name']} - ${v['number_plate']}' == picked);
                        setS(() => selVehicle = match['id'] as String);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    label: 'Driver (optional)',
                    prefixIcon: Icons.person_outline_rounded,
                    readOnly: true,
                    controller: TextEditingController(
                      text: selDriver != null
                          ? drivers.firstWhere((d) => d['id'] == selDriver)['name']
                          : '',
                    ),
                    onTap: () async {
                      final picked = await _showPicker(context, 'Select Driver', drivers.map((d) => d['name'].toString()).toList());
                      if (picked != null) {
                        final match = drivers.firstWhere((d) => d['name'] == picked);
                        setS(() => selDriver = match['id'] as String);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  PremiumSegmentedControl<String>(
                    selected: payStatus,
                    options: const [
                      'pending',
                      'paid',
                    ],
                    labelBuilder: (v) => v == 'pending' ? 'Pending' : 'Paid',
                    iconBuilder: (v) => v == 'pending'
                        ? Icons.hourglass_empty_rounded
                        : Icons.check_circle_rounded,
                    onChanged: (v) => setS(() => payStatus = v),
                  ),

                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(child: PremiumButtons.ghost(label: 'Cancel', icon: Icons.close_rounded, onPressed: () => Navigator.pop(ctx))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PremiumButtons.primary(
                          label: 'Update',
                          icon: Icons.save_rounded,
                          onPressed: () async {
                            await widget.firebaseService.updateBookingTrip(trip['id'] as String, {
                              'customer_name': nameCtrl.text.trim(),
                              'destination': destCtrl.text.trim(),
                              'vehicle_id': selVehicle,
                              'driver_id': selDriver,
                              'amount': double.tryParse(amtCtrl.text.trim()) ?? 0,
                              'payment_status': payStatus,
                              'trip_date': dateCtrl.text.trim(),
                            });
                            if (mounted) Navigator.pop(ctx);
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

  Future<void> _confirmDeleteOffice(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(24), boxShadow: AppTheme.elevatedShadows),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppTheme.error.withValues(alpha: 0.15), shape: BoxShape.circle), child: Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 32)),
              const SizedBox(height: 16),
              Text('Delete this office?', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)),
              const SizedBox(height: 8),
              Text('This action cannot be undone. All office data will be permanently removed.', style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: PremiumButtons.ghost(label: 'Cancel', icon: Icons.close_rounded, onPressed: () => Navigator.pop(c, false))),
                  const SizedBox(width: 12),
                  Expanded(child: PremiumButtons.destructive(label: 'Delete', icon: Icons.delete_rounded, onPressed: () => Navigator.pop(c, true))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirm == true) {
      await widget.firebaseService.deleteGovtOffice(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Office deleted', style: AppTheme.bodyMedium.copyWith(color: Colors.white)), backgroundColor: AppTheme.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        );
      }
    }
  }

  Future<void> _confirmDeleteBooking(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: BorderRadius.circular(24), boxShadow: AppTheme.elevatedShadows),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppTheme.error.withValues(alpha: 0.15), shape: BoxShape.circle), child: Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 32)),
              const SizedBox(height: 16),
              Text('Delete this booking?', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)),
              const SizedBox(height: 8),
              Text('This action cannot be undone.', style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary), textAlign: TextAlign.center),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(child: PremiumButtons.ghost(label: 'Cancel', icon: Icons.close_rounded, onPressed: () => Navigator.pop(c, false))),
                  const SizedBox(width: 12),
                  Expanded(child: PremiumButtons.destructive(label: 'Delete', icon: Icons.delete_rounded, onPressed: () => Navigator.pop(c, true))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirm == true) {
      await widget.firebaseService.deleteBookingTrip(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking deleted', style: AppTheme.bodyMedium.copyWith(color: Colors.white)), backgroundColor: AppTheme.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        );
      }
    }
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
          decoration: BoxDecoration(color: AppTheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), boxShadow: AppTheme.elevatedShadows),
          child: Column(
            children: [
              Container(width: 40, height: 4, margin: const EdgeInsets.only(top: 12), decoration: BoxDecoration(color: AppTheme.glassBorder, borderRadius: BorderRadius.circular(2))),
              Padding(padding: const EdgeInsets.all(20), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(title, style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)), IconButton(icon: Icon(Icons.close_rounded, color: AppTheme.textMuted), onPressed: () => Navigator.pop(context))])),
              Expanded(child: ListView.builder(controller: scrollController, padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: options.length, itemBuilder: (context, index) => ListTile(title: Text(options[index], style: AppTheme.bodyMedium), onTap: () => Navigator.pop(context, options[index])))),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddAssignmentRow extends StatefulWidget {
  final List<Map<String, dynamic>> vehicles;
  final List<Map<String, dynamic>> drivers;
  final Future<void> Function(String vehicleId, String? driverId) onAdd;

  const _AddAssignmentRow({
    required this.vehicles,
    required this.drivers,
    required this.onAdd,
  });

  @override
  State<_AddAssignmentRow> createState() => _AddAssignmentRowState();
}

class _AddAssignmentRowState extends State<_AddAssignmentRow> {
  String? _selVehicle;
  String? _selDriver;
  bool _adding = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Align(alignment: Alignment.centerLeft, child: Text('Add Vehicle:', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
        const SizedBox(height: 8),
        PremiumTextField(
          label: 'Select Vehicle',
          prefixIcon: Icons.directions_car_rounded,
          readOnly: true,
          controller: TextEditingController(
            text: _selVehicle != null
                ? widget.vehicles.firstWhere((v) => v['id'] == _selVehicle)['car_name'] + ' - ' + widget.vehicles.firstWhere((v) => v['id'] == _selVehicle)['number_plate']
                : '',
          ),
          onTap: () async {
            final picked = await showModalBottomSheet<String>(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (context) => DraggableScrollableSheet(
                initialChildSize: 0.5,
                maxChildSize: 0.8,
                minChildSize: 0.3,
                expand: false,
                builder: (context, scrollController) => Container(
                  decoration: BoxDecoration(color: AppTheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), boxShadow: AppTheme.elevatedShadows),
                  child: Column(
                    children: [
                      Container(width: 40, height: 4, margin: const EdgeInsets.only(top: 12), decoration: BoxDecoration(color: AppTheme.glassBorder, borderRadius: BorderRadius.circular(2))),
                      Padding(padding: const EdgeInsets.all(20), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Select Vehicle', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)), IconButton(icon: Icon(Icons.close_rounded, color: AppTheme.textMuted), onPressed: () => Navigator.pop(context))])),
                      Expanded(child: ListView.builder(controller: scrollController, padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: widget.vehicles.length, itemBuilder: (context, index) => ListTile(title: Text('${widget.vehicles[index]['car_name']} - ${widget.vehicles[index]['number_plate']}', style: AppTheme.bodyMedium), onTap: () => Navigator.pop(context, '${widget.vehicles[index]['car_name']} - ${widget.vehicles[index]['number_plate']}')))),
                    ],
                  ),
                ),
              ),
            );
            if (picked != null) {
              final match = widget.vehicles.firstWhere((v) => '${v['car_name']} - ${v['number_plate']}' == picked);
              setState(() => _selVehicle = match['id'] as String);
            }
          },
        ),
        const SizedBox(height: 12),
        PremiumTextField(
          label: 'Select Driver (optional)',
          prefixIcon: Icons.person_outline_rounded,
          readOnly: true,
          controller: TextEditingController(
            text: _selDriver != null
                ? widget.drivers.firstWhere((d) => d['id'] == _selDriver)['name']
                : '',
          ),
          onTap: () async {
            final picked = await showModalBottomSheet<String>(
              context: context,
              backgroundColor: Colors.transparent,
              isScrollControlled: true,
              builder: (context) => DraggableScrollableSheet(
                initialChildSize: 0.5,
                maxChildSize: 0.8,
                minChildSize: 0.3,
                expand: false,
                builder: (context, scrollController) => Container(
                  decoration: BoxDecoration(color: AppTheme.surface, borderRadius: const BorderRadius.vertical(top: Radius.circular(24)), boxShadow: AppTheme.elevatedShadows),
                  child: Column(
                    children: [
                      Container(width: 40, height: 4, margin: const EdgeInsets.only(top: 12), decoration: BoxDecoration(color: AppTheme.glassBorder, borderRadius: BorderRadius.circular(2))),
                      Padding(padding: const EdgeInsets.all(20), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Select Driver', style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)), IconButton(icon: Icon(Icons.close_rounded, color: AppTheme.textMuted), onPressed: () => Navigator.pop(context))])),
                      Expanded(child: ListView.builder(controller: scrollController, padding: const EdgeInsets.symmetric(horizontal: 20), itemCount: widget.drivers.length, itemBuilder: (context, index) => ListTile(title: Text(widget.drivers[index]['name'].toString(), style: AppTheme.bodyMedium), onTap: () => Navigator.pop(context, widget.drivers[index]['name'].toString())))),
                    ],
                  ),
                ),
              ),
            );
            if (picked != null) {
              final match = widget.drivers.firstWhere((d) => d['name'] == picked);
              setState(() => _selDriver = match['id'] as String);
            }
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: PremiumButtons.primary(
            label: _adding ? 'Assigning...' : 'Assign',
            icon: _adding ? Icons.hourglass_empty_rounded : Icons.add_rounded,
            isFullWidth: true,
            onPressed: _adding
                ? () {}
                : () async {
                    if (_selVehicle == null) return;
                    setState(() => _adding = true);
                    await widget.onAdd(_selVehicle!, _selDriver);
                    setState(() {
                      _adding = false;
                      _selVehicle = null;
                      _selDriver = null;
                    });
                  },
          ),
        ),
      ],
    );
  }
}