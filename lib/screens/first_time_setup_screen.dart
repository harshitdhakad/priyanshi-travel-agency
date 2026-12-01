import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firebase_service.dart';
import '../services/app_theme.dart';

class FirstTimeSetupScreen extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;
  final VoidCallback onSetupComplete;

  const FirstTimeSetupScreen({
    super.key,
    required this.authService,
    required this.firebaseService,
    required this.onSetupComplete,
  });

  @override
  State<FirstTimeSetupScreen> createState() => _FirstTimeSetupScreenState();
}

class _FirstTimeSetupScreenState extends State<FirstTimeSetupScreen>
    with TickerProviderStateMixin {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  bool _obscurePass = true;
  bool _isLoading = false;
  String? _error;
  bool _setupExists = false;

  late AnimationController _logoController;
  late AnimationController _formController;
  late Animation<double> _logoAnimation;
  late Animation<double> _formAnimation;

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

    _logoAnimation = CurvedAnimation(
      parent: _logoController,
      curve: Curves.easeOutCubic,
    );
    _formAnimation = CurvedAnimation(
      parent: _formController,
      curve: Curves.easeOutCubic,
    );

    _logoController.forward();
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) _formController.forward();
    });

    _checkIfSetupExists();
  }

  Future<void> _checkIfSetupExists() async {
    try {
      final directors = await widget.firebaseService.getProfilesRaw('director');
      if (mounted) {
        setState(() => _setupExists = directors.isNotEmpty);
      }
    } catch (_) {
      if (mounted) setState(() => _setupExists = false);
    }
  }

  @override
  void dispose() {
    _logoController.dispose();
    _formController.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _createDirector() async {
    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      setState(() => _error = 'Passwords do not match');
      return;
    }
    if (_passwordCtrl.text.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters');
      return;
    }
    if (_usernameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _nameCtrl.text.trim().isEmpty) {
      setState(() => _error = 'Please fill all required fields');
      return;
    }

    HapticFeedback.lightImpact();
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await widget.firebaseService.register(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        role: UserRole.director,
        name: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        address: _addressCtrl.text.trim().isEmpty ? null : _addressCtrl.text.trim(),
      );

      if (mounted) {
        widget.onSetupComplete();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _error = e.toString().replaceFirst('Exception: ', '');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_setupExists) {
      return const SizedBox.shrink();
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.heroGradient),
        child: Stack(
          children: [
            // Background glow
            Positioned(
              top: -100,
              right: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.accentTeal.withValues(alpha: 0.15),
                      AppTheme.accentTeal.withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -150,
              left: -150,
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.highlightGold.withValues(alpha: 0.1),
                      AppTheme.highlightGold.withValues(alpha: 0.03),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),

            // Content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Logo
                      ScaleTransition(
                        scale: Tween<double>(begin: 0.5, end: 1.0).animate(
                          CurvedAnimation(
                              parent: _logoController, curve: Curves.elasticOut),
                        ),
                        child: FadeTransition(
                          opacity: _logoAnimation,
                          child: Container(
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  AppTheme.accentTeal.withValues(alpha: 0.2),
                                  AppTheme.primaryNavy.withValues(alpha: 0.3),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.accentTeal.withValues(alpha: 0.3),
                                  blurRadius: 40,
                                  spreadRadius: 8,
                                ),
                              ],
                              border: Border.all(
                                color: AppTheme.glassBorder,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.admin_panel_settings_rounded,
                              size: 72,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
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
                                'First Time Setup',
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
                                'Create Director Account',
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
                                  'Priyanshi Travel Agency v2.0.0',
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

                      // Form
                      FadeTransition(
                        opacity: _formAnimation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.4),
                            end: Offset.zero,
                          ).animate(_formAnimation),
                          child: _buildSetupForm(),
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

  Widget _buildSetupForm() {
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
          // Info banner
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentTeal.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppTheme.accentTeal.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentTeal.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.info_outline_rounded,
                    color: AppTheme.accentTeal,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No director account exists. Create the first administrator account.',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Name
          _buildField(
            controller: _nameCtrl,
            label: 'Full Name',
            icon: Icons.person_outline_rounded,
            hint: 'Enter your full name',
          ),
          const SizedBox(height: 20),

          // Username
          _buildField(
            controller: _usernameCtrl,
            label: 'Username',
            icon: Icons.badge_outlined,
            hint: 'Choose a username (e.g., admin)',
          ),
          const SizedBox(height: 20),

          // Email
          _buildField(
            controller: _emailCtrl,
            label: 'Email',
            icon: Icons.email_outlined,
            hint: 'admin@priyanshi.com',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 20),

          // Phone
          _buildField(
            controller: _phoneCtrl,
            label: 'Phone (Optional)',
            icon: Icons.phone_outlined,
            hint: '+91-XXXXXXXXXX',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 20),

          // Address
          _buildField(
            controller: _addressCtrl,
            label: 'Address (Optional)',
            icon: Icons.location_on_outlined,
            hint: 'Office address',
          ),
          const SizedBox(height: 20),

          // Password
          _buildField(
            controller: _passwordCtrl,
            label: 'Password',
            icon: Icons.lock_outline_rounded,
            hint: 'Minimum 6 characters',
            obscure: true,
          ),
          const SizedBox(height: 20),

          // Confirm Password
          _buildField(
            controller: _confirmPasswordCtrl,
            label: 'Confirm Password',
            icon: Icons.lock_outline_rounded,
            hint: 'Re-enter password',
            obscure: true,
          ),
          const SizedBox(height: 16),

          // Error
          if (_error != null) _buildErrorMessage(),
          if (_error != null) const SizedBox(height: 20),

          // Create button
          _isLoading
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        const CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(AppTheme.accentTeal),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Creating Director Account...',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : AppTheme.glowingButton(
                  onPressed: _createDirector,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  borderRadius: 18,
                  shadows: [
                    BoxShadow(
                      color: AppTheme.accentTeal.withValues(alpha: 0.4),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                    BoxShadow(
                      color: AppTheme.accentTeal.withValues(alpha: 0.2),
                      blurRadius: 60,
                      spreadRadius: 12,
                    ),
                  ],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.admin_panel_settings_rounded, size: 22),
                      const SizedBox(width: 10),
                      Text(
                        'CREATE DIRECTOR ACCOUNT',
                        style: AppTheme.titleMedium.copyWith(
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    bool obscure = false,
    TextInputType? keyboardType,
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
            keyboardType: keyboardType,
            style: AppTheme.bodyLarge.copyWith(color: AppTheme.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTheme.bodyMedium.copyWith(color: AppTheme.textHint),
              prefixIcon: Icon(icon, color: AppTheme.textMuted, size: 22),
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
}