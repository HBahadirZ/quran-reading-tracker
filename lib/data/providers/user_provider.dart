import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/app_user.dart';
import '../models/reading_log.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'house_provider.dart';

/// Tüm kullanıcılar stream provider
final allUsersProvider = StreamProvider<List<AppUser>>((ref) {
  return ref.watch(firestoreServiceProvider).getUsersStream();
});

/// Bir eve ait kullanıcılar
final houseUsersProvider = StreamProvider.family<List<AppUser>, String>((ref, houseId) {
  return ref.watch(firestoreServiceProvider).getHouseUsersStream(houseId);
});

/// Kullanıcının okuma logları
final userReadingLogsProvider = StreamProvider.family<List<ReadingLog>, String>((ref, userId) {
  return ref.watch(firestoreServiceProvider).getUserReadingLogs(userId);
});

/// Okuma state
class ReadingState {
  final bool isLoading;
  final String? error;
  final bool success;

  const ReadingState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });

  ReadingState copyWith({
    bool? isLoading,
    String? error,
    bool? success,
  }) {
    return ReadingState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      success: success ?? this.success,
    );
  }
}

/// Okuma notifier
class ReadingNotifier extends StateNotifier<ReadingState> {
  final FirestoreService _firestoreService;

  ReadingNotifier(this._firestoreService) : super(const ReadingState());

  Future<void> completePage({
    required String userId,
    required String houseId,
    required int pageNumber,
    required int currentPage,
    required int totalPagesRead,
  }) async {
    state = state.copyWith(isLoading: true, error: null, success: false);
    
    try {
      await _firestoreService.completePage(
        userId: userId,
        houseId: houseId,
        pageNumber: pageNumber,
        currentPage: currentPage,
        totalPagesRead: totalPagesRead,
      );
      state = state.copyWith(isLoading: false, success: true);
      
      // Başarı durumunu kısa süre sonra sıfırla
      await Future.delayed(const Duration(seconds: 2));
      state = state.copyWith(success: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Esnek okuma kaydı (cüz/sure/sayfa aralığı + tekrar)
  Future<void> addReadingEntry({
    required String userId,
    required String houseId,
    required int pageCount,
    required int repeatCount,
  }) async {
    state = state.copyWith(isLoading: true, error: null, success: false);
    try {
      await _firestoreService.addReadingEntry(
        userId: userId,
        houseId: houseId,
        pageCount: pageCount,
        repeatCount: repeatCount,
      );
      state = state.copyWith(isLoading: false, success: true);
      await Future.delayed(const Duration(seconds: 2));
      state = state.copyWith(success: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Okuma kaydını sil (yanlış eklemeyi kaldır)
  Future<void> deleteReadingEntry({required String logId, required String userId}) async {
    try {
      await _firestoreService.deleteReadingEntry(logId: logId, userId: userId);
    } catch (e) {
      rethrow;
    }
  }

  void reset() {
    state = const ReadingState();
  }
}

/// Okuma provider
final readingNotifierProvider = StateNotifierProvider<ReadingNotifier, ReadingState>((ref) {
  return ReadingNotifier(ref.watch(firestoreServiceProvider));
});

/// Kullanıcı oluşturma state
class CreateUserState {
  final bool isLoading;
  final String? error;
  final bool success;
  final String? createdUserId;

  const CreateUserState({
    this.isLoading = false,
    this.error,
    this.success = false,
    this.createdUserId,
  });

  CreateUserState copyWith({
    bool? isLoading,
    String? error,
    bool? success,
    String? createdUserId,
  }) {
    return CreateUserState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      success: success ?? this.success,
      createdUserId: createdUserId,
    );
  }
}

/// Kullanıcı yönetimi notifier
class UserManagementNotifier extends StateNotifier<CreateUserState> {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  UserManagementNotifier(this._authService, this._firestoreService) 
      : super(const CreateUserState());

  Future<void> createUser({
    required String email,
    required String password,
    required String displayName,
    required String houseId,
    String role = 'user',
  }) async {
    state = state.copyWith(isLoading: true, error: null, success: false);
    
    try {
      final userId = await _authService.createUserByAdmin(
        email: email,
        password: password,
        displayName: displayName,
        houseId: houseId,
        role: role,
      );
      
      state = state.copyWith(
        isLoading: false,
        success: true,
        createdUserId: userId,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> moveUserToHouse(String userId, String oldHouseId, String newHouseId) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _firestoreService.moveUserToHouse(userId, oldHouseId, newHouseId);
      state = state.copyWith(isLoading: false, success: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const CreateUserState();
  }
}

/// Kullanıcı yönetimi provider
final userManagementProvider = StateNotifierProvider<UserManagementNotifier, CreateUserState>((ref) {
  return UserManagementNotifier(
    AuthService(),
    ref.watch(firestoreServiceProvider),
  );
});
