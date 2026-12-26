import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/house.dart';
import '../../../data/providers/house_provider.dart';

/// İlk 3 için yeşil tonlu madalya renkleri
class _MedalColors {
  static const Color first = Color(0xFF2E7D32); // yeşil-altın
  static const Color second = Color(0xFF558B2F); // gümüş yeşil
  static const Color third = Color(0xFF6B8E6B); // bronz yeşil
}

/// Sıralama tablosu ekranı. [embedded] true ise Scaffold ve geri butonu yok (alt nav içinde).
class LeaderboardScreen extends ConsumerWidget {
  const LeaderboardScreen({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leaderboard = ref.watch(leaderboardProvider);
    final size = (MediaQuery.maybeOf(context)?.size ?? const Size(800, 600));
    final isWide = size.width > 900;

    final content = Container(
      decoration: const BoxDecoration(
        gradient: AppGradients.heroGradient,
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Header (embedded ise geri butonu yok)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (!embedded)
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  Expanded(
                    child: Text(
                      'Leaderboard',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.amiri(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  if (!embedded) const SizedBox(width: 48),
                ],
              ),
            ),
            // Content
            Expanded(
              child: leaderboard.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
                error: (error, _) => Center(
                  child: Text(
                    'Error: $error',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                data: (houses) {
                  if (houses.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.leaderboard,
                            size: 80,
                            color: Colors.white.withOpacity(0.5),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'No houses added yet',
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              color: Colors.white70,
                            ),
                          ),
                        ],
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
                        constraints: const BoxConstraints(maxWidth: 800),
                        child: Column(
                          children: [
                            // Top 3 podium (font hiyerarşisi + yeşil madalya)
                            if (houses.length >= 1) ...[
                              _buildPodium(context, ref, houses),
                              const SizedBox(height: 32),
                            ],
                            if (houses.length > 3)
                              _buildRemainingList(context, ref, houses),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    return embedded ? content : Scaffold(body: content);
  }

  Widget _buildPodium(BuildContext context, WidgetRef ref, List<House> houses) {
    final size = (MediaQuery.maybeOf(context)?.size ?? const Size(800, 600));
    final isSmall = size.width < 600;

    // En az 1 ev var
    final first = houses[0];
    final second = houses.length > 1 ? houses[1] : null;
    final third = houses.length > 2 ? houses[2] : null;

    if (isSmall) {
      // Mobil görünüm - dikey liste
      return Column(
        children: [
          _buildPodiumCard(context, ref, first, 1, isTop: true),
          if (second != null) ...[
            const SizedBox(height: 12),
            _buildPodiumCard(context, ref, second, 2),
          ],
          if (third != null) ...[
            const SizedBox(height: 12),
            _buildPodiumCard(context, ref, third, 3),
          ],
        ],
      );
    }

    // Desktop görünüm - podium düzeni
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        // 2. sıra (sol)
        if (second != null)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: _buildPodiumCard(context, ref, second, 2),
            ),
          ),

        const SizedBox(width: 16),

        // 1. sıra (orta, yüksek)
        Expanded(
          child: _buildPodiumCard(context, ref, first, 1, isTop: true),
        ),

        const SizedBox(width: 16),

        // 3. sıra (sağ)
        if (third != null)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 60),
              child: _buildPodiumCard(context, ref, third, 3),
            ),
          ),
      ],
    );
  }

  Widget _buildPodiumCard(
    BuildContext context,
    WidgetRef ref,
    House house,
    int rank, {
    bool isTop = false,
  }) {
    final Color rankColor;
    final double iconSize;
    switch (rank) {
      case 1:
        rankColor = _MedalColors.first;
        iconSize = 32;
        break;
      case 2:
        rankColor = _MedalColors.second;
        iconSize = 28;
        break;
      case 3:
        rankColor = _MedalColors.third;
        iconSize = 24;
        break;
      default:
        rankColor = AppColors.textSecondary;
        iconSize = 20;
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isTop ? AppShadows.goldGlow : AppShadows.elevatedShadow,
      ),
      child: Column(
        children: [
          // Üst kısım - Kupa
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: rankColor.withOpacity(0.1),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.emoji_events,
                  color: rankColor,
                  size: iconSize,
                ),
                const SizedBox(width: 8),
                Text(
                  '$rank. Sıra',
                  style: GoogleFonts.cairo(
                    fontSize: isTop ? 18 : 14,
                    fontWeight: FontWeight.bold,
                    color: rankColor,
                  ),
                ),
              ],
            ),
          ),

          // Ev bilgileri
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Ev ikonu
                Container(
                  width: isTop ? 80 : 64,
                  height: isTop ? 80 : 64,
                  decoration: BoxDecoration(
                    color: house.color.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: house.color.withOpacity(0.3),
                      width: 3,
                    ),
                  ),
                  child: Icon(
                    house.icon,
                    color: house.color,
                    size: isTop ? 40 : 32,
                  ),
                ),
                const SizedBox(height: 16),

                // Ev adı (ilk 3: daha büyük font, bold)
                Text(
                  house.name,
                  style: GoogleFonts.cairo(
                    fontSize: rank <= 3 ? (isTop ? 22 : 18) : 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),

                // Points per person
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: AppGradients.goldGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${house.pointsPerPersonLabel} pts/person',
                    style: GoogleFonts.cairo(
                      fontSize: isTop ? 18 : 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Üye sayısı
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.people,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${house.memberCount} members',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRemainingList(
      BuildContext context, WidgetRef ref, List<House> houses) {
    final remainingHouses = houses.skip(3).toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(8),
        itemCount: remainingHouses.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final house = remainingHouses[index];
          final rank = index + 4;

          return KeyedSubtree(
            key: ValueKey('house_${house.id}'),
            child: _buildListItem(context, ref, house, rank),
          );
        },
      ),
    );
  }

  Widget _buildListItem(
      BuildContext context, WidgetRef ref, House house, int rank) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Sıralama
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Ev ikonu
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: house.color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              house.icon,
              color: house.color,
              size: 24,
            ),
          ),
        ],
      ),
      title: Text(
        house.name,
        style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        '${house.memberCount} members',
        style: GoogleFonts.cairo(
          fontSize: 12,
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
          '${house.pointsPerPersonLabel}',
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: house.color,
          ),
        ),
      ),
    );
  }
}
