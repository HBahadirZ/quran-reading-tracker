import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/providers/auth_provider.dart';
import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/user/user_main_screen.dart';
import '../../presentation/screens/user/reading_screen.dart';
import '../../presentation/screens/user/add_reading_entry_screen.dart';
import '../../presentation/screens/admin/admin_dashboard.dart';
import '../../presentation/screens/admin/manage_houses_screen.dart';
import '../../presentation/screens/admin/manage_users_screen.dart';
import '../../presentation/screens/leaderboard/leaderboard_screen.dart';
import '../../presentation/screens/splash_screen.dart';

/// Route names
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String userDashboard = '/user';
  static const String reading = '/user/reading';
  static const String addReadingEntry = '/user/add-reading';
  static const String adminDashboard = '/admin';
  static const String manageHouses = '/admin/houses';
  static const String manageUsers = '/admin/users';
  static const String leaderboard = '/leaderboard';
}

/// Auth state değişikliklerini dinleyen notifier
class RouterRefreshNotifier extends ChangeNotifier {
  RouterRefreshNotifier(this._ref) {
    // Refresh router when auth state changes
    _ref.listen(authStateProvider, (_, __) => notifyListeners());
    _ref.listen(currentUserProvider, (_, __) => notifyListeners());
  }

  final Ref _ref;
}

/// Router refresh notifier provider
final routerRefreshNotifierProvider = Provider<RouterRefreshNotifier>((ref) {
  return RouterRefreshNotifier(ref);
});

/// App Router Provider - created once
final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = ref.watch(routerRefreshNotifierProvider);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    debugLogDiagnostics: false,
    refreshListenable: refreshNotifier,
    
    redirect: (context, state) {
      // Read current state on each redirect
      final authState = ref.read(authStateProvider);
      final currentUser = ref.read(currentUserProvider);
      
      final authStateValue = authState.valueOrNull;
      final currentUserValue = currentUser.valueOrNull;
      
      final isLoggedIn = authStateValue != null;
      final user = currentUserValue;
      
      final isOnSplash = state.matchedLocation == AppRoutes.splash;
      final isOnLogin = state.matchedLocation == AppRoutes.login;
      final isOnAdminRoute = state.matchedLocation.startsWith('/admin');

      // If on splash - redirect only if user exists, else stay on splash
      // (Splash has its own timeout to login)
      if (isOnSplash) {
        if (user != null) {
          return user.isAdmin ? AppRoutes.adminDashboard : AppRoutes.userDashboard;
        }
        // Stay on splash while loading
        return null;
      }

      // If on login and user is signed in, redirect
      if (isOnLogin && user != null) {
        return user.isAdmin ? AppRoutes.adminDashboard : AppRoutes.userDashboard;
      }

      // Not signed in and on protected page -> redirect to login
      if (!isLoggedIn && !isOnLogin) {
        return AppRoutes.login;
      }

      // Signed in but no user data -> redirect to login
      if (isLoggedIn && user == null && !isOnLogin) {
        return AppRoutes.login;
      }

      // User trying to access admin route
      if (isOnAdminRoute && user != null && !user.isAdmin) {
        return AppRoutes.userDashboard;
      }

      return null;
    },

    routes: [
      // Splash
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) => const SplashScreen(),
      ),

      // Login
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginScreen(),
      ),

      // User Routes (alt navigasyon: İlerlemem + Takımım + Sıralama)
      GoRoute(
        path: AppRoutes.userDashboard,
        builder: (context, state) => const UserMainScreen(),
      ),
      GoRoute(
        path: AppRoutes.reading,
        builder: (context, state) => const ReadingScreen(),
      ),
      GoRoute(
        path: AppRoutes.addReadingEntry,
        builder: (context, state) => const AddReadingEntryScreen(),
      ),

      // Admin Routes
      GoRoute(
        path: AppRoutes.adminDashboard,
        builder: (context, state) => const AdminDashboard(),
      ),
      GoRoute(
        path: AppRoutes.manageHouses,
        builder: (context, state) => const ManageHousesScreen(),
      ),
      GoRoute(
        path: AppRoutes.manageUsers,
        builder: (context, state) => const ManageUsersScreen(),
      ),

      // Leaderboard (herkes erişebilir)
      GoRoute(
        path: AppRoutes.leaderboard,
        builder: (context, state) => const LeaderboardScreen(),
      ),
    ],

    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(state.matchedLocation),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRoutes.splash),
              child: const Text('Back to My Progress'),
            ),
          ],
        ),
      ),
    ),
  );
});
