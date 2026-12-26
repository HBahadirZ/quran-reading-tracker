import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../core/router/app_router.dart';
import '../../data/providers/auth_provider.dart';
import '../../data/providers/house_provider.dart';

/// App drawer
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final isAdmin = ref.watch(isAdminProvider);

    return Drawer(
      child: Column(
        children: [
          // Header
          currentUser.when(
            loading: () => const DrawerHeader(
              decoration: BoxDecoration(
                gradient: AppGradients.primaryGradient,
              ),
              child:
                  Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
            error: (_, __) => const SizedBox(),
            data: (user) {
              if (user == null) return const SizedBox();

              final houseAsync = user.houseId != null
                  ? ref.watch(houseProvider(user.houseId!))
                  : null;

              return DrawerHeader(
                decoration: const BoxDecoration(
                  gradient: AppGradients.primaryGradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Avatar
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.gold.withOpacity(0.5),
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          user.displayName.isNotEmpty
                              ? user.displayName[0].toUpperCase()
                              : '?',
                          style: GoogleFonts.cairo(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Name
                    Text(
                      user.displayName,
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    // Email
                    Text(
                      user.email,
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),

                    const SizedBox(height: 8),

                    // House badge
                    if (houseAsync != null)
                      houseAsync.when(
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                        data: (house) {
                          if (house == null) return const SizedBox();
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  house.icon,
                                  size: 14,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  house.name,
                                  style: GoogleFonts.cairo(
                                    fontSize: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),

          // Menu items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                // User menu
                _buildMenuItem(
                  context,
                  icon: Icons.dashboard,
                  title: 'My Progress',
                  onTap: () {
                    Navigator.pop(context);
                    context.go(isAdmin
                        ? AppRoutes.adminDashboard
                        : AppRoutes.userDashboard);
                  },
                ),

                _buildMenuItem(
                  context,
                  icon: Icons.add_circle_outline,
                  title: 'Add Reading',
                  onTap: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.addReadingEntry);
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.menu_book,
                  title: 'Continue Reading',
                  onTap: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.reading);
                  },
                ),
                _buildMenuItem(
                  context,
                  icon: Icons.leaderboard,
                  title: 'Leaderboard',
                  onTap: () {
                    Navigator.pop(context);
                    context.push(AppRoutes.leaderboard);
                  },
                ),

                // Admin menu
                if (isAdmin) ...[
                  const Divider(),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      'MANAGEMENT',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textSecondary,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.home_work,
                    title: 'House Management',
                    onTap: () {
                      Navigator.pop(context);
                      context.push(AppRoutes.manageHouses);
                    },
                  ),
                  _buildMenuItem(
                    context,
                    icon: Icons.people,
                    title: 'User Management',
                    onTap: () {
                      Navigator.pop(context);
                      context.push(AppRoutes.manageUsers);
                    },
                  ),
                ],
              ],
            ),
          ),

          // Sign out
          const Divider(),
          _buildMenuItem(
            context,
            icon: Icons.logout,
            title: 'Sign Out',
            textColor: AppColors.error,
            onTap: () {
              Navigator.pop(context);
              ref.read(authNotifierProvider.notifier).signOut();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: textColor ?? AppColors.textSecondary),
      title: Text(
        title,
        style: GoogleFonts.cairo(
          fontWeight: FontWeight.w500,
          color: textColor ?? AppColors.textPrimary,
        ),
      ),
      onTap: onTap,
      horizontalTitleGap: 8,
    );
  }
}
