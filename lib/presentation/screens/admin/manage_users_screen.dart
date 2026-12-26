import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/app_user.dart';
import '../../../data/models/house.dart';
import '../../../data/providers/house_provider.dart';
import '../../../data/providers/user_provider.dart';
import '../../widgets/house_badge.dart';

/// User management screen
class ManageUsersScreen extends ConsumerWidget {
  const ManageUsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(allUsersProvider);
    final houses = ref.watch(housesProvider);
    final size = MediaQuery.maybeOf(context)?.size ?? const Size(800, 600);
    final isWide = size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Management'),
      ),
      floatingActionButton: houses.when(
        loading: () => null,
        error: (_, __) => null,
        data: (houseList) {
          if (houseList.isEmpty) return null;
          return FloatingActionButton.extended(
            onPressed: () => _showCreateUserDialog(context, ref, houseList),
            icon: const Icon(Icons.person_add),
            label: const Text('New User'),
            backgroundColor: AppColors.primaryGreen,
          );
        },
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
                      Icons.warning_amber,
                      size: 80,
                      color: AppColors.warning,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'You must create a house first',
                      style: GoogleFonts.cairo(
                        fontSize: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You need at least one house to add users',
                      style: GoogleFonts.cairo(
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }

            return users.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text('Error: $error')),
              data: (userList) {
                if (userList.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people,
                          size: 80,
                          color: AppColors.textMuted,
                        ),
                        const SizedBox(height: 24),
                        Text(
                          'No users added yet',
                          style: GoogleFonts.cairo(
                            fontSize: 20,
                            color: AppColors.textSecondary,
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
                            '${userList.length} Users',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 24),

                          // Kullanıcı listesi
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: userList.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final user = userList[index];
                              final userHouse = houseList.firstWhere(
                                (h) => h.id == user.houseId,
                                orElse: () => House(
                                  id: '',
                                  name: 'Unknown',
                                  colorHex: '#999999',
                                  createdAt: DateTime.now(),
                                ),
                              );

                              return _buildUserCard(
                                  context, ref, user, userHouse, houseList);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildUserCard(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
    House house,
    List<House> allHouses,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: house.color.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  user.displayName.isNotEmpty
                      ? user.displayName[0].toUpperCase()
                      : '?',
                  style: GoogleFonts.cairo(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: house.color,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // User info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        user.displayName,
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (user.isAdmin)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Admin',
                            style: GoogleFonts.cairo(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.goldDark,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.email,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // House badge
            if (house.id.isNotEmpty) HouseBadge(house: house, compact: true),

            const SizedBox(width: 16),

            // Stats
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    const Icon(Icons.auto_stories,
                        size: 14, color: AppColors.textSecondary),
                    const SizedBox(width: 4),
                    Text(
                      '${user.totalPagesRead} pages',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Page ${user.currentPage}/${AppConstants.totalQuranPages}',
                  style: GoogleFonts.cairo(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),

            const SizedBox(width: 8),

            // Actions
            if (!user.isAdmin && user.houseId != null)
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, size: 20),
                onSelected: (value) {
                  if (value == 'move') {
                    _showMoveUserDialog(context, ref, user, allHouses);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'move',
                    child: Row(
                      children: [
                        Icon(Icons.swap_horiz, size: 20),
                        SizedBox(width: 12),
                        Text('Change House'),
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

  void _showCreateUserDialog(
      BuildContext context, WidgetRef ref, List<House> houses) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    String? selectedHouseId;
    bool isAdmin = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final userManagement = ref.watch(userManagementProvider);

          return AlertDialog(
            title: Text(
              'Add New User',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            content: SizedBox(
              width: 400,
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Full name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Email is required';
                          }
                          if (!value.contains('@')) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          prefixIcon: Icon(Icons.lock),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password is required';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      HouseSelector(
                        houses: houses,
                        selectedHouseId: selectedHouseId,
                        onChanged: (value) {
                          setState(() => selectedHouseId = value);
                        },
                      ),
                      const SizedBox(height: 16),
                      CheckboxListTile(
                        title: Text(
                          'Grant admin access',
                          style: GoogleFonts.cairo(),
                        ),
                        subtitle: Text(
                          'This user can access the admin panel',
                          style: GoogleFonts.cairo(fontSize: 12),
                        ),
                        value: isAdmin,
                        onChanged: (value) {
                          setState(() => isAdmin = value ?? false);
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                      if (userManagement.error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: Text(
                            userManagement.error!,
                            style: GoogleFonts.cairo(
                              color: AppColors.error,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: userManagement.isLoading
                    ? null
                    : () async {
                        if (formKey.currentState?.validate() ?? false) {
                          if (selectedHouseId == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Please select a house')),
                            );
                            return;
                          }

                          await ref
                              .read(userManagementProvider.notifier)
                              .createUser(
                                email: emailController.text.trim(),
                                password: passwordController.text,
                                displayName: nameController.text.trim(),
                                houseId: selectedHouseId!,
                                role: isAdmin ? 'admin' : 'user',
                              );

                          if (ref.read(userManagementProvider).success) {
                            if (context.mounted) {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      'User ${nameController.text} created'),
                                  backgroundColor: AppColors.success,
                                ),
                              );
                            }
                          }
                        }
                      },
                child: userManagement.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showMoveUserDialog(
    BuildContext context,
    WidgetRef ref,
    AppUser user,
    List<House> houses,
  ) {
    String? selectedHouseId = user.houseId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            'Change House - ${user.displayName}',
            style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
          ),
          content: SizedBox(
            width: 400,
            child: HouseSelector(
              houses: houses,
              selectedHouseId: selectedHouseId,
              labelText: 'New House',
              onChanged: (value) {
                setState(() => selectedHouseId = value);
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (selectedHouseId == null ||
                    selectedHouseId == user.houseId) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Select a different house')),
                  );
                  return;
                }

                await ref.read(userManagementProvider.notifier).moveUserToHouse(
                      user.id,
                      user.houseId!,
                      selectedHouseId!,
                    );

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${user.displayName} moved to new house'),
                      backgroundColor: AppColors.success,
                    ),
                  );
                }
              },
              child: const Text('Change'),
            ),
          ],
        ),
      ),
    );
  }
}
