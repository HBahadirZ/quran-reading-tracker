import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/house.dart';
import '../services/firestore_service.dart';

/// FirestoreService provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) {
  return FirestoreService();
});

/// Tüm evler stream provider
final housesProvider = StreamProvider<List<House>>((ref) {
  return ref.watch(firestoreServiceProvider).getHousesStream();
});

/// Leaderboard provider (sıralı evler)
final leaderboardProvider = StreamProvider<List<House>>((ref) {
  return ref.watch(firestoreServiceProvider).getLeaderboard();
});

/// Tek ev provider
final houseProvider = StreamProvider.family<House?, String>((ref, houseId) {
  return ref.watch(firestoreServiceProvider).getHouseStream(houseId);
});

/// Global istatistikler provider
final globalStatsProvider = FutureProvider<Map<String, int>>((ref) {
  return ref.watch(firestoreServiceProvider).getGlobalStats();
});

/// Ev oluşturma state
class CreateHouseState {
  final bool isLoading;
  final String? error;
  final bool success;

  const CreateHouseState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });

  CreateHouseState copyWith({
    bool? isLoading,
    String? error,
    bool? success,
  }) {
    return CreateHouseState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      success: success ?? this.success,
    );
  }
}

/// Ev yönetimi notifier
class HouseNotifier extends StateNotifier<CreateHouseState> {
  final FirestoreService _firestoreService;

  HouseNotifier(this._firestoreService) : super(const CreateHouseState());

  Future<void> createHouse(House house) async {
    state = state.copyWith(isLoading: true, error: null, success: false);
    
    try {
      await _firestoreService.createHouse(house);
      state = state.copyWith(isLoading: false, success: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> updateHousePoints(String houseId, int adjustment) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _firestoreService.adjustHousePoints(houseId, adjustment);
      state = state.copyWith(isLoading: false, success: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> deleteHouse(String houseId) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      await _firestoreService.deleteHouse(houseId);
      state = state.copyWith(isLoading: false, success: true);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void reset() {
    state = const CreateHouseState();
  }
}

/// Ev yönetimi provider
final houseNotifierProvider = StateNotifierProvider<HouseNotifier, CreateHouseState>((ref) {
  return HouseNotifier(ref.watch(firestoreServiceProvider));
});
