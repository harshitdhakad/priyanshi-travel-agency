import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'services/auth_service.dart';
import 'services/firebase_service.dart';
import 'models/user_model.dart';
import 'services/app_theme.dart';
import 'services/localization_service.dart';
import 'screens/splash_screen.dart';
import 'screens/first_time_setup_screen.dart';
import 'screens/login_screen.dart';
import 'screens/director/director_dashboard.dart';
import 'screens/driver/driver_dashboard.dart';
import 'screens/staff/staff_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env.firebase');

  // Initialize Firebase
  final firebaseService = await FirebaseService.initialize();

  // Initialize AuthService with Firebase
  final authService = AuthService();
  authService.setFirebaseService(firebaseService);

  await AppLocalizations().loadLocale();
  runApp(MyApp(
    authService: authService,
    firebaseService: firebaseService,
  ));
}

class MyApp extends StatefulWidget {
  final AuthService authService;
  final FirebaseService firebaseService;

  const MyApp({
    super.key,
    required this.authService,
    required this.firebaseService,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  final AppLocalizations _loc = AppLocalizations();

  Timer? _reminderTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loc.addListener(() => setState(() {}));
    _initApp();
  }

  Future<void> _initApp() async {
    try {
      await widget.authService.restoreSession();
    } catch (_) {
      // Continue anyway
    }
    _startReminderTimer();
  }

  void _onSplashComplete() {
    // Mark splash complete
  }

  void _startReminderTimer() {
    _reminderTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      widget.firebaseService.checkExpiredAppointments();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // App resumed
    }
  }

  @override
  void dispose() {
    _reminderTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _loc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navKey,
      title: 'Priyanshi Travel Agency',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: _buildAppHome(),
      builder: (context, child) {
        return AnimatedBuilder(
          animation: _loc,
          builder: (context, _) {
            // For now, use LTR for all locales
            return child!;
          },
        );
      },
    );
  }

  Widget _buildAppHome() {
    return FutureBuilder<bool>(
      future: _checkDirectorExists(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final directorExists = snapshot.data ?? false;

        if (!directorExists) {
          return FirstTimeSetupScreen(
            authService: widget.authService,
            firebaseService: widget.firebaseService,
            onSetupComplete: () {
              setState(() {}); // Rebuild to show login
            },
          );
        }

        // Check if user is already logged in
        if (widget.authService.isLoggedIn) {
          return _buildRoleBasedHome();
        }

        return AnimatedSplashScreen(onComplete: _onSplashComplete);
      },
    );
  }

  Future<bool> _checkDirectorExists() async {
    try {
      final directors = await widget.firebaseService.getProfilesRaw('director');
      return directors.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Widget _buildRoleBasedHome() {
    final user = widget.authService.currentUser;
    if (user == null) {
      return AnimatedSplashScreen(onComplete: _onSplashComplete);
    }

    switch (user.role) {
      case UserRole.director:
        return DirectorDashboard(
          authService: widget.authService,
          firebaseService: widget.firebaseService,
        );
      case UserRole.staff:
        return StaffDashboard(
          authService: widget.authService,
          firebaseService: widget.firebaseService,
        );
      case UserRole.driver:
        return DriverDashboard(
          authService: widget.authService,
          firebaseService: widget.firebaseService,
        );
    }
  }
}

class _PremiumLoader extends StatefulWidget {
  const _PremiumLoader();

  @override
  State<_PremiumLoader> createState() => _PremiumLoaderState();
}

class _PremiumLoaderState extends State<_PremiumLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer ring
            Transform.rotate(
              angle: _controller.value * 2 * 3.14159,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      AppTheme.accentTeal.withValues(alpha: 0),
                      AppTheme.accentTeal.withValues(alpha: 0.3),
                      AppTheme.accentTeal,
                      AppTheme.highlightGold,
                      AppTheme.accentTeal.withValues(alpha: 0.3),
                      AppTheme.accentTeal.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 0.3, 0.5, 0.6, 0.8, 1.0],
                  ),
                ),
              ),
            ),
            // Inner ring (counter rotation)
            Transform.rotate(
              angle: -_controller.value * 2 * 3.14159,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      AppTheme.highlightGold.withValues(alpha: 0),
                      AppTheme.highlightGold.withValues(alpha: 0.2),
                      AppTheme.highlightGold,
                      AppTheme.accentTeal,
                      AppTheme.highlightGold.withValues(alpha: 0.2),
                      AppTheme.highlightGold.withValues(alpha: 0),
                    ],
                    stops: const [0.0, 0.3, 0.5, 0.6, 0.8, 1.0],
                  ),
                ),
              ),
            ),
            // Center logo
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.goldGradient,
                boxShadow: AppTheme.goldGlowShadows,
              ),
              child: const Icon(
                Icons.local_taxi_rounded,
                color: AppTheme.primaryNavy,
                size: 28,
              ),
            ),
          ],
        );
      },
    );
  }
}