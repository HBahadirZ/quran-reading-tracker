import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/router/app_router.dart';
import '../../data/providers/auth_provider.dart';

/// App splash screen
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _navigated = false;
  Timer? _timeoutTimer;

  @override
  void initState() {
    super.initState();
    // After 5 seconds, go to login (timeout)
    _timeoutTimer = Timer(const Duration(seconds: 5), () {
      _navigateToLogin();
    });
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    super.dispose();
  }

  void _navigateToLogin() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _timeoutTimer?.cancel();
    debugPrint('Splash -> Navigating to Login');
    context.go(AppRoutes.login);
  }

  void _navigateToDashboard(bool isAdmin) {
    if (_navigated || !mounted) return;
    _navigated = true;
    _timeoutTimer?.cancel();
    final route = isAdmin ? AppRoutes.adminDashboard : AppRoutes.userDashboard;
    debugPrint('Splash -> Navigating to $route');
    context.go(route);
  }

  @override
  Widget build(BuildContext context) {
    // Listen to auth state
    final authState = ref.watch(authStateProvider);
    ref.watch(currentUserProvider); // Değişiklikleri tetiklemek için

    // Navigate based on auth state
    ref.listen(currentUserProvider, (previous, next) {
      next.whenData((user) {
        if (user != null) {
          _navigateToDashboard(user.isAdmin);
        }
      });
    });

    // If auth loaded and no user, go to login
    ref.listen(authStateProvider, (previous, next) {
      if (!next.isLoading && !next.hasError && next.valueOrNull == null) {
        _navigateToLogin();
      }
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.heroGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo / Icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.gold.withOpacity(0.5),
                    width: 3,
                  ),
                  boxShadow: AppShadows.goldGlow,
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 60,
                  color: AppColors.gold,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Title
              Text(
                'Holy Quran',
                style: GoogleFonts.amiri(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1.2,
                ),
              ),
              
              const SizedBox(height: 8),
              
              Text(
                'Reading Tracker',
                style: GoogleFonts.cairo(
                  fontSize: 18,
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w500,
                ),
              ),
              
              const SizedBox(height: 48),
              
              // Loading indicator
              SizedBox(
                width: 40,
                height: 40,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.gold.withOpacity(0.8),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Status indicator
              authState.when(
                loading: () => Text(
                  'Loading...',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                error: (e, _) => Text(
                  'Connection error',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: Colors.red.shade200,
                  ),
                ),
                data: (user) => Text(
                  user != null ? 'Welcome...' : 'Waiting for sign in...',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
