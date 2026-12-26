import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/house_provider.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/app_drawer.dart';

/// Admin main screen
class AdminDashboard extends ConsumerWidget {
  const AdminDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final houses = ref.watch(housesProvider);
    final globalStats = ref.watch(globalStatsProvider);
    final size = MediaQuery.maybeOf(context)?.size ?? const Size(800, 600);
    final isWide = size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Panel'),
        actions: [
          IconButton(
            icon: const Icon(Icons.leaderboard),
            tooltip: 'Leaderboard',
            onPressed: () => context.push(AppRoutes.leaderboard),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
          ),
        ],
      ),
      drawer: const AppDrawer(),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.subtleGradient,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isWide ? 32 : 16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome
                  currentUser.when(
                    loading: () => const SizedBox(),
                    error: (_, __) => const SizedBox(),
                    data: (user) {
                      if (user == null) return const SizedBox();
                      return _buildWelcomeSection(context, user.displayName);
                    },
                  ),

                  const SizedBox(height: 24),

                  // Global stats
                  Text(
                    'Overview',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  
                  globalStats.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Text('Error: $error'),
                    data: (stats) {
                      return Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: [
                          StatsCard(
                            title: 'Total Houses',
                            value: '${stats['totalHouses']}',
                            icon: Icons.home_work,
                            color: AppColors.primaryGreen,
                          ),
                          StatsCard(
                            title: 'Total Users',
                            value: '${stats['totalUsers']}',
                            icon: Icons.people,
                            color: AppColors.info,
                          ),
                          StatsCard(
                            title: 'Pages Read',
                            value: '${stats['totalPagesRead']}',
                            icon: Icons.auto_stories,
                            color: AppColors.gold,
                          ),
                          StatsCard(
                            title: 'Completed Khatm',
                            value: '${stats['totalHatims']}',
                            icon: Icons.emoji_events,
                            color: AppColors.emerald,
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  // Quick actions
                  Text(
                    'Quick Actions',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      _buildActionCard(
                        context,
                        icon: Icons.add_home,
                        title: 'Add New House',
                        subtitle: 'Create a new house',
                        color: AppColors.primaryGreen,
                        onTap: () => context.push(AppRoutes.manageHouses),
                      ),
                      _buildActionCard(
                        context,
                        icon: Icons.person_add,
                        title: 'Add User',
                        subtitle: 'Register new user',
                        color: AppColors.info,
                        onTap: () => context.push(AppRoutes.manageUsers),
                      ),
                      _buildActionCard(
                        context,
                        icon: Icons.leaderboard,
                        title: 'Leaderboard',
                        subtitle: 'View house rankings',
                        color: AppColors.gold,
                        onTap: () => context.push(AppRoutes.leaderboard),
                      ),
                    ],
                  ),

                  const SizedBox(height: 40),

                  // Houses list
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Houses',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      TextButton.icon(
                        onPressed: () => context.push(AppRoutes.manageHouses),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: const Text('View All'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  houses.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Text('Error: $error'),
                    data: (houseList) {
                      if (houseList.isEmpty) {
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              children: [
                                Icon(
                                  Icons.home_work,
                                  size: 48,
                                  color: AppColors.textMuted,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'No houses added yet',
                                  style: GoogleFonts.cairo(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ElevatedButton.icon(
                                  onPressed: () => context.push(AppRoutes.manageHouses),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Add First House'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 400,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: isWide ? 2.2 : 1.8,
                        ),
                        itemCount: houseList.length > 6 ? 6 : houseList.length,
                        itemBuilder: (context, index) {
                          final house = houseList[index];
                          return _buildHouseCard(context, house, index + 1);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context, String name) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.gold.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.admin_panel_settings,
                size: 16,
                color: AppColors.goldDark,
              ),
              const SizedBox(width: 6),
              Text(
                'Admin',
                style: GoogleFonts.cairo(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.goldDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello,',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                name,
                style: GoogleFonts.amiri(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 200,
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHouseCard(BuildContext context, dynamic house, int rank) {
    final Color rankColor;
    final IconData? rankIcon;
    
    switch (rank) {
      case 1:
        rankColor = AppColors.gold;
        rankIcon = Icons.emoji_events;
        break;
      case 2:
        rankColor = Colors.grey.shade400;
        rankIcon = Icons.emoji_events;
        break;
      case 3:
        rankColor = Colors.brown.shade400;
        rankIcon = Icons.emoji_events;
        break;
      default:
        rankColor = AppColors.textSecondary;
        rankIcon = null;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Rank
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: rankColor.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: rankIcon != null
                        ? Icon(rankIcon, size: 18, color: rankColor)
                        : Text(
                            '$rank',
                            style: GoogleFonts.cairo(
                              fontWeight: FontWeight.bold,
                              color: rankColor,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // House icon and name
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: house.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(house.icon, color: house.color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    house.name,
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildHouseInfo(Icons.people, '${house.memberCount} members'),
                _buildHouseInfo(Icons.auto_stories, '${house.displayPoints} pts'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHouseInfo(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: GoogleFonts.cairo(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}
