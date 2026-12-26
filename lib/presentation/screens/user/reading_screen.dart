import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/providers/auth_provider.dart';
import '../../../data/providers/global_reading_provider.dart';
import '../../../data/models/page_assignment.dart';

/// Quran reading screen - Shared reading system
class ReadingScreen extends ConsumerStatefulWidget {
  const ReadingScreen({super.key});

  @override
  ConsumerState<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends ConsumerState<ReadingScreen> {
  Timer? _countdownTimer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    // On load: reset state and find available page
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Reset state first
      ref.read(globalReadingNotifierProvider.notifier).reset();
      // Then find page
      _findAndClaimPage();
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    // Note: cannot use ref in dispose; 15 min timeout will release the page. Use "Cancel" button for manual cancel.
    super.dispose();
  }

  Future<void> _findAndClaimPage() async {
    final user = ref.read(currentUserProvider).valueOrNull;
    if (user == null) {
      debugPrint('❌ User not found');
      return;
    }

    debugPrint('🔍 Searching for page for user ${user.id}...');

    final pageNumber = await ref.read(globalReadingNotifierProvider.notifier).findAndClaimPage(
      userId: user.id,
      houseId: user.houseId ?? '',
    );

    if (pageNumber != null && mounted) {
      debugPrint('✅ Page $pageNumber found and locked');
      _startCountdown();
    } else {
      debugPrint('❌ No available page found');
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _remainingSeconds = PageAssignment.lockTimeout.inSeconds;
    
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      
      setState(() {
        _remainingSeconds--;
      });
      
      if (_remainingSeconds <= 0) {
        timer.cancel();
        // Time's up, exit page
        if (mounted) {
          Navigator.of(context).pop();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    final readingState = ref.watch(globalReadingNotifierProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F0E8),
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreenDark,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            // Okumayı iptal et
            final user = currentUser.valueOrNull;
            if (user != null && readingState.pageNumber != null) {
              ref.read(globalReadingNotifierProvider.notifier).cancelReading(user.id);
            }
            Navigator.of(context).pop();
          },
        ),
        title: readingState.pageNumber != null
            ? Text(
                'Sayfa ${readingState.pageNumber} / ${AppConstants.totalQuranPages}',
                style: GoogleFonts.amiri(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              )
            : const Text('Sayfa Aranıyor...'),
      ),
      body: _buildBody(currentUser, readingState),
    );
  }

  Widget _buildBody(
    AsyncValue<dynamic> currentUser,
    ActiveReadingSession readingState,
  ) {
    // Yükleniyor
    if (readingState.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Searching for available page...',
              style: GoogleFonts.cairo(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    // Hata
    if (readingState.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.info_outline,
                size: 64,
                color: AppColors.warning,
              ),
              const SizedBox(height: 16),
              Text(
                readingState.error!,
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(globalReadingNotifierProvider.notifier).reset();
                  _findAndClaimPage();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    // Page not found - but wait, maybe still searching
    if (readingState.pageNumber == null && !readingState.isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(
                width: 60,
                height: 60,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Searching for Page',
                style: GoogleFonts.amiri(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Finding an available page...',
                textAlign: TextAlign.center,
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 32),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    // Success overlay
    if (readingState.justCompleted) {
      return _buildSuccessOverlay();
    }

    // Sayfa görüntüleyici - kaydırılabilir
    return SingleChildScrollView(
      child: Column(
        children: [
          // Quran page - full width
          _buildQuranPage(readingState.pageNumber!),
          
          // Bottom controls
          _buildBottomControls(readingState),
        ],
      ),
    );
  }

  Widget _buildQuranPage(int pageNumber) {
    final imageUrl = AppConstants.getQuranPageUrl(pageNumber);

    return Container(
      width: double.infinity,
      color: Colors.white,
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.fitWidth,
        placeholder: (context, url) => Container(
          width: double.infinity,
          height: MediaQuery.of(context).size.height * 0.8,
          color: const Color(0xFFF5F0E8),
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (context, url, error) => _buildErrorWidget(),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Container(
      width: double.infinity,
      height: 600,
      color: Colors.grey[200],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Page failed to load',
            style: GoogleFonts.cairo(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => setState(() {}),
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls(ActiveReadingSession readingState) {
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Container(
      padding: const EdgeInsets.all(20),
      color: const Color(0xFFF5F0E8),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Complete button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: readingState.isCompleting || user == null
                    ? null
                    : () async {
                        await ref.read(globalReadingNotifierProvider.notifier).completePage(
                          userId: user.id,
                          houseId: user.houseId ?? '',
                        );
                        
                        // After successful completion find next page
                        await Future.delayed(const Duration(seconds: 2));
                        if (mounted) {
                          // Auto-find next page
                          final nextPage = await ref.read(globalReadingNotifierProvider.notifier).findAndClaimPage(
                            userId: user.id,
                            houseId: user.houseId ?? '',
                          );
                          
                          if (nextPage != null && mounted) {
                            // Next page found, restart timer
                            _startCountdown();
                          } else if (mounted) {
                            // No available page, return to dashboard
                            Navigator.of(context).pop();
                          }
                        }
                      },
                icon: readingState.isCompleting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle, size: 24),
                label: Text(
                  'I Completed the Page',
                  style: GoogleFonts.cairo(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gold,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Cancel button
            TextButton(
              onPressed: () {
                if (user != null && readingState.pageNumber != null) {
                  ref.read(globalReadingNotifierProvider.notifier).cancelReading(user.id);
                }
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: GoogleFonts.cairo(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(32),
          margin: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.mintGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  size: 48,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Congratulations!',
                style: GoogleFonts.amiri(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreen,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Page completed successfully',
                style: GoogleFonts.cairo(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '1 point added to your house!',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: AppColors.gold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
