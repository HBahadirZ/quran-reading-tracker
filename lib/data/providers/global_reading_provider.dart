import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/page_assignment.dart';
import '../services/firestore_service.dart';
import 'house_provider.dart';

/// Global okuma istatistikleri stream provider
final globalReadingStatsProvider = StreamProvider<GlobalReadingStats>((ref) {
  return ref.watch(firestoreServiceProvider).getGlobalReadingStatsStream();
});

/// Aktif okuma oturumu state
class ActiveReadingSession {
  final int? pageNumber;
  final DateTime? startedAt;
  final bool isLoading;
  final String? error;
  final bool isCompleting;
  final bool justCompleted;

  const ActiveReadingSession({
    this.pageNumber,
    this.startedAt,
    this.isLoading = false,
    this.error,
    this.isCompleting = false,
    this.justCompleted = false,
  });

  /// Kalan süre (saniye)
  int get remainingSeconds {
    if (startedAt == null) return 0;
    final elapsed = DateTime.now().difference(startedAt!);
    final remaining = PageAssignment.lockTimeout - elapsed;
    return remaining.isNegative ? 0 : remaining.inSeconds;
  }

  /// Süre dolmuş mu?
  bool get isExpired {
    if (startedAt == null) return true;
    final elapsed = DateTime.now().difference(startedAt!);
    return elapsed > PageAssignment.lockTimeout;
  }

  ActiveReadingSession copyWith({
    int? pageNumber,
    DateTime? startedAt,
    bool? isLoading,
    String? error,
    bool? isCompleting,
    bool? justCompleted,
    bool clearPage = false,
  }) {
    return ActiveReadingSession(
      pageNumber: clearPage ? null : (pageNumber ?? this.pageNumber),
      startedAt: clearPage ? null : (startedAt ?? this.startedAt),
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isCompleting: isCompleting ?? this.isCompleting,
      justCompleted: justCompleted ?? this.justCompleted,
    );
  }
}

/// Global okuma oturumu yönetici
class GlobalReadingNotifier extends StateNotifier<ActiveReadingSession> {
  final FirestoreService _firestoreService;
  Timer? _expirationTimer;

  GlobalReadingNotifier(this._firestoreService) : super(const ActiveReadingSession());

  @override
  void dispose() {
    _expirationTimer?.cancel();
    super.dispose();
  }

  /// Müsait sayfa bul ve kilitle
  Future<int?> findAndClaimPage({
    required String userId,
    required String houseId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Müsait sayfa bul
      final availablePage = await _firestoreService.findNextAvailablePage();
      
      if (availablePage == null) {
        state = state.copyWith(
          isLoading: false,
          error: 'Tüm sayfalar şu anda okunuyor veya tamamlandı.',
        );
        return null;
      }

      // Sayfayı kilitle
      final claimed = await _firestoreService.claimPage(
        pageNumber: availablePage,
        userId: userId,
        houseId: houseId,
      );

      if (!claimed) {
        // Başka biri almış olabilir, tekrar dene
        state = state.copyWith(isLoading: false);
        return findAndClaimPage(userId: userId, houseId: houseId);
      }

      final now = DateTime.now();
      state = state.copyWith(
        isLoading: false,
        pageNumber: availablePage,
        startedAt: now,
        error: null,
      );

      // Timeout timer'ı başlat
      _startExpirationTimer();

      return availablePage;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Sayfa alınırken hata: $e',
      );
      return null;
    }
  }

  /// Belirli bir sayfayı kilitle
  Future<bool> claimSpecificPage({
    required int pageNumber,
    required String userId,
    required String houseId,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final claimed = await _firestoreService.claimPage(
        pageNumber: pageNumber,
        userId: userId,
        houseId: houseId,
      );

      if (!claimed) {
        state = state.copyWith(
          isLoading: false,
          error: 'Bu sayfa şu anda müsait değil.',
        );
        return false;
      }

      final now = DateTime.now();
      state = state.copyWith(
        isLoading: false,
        pageNumber: pageNumber,
        startedAt: now,
        error: null,
      );

      _startExpirationTimer();
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Sayfa alınırken hata: $e',
      );
      return false;
    }
  }

  /// Sayfayı tamamla
  Future<void> completePage({
    required String userId,
    required String houseId,
  }) async {
    if (state.pageNumber == null) return;

    state = state.copyWith(isCompleting: true, error: null);

    try {
      await _firestoreService.completePageGlobal(
        pageNumber: state.pageNumber!,
        userId: userId,
        houseId: houseId,
      );

      _expirationTimer?.cancel();
      
      state = state.copyWith(
        isCompleting: false,
        justCompleted: true,
        clearPage: true,
      );

      // 2 saniye sonra justCompleted'ı sıfırla (StateNotifier dispose edilmemişse)
      Future.delayed(const Duration(seconds: 2), () {
        // StateNotifier'da mounted yok, state erişimi try-catch ile kontrol
        try {
          state = state.copyWith(justCompleted: false);
        } catch (_) {
          // Notifier dispose edilmiş olabilir, sessizce geç
        }
      });
    } catch (e) {
      state = state.copyWith(
        isCompleting: false,
        error: 'Sayfa tamamlanırken hata: $e',
      );
    }
  }

  /// Okumayı iptal et
  Future<void> cancelReading(String userId) async {
    if (state.pageNumber == null) return;

    try {
      await _firestoreService.releasePageLock(state.pageNumber!, userId);
      _expirationTimer?.cancel();
      state = const ActiveReadingSession();
    } catch (e) {
      state = state.copyWith(error: 'İptal edilirken hata: $e');
    }
  }

  /// Timeout timer'ı başlat
  void _startExpirationTimer() {
    _expirationTimer?.cancel();
    _expirationTimer = Timer(PageAssignment.lockTimeout, () {
      // Süre doldu, state'i sıfırla
      state = state.copyWith(
        clearPage: true,
        error: 'Okuma süresi doldu. Sayfa tekrar havuza eklendi.',
      );
    });
  }

  /// State'i sıfırla
  void reset() {
    _expirationTimer?.cancel();
    state = const ActiveReadingSession();
  }
}

/// Global okuma notifier provider
final globalReadingNotifierProvider = StateNotifierProvider<GlobalReadingNotifier, ActiveReadingSession>((ref) {
  return GlobalReadingNotifier(ref.watch(firestoreServiceProvider));
});

/// Belirli bir sayfanın durumu
final pageAssignmentProvider = StreamProvider.family<PageAssignment, int>((ref, pageNumber) {
  return ref.watch(firestoreServiceProvider).getPageAssignmentStream(pageNumber);
});
