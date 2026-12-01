import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';
import '../services/app_theme.dart';

class LoginScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  const LoginScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  UserRole _selectedRole = UserRole.director;
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _isLoading = false;
  String? _error;

  late AnimationController _logoController;
  late AnimationController _formController;
  late AnimationController _glowController;
  late Animation<double> _logoAnimation;
  late Animation<double> _formAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();

    _logoController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _formController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _glowController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _logoAnimation = CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOutCubic,
    );
    _formAnimation = CurvedAnimation(
      parent: _formController,
      curve: Curves.easeOutCubic,
    );
    _glowAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );

    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _formController.forward();
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _formController.dispose();
    _glowController.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    HapticFeedback.lightImpact();
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final roleStr = _selectedRole.name;
    final profile = await widget.firebaseService.login(
      _usernameCtrl.text.trim(),
      _passwordCtrl.text,
      roleStr,
    );

    if (profile != null) {
      widget.authService.loginFromProfile(profile, _selectedRole);
    } else {
      HapticFeedback.heavyImpact();
      setState(() {
        _isLoading = false;
        _error = 'Invalid credentials or wrong role selected';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.heroGradient,
        ),
        child: Stack(
          children: [
            // Animated background elements
            _buildBackgroundElements(),

            // Main content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo with animation
                      _buildAnimatedLogo(),
                      const SizedBox(height: 24),

                      // Title
                      FadeTransition(
                        opacity: _logoAnimation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.3),
                            end: Offset.zero,
                          ).animate(_logoAnimation),
                          child: Column(
                            children: [
                              Text(
                                'Priyanshi',
                                style: AppTheme.displayLarge.copyWith(
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.5,
                                  background: Paint()
                                    ..shader = AppTheme.goldGradient.createShader(
                                      const Rect.fromLTWH(0, 0, 300, 70),
                                    ),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Travel Agency',
                                style: AppTheme.headlineMedium.copyWith(
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppTheme.accentGradient,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Premium Fleet Management',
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
                      ),

                      const SizedBox(height: 48),

                      // Form with animation
                      FadeTransition(
                        opacity: _formAnimation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(_formAnimation),
                          child: _buildLoginForm(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBackgroundElements() {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Stack(
          children: [
            // Top glow
            Positioned(
              top: -100,
              right: -100,
              child: Transform.scale(
                scale: 0.8 + (_glowAnimation.value * 0.2),
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.accentTeal.withValues(alpha: 0.15 * _glowAnimation.value),
                        AppTheme.accentTeal.withValues(alpha: 0.05 * _glowAnimation.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom glow
            Positioned(
              bottom: -150,
              left: -150,
              child: Transform.scale(
                scale: 0.7 + (_glowAnimation.value * 0.3),
                child: Container(
                  width: 400,
                  height: 400,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppTheme.highlightGold.withValues(alpha: 0.1 * _glowAnimation.value),
                        AppTheme.highlightGold.withValues(alpha: 0.03 * _glowAnimation.value),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Subtle grid pattern
            Positioned.fill(
              child: CustomPaint(
                painter: _GridPainter(opacity: 0.03),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAnimatedLogo() {
    return ScaleTransition(
      scale: Tween<double>(begin: 0.5, end: 1.0).animate(
        CurvedAnimation(parent: _logoController, curve: Curves.elasticOut),
      ),
      child: FadeTransition(
        opacity: _logoAnimation,
        child: AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentTeal.withValues(alpha: 0.2 * _glowAnimation.value),
                    AppTheme.primaryNavy.withValues(alpha: 0.3),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentTeal.withValues(alpha: 0.3 * _glowAnimation.value),
                    blurRadius: 40,
                    spreadRadius: 8,
                  ),
                  BoxShadow(
                    color: AppTheme.accentTeal.withValues(alpha: 0.15 * _glowAnimation.value),
                    blurRadius: 80,
                    spreadRadius: 20,
                  ),
                ],
                border: Border.all(
                  color: AppTheme.glassBorder,
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.directions_car_filled_rounded,
                size: 72,
                color: Colors.white,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLoginForm() {
    return AppTheme.glassCard(
      padding: const EdgeInsets.all(32),
      borderRadius: 28,
      blur: 30,
      borderColor: AppTheme.glassBorder.withValues(alpha: 0.5),
      shadows: [
        BoxShadow(
          color: AppTheme.primaryNavy.withValues(alpha: 0.5),
          blurRadius: 40,
          offset: const Offset(0, 20),
        ),
        BoxShadow(
          color: AppTheme.accentTeal.withValues(alpha: 0.08),
          blurRadius: 60,
          offset: const Offset(0, 30),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Role selector
          _buildRoleSelector(),
          const SizedBox(height: 28),

          // Username field
          _buildPremiumTextField(
            controller: _usernameCtrl,
            label: 'Username',
            icon: Icons.person_outline_rounded,
            hint: 'Enter your username',
          ),
          const SizedBox(height: 20),

          // Password field
          _buildPremiumTextField(
            controller: _passwordCtrl,
            label: 'Password',
            icon: Icons.lock_outline_rounded,
            hint: 'Enter your password',
            obscure: true,
          ),
          const SizedBox(height: 16),

          // Error message
          if (_error != null) _buildErrorMessage(),
          if (_error != null) const SizedBox(height: 20),

          // Login button
          _buildLoginButton(),
          const SizedBox(height: 28),

          // Footer hint
          _buildFooterHint(),
        ],
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sign in as',
          style: AppTheme.labelMedium.copyWith(
            color: AppTheme.textMuted,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.divider, width: 1),
          ),
          child: Row(
            children: UserRole.values.map((role) {
              final isSelected = _selectedRole == role;
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedRole = role);
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          gradient: isSelected ? AppTheme.accentGradient : null,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: AppTheme.accentTeal.withValues(alpha: 0.3),
                                    blurRadius: 20,
                                    offset: const Offset(0, 4),
                                  ),
                                ]
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              role == UserRole.director
                                  ? Icons.business_center_rounded
                                  : role == UserRole.driver
                                      ? Icons.directions_car_rounded
                                      : Icons.badge_rounded,
                              size: 20,
                              color: isSelected
                                  ? AppTheme.primaryNavy
                                  : AppTheme.textMuted,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _getRoleDisplayName(role),
                              style: AppTheme.labelMedium.copyWith(
                                color: isSelected
                                    ? AppTheme.primaryNavy
                                    : AppTheme.textSecondary,
                                fontWeight:
                                    isSelected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  String _getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.director:
        return 'Director';
      case UserRole.driver:
        return 'Driver';
      case UserRole.staff:
        return 'Staff';
    }
  }

  Widget _buildPremiumTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    bool obscure = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.textSecondary,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 10),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryNavy.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure ? _obscurePass : false,
            style: AppTheme.bodyLarge.copyWith(color: AppTheme.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
              prefixIcon: Icon(
                icon,
                color: AppTheme.textMuted,
                size: 22,
              ),
              suffixIcon: obscure
                  ? IconButton(
                      icon: Icon(
                        _obscurePass
                            ? Icons.visibility_off_rounded
                            : Icons.visibility_rounded,
                        color: AppTheme.textMuted,
                        size: 22,
                      ),
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        setState(() => _obscurePass = !_obscurePass);
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppTheme.surfaceElevated,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: AppTheme.divider,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppTheme.accentTeal,
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppTheme.error,
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: AppTheme.error,
                  width: 2,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorMessage() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.error.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppTheme.error.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              color: AppTheme.error,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _error!,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.error,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return AppTheme.glowingButton(
          onPressed: _isLoading ? () {} : _login,
          padding: const EdgeInsets.symmetric(vertical: 20),
          borderRadius: 18,
          shadows: [
            BoxShadow(
              color: AppTheme.accentTeal.withValues(alpha: 0.4 * _glowAnimation.value),
              blurRadius: 30,
              spreadRadius: 4,
            ),
            BoxShadow(
              color: AppTheme.accentTeal.withValues(alpha: 0.2 * _glowAnimation.value),
              blurRadius: 60,
              spreadRadius: 12,
            ),
          ],
          child: _isLoading
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryNavy),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Text(
                      'Signing in...',
                      style: AppTheme.titleMedium.copyWith(
                        color: AppTheme.primaryNavy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.login_rounded,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'SIGN IN',
                      style: AppTheme.titleMedium.copyWith(
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildFooterHint() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppTheme.surfaceElevated.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppTheme.divider.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: AppTheme.textMuted,
              ),
              const SizedBox(width: 8),
              Text(
                'Contact Director for credentials',
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Version info
        Text(
          'v2.0.0 • Premium Fleet Management',
          style: AppTheme.labelSmall.copyWith(
            color: AppTheme.textHint,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _GridPainter extends CustomPainter {
  final double opacity;
  _GridPainter({required this.opacity});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    const spacing = 40.0;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        paint,
      );
    }
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}