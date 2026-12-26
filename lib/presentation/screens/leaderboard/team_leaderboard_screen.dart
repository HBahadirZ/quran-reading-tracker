import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/app_user.dart';
import '../../../data/models/house.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/house_provider.dart';
import '../../../data/providers/user_provider.dart';

/// İlk 3 için madalya renkleri (leaderboard_screen ile aynı)
class _MedalColors {
  static const Color first = Color(0xFF2E7D32);
  static const Color second = Color(0xFF558B2F);
  static const Color third = Color(0xFF6B8E6B);
}

/// My Team: User's house ranking. If [embedded] is true, shown inside bottom nav.
class TeamLeaderboardScreen extends ConsumerWidget {
  const TeamLeaderboardScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(currentUserProvider).valueOrNull;
    final size = MediaQuery.maybeOf(context)?.size ?? const Size(800, 600);
    final isWide = size.width > 900;

    final content = Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.heroGradient,
      ),
      child: SafeArea(
        child: currentUser == null
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : currentUser.houseId == null
                ? _buildNoHouse(context)
                : _buildTeamContent(context, ref, currentUser.houseId!, isWide),
      ),
    );
    return embedded ? content : Scaffold(body: content);
  }

  Widget _buildNoHouse(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.groups_outlined,
            size: 80,
            color: Colors.white.withOpacity(0.5),
          ),
          const SizedBox(height: 24),
          Text(
            'You are not a member of any house',
            style: GoogleFonts.cairo(
              fontSize: 18,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Join a team to see the house ranking.',
            style: GoogleFonts.cairo(
              fontSize: 14,
              color: Colors.white54,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTeamContent(
    BuildContext context,
    WidgetRef ref,
    String houseId,
    bool isWide,
  ) {
    final houseAsync = ref.watch(houseProvider(houseId));
    final usersAsync = ref.watch(houseUsersProvider(houseId));

    return houseAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
      error: (e, _) => Center(
        child: Text(
          'Error: $e',
          style: const TextStyle(color: Colors.white),
        ),
      ),
      data: (house) {
        if (house == null) return _buildNoHouse(context);
        return usersAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: Colors.white),
          ),
          error: (e, _) => Center(
            child: Text('Error: $e', style: const TextStyle(color: Colors.white)),
          ),
          data: (users) {
            if (users.isEmpty) {
              return Center(
                child: Text(
                  'No members in this house yet',
                  style: GoogleFonts.cairo(color: Colors.white70),
                ),
              );
            }
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 48 : 16,
                vertical: 16,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    children: [
                      _buildHeader(house),
                      const SizedBox(height: 24),
                      _buildMemberList(context, ref, house, users),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(House house) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: house.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(house.icon, color: house.color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Team',
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  house.name,
                  style: GoogleFonts.cairo(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${house.pointsPerPersonLabel} pts/person • ${house.memberCount} members',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberList(
    BuildContext context,
    WidgetRef ref,
    House house,
    List<AppUser> users,
  ) {
    final currentUser = ref.read(currentUserProvider).valueOrNull;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: users.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final user = users[index];
          final rank = index + 1;
          final isMe = currentUser?.id == user.id;
          Color? medalColor;
          if (rank == 1) medalColor = _MedalColors.first;
          if (rank == 2) medalColor = _MedalColors.second;
          if (rank == 3) medalColor = _MedalColors.third;

          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (medalColor != null)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.emoji_events,
                      color: medalColor,
                      size: rank <= 3 ? 22 : 18,
                    ),
                  ),
                CircleAvatar(
                  backgroundColor: house.color.withOpacity(0.15),
                  child: Text(
                    user.displayName.isNotEmpty
                        ? user.displayName[0].toUpperCase()
                        : '?',
                    style: TextStyle(color: house.color),
                  ),
                ),
              ],
            ),
            title: Text(
              user.displayName + (isMe ? ' (Sen)' : ''),
              style: GoogleFonts.cairo(
                fontWeight: rank <= 3 ? FontWeight.bold : FontWeight.w500,
                fontSize: rank <= 3 ? 17 : 15,
              ),
            ),
            subtitle: Text(
              '${user.totalPoints} points',
              style: GoogleFonts.cairo(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: house.color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$rank.',
                style: GoogleFonts.cairo(
                  fontWeight: rank <= 3 ? FontWeight.bold : FontWeight.w500,
                  fontSize: rank <= 3 ? 16 : 14,
                  color: house.color,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
