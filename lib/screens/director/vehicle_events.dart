import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class VehicleEventsScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const VehicleEventsScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<VehicleEventsScreen> createState() => _VehicleEventsScreenState();
}

class _VehicleEventsScreenState extends State<VehicleEventsScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  String _selectedFilter = 'All';
  final List<String> _filters = ['All', 'Service', 'Insurance', 'PUCC', 'Fitness', 'Other'];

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
            title: 'Vehicle Events',
            subtitle: 'Maintenance, compliance & service tracking',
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
      stream: widget.firebaseService.eventsStream(),
      builder: (ctx, snap) {
        final events = snap.data ?? [];
        final filteredEvents = _selectedFilter == 'All'
            ? events
            : events
                .where((e) =>
                    (e['event_type']?.toString().toLowerCase() ?? '') ==
                    _selectedFilter.toLowerCase())
                .toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with filter
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Vehicle Events',
                    style: AppTheme.headlineSmall.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryNavy,
                    ),
                  ),
                  PremiumButtons.outlined(
                    label: '${filteredEvents.length} events',
                    icon: Icons.filter_list_rounded,
                    onPressed: () {},
                    borderColor: AppTheme.glassBorder,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Filter chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _filters.map((filter) {
                    final isSelected = _selectedFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: FilterChip(
                        label: Text(
                          filter,
                          style: AppTheme.labelMedium.copyWith(
                            color: isSelected
                                ? AppTheme.primaryNavy
                                : AppTheme.textSecondary,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (_) =>
                            setState(() => _selectedFilter = filter),
                        backgroundColor: AppTheme.surfaceVariant,
                        selectedColor: AppTheme.highlightGold.withValues(alpha: 0.2),
                        checkmarkColor: AppTheme.highlightGold,
                        side: BorderSide(
                          color: isSelected
                              ? AppTheme.highlightGold
                              : AppTheme.glassBorder,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 24),

              // Events list
              if (filteredEvents.isEmpty)
                PremiumEmptyState(
                  icon: _selectedFilter == 'All'
                      ? Icons.event_busy_rounded
                      : Icons.filter_alt_off_rounded,
                  title: _selectedFilter == 'All'
                      ? 'No vehicle events'
                      : 'No $_selectedFilter events',
                  message: _selectedFilter == 'All'
                      ? 'Add vehicle events to track maintenance and compliance'
                      : 'Try changing the filter or add a new event',
                  actionLabel: _selectedFilter == 'All' ? 'Add Event' : null,
                  onAction: _selectedFilter == 'All' ? _showAddEventDialog : null,
                )
              else
                ...filteredEvents.asMap().entries.map((entry) {
                  final index = entry.key;
                  final e = entry.value;
                  return _buildEventCard(e, index);
                }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEventCard(Map<String, dynamic> e, int index) {
    final eventType = e['event_type']?.toString() ?? 'Other';
    final eventColor = _eventColor(eventType);
    final eventIcon = _eventIcon(eventType);
    final vehicleNumber = e['vehicle_number']?.toString() ?? 'N/A';
    final description = e['description']?.toString() ?? '';
    final eventDate = e['event_date']?.toString() ?? '';
    final nextDueDate = e['next_due_date']?.toString();
    final cost = e['cost'] != null
        ? double.tryParse(e['cost'].toString()) ?? 0
        : null;
    final isUpcoming =
        nextDueDate != null && DateTime.tryParse(nextDueDate)?.isAfter(DateTime.now()) == true;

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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event type icon
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    eventColor.withValues(alpha: 0.2),
                    eventColor.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: eventColor.withValues(alpha: 0.3)),
              ),
              child: Icon(eventIcon, color: eventColor, size: 28),
            ),
            const SizedBox(width: 16),

            // Event details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        eventType,
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      if (isUpcoming) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.warning.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.warning.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: AppTheme.warning,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Upcoming',
                                style: AppTheme.labelSmall.copyWith(
                                  color: AppTheme.warning,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    children: [
                      _detailChip(
                        Icons.directions_car_rounded,
                        vehicleNumber,
                        AppTheme.info,
                      ),
                      if (eventDate.isNotEmpty)
                        _detailChip(
                          Icons.calendar_today_rounded,
                          _formatDate(eventDate),
                          AppTheme.accentTeal,
                        ),
                      if (nextDueDate != null && nextDueDate.isNotEmpty)
                        _detailChip(
                          Icons.event_busy_rounded,
                          'Next: ${_formatDate(nextDueDate)}',
                          isUpcoming ? AppTheme.warning : AppTheme.textMuted,
                        ),
                      if (cost != null)
                        _detailChip(
                          Icons.currency_rupee_rounded,
                          '₹${cost.toStringAsFixed(0)}',
                          AppTheme.highlightGold,
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Action menu
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_vert_rounded,
                color: AppTheme.textMuted,
                size: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_rounded,
                          size: 18, color: AppTheme.textSecondary),
                      const SizedBox(width: 10),
                      Text('Edit', style: AppTheme.bodyMedium),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_rounded,
                          size: 18, color: AppTheme.error),
                      const SizedBox(width: 10),
                      Text('Delete',
                          style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.error)),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'edit') {
                  _showAddEventDialog(existingEvent: e);
                } else if (value == 'delete') {
                  _confirmDelete(e['id'] as String);
                }
              },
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

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('dd MMM yyyy').format(date);
    } catch (_) {
      return dateStr;
    }
  }

  Color _eventColor(String type) {
    switch (type.toLowerCase()) {
      case 'service':
        return AppTheme.info;
      case 'insurance':
        return AppTheme.success;
      case 'pucc':
        return AppTheme.warning;
      case 'fitness':
        return AppTheme.accentTeal;
      default:
        return AppTheme.highlightGold;
    }
  }

  IconData _eventIcon(String type) {
    switch (type.toLowerCase()) {
      case 'service':
        return Icons.build_rounded;
      case 'insurance':
        return Icons.shield_rounded;
      case 'pucc':
        return Icons.eco_rounded;
      case 'fitness':
        return Icons.fitness_center_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  void _showAddEventDialog({Map<String, dynamic>? existingEvent}) {
    final isEditing = existingEvent != null;
    final typeController = TextEditingController(
      text: existingEvent?['event_type']?.toString() ?? '',
    );
    final descController = TextEditingController(
      text: existingEvent?['description']?.toString() ?? '',
    );
    final vehicleController = TextEditingController(
      text: existingEvent?['vehicle_number']?.toString() ?? '',
    );
    final dateController = TextEditingController(
      text: existingEvent?['event_date']?.toString() ?? '',
    );
    final nextDueController = TextEditingController(
      text: existingEvent?['next_due_date']?.toString() ?? '',
    );
    final costController = TextEditingController(
      text: existingEvent?['cost']?.toString() ?? '',
    );

    String selectedType = existingEvent?['event_type']?.toString() ?? _filters[1];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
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
                      isEditing ? 'Edit Event' : 'Add Vehicle Event',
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
                      // Event Type Selector
                      Text(
                        'Event Type',
                        style: AppTheme.labelMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _filters.skip(1).map((type) {
                          final color = _eventColor(type);
                          final isSelected = selectedType == type;
                          return GestureDetector(
                            onTap: () => setState(() => selectedType = type),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                gradient: isSelected
                                    ? LinearGradient(
                                        colors: [
                                          color,
                                          color.withValues(alpha: 0.7),
                                        ],
                                      )
                                    : null,
                                color: isSelected ? null : AppTheme.surfaceVariant,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isSelected
                                      ? color
                                      : AppTheme.glassBorder,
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
                                    _eventIcon(type),
                                    color: isSelected
                                        ? Colors.white
                                        : color,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    type,
                                    style: AppTheme.labelMedium.copyWith(
                                      color: isSelected
                                          ? Colors.white
                                          : color,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),

                      // Description
                      PremiumTextField(
                        controller: descController,
                        label: 'Description',
                        hint: 'Enter event details...',
                        prefixIcon: Icons.description_rounded,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      // Vehicle Number
                      PremiumTextField(
                        controller: vehicleController,
                        label: 'Vehicle Number',
                        hint: 'e.g., MH 12 AB 1234',
                        prefixIcon: Icons.directions_car_rounded,
                      ),
                      const SizedBox(height: 16),

                      // Event Date
                      PremiumTextField(
                        controller: dateController,
                        label: 'Event Date',
                        hint: 'YYYY-MM-DD',
                        prefixIcon: Icons.calendar_today_rounded,
                        readOnly: true,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            dateController.text =
                                DateFormat('yyyy-MM-dd').format(picked);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Next Due Date
                      PremiumTextField(
                        controller: nextDueController,
                        label: 'Next Due Date (Optional)',
                        hint: 'YYYY-MM-DD',
                        prefixIcon: Icons.event_busy_rounded,
                        readOnly: true,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now().add(const Duration(days: 30)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            nextDueController.text =
                                DateFormat('yyyy-MM-dd').format(picked);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      // Cost
                      PremiumTextField(
                        controller: costController,
                        label: 'Cost (Optional)',
                        hint: '₹0',
                        prefixIcon: Icons.currency_rupee_rounded,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 32),

                      // Save Button
                      PremiumButtons.primary(
                        label: isEditing ? 'Update Event' : 'Add Event',
                        icon: isEditing ? Icons.save_rounded : Icons.add_rounded,
                        isFullWidth: true,
                        onPressed: () async {
                          final eventData = {
                            'event_type': selectedType,
                            'description': descController.text.trim(),
                            'vehicle_number': vehicleController.text.trim(),
                            'event_date': dateController.text.trim(),
                            'next_due_date':
                                nextDueController.text.trim().isEmpty
                                    ? null
                                    : nextDueController.text.trim(),
                            'cost': costController.text.trim().isEmpty
                                ? null
                                : double.tryParse(costController.text.trim()),
                          };

                          if (isEditing) {
                            await widget.firebaseService.updateEvent(
                              existingEvent['id'] as String,
                              eventData,
                            );
                          } else {
                            await widget.firebaseService.addEvent(eventData);
                          }

                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isEditing
                                      ? 'Event updated successfully'
                                      : 'Event added successfully',
                                  style: AppTheme.bodyMedium.copyWith(
                                      color: Colors.white),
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

  void _confirmDelete(String eventId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Event', style: AppTheme.titleLarge),
        content: Text(
          'Are you sure you want to delete this event? This action cannot be undone.',
          style: AppTheme.bodyMedium,
        ),
        actions: [
          PremiumButtons.outlined(
            label: 'Cancel',
            onPressed: () => Navigator.pop(context),
            borderColor: AppTheme.glassBorder,
          ),
          PremiumButtons.destructive(
            label: 'Delete',
            onPressed: () async {
              await widget.firebaseService.deleteEvent(eventId);
              if (mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Event deleted successfully',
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