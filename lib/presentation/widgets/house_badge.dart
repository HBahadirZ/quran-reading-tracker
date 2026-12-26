import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/house.dart';

/// Ev rozeti widget'ı
class HouseBadge extends StatelessWidget {
  final House house;
  final bool showPoints;
  final bool compact;

  const HouseBadge({
    super.key,
    required this.house,
    this.showPoints = true,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return _buildCompact(context);
    }
    return _buildFull(context);
  }

  Widget _buildFull(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Ev ikonu
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: house.color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: house.color.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                house.icon,
                color: house.color,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),

            // Ev bilgileri
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    house.name,
                    style: GoogleFonts.cairo(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (house.description != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      house.description!,
                      style: GoogleFonts.cairo(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildInfoChip(
                        Icons.people,
                        '${house.memberCount} members',
                      ),
                      const SizedBox(width: 12),
                      if (showPoints)
                        _buildInfoChip(
                          Icons.auto_stories,
                          '${house.displayPoints} pages',
                        ),
                    ],
                  ),
                ],
              ),
            ),

            // Puan
            if (showPoints)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: house.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      '${house.displayPoints}',
                      style: GoogleFonts.cairo(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: house.color,
                      ),
                    ),
                    Text(
                      'points',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: house.color.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompact(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: house.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: house.color.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            house.icon,
            color: house.color,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            house.name,
            style: GoogleFonts.cairo(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: house.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: AppColors.textSecondary,
        ),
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

/// Ev seçici dropdown
class HouseSelector extends StatelessWidget {
  final List<House> houses;
  final String? selectedHouseId;
  final ValueChanged<String?> onChanged;
  final String? labelText;

  const HouseSelector({
    super.key,
    required this.houses,
    this.selectedHouseId,
    required this.onChanged,
    this.labelText,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selectedHouseId,
      decoration: InputDecoration(
        labelText: labelText ?? 'Select House',
        prefixIcon: const Icon(Icons.home),
      ),
      items: houses.map((house) {
        return DropdownMenuItem<String>(
          value: house.id,
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: house.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(
                  house.icon,
                  size: 14,
                  color: house.color,
                ),
              ),
              const SizedBox(width: 12),
              Text(house.name),
            ],
          ),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select a house';
        }
        return null;
      },
    );
  }
}
