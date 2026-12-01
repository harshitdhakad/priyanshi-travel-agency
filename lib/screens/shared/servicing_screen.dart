import 'package:flutter/material.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/government_pdf_service.dart';
import '../../services/pdf_save_helper.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class ServicingScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final bool isDriverView;
  final String? currentDriverId;
  const ServicingScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.isDriverView = false,
    this.currentDriverId,
  });

  @override
  State<ServicingScreen> createState() => _ServicingScreenState();
}

class _ServicingScreenState extends State<ServicingScreen>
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

  Future<void> _showAddServicing() async {
    final vehicles = await widget.firebaseService.getVehiclesRaw();
    if (!mounted) return;

    String? selVehicleId;
    final dateCtrl = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
    );
    final costCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final partsCtrl = TextEditingController();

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
                        'Add Servicing Record',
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
                    label: 'Select Vehicle *',
                    prefixIcon: Icons.directions_car_rounded,
                    readOnly: true,
                    controller: TextEditingController(
                      text: selVehicleId != null
                          ? vehicles.firstWhere((v) => v['id'] == selVehicleId)['car_name'] +
                              ' - ' +
                              vehicles.firstWhere((v) => v['id'] == selVehicleId)['number_plate']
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
                        setS(() => selVehicleId = match['id'] as String);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    controller: dateCtrl,
                    label: 'Servicing Date',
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

                  PremiumTextField(
                    controller: partsCtrl,
                    label: 'Parts Serviced (comma separated)',
                    hint: 'Oil, Brake, Tyre, Filter',
                    prefixIcon: Icons.build_rounded,
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    controller: costCtrl,
                    label: 'Cost (₹)',
                    prefixIcon: Icons.currency_rupee_rounded,
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  PremiumTextField(
                    controller: descCtrl,
                    label: 'Description (optional)',
                    prefixIcon: Icons.description_rounded,
                    maxLines: 2,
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
                          label: 'Save Record',
                          icon: Icons.save_rounded,
                          onPressed: () async {
                            if (selVehicleId == null) return;
                            final parts = partsCtrl.text
                                .split(',')
                                .map((s) => s.trim())
                                .where((s) => s.isNotEmpty)
                                .toList();
                            await widget.firebaseService.addServicing(
                              vehicleId: selVehicleId!,
                              vehicleNumber: vehicles.firstWhere((v) => v['id'] == selVehicleId)['number_plate'],
                              date: dateCtrl.text,
                              partsServiced: parts,
                              cost: double.tryParse(costCtrl.text.trim()) ?? 0,
                              description: descCtrl.text.trim(),
                            );
                            if (mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Servicing record added', style: AppTheme.bodyMedium.copyWith(color: Colors.white)),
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
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: AppTheme.elevatedShadows,
          ),
          child: Column(
            children: [
              Container(width: 40, height: 4, margin: const EdgeInsets.only(top: 12), decoration: BoxDecoration(color: AppTheme.glassBorder, borderRadius: BorderRadius.circular(2))),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: AppTheme.titleLarge.copyWith(fontWeight: FontWeight.w700, color: AppTheme.primaryNavy)),
                    IconButton(icon: Icon(Icons.close_rounded, color: AppTheme.textMuted), onPressed: () => Navigator.pop(context)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: options.length,
                  itemBuilder: (context, index) => ListTile(
                    title: Text(options[index], style: AppTheme.bodyMedium),
                    onTap: () => Navigator.pop(context, options[index]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          PremiumSliverAppBar(
            title: 'Vehicle Servicing',
            subtitle: 'Maintenance records & service history',
            authService: widget.authService,
            gradient: AppTheme.directorGradient,
            expandedHeight: 120,
            actions: [
              if (!widget.isDriverView)
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  child: PremiumButtons.primary(
                    label: 'Add Service',
                    icon: Icons.add_rounded,
                    isFullWidth: false,
                    onPressed: _showAddServicing,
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
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: widget.firebaseService.servicingStream(),
      builder: (context, snap) {
        final records = snap.data ?? [];

        // Group by vehicle
        final vehicleMap = <String, List<Map<String, dynamic>>>{};
        for (var r in records) {
          final vNum = r['vehicle_number'] ?? 'Unknown';
          vehicleMap.putIfAbsent(vNum, () => []).add(r);
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (vehicleMap.isEmpty)
                PremiumEmptyState(
                  icon: Icons.build_outlined,
                  title: 'No servicing records',
                  message: 'Add your first service record to track vehicle maintenance',
                  actionLabel: 'Add Service Record',
                  onAction: _showAddServicing,
                )
              else
                ...vehicleMap.entries.map((entry) {
                  final lastService = entry.value.first;
                  final lastDate = lastService['servicing_date'] ?? '';
                  int? daysAgo;
                  try {
                    daysAgo = DateTime.now().difference(DateTime.parse(lastDate)).inDays;
                  } catch (_) {}

                  return TweenAnimationBuilder<double>(
                    duration: const Duration(milliseconds: 400),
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
                    child: _buildVehicleServiceCard(entry.key, entry.value, daysAgo, lastDate),
                  );
                }).toList(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildVehicleServiceCard(String vehicleName, List<Map<String, dynamic>> services, int? daysAgo, String lastDate) {
    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(0),
      borderRadius: 20,
      blur: 15,
      child: ExpansionTile(
        tilePadding: const EdgeInsets.all(20),
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.warning.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(Icons.build_rounded, color: AppTheme.warning, size: 24),
        ),
        title: Text(
          vehicleName,
          style: AppTheme.titleMedium.copyWith(fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
        ),
        subtitle: Text(
          'Last service: $lastDate${daysAgo != null ? ' ($daysAgo days ago)' : ''} • ${services.length} record(s)',
          style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: daysAgo != null && daysAgo > 90
                ? AppTheme.error.withValues(alpha: 0.15)
                : AppTheme.success.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            daysAgo != null && daysAgo > 90 ? 'OVERDUE' : 'OK',
            style: AppTheme.labelSmall.copyWith(
              color: daysAgo != null && daysAgo > 90 ? AppTheme.error : AppTheme.success,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        children: [
          ...services.map((r) {
            final parts = r['parts_serviced'];
            final partsList = parts is List
                ? parts.map((p) => p.toString()).toList()
                : [];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(color: AppTheme.glassBorder, height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      r['servicing_date'] ?? '',
                      style: AppTheme.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      '₹${r['cost'] ?? 0}',
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.success,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                if (partsList.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: partsList.map((p) => PremiumChip(
                      label: p,
                      selectedColor: AppTheme.info,
                      icon: Icons.build_rounded,
                    )).toList(),
                  ),
                ],
                if (r['description'] != null && r['description'].toString().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    r['description'],
                    style: AppTheme.bodySmall.copyWith(color: AppTheme.textSecondary),
                  ),
                ],
              ],
            );
          }).toList(),
          const Divider(color: AppTheme.glassBorder, height: 24),
          SizedBox(
            width: double.infinity,
            child: PremiumButtons.outlined(
              label: 'Download PDF Report',
              icon: Icons.picture_as_pdf_rounded,
              isFullWidth: true,
              onPressed: () async {
                try {
                  final pdfBytes = await GovernmentPdfService.generateServicingPdf(
                    vehicleName: vehicleName.split(' - ').firstOrNull ?? vehicleName,
                    vehicleNumber: vehicleName,
                    agencyName: 'Priyanshi Travel Agency',
                    records: services,
                  );
                  final safeName = vehicleName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_');
                  await PdfSaveHelper.saveOrSharePdf(
                    context: context,
                    pdfBytes: pdfBytes,
                    suggestedFileName: 'servicing_$safeName.pdf',
                  );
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
              borderColor: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}