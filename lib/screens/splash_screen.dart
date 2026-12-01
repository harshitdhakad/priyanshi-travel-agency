import 'package:flutter/material.dart';
import '../services/app_theme.dart';

class AnimatedSplashScreen extends StatefulWidget {
  final VoidCallback onComplete;
  const AnimatedSplashScreen({super.key, required this.onComplete});

  @override
  State<AnimatedSplashScreen> createState() => _AnimatedSplashScreenState();
}

class _AnimatedSplashScreenState extends State<AnimatedSplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _glowController;
  late AnimationController _particleController;

  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _titleFade;
  late Animation<Offset> _titleSlide;
  late Animation<double> _subtitleFade;
  late Animation<Offset> _subtitleSlide;
  late Animation<double> _taglineFade;
  late Animation<double> _creditFade;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    _logoScale = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
      ),
    );
    _titleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.3, 0.6, curve: Curves.easeOut),
      ),
    );
    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _mainController,
            curve: const Interval(0.3, 0.7, curve: Curves.easeOutCubic),
          ),
        );
    _subtitleFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.5, 0.7, curve: Curves.easeOut),
      ),
    );
    _subtitleSlide = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _mainController,
            curve: const Interval(0.5, 0.8, curve: Curves.easeOutCubic),
          ),
        );
    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.6, 0.85, curve: Curves.easeOut),
      ),
    );
    _creditFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.8, 1.0, curve: Curves.easeOut),
      ),
    );

    _mainController.forward();

    Future.delayed(const Duration(milliseconds: 3500), () {
      if (mounted) widget.onComplete();
    });
  }

  @override
  void dispose() {
    _mainController.dispose();
    _glowController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: AppTheme.heroGradient,
        ),
        child: Stack(
          children: [
            // Animated background particles
            _buildParticles(),
            // Glow effects
            _buildGlows(),
            // Main content
            SafeArea(
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  // Logo with animations
                  _buildAnimatedLogo(),
                  const SizedBox(height: 28),
                  // Title
                  _buildTitle(),
                  const SizedBox(height: 10),
                  // Subtitle
                  _buildSubtitle(),
                  const SizedBox(height: 18),
                  // Tagline badge
                  _buildTagline(),
                  const Spacer(flex: 4),
                  // Credit
                  _buildCredit(),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _ParticlePainter(
            progress: _particleController.value,
          ),
        );
      },
    );
  }

  Widget _buildGlows() {
    return AnimatedBuilder(
      animation: _glowController,
      builder: (context, child) {
        return Stack(
          children: [
            // Top right glow
            Positioned(
              top: -80,
              right: -80,
              child: Transform.scale(
                scale: 0.8 + (_glowController.value * 0.3),
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.accentTeal.withValues(alpha: 0.15 * _glowController.value),
                        AppTheme.accentTeal.withValues(alpha: 0.05 * _glowController.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom left glow
            Positioned(
              bottom: -120,
              left: -120,
              child: Transform.scale(
                scale: 0.7 + (_glowController.value * 0.4),
                child: Container(
                  width: 350,
                  height: 350,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.highlightGold.withValues(alpha: 0.12 * _glowController.value),
                        AppTheme.highlightGold.withValues(alpha: 0.04 * _glowController.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Center subtle glow
            Center(
              child: Transform.scale(
                scale: 0.9 + (_glowController.value * 0.15),
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.accentTeal.withValues(alpha: 0.06 * _glowController.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedLogo() {
    return ScaleTransition(
      scale: _logoScale,
      child: FadeTransition(
        opacity: _logoFade,
        child: AnimatedBuilder(
          animation: _glowController,
          builder: (context, child) {
            return Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentTeal.withValues(alpha: 0.2 * _glowController.value),
                    AppTheme.primaryNavy.withValues(alpha: 0.3),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentTeal.withValues(alpha: 0.4 * _glowController.value),
                    blurRadius: 60,
                    spreadRadius: 12,
                  ),
                  BoxShadow(
                    color: AppTheme.accentTeal.withValues(alpha: 0.2 * _glowController.value),
                    blurRadius: 100,
                    spreadRadius: 24,
                  ),
                ],
                border: Border.all(
                  color: AppTheme.glassBorder.withValues(alpha: 0.5 * _glowController.value),
                  width: 2,
                ),
              ),
              child: const Icon(
                Icons.directions_car_filled_rounded,
                size: 80,
                color: Colors.white,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return FadeTransition(
      opacity: _titleFade,
      child: SlideTransition(
        position: _titleSlide,
        child: Column(
          children: [
            ShaderMask(
              shaderCallback: (bounds) => AppTheme.goldGradient.createShader(bounds),
              child: Text(
                'Priyanshi',
                style: AppTheme.displayLarge.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -1.5,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Travel Agency',
              style: AppTheme.headlineMedium.copyWith(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return FadeTransition(
      opacity: _subtitleFade,
      child: SlideTransition(
        position: _subtitleSlide,
        child: Text(
          'Premium Fleet Management Platform',
          style: AppTheme.bodyLarge.copyWith(
            color: AppTheme.textMuted,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w400,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildTagline() {
    return FadeTransition(
      opacity: _taglineFade,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
        decoration: BoxDecoration(
          gradient: AppTheme.accentGradient,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentTeal.withValues(alpha: 0.3),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.business_center_rounded,
              size: 16,
              color: AppTheme.primaryNavy,
            ),
            const SizedBox(width: 10),
            Text(
              'Director: Mr. Rajesh Kumar Dhakad',
              style: AppTheme.labelMedium.copyWith(
                color: AppTheme.primaryNavy,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCredit() {
    return FadeTransition(
      opacity: _creditFade,
      child: Column(
        children: [
          Container(
            width: 60,
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.divider.withValues(alpha: 0),
                  AppTheme.divider,
                  AppTheme.divider.withValues(alpha: 0),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.code_rounded,
                  size: 12,
                  color: AppTheme.primaryNavy,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Developed by Harshit Dhakad',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textMuted,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'v2.0.0 • Built with Flutter & Firebase',
            style: AppTheme.labelSmall.copyWith(
              color: AppTheme.textHint,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  _ParticlePainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    // Generate consistent particles based on progress
    for (int i = 0; i < 30; i++) {
      final seed = i * 137.5; // Golden angle for distribution
      final x = (size.width * 0.1) +
          (size.width * 0.8) * ((seed * 0.01) % 1.0);
      final baseY = (size.height * 0.1) +
          (size.height * 0.8) * ((seed * 0.017) % 1.0);

      // Animate vertically
      final y = (baseY - progress * size.height * 1.2) % (size.height * 1.2);
      final finalY = y - size.height * 0.1;

      // Size variation
      final particleSize = 1.5 + ((seed * 0.07) % 1.0) * 3;

      // Opacity variation
      final opacity = 0.05 + ((seed * 0.03) % 1.0) * 0.15;

      // Color variation
      final hue = (seed * 0.1) % 1.0;
      final isGold = hue < 0.3;

      paint.color = isGold
          ? AppTheme.highlightGold.withValues(alpha: opacity)
          : AppTheme.accentTeal.withValues(alpha: opacity);

      canvas.drawCircle(
        Offset(x, finalY),
        particleSize,
        paint,
      );
    }

    // Draw connecting lines for nearby particles (subtle network effect)
    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.3
      ..color = AppTheme.accentTeal.withValues(alpha: 0.02);

    // Just a few subtle lines
    for (int i = 0; i < 5; i++) {
      final startX = size.width * (0.1 + (i * 0.2));
      final startY = size.height * (0.2 + (progress * 0.5 + i * 0.1) % 1.0);
      final endX = startX + 40 * (1 - progress);
      final endY = startY + 20;

      canvas.drawLine(
        Offset(startX, startY),
        Offset(endX, endY),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _ParticlePainter && oldDelegate.progress != progress;
  }
}