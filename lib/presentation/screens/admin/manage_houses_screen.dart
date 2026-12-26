import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/house.dart';
import '../../../data/providers/house_provider.dart';

/// House management screen
class ManageHousesScreen extends ConsumerWidget {
  const ManageHousesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final houses = ref.watch(housesProvider);
    final size = MediaQuery.maybeOf(context)?.size ?? const Size(800, 600);
    final isWide = size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('House Management'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateHouseDialog(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('New House'),
        backgroundColor: AppColors.primaryGreen,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.subtleGradient,
        ),
        child: houses.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Error: $error')),
          data: (houseList) {
            if (houseList.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.home_work,
                      size: 80,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'No houses added yet',
                      style: GoogleFonts.cairo(
                        fontSize: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Get started by adding your first house',
                      style: GoogleFonts.cairo(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: EdgeInsets.all(isWide ? 32 : 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${houseList.length} Houses',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 24),
                      
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: houseList.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final house = houseList[index];
                          return _buildHouseCard(context, ref, house);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHouseCard(BuildContext context, WidgetRef ref, House house) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // House icon
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: house.color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: house.color.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    house.icon,
                    color: house.color,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                
                // House info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        house.name,
                        style: GoogleFonts.cairo(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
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
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Action buttons
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    switch (value) {
                      case 'adjust':
                        _showAdjustPointsDialog(context, ref, house);
                        break;
                      case 'delete':
                        _showDeleteConfirmDialog(context, ref, house);
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'adjust',
                      child: Row(
                        children: [
                          Icon(Icons.tune, size: 20),
                          SizedBox(width: 12),
                          Text('Adjust Points'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 12),
                          Text('Delete', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
            
            // Stats
            Row(
              children: [
                _buildStatItem(
                  Icons.people,
                  '${house.memberCount}',
                  'Members',
                ),
                const SizedBox(width: 24),
                _buildStatItem(
                  Icons.auto_stories,
                  '${house.totalPoints}',
                  'Reading Points',
                ),
                const SizedBox(width: 24),
                _buildStatItem(
                  Icons.add_circle,
                  '${house.bonusPoints}',
                  'Bonus Points',
                  color: house.bonusPoints >= 0 ? AppColors.success : AppColors.error,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: house.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.stars, size: 18, color: AppColors.gold),
                      const SizedBox(width: 8),
                      Text(
                        '${house.displayPoints} total',
                        style: GoogleFonts.cairo(
                          fontWeight: FontWeight.bold,
                          color: house.color,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, {Color? color}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color ?? AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(
          value,
          style: GoogleFonts.cairo(
            fontWeight: FontWeight.bold,
            color: color ?? AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  void _showCreateHouseDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    String selectedColor = HouseColors.available[0]['hex'];
    String selectedIcon = HouseIcons.available[0]['name'];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            'Create New House',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 400,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'House Name',
                      prefixIcon: Icon(Icons.home),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                      labelText: 'Description (Optional)',
                      prefixIcon: Icon(Icons.description),
                    ),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 24),
                  
                  Text(
                    'Select Color',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HouseColors.available.map((colorData) {
                      final hex = colorData['hex'] as String;
                      final isSelected = hex == selectedColor;
                      return GestureDetector(
                        onTap: () => setState(() => selectedColor = hex),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(int.parse(hex.replaceFirst('#', '0xFF'))),
                            shape: BoxShape.circle,
                            border: isSelected
                                ? Border.all(color: Colors.white, width: 3)
                                : null,
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: Color(int.parse(hex.replaceFirst('#', '0xFF')))
                                          .withOpacity(0.5),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    )
                                  ]
                                : null,
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 20)
                              : null,
                        ),
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 24),
                  Text(
                    'Select Icon',
                    style: GoogleFonts.cairo(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HouseIcons.available.map((iconData) {
                      final name = iconData['name'] as String;
                      final icon = iconData['icon'] as IconData;
                      final isSelected = name == selectedIcon;
                      return GestureDetector(
                        onTap: () => setState(() => selectedIcon = name),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color(int.parse(selectedColor.replaceFirst('#', '0xFF')))
                                    .withOpacity(0.2)
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected
                                ? Border.all(
                                    color: Color(int.parse(selectedColor.replaceFirst('#', '0xFF'))),
                                    width: 2,
                                  )
                                : null,
                          ),
                          child: Icon(
                            icon,
                            color: isSelected
                                ? Color(int.parse(selectedColor.replaceFirst('#', '0xFF')))
                                : AppColors.textSecondary,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter house name')),
                  );
                  return;
                }

                final house = House(
                  id: '',
                  name: nameController.text.trim(),
                  description: descController.text.trim().isEmpty
                      ? null
                      : descController.text.trim(),
                  colorHex: selectedColor,
                  iconName: selectedIcon,
                  createdAt: DateTime.now(),
                );

                await ref.read(houseNotifierProvider.notifier).createHouse(house);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('House ${house.name} created'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAdjustPointsDialog(BuildContext context, WidgetRef ref, House house) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Adjust Points - ${house.name}',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Current bonus points: ${house.bonusPoints}',
              style: GoogleFonts.cairo(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: const TextInputType.numberWithOptions(signed: true),
              decoration: const InputDecoration(
                labelText: 'Points to Add/Subtract',
                hintText: 'e.g. 10 or -5',
                prefixIcon: Icon(Icons.add_circle_outline),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Positive value adds points, negative value subtracts.',
              style: GoogleFonts.cairo(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final adjustment = int.tryParse(controller.text);
              if (adjustment == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Enter a valid number')),
                );
                return;
              }

              await ref.read(houseNotifierProvider.notifier)
                  .updateHousePoints(house.id, adjustment);
              
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      adjustment >= 0
                          ? '$adjustment points added to ${house.name}'
                          : '${adjustment.abs()} points removed from ${house.name}',
                    ),
                    backgroundColor: AppColors.success,
                  ),
                );
              }
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, WidgetRef ref, House house) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Delete House',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to delete "${house.name}"?\n\n'
          'Note: This will fail if there are users assigned to this house.',
          style: GoogleFonts.cairo(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref.read(houseNotifierProvider.notifier).deleteHouse(house.id);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('House ${house.name} deleted'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: AppColors.error,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
