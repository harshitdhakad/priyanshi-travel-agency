import 'package:flutter/material.dart';
import '../../services/app_theme.dart';
import '../../services/localization_service.dart';
import '../../widgets/premium_app_bar.dart';

class DriverAboutScreen extends StatefulWidget {
  const DriverAboutScreen({super.key});

  @override
  State<DriverAboutScreen> createState() => _DriverAboutScreenState();
}

class _DriverAboutScreenState extends State<DriverAboutScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;

  final AppLocalizations _loc = AppLocalizations();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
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
            title: 'About Us',
            subtitle: 'Priyanshi Travel Agency',
            gradient: AppTheme.driverGradient,
            expandedHeight: 120,
          ),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeController,
              child: SlideTransition(
                position:
                    Tween<Offset>(
                      begin: const Offset(0, 0.1),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: _fadeController,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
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
          // Agency header card
          _buildAgencyHeader(),
          const SizedBox(height: 28),

          // About Us section
          _buildSection(_loc.t('about_us'), Icons.info_outline_rounded, AppTheme.info, [
            _loc.locale == 'hi'
                ? 'प्रियांशी ट्रैवल एजेंसी राजस्थान, भारत में स्थित एक प्रीमियम ट्रैवल सर्विस प्रदाता है। '
                      'हम प्रोफेशनल ड्राइवर्स और अच्छी तरह से रखरखाव किए गए वाहनों के साथ अंतर-शहर और शहर के भीतर कैब सेवाएं प्रदान करते हैं। '
                      'हमारा बेड़ा जयपुर, उदयपुर, जोधपुर, पुष्कर और अन्य प्रमुख पर्यटन स्थलों सहित राजस्थान के सभी प्रमुख पर्यटन स्थलों को कवर करता है।\n\n'
                      'हम समय की पाबंदी, सुरक्षा और ग्राहक संतुष्टि पर गर्व करते हैं। हमारे ड्राइवर प्रशिक्षित पेशेवर हैं '
                      'जो हर यात्री के लिए आरामदायक और सुरक्षित यात्रा सुनिश्चित करते हैं।'
                : 'Priyanshi Travel Agency is a premium travel service provider based in Rajasthan, India. '
                      'We offer inter-city and intra-city cab services with professional drivers and well-maintained vehicles. '
                      'Our fleet covers major tourist destinations across Rajasthan including Jaipur, Udaipur, Jodhpur, Pushkar, and more.\n\n'
                      'We pride ourselves on punctuality, safety, and customer satisfaction. Our drivers are trained professionals '
                      'who ensure a comfortable and safe journey for every passenger.',
          ]),
          const SizedBox(height: 24),

          // Leadership Card
          _buildPersonCard(
            title: _loc.locale == 'hi' ? 'निर्देशक' : 'Leadership',
            name: 'Mr. Rajesh Kumar Dhakad',
            role: _loc.locale == 'hi'
                ? 'संस्थापक एवं निर्देशक'
                : 'Founder & Director',
            bio: _loc.locale == 'hi'
                ? 'श्री राजेश कुमार ढाकड़, प्रियांशी ट्रैवल एजेंसी के दूरदर्शी नेता और संस्थापक हैं। '
                      'यात्रा उद्योग में दशकों के अनुभव के साथ, उन्होंने एजेंसी को राजस्थान के सबसे विश्वसनीय ट्रैवल सर्विस प्रदाताओं में से एक के रूप में विकसित किया है। '
                      'ग्राहक संतुष्टि और गुणवत्तापूर्ण सेवा के प्रति उनकी प्रतिबद्धता ही एजेंसी की सफलता की आधारशिला है।'
                : 'Mr. Rajesh Kumar Dhakad is the visionary leader and founder of Priyanshi Travel Agency. '
                      'With decades of experience in the travel industry, he has built the agency into one of the most trusted travel service providers in Rajasthan. '
                      'His commitment to customer satisfaction and quality service has been the cornerstone of the agency\'s success. '
                      'Under his leadership, the fleet has grown to serve thousands of satisfied customers across the state.',
            icon: Icons.business_center_rounded,
            gradient: AppTheme.primaryGradient,
            color: AppTheme.primary,
          ),
          const SizedBox(height: 20),

          // Developer Card
          _buildPersonCard(
            title: _loc.locale == 'hi' ? 'डेवलपर' : 'Development',
            name: 'Harshit Dhakad',
            role: _loc.locale == 'hi'
                ? 'फुल-स्टैक मोबाइल ऐप डेवलपर'
                : 'Full-Stack Mobile App Developer',
            bio: _loc.locale == 'hi'
                ? 'हर्षित ढाकड़ एक कुशल फुल-स्टैक मोबाइल एप्लिकेशन डेवलपर हैं जिन्होंने इस ऐप को बनाया है। '
                      'Flutter, Dart और Supabase जैसे आधुनिक तकनीकों में विशेषज्ञता के साथ, उन्होंने प्रियांशी ट्रैवल एजेंसी के लिए एक सहज और शक्तिशाली प्रबंधन प्रणाली विकसित की है। '
                      'एक सहज यूज़र इंटरफ़ेस और मज़बूत बैकएंड बनाने पर उनका ध्यान एप्लीकेशन की विश्वसनीयता और प्रदर्शन सुनिश्चित करता है।'
                : 'Harshit Dhakad is a skilled full-stack mobile application developer who crafted this application from the ground up. '
                      'With expertise in modern technologies like Flutter, Dart, and Supabase, he has developed a seamless and powerful management system for Priyanshi Travel Agency. '
                      'His focus on creating an intuitive user interface combined with a robust backend ensures the application\'s reliability and performance. '
                      'He is passionate about building technology solutions that simplify business operations.',
            icon: Icons.code_rounded,
            gradient: LinearGradient(
              colors: [AppTheme.accent, const Color(0xFF6D28D9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            color: AppTheme.accent,
          ),
          const SizedBox(height: 28),

          // Our Services
          _buildSection(
            _loc.t('our_services'),
            Icons.miscellaneous_services_rounded,
            AppTheme.success,
            [],
          ),
          const SizedBox(height: 16),
          _serviceItem(
            Icons.airport_shuttle_rounded,
            _loc.locale == 'hi' ? 'एयरपोर्ट ट्रांसफर' : 'Airport Transfers',
            _loc.locale == 'hi'
                ? 'सभी प्रमुख हवाई अड्डों तक पिकअप और ड्रॉप'
                : 'Pickup and drop to all major airports',
          ),
          _serviceItem(
            Icons.hotel_rounded,
            _loc.locale == 'hi' ? 'होटल ट्रांसफर' : 'Hotel Transfers',
            _loc.locale == 'hi'
                ? 'होटलों तक आरामदायक सवारी'
                : 'Comfortable rides to and from hotels',
          ),
          _serviceItem(
            Icons.map_rounded,
            _loc.locale == 'hi' ? 'सिटी टूर' : 'City Tours',
            _loc.locale == 'hi'
                ? 'राजस्थान के विरासत शहरों की गाइडेड टूर'
                : 'Guided tours of Rajasthan\'s heritage cities',
          ),
          _serviceItem(
            Icons.directions_car_rounded,
            _loc.locale == 'hi' ? 'आउटस्टेशन कैब' : 'Outstation Cabs',
            _loc.locale == 'hi'
                ? 'अनुभवी ड्राइवर्स के साथ लंबी दूरी की यात्रा'
                : 'Long-distance travel with experienced drivers',
          ),
          _serviceItem(
            Icons.calendar_month_rounded,
            _loc.locale == 'hi' ? 'मासिक किराया' : 'Monthly Rentals',
            _loc.locale == 'hi'
                ? 'मासिक आधार पर ड्राइवर के साथ वाहन'
                : 'Vehicle with driver on monthly basis',
          ),
          const SizedBox(height: 28),

          // Contact info
          _buildSection(
            _loc.t('contact'),
            Icons.contact_mail_rounded,
            AppTheme.warning,
            [],
          ),
          const SizedBox(height: 16),
          _buildContactCard(),
          const SizedBox(height: 24),

          // Version
          Text(
            _loc.t('version'),
            style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildAgencyHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: AppTheme.glassCard(
        padding: const EdgeInsets.all(28),
        borderRadius: 24,
        blur: 20,
        borderColor: Colors.white.withValues(alpha: 0.2),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.directions_car_filled_rounded,
                size: 56,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _loc.t('app_name'),
              style: AppTheme.headlineMedium.copyWith(
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _loc.t('premium_travel'),
              style: AppTheme.bodyLarge.copyWith(
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(
                _loc.t('splash_subtitle'),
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

  Widget _buildSection(
    String title,
    IconData icon,
    Color color,
    List<String> content,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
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
        if (content.isNotEmpty) ...[
          const SizedBox(height: 16),
          ...content.map(
            (c) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                c,
                style: AppTheme.bodyLarge.copyWith(
                  height: 1.7,
                  color: AppTheme.textSecondary,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPersonCard({
    required String title,
    required String name,
    required String role,
    required String bio,
    required IconData icon,
    required Gradient gradient,
    required Color color,
  }) {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 20,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: gradient,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 36),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.labelMedium.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  name,
                  style: AppTheme.titleMedium.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  role,
                  style: AppTheme.labelMedium.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  bio,
                  style: AppTheme.bodyMedium.copyWith(
                    height: 1.6,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceItem(IconData icon, String title, String desc) {
    return AppTheme.glassCard(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      blur: 15,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppTheme.primary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.titleSmall.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: AppTheme.bodySmall.copyWith(color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactCard() {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      blur: 20,
      child: Column(
        children: [
          _contactRow(
            Icons.location_on_rounded,
            'Plot 45, MI Road, Jaipur, Rajasthan 302001',
          ),
          const Divider(height: 24, color: AppTheme.glassBorder),
          _contactRow(Icons.phone_rounded, '+91 141 2345678'),
          const Divider(height: 24, color: AppTheme.glassBorder),
          _contactRow(Icons.email_rounded, 'info@priyanshitravel.com'),
          const Divider(height: 24, color: AppTheme.glassBorder),
          _contactRow(
            Icons.access_time_rounded,
            _loc.locale == 'hi'
                ? 'सोम-शनि: सुबह 8:00 - रात 8:00'
                : 'Mon-Sat: 8:00 AM - 8:00 PM',
          ),
        ],
      ),
    );
  }

  Widget _contactRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: AppTheme.bodyMedium.copyWith(color: AppTheme.textSecondary),
          ),
        ),
      ],
    );
  }
}
