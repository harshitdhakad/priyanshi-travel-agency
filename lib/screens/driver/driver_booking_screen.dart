import 'dart:io';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import '../../services/auth_service.dart';
import '../../services/firebase_service.dart';
import '../../services/app_theme.dart';
import '../../services/pdf_save_helper.dart';
import '../../widgets/premium_components.dart';
import '../../widgets/premium_app_bar.dart';
import 'package:intl/intl.dart';

class DriverBookingScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final String? driverId;
  const DriverBookingScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    this.driverId,
  });

  @override
  State<DriverBookingScreen> createState() => _DriverBookingScreenState();
}

class _DriverBookingScreenState extends State<DriverBookingScreen>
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
            title: 'My Bookings',
            subtitle: 'Assigned trips & details',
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
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.info.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.book_online_rounded, color: AppTheme.info, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                'Booking Assignments',
                style: AppTheme.titleLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.primaryNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Booking list with live stream
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: widget.firebaseService.bookingTripsStream(),
            builder: (context, snap) {
              var trips = snap.data ?? [];
              if (widget.driverId != null) {
                trips = trips
                    .where(
                      (t) =>
                          t['driver_id'] == widget.driverId ||
                          t['vehicle_id'] == widget.driverId,
                    )
                    .toList();
              }
              // Sort by trip_date descending
              trips.sort((a, b) => (b['trip_date'] ?? '').compareTo(a['trip_date'] ?? ''));

              if (trips.isEmpty) {
                return PremiumEmptyState(
                  icon: Icons.bookmark_outline_rounded,
                  title: 'No bookings assigned',
                  message: 'Your assigned booking trips will appear here',
                );
              }
              return Column(
                children: trips.asMap().entries.map((entry) {
                  final index = entry.key;
                  final t = entry.value;
                  return _buildBookingCard(t, index);
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(Map<String, dynamic> t, int index) {
    final paymentStatus = t['payment_status']?.toString() ?? 'pending';
    final statusColor = paymentStatus == 'paid' ? AppTheme.success : AppTheme.warning;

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
                      child: Icon(
                        Icons.bookmark_rounded,
                        color: statusColor,
                        size: 18,
                      ),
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
                          _formatDate(t['trip_date']?.toString() ?? ''),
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

            // Trip details
            Row(
              children: [
                Expanded(
                  child: _bookingDetail(
                    Icons.flag_rounded,
                    'Destination',
                    t['destination']?.toString() ?? 'Not filled yet',
                    AppTheme.info,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _bookingDetail(
                    Icons.currency_rupee_rounded,
                    'Amount',
                    '₹${t['amount'] ?? 0}',
                    AppTheme.success,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: PremiumButtons.outlined(
                    label: 'Fill Details',
                    icon: Icons.edit_rounded,
                    isFullWidth: true,
                    onPressed: () => _showFillDetails(t),
                    borderColor: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PremiumButtons.primary(
                    label: 'Generate PDF',
                    icon: Icons.picture_as_pdf_rounded,
                    isFullWidth: true,
                    onPressed: () => _generateBookingPdf(t),
                  ),
                ),
              ],
            ),
          ],
        ),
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

  Future<void> _showFillDetails(Map<String, dynamic> trip) async {
    final destCtrl = TextEditingController(text: trip['destination']?.toString() ?? '');
    final amtCtrl = TextEditingController(text: (trip['amount'] ?? 0).toString());
    String payStatus = trip['payment_status']?.toString() ?? 'pending';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        maxChildSize: 0.9,
        minChildSize: 0.4,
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
                      'Fill Booking Details',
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
                    children: [
                      PremiumTextField(
                        controller: destCtrl,
                        label: 'Destination / Route',
                        prefixIcon: Icons.flag_rounded,
                      ),
                      const SizedBox(height: 16),

                      PremiumTextField(
                        controller: amtCtrl,
                        label: 'Amount (₹)',
                        prefixIcon: Icons.currency_rupee_rounded,
                        keyboardType: TextInputType.number,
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
                        onChanged: (v) => setState(() => payStatus = v),
                      ),
                      const SizedBox(height: 32),

                      PremiumButtons.primary(
                        label: 'Save Changes',
                        icon: Icons.save_rounded,
                        isFullWidth: true,
                        onPressed: () async {
                          await widget.firebaseService.updateBookingTrip(trip['id'] as String, {
                            'destination': destCtrl.text.trim(),
                            'amount': double.tryParse(amtCtrl.text.trim()) ?? 0,
                            'payment_status': payStatus,
                          });
                          if (mounted) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Booking updated successfully',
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

  Future<void> _generateBookingPdf(Map<String, dynamic> trip) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Header(level: 0, text: 'Booking Trip Receipt'),
            pw.Paragraph(
              text: 'Date: ${DateFormat('dd MMM yyyy').format(DateTime.now())}',
            ),
            pw.SizedBox(height: 10),
            pw.Text(
              'Customer: ${trip['customer_name'] ?? ''}',
              style: pw.TextStyle(fontSize: 14),
            ),
            pw.Text(
              'Destination: ${trip['destination'] ?? 'N/A'}',
              style: pw.TextStyle(fontSize: 14),
            ),
            pw.Text(
              'Amount: ₹${trip['amount'] ?? 0}',
              style: pw.TextStyle(fontSize: 14),
            ),
            pw.Text(
              'Payment: ${trip['payment_status']?.toUpperCase() ?? 'PENDING'}',
              style: pw.TextStyle(fontSize: 14),
            ),
            pw.Text(
              'Trip Date: ${trip['trip_date'] ?? ''}',
              style: pw.TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
    );
    final bytes = await pdf.save();
    final safeName = (trip['customer_name'] ?? 'trip').toString().replaceAll(
      RegExp(r'[^a-zA-Z0-9._\- ]'),
      '_',
    );
    await PdfSaveHelper.saveOrSharePdf(
      context: context,
      pdfBytes: bytes,
      suggestedFileName: 'booking_$safeName.pdf',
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
}