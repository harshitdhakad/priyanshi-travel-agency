import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class EventsScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final bool isDriverView;
  const EventsScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.isDriverView = false,
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen>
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
            title: 'Events & Fleet Deployment',
            subtitle: 'Manage events, track payments & assignments',
            authService: widget.authService,
            gradient: AppTheme.directorGradient,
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
            _buildCreateEventButton(),
          const SizedBox(height: 24),
          _buildEventsList(),
        ],
      ),
    );
  }

  Widget _buildCreateEventButton() {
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
            child: Icon(Icons.event_rounded, color: AppTheme.primary, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create New Event',
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryNavy,
                  ),
                ),
                Text(
                  'Deploy fleet, track payments & assignments',
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
          PremiumButtons.primary(
            label: 'New Event',
            icon: Icons.add_rounded,
            onPressed: _showAddEventDialog,
          ),
        ],
      ),
    );
  }

  Future<void> _showAddEventDialog() async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    if (!mounted) return;

    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final receivedCtrl = TextEditingController();
    final pendingCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    List<String> selectedVehicleIds = [];
    String status = 'upcoming';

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
                        'Create Event',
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
                    controller: titleCtrl,
                    label: 'Event Title *',
                    prefixIcon: Icons.title_rounded,
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    controller: descCtrl,
                    label: 'Description',
                    prefixIcon: Icons.description_rounded,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    controller: dateCtrl,
                    label: 'Event Date',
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

                  Row(
                    children: [
                      Expanded(
                        child: PremiumTextField(
                          controller: receivedCtrl,
                          label: 'Payment Received (₹)',
                          prefixIcon: Icons.check_circle_rounded,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: PremiumTextField(
                          controller: pendingCtrl,
                          label: 'Payment Pending (₹)',
                          prefixIcon: Icons.pending_rounded,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  PremiumSegmentedControl<String>(
                    selected: status,
                    options: const [
                      'upcoming',
                      'active',
                      'completed',
                    ],
                    labelBuilder: (v) => v == 'upcoming'
                        ? 'Upcoming'
                        : v == 'active'
                            ? 'Active'
                            : 'Completed',
                    iconBuilder: (v) => v == 'upcoming'
                        ? Icons.schedule_rounded
                        : v == 'active'
                            ? Icons.play_circle_rounded
                            : Icons.check_circle_rounded,
                    onChanged: (v) => setS(() => status = v),
                  ),
                  const SizedBox(height: 20),

                  Text('Assign Vehicles', style: AppTheme.labelMedium.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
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
                              if (sel) {
                                selectedVehicleIds.add(vId);
                              } else {
                                selectedVehicleIds.remove(vId);
                              }
                            });
                          },
                          selectedColor: AppTheme.primary,
                          backgroundColor: AppTheme.surface,
                          side: BorderSide(color: AppTheme.glassBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        );
                      }).toList(),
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
                          label: 'Create Event',
                          icon: Icons.check_rounded,
                          onPressed: () async {
                            if (titleCtrl.text.trim().isEmpty) return;
                            await widget.firebaseService.addEvent({
                              'title': titleCtrl.text.trim(),
                              'description': descCtrl.text.trim(),
                              'event_date': dateCtrl.text.trim(),
                              'created_by': widget.authService.currentUser?.username ?? 'admin',
                              'vehicles_assigned': selectedVehicleIds,
                              'payment_received': double.tryParse(receivedCtrl.text.trim()) ?? 0,
                              'payment_pending': double.tryParse(pendingCtrl.text.trim()) ?? 0,
                              'status': status,
                              'created_at': DateTime.now().toIso8601String(),
                            });
                            if (mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Event created successfully',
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

  Future<void> _showEditEventDialog(Map<String, dynamic> event) async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    if (!mounted) return;

    final titleCtrl = TextEditingController(text: event['title'] ?? '');
    final descCtrl = TextEditingController(text: event['description'] ?? '');
    final receivedCtrl = TextEditingController(
      text: (event['payment_received'] ?? 0).toString(),
    );
    final pendingCtrl = TextEditingController(
      text: (event['payment_pending'] ?? 0).toString(),
    );
    String status = event['status'] ?? 'upcoming';
    List<dynamic> currentAssigned = event['vehicles_assigned'] is List
        ? List.from(event['vehicles_assigned'])
        : [];
    List<String> selectedVehicleIds = currentAssigned.map((e) => e.toString()).toList();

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
                        'Edit Event',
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
                    controller: titleCtrl,
                    label: 'Title',
                    prefixIcon: Icons.title_rounded,
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    controller: descCtrl,
                    label: 'Description',
                    prefixIcon: Icons.description_rounded,
                    maxLines: 2,
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: PremiumTextField(
                          controller: receivedCtrl,
                          label: 'Payment Received (₹)',
                          prefixIcon: Icons.check_circle_rounded,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: PremiumTextField(
                          controller: pendingCtrl,
                          label: 'Payment Pending (₹)',
                          prefixIcon: Icons.pending_rounded,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  PremiumSegmentedControl<String>(
                    selected: status,
                    options: const [
                      'upcoming',
                      'active',
                      'completed',
                    ],
                    labelBuilder: (v) => v == 'upcoming'
                        ? 'Upcoming'
                        : v == 'active'
                            ? 'Active'
                            : 'Completed',
                    iconBuilder: (v) => v == 'upcoming'
                        ? Icons.schedule_rounded
                        : v == 'active'
                            ? Icons.play_circle_rounded
                            : Icons.check_circle_rounded,
                    onChanged: (v) => setS(() => status = v),
                  ),
                  const SizedBox(height: 20),

                  Text('Assigned Vehicles', style: AppTheme.labelMedium.copyWith(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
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
                              if (sel) {
                                selectedVehicleIds.add(vId);
                              } else {
                                selectedVehicleIds.remove(vId);
                              }
                            });
                          },
                          selectedColor: AppTheme.primary,
                          backgroundColor: AppTheme.surface,
                          side: BorderSide(color: AppTheme.glassBorder),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        );
                      }).toList(),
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
                          label: 'Update Event',
                          icon: Icons.save_rounded,
                          onPressed: () async {
                            await widget.firebaseService.updateEvent(event['id'] as String, {
                              'title': titleCtrl.text.trim(),
                              'description': descCtrl.text.trim(),
                              'vehicles_assigned': selectedVehicleIds,
                              'payment_received': double.tryParse(receivedCtrl.text.trim()) ?? 0,
                              'payment_pending': double.tryParse(pendingCtrl.text.trim()) ?? 0,
                              'status': status,
                            });
                            if (mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Event updated successfully',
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

  Widget _buildEventsList() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.eventsStream(),
      builder: (context, snap) {
        final events = snap.data ?? [];

        if (events.isEmpty) {
          return PremiumEmptyState(
            icon: Icons.event_busy_rounded,
            title: 'No events created yet',
            message: widget.isDriverView
                ? 'Events assigned to your vehicle will appear here'
                : 'Create events to manage fleet deployments',
          );
        }

        return Column(
          children: events.asMap().entries.map((entry) {
            final index = entry.key;
            final event = entry.value;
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
              child: _buildEventCard(event),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildEventCard(Map<String, dynamic> event) {
    final assignedVehicles = event['vehicles_assigned'] is List
        ? List<String>.from(event['vehicles_assigned'])
        : <String>[];
    final received = (event['payment_received'] ?? 0) as num;
    final pending = (event['payment_pending'] ?? 0) as num;
    final status = event['status']?.toString() ?? 'upcoming';
    final statusColor = _getStatusColor(status);

    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 15,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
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
                    child: Icon(Icons.event_rounded, color: statusColor, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event['title']?.toString() ?? 'Untitled Event',
                          style: AppTheme.titleMedium.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          'Date: ${event['event_date'] ?? 'N/A'}',
                          style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (!widget.isDriverView)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit_rounded, size: 20, color: AppTheme.primary),
                      onPressed: () => _showEditEventDialog(event),
                      tooltip: 'Edit',
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_outline_rounded, size: 20, color: AppTheme.error),
                      onPressed: () => _confirmDelete(event['id'] as String),
                      tooltip: 'Delete',
                    ),
                  ],
                ),
            ],
          ),

          // Description
          if (event['description'] != null &&
              event['description'].toString().isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12, left: 42),
              child: Text(
                event['description'],
                style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
              ),
            ),

          const SizedBox(height: 16),

          // Assigned vehicles
          if (assignedVehicles.isNotEmpty)
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: widget.firebaseService.vehiclesStream(),
              builder: (ctx, vSnap) {
                final allVehicles = vSnap.data ?? [];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assigned Vehicles (${assignedVehicles.length})',
                      style: AppTheme.labelMedium.copyWith(
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: assignedVehicles.map((vId) {
                        final match = allVehicles.where((v) => v['id'] == vId);
                        final label = match.isNotEmpty
                            ? '${match.first['car_name']} ${match.first['number_plate']}'
                            : 'Vehicle ($vId)';
                        return PremiumChip(
                          label: label,
                          icon: Icons.directions_car_rounded,
                          selectedColor: AppTheme.info,
                          isSelected: false,
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
            ),

          // Payment summary
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.background,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.glassBorder),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _paymentChip('Vehicles', assignedVehicles.length.toString(), Icons.directions_car_rounded, AppTheme.info),
                _paymentChip('Received', '₹${received.toStringAsFixed(0)}', Icons.check_circle_rounded, AppTheme.success),
                _paymentChip('Pending', '₹${pending.toStringAsFixed(0)}', Icons.pending_rounded, AppTheme.warning),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Status badge
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: statusColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                status.toUpperCase(),
                style: AppTheme.labelSmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentChip(String label, String value, IconData icon, Color color) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              value,
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: AppTheme.labelSmall.copyWith(color: AppTheme.textMuted)),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return AppTheme.success;
      case 'active':
        return AppTheme.warning;
      case 'upcoming':
      default:
        return AppTheme.info;
    }
  }

  Future<void> _confirmDelete(String eventId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (c) => Dialog(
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
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.error.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.warning_amber_rounded, color: AppTheme.error, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                'Delete this event?',
                style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy),
              ),
              const SizedBox(height: 8),
              Text(
                'This action cannot be undone. All event data will be permanently removed.',
                style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: PremiumButtons.ghost(
                      label: 'Cancel',
                      icon: Icons.close_rounded,
                      onPressed: () => Navigator.pop(c, false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PremiumButtons.destructive(
                      label: 'Delete',
                      icon: Icons.delete_rounded,
                      onPressed: () => Navigator.pop(c, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirm == true) {
      await widget.firebaseService.deleteEvent(eventId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Event deleted', style: AppTheme.bodyMedium.copyWith(color: Colors.white)),
            backgroundColor: AppTheme.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }
}