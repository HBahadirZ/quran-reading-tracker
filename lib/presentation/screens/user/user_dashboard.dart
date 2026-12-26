import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/router/app_router.dart';
import '../../../data/models/app_user.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/house_provider.dart';
import '../../../data/providers/user_provider.dart';
import '../../widgets/stats_card.dart';
import '../../widgets/house_badge.dart';

/// User main screen (content). If [embedded] is true, only the body is returned (inside bottom nav shell).
class UserDashboard extends ConsumerWidget {
  const UserDashboard({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider);
    final size = MediaQuery.maybeOf(context)?.size ?? const Size(800, 600);
    final isWide = size.width > 900;

    final body = currentUser.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Error: $error')),
      data: (user) {
        if (user == null) {
          return const Center(child: Text('User not found'));
        }

        final houseAsync = user.houseId != null
            ? ref.watch(houseProvider(user.houseId!))
            : null;

        return Container(
          decoration: BoxDecoration(
            gradient: AppGradients.subtleGradient,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isWide ? 32 : 16),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome message
                    _buildWelcomeSection(context, user.displayName),

                    const SizedBox(height: 20),

                    // Add Reading - large, at top
                    _buildAddReadingButton(context),

                    const SizedBox(height: 28),

                    // Personal stats cards
                    Text(
                      'My Personal Statistics',
                      style: GoogleFonts.cairo(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        StatsCard(
                          title: 'Total Points',
                          value: '${user.totalPoints}',
                          subtitle: ' points',
                          icon: Icons.auto_stories,
                          color: AppColors.primaryGreen,
                        ),
                        _GlobalRankCard(user: user),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // House info
                    if (houseAsync != null)
                      houseAsync.when(
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                        data: (house) {
                          if (house == null) return const SizedBox();
                          return HouseBadge(house: house);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    if (embedded) return body;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Holy Quran'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () => ref.read(authNotifierProvider.notifier).signOut(),
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _buildWelcomeSection(BuildContext context, String name) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Good morning';
    } else if (hour < 18) {
      greeting = 'Good afternoon';
    } else {
      greeting = 'Good evening';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting,',
          style: GoogleFonts.cairo(
            fontSize: 16,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          name,
          style: GoogleFonts.amiri(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: AppColors.primaryGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildAddReadingButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => context.push(AppRoutes.addReadingEntry),
        icon: const Icon(Icons.add_circle_outline, size: 28),
        label: const Text('Add Reading (Juz / Surah / Page)'),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          textStyle: GoogleFonts.cairo(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/// Global rank card: rank + page gap to next person
class _GlobalRankCard extends ConsumerWidget {
  const _GlobalRankCard({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allUsersAsync = ref.watch(allUsersProvider);
    return allUsersAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (users) {
        final myIndex = users.indexWhere((u) => u.id == user.id);
        if (myIndex < 0) return const SizedBox.shrink();
        final rank = myIndex + 1;
        final total = users.length;
        final int? pageGapToNext;
        if (myIndex > 0) {
          final nextUser = users[myIndex - 1];
          pageGapToNext = nextUser.totalPoints - user.totalPoints;
        } else {
          pageGapToNext = null;
        }
        final subtitle = pageGapToNext != null
            ? '/$total • Gap $pageGapToNext pages!'
            : 'You\'re in the lead!';
        return StatsCard(
          title: 'Global rank',
          value: '$rank.',
          subtitle: subtitle,
          icon: Icons.emoji_events,
          color: AppColors.gold,
        );
      },
    );
  }
}
