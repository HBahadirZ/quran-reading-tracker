import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../../core/constants/app_constants.dart';

/// Firestore işlemleri servisi
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ EV (HOUSE) İŞLEMLERİ ============

  /// Tüm evleri getir
  Stream<List<House>> getHousesStream() {
    return _firestore
        .collection(AppConstants.housesCollection)
        .orderBy('totalPoints', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => House.fromFirestore(doc)).toList());
  }

  /// Tek ev getir
  Future<House?> getHouse(String houseId) async {
    final doc = await _firestore
        .collection(AppConstants.housesCollection)
        .doc(houseId)
        .get();
    return doc.exists ? House.fromFirestore(doc) : null;
  }

  /// Ev stream'i
  Stream<House?> getHouseStream(String houseId) {
    return _firestore
        .collection(AppConstants.housesCollection)
        .doc(houseId)
        .snapshots()
        .map((doc) => doc.exists ? House.fromFirestore(doc) : null);
  }

  /// Yeni ev oluştur
  Future<String> createHouse(House house) async {
    final docRef = await _firestore
        .collection(AppConstants.housesCollection)
        .add(house.toFirestore());
    return docRef.id;
  }

  /// Ev güncelle
  Future<void> updateHouse(String houseId, Map<String, dynamic> data) async {
    await _firestore
        .collection(AppConstants.housesCollection)
        .doc(houseId)
        .update(data);
  }

  /// Ev puanını manuel ayarla (Admin)
  Future<void> adjustHousePoints(String houseId, int adjustment) async {
    await _firestore
        .collection(AppConstants.housesCollection)
        .doc(houseId)
        .update({'bonusPoints': FieldValue.increment(adjustment)});
  }

  /// Ev sil
  Future<void> deleteHouse(String houseId) async {
    // Önce bu eve bağlı kullanıcıları kontrol et
    final usersInHouse = await _firestore
        .collection(AppConstants.usersCollection)
        .where('houseId', isEqualTo: houseId)
        .get();

    if (usersInHouse.docs.isNotEmpty) {
      throw Exception('Bu eve bağlı kullanıcılar var. Önce kullanıcıları başka eve taşıyın.');
    }

    await _firestore
        .collection(AppConstants.housesCollection)
        .doc(houseId)
        .delete();
  }

  // ============ KULLANICI İŞLEMLERİ ============

  /// Tüm kullanıcıları getir (totalPoints'e göre sıralı)
  Stream<List<AppUser>> getUsersStream() {
    return _firestore
        .collection(AppConstants.usersCollection)
        .orderBy('totalPoints', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList());
  }

  /// Bir eve ait kullanıcıları getir (grup içi sıralama - totalPoints)
  Stream<List<AppUser>> getHouseUsersStream(String houseId) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .where('houseId', isEqualTo: houseId)
        .orderBy('totalPoints', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList());
  }

  /// Kullanıcı güncelle
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .update(data);
  }

  /// Kullanıcıyı başka eve taşı
  Future<void> moveUserToHouse(String userId, String oldHouseId, String newHouseId) async {
    final batch = _firestore.batch();

    // Kullanıcının evini güncelle
    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(userId),
      {'houseId': newHouseId},
    );

    // Eski evin üye sayısını azalt
    batch.update(
      _firestore.collection(AppConstants.housesCollection).doc(oldHouseId),
      {'memberCount': FieldValue.increment(-1)},
    );

    // Yeni evin üye sayısını artır
    batch.update(
      _firestore.collection(AppConstants.housesCollection).doc(newHouseId),
      {'memberCount': FieldValue.increment(1)},
    );

    await batch.commit();
  }

  // ============ OKUMA İŞLEMLERİ ============

  /// Sayfa tamamla
  Future<void> completePage({
    required String userId,
    required String houseId,
    required int pageNumber,
    required int currentPage,
    required int totalPagesRead,
  }) async {
    final batch = _firestore.batch();

    // Sonraki sayfa hesapla (604'ten sonra 1'e dön)
    final nextPage = currentPage >= AppConstants.totalQuranPages ? 1 : currentPage + 1;

    // Kullanıcı verilerini güncelle
    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(userId),
      {
        'currentPage': nextPage,
        'totalPagesRead': totalPagesRead + 1,
        'lastReadAt': Timestamp.now(),
      },
    );

    // Evin toplam puanını artır
    batch.update(
      _firestore.collection(AppConstants.housesCollection).doc(houseId),
      {'totalPoints': FieldValue.increment(1)},
    );

    // Okuma logu ekle (1 sayfa = 1 puan)
    batch.set(
      _firestore.collection(AppConstants.readingLogsCollection).doc(),
      ReadingLog(
        id: '',
        userId: userId,
        houseId: houseId,
        pageCount: 1,
        repeatCount: 1,
        points: 1,
        timestamp: DateTime.now(),
        pageNumber: pageNumber,
      ).toFirestore(),
    );

    await batch.commit();
  }

  /// Esnek okuma kaydı ekle (cüz/sure/sayfa aralığı + tekrar)
  /// Puan = pageCount * repeatCount; hem kullanıcı hem grup anında güncellenir.
  Future<void> addReadingEntry({
    required String userId,
    required String houseId,
    required int pageCount,
    required int repeatCount,
  }) async {
    if (pageCount < 1 || repeatCount < 1 || repeatCount > 10) {
      throw ArgumentError('pageCount >= 1, repeatCount 1-10 olmalı');
    }
    final points = pageCount * repeatCount;
    final batch = _firestore.batch();

    final logRef = _firestore.collection(AppConstants.readingLogsCollection).doc();
    batch.set(logRef, ReadingLog(
      id: logRef.id,
      userId: userId,
      houseId: houseId,
      pageCount: pageCount,
      repeatCount: repeatCount,
      points: points,
      timestamp: DateTime.now(),
    ).toFirestore());

    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(userId),
      {
        'totalPagesRead': FieldValue.increment(pageCount),
        'totalPoints': FieldValue.increment(points),
        'lastReadAt': Timestamp.now(),
      },
    );

    if (houseId.isNotEmpty) {
      batch.update(
        _firestore.collection(AppConstants.housesCollection).doc(houseId),
        {'totalPoints': FieldValue.increment(points)},
      );
    }

    await batch.commit();
  }

  /// Okuma kaydını sil (yanlış ekleme çıkarma). Kullanıcı ve ev puanları güncellenir.
  Future<void> deleteReadingEntry({
    required String logId,
    required String userId,
  }) async {
    final logRef = _firestore
        .collection(AppConstants.readingLogsCollection)
        .doc(logId);
    final logDoc = await logRef.get();
    if (!logDoc.exists) {
      throw Exception('Kayıt bulunamadı');
    }
    final log = ReadingLog.fromFirestore(logDoc);
    if (log.userId != userId) {
      throw Exception('Bu kaydı silme yetkiniz yok');
    }

    final batch = _firestore.batch();
    batch.delete(logRef);
    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(log.userId),
      {
        'totalPagesRead': FieldValue.increment(-log.pageCount),
        'totalPoints': FieldValue.increment(-log.points),
      },
    );
    if (log.houseId.isNotEmpty) {
      batch.update(
        _firestore.collection(AppConstants.housesCollection).doc(log.houseId),
        {'totalPoints': FieldValue.increment(-log.points)},
      );
    }
    await batch.commit();
  }

  /// Kullanıcının okuma loglarını getir
  Stream<List<ReadingLog>> getUserReadingLogs(String userId, {int limit = 50}) {
    return _firestore
        .collection(AppConstants.readingLogsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReadingLog.fromFirestore(doc)).toList());
  }

  /// Evin okuma loglarını getir
  Stream<List<ReadingLog>> getHouseReadingLogs(String houseId, {int limit = 100}) {
    return _firestore
        .collection(AppConstants.readingLogsCollection)
        .where('houseId', isEqualTo: houseId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => ReadingLog.fromFirestore(doc)).toList());
  }

  // ============ LEADERBOARD ============

  /// Sıralama için evleri getir
  Stream<List<House>> getLeaderboard() {
    return _firestore
        .collection(AppConstants.housesCollection)
        .snapshots()
        .map((snapshot) {
      final houses = snapshot.docs.map((doc) => House.fromFirestore(doc)).toList();
      // Kişi başı puana göre sırala (totalPoints + bonusPoints / memberCount)
      houses.sort((a, b) => b.pointsPerPerson.compareTo(a.pointsPerPerson));
      return houses;
    });
  }

  // ============ İSTATİSTİKLER ============

  /// Toplam istatistikler
  Future<Map<String, int>> getGlobalStats() async {
    final usersSnapshot = await _firestore
        .collection(AppConstants.usersCollection)
        .get();
    
    final housesSnapshot = await _firestore
        .collection(AppConstants.housesCollection)
        .get();

    int totalPages = 0;
    for (final doc in usersSnapshot.docs) {
      totalPages += (doc.data()['totalPagesRead'] as int?) ?? 0;
    }

    return {
      'totalUsers': usersSnapshot.docs.length,
      'totalHouses': housesSnapshot.docs.length,
      'totalPagesRead': totalPages,
      'totalHatims': totalPages ~/ AppConstants.totalQuranPages,
    };
  }

  // ============ ORTAK OKUMA SİSTEMİ ============

  /// Sayfa koleksiyonu adı
  static const String _pagesCollection = 'pages';

  /// Tüm sayfa atamalarını stream olarak getir
  Stream<List<PageAssignment>> getPageAssignmentsStream() {
    return _firestore
        .collection(_pagesCollection)
        .orderBy('pageNumber')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PageAssignment.fromFirestore(doc)).toList());
  }

  /// Tek bir sayfanın durumunu getir
  Future<PageAssignment?> getPageAssignment(int pageNumber) async {
    final doc = await _firestore
        .collection(_pagesCollection)
        .doc(pageNumber.toString())
        .get();
    
    if (!doc.exists) {
      // Sayfa henüz oluşturulmamış, müsait demek
      return PageAssignment(pageNumber: pageNumber);
    }
    
    return PageAssignment.fromFirestore(doc);
  }

  /// Tek bir sayfanın stream'i
  Stream<PageAssignment> getPageAssignmentStream(int pageNumber) {
    return _firestore
        .collection(_pagesCollection)
        .doc(pageNumber.toString())
        .snapshots()
        .map((doc) {
          if (!doc.exists) {
            return PageAssignment(pageNumber: pageNumber);
          }
          return PageAssignment.fromFirestore(doc);
        });
  }

  /// Müsait olan ilk sayfayı bul
  /// Öncelik: Tamamlanmamış ve (kimsede olmayan VEYA timeout olmuş)
  Future<int?> findNextAvailablePage() async {
    final now = DateTime.now();
    final timeoutThreshold = now.subtract(PageAssignment.lockTimeout);

    debugPrint('🔍 Müsait sayfa aranıyor...');

    try {
      // Tüm sayfaları getir (index gerektirmeyen basit sorgu)
      final snapshot = await _firestore
          .collection(_pagesCollection)
          .get();

      debugPrint('📊 DB\'de ${snapshot.docs.length} sayfa kaydı var');

      // Mevcut sayfa durumlarını map'e çevir
      final pageStates = <int, PageAssignment>{};
      for (final doc in snapshot.docs) {
        final assignment = PageAssignment.fromFirestore(doc);
        pageStates[assignment.pageNumber] = assignment;
      }

      int completedCount = 0;
      int inProgressCount = 0;

      // 1'den 604'e kadar kontrol et
      for (int i = 1; i <= AppConstants.totalQuranPages; i++) {
        final assignment = pageStates[i];
        
        // Sayfa henüz DB'de yok = müsait
        if (assignment == null) {
          debugPrint('✅ Sayfa $i müsait (DB\'de yok)');
          return i;
        }
        
        // Sayfa tamamlanmış = atla
        if (assignment.isCompleted) {
          completedCount++;
          continue;
        }
        
        // Sayfa kimsede değil = müsait
        if (assignment.currentReaderId == null) {
          debugPrint('✅ Sayfa $i müsait (kilit yok)');
          return i;
        }
        
        // Timeout olmuş = müsait
        if (assignment.readingStartedAt != null &&
            assignment.readingStartedAt!.isBefore(timeoutThreshold)) {
          debugPrint('✅ Sayfa $i müsait (timeout)');
          return i;
        }
        
        inProgressCount++;
      }

      debugPrint('❌ Müsait sayfa yok: $completedCount tamamlandı, $inProgressCount okunuyor');
      return null;
    } catch (e) {
      debugPrint('❌ Sayfa arama hatası: $e');
      return null;
    }
  }

  /// Sayfayı kullanıcıya ata (kilitle)
  Future<bool> claimPage({
    required int pageNumber,
    required String userId,
    required String houseId,
  }) async {
    final docRef = _firestore.collection(_pagesCollection).doc(pageNumber.toString());
    
    try {
      // Transaction ile atomic güncelleme
      return await _firestore.runTransaction<bool>((transaction) async {
        final doc = await transaction.get(docRef);
        
        PageAssignment? current;
        if (doc.exists) {
          current = PageAssignment.fromFirestore(doc);
          
          // Sayfa zaten tamamlanmış
          if (current.isCompleted) {
            return false;
          }
          
          // Sayfa başkasında ve timeout olmamış
          if (current.currentReaderId != null &&
              current.currentReaderId != userId &&
              current.isBeingRead) {
            return false;
          }
        }
        
        // Sayfayı kilitle
        final assignment = PageAssignment(
          pageNumber: pageNumber,
          isCompleted: false,
          currentReaderId: userId,
          currentReaderHouseId: houseId,
          readingStartedAt: DateTime.now(),
        );
        
        transaction.set(docRef, assignment.toFirestore());
        return true;
      });
    } catch (e) {
      return false;
    }
  }

  /// Sayfayı tamamla
  Future<void> completePageGlobal({
    required int pageNumber,
    required String userId,
    required String houseId,
  }) async {
    final batch = _firestore.batch();
    final docRef = _firestore.collection(_pagesCollection).doc(pageNumber.toString());

    // Sayfayı tamamlandı olarak işaretle
    batch.set(docRef, {
      'pageNumber': pageNumber,
      'isCompleted': true,
      'completedByUserId': userId,
      'completedByHouseId': houseId,
      'completedAt': Timestamp.now(),
      'currentReaderId': null,
      'currentReaderHouseId': null,
      'readingStartedAt': null,
    });

    // Kullanıcı istatistiklerini güncelle (1 sayfa = 1 puan)
    batch.update(
      _firestore.collection(AppConstants.usersCollection).doc(userId),
      {
        'totalPagesRead': FieldValue.increment(1),
        'totalPoints': FieldValue.increment(1),
        'lastReadAt': Timestamp.now(),
      },
    );

    // Evin puanını artır
    if (houseId.isNotEmpty) {
      batch.update(
        _firestore.collection(AppConstants.housesCollection).doc(houseId),
        {'totalPoints': FieldValue.increment(1)},
      );
    }

    // Okuma logu ekle (1 sayfa = 1 puan)
    batch.set(
      _firestore.collection(AppConstants.readingLogsCollection).doc(),
      ReadingLog(
        id: '',
        userId: userId,
        houseId: houseId,
        pageCount: 1,
        repeatCount: 1,
        points: 1,
        timestamp: DateTime.now(),
        pageNumber: pageNumber,
      ).toFirestore(),
    );

    await batch.commit();
  }

  /// Sayfa kilidini serbest bırak (iptal)
  Future<void> releasePageLock(int pageNumber, String userId) async {
    final docRef = _firestore.collection(_pagesCollection).doc(pageNumber.toString());
    
    await _firestore.runTransaction((transaction) async {
      final doc = await transaction.get(docRef);
      
      if (!doc.exists) return;
      
      final current = PageAssignment.fromFirestore(doc);
      
      // Sadece kilitleyen kullanıcı serbest bırakabilir
      if (current.currentReaderId != userId) return;
      
      // Kilidi kaldır
      transaction.update(docRef, {
        'currentReaderId': null,
        'currentReaderHouseId': null,
        'readingStartedAt': null,
      });
    });
  }

  /// Global okuma istatistikleri
  Future<GlobalReadingStats> getGlobalReadingStats() async {
    final snapshot = await _firestore
        .collection(_pagesCollection)
        .get();

    int completed = 0;
    int inProgress = 0;
    final now = DateTime.now();
    final timeoutThreshold = now.subtract(PageAssignment.lockTimeout);

    for (final doc in snapshot.docs) {
      final assignment = PageAssignment.fromFirestore(doc);
      
      if (assignment.isCompleted) {
        completed++;
      } else if (assignment.currentReaderId != null &&
                 assignment.readingStartedAt != null &&
                 assignment.readingStartedAt!.isAfter(timeoutThreshold)) {
        inProgress++;
      }
    }

    return GlobalReadingStats(
      totalPages: AppConstants.totalQuranPages,
      completedPages: completed,
      inProgressPages: inProgress,
      availablePages: AppConstants.totalQuranPages - completed - inProgress,
    );
  }

  /// Global okuma istatistikleri stream
  Stream<GlobalReadingStats> getGlobalReadingStatsStream() {
    return _firestore
        .collection(_pagesCollection)
        .snapshots()
        .map((snapshot) {
      int completed = 0;
      int inProgress = 0;
      final now = DateTime.now();
      final timeoutThreshold = now.subtract(PageAssignment.lockTimeout);

      for (final doc in snapshot.docs) {
        final assignment = PageAssignment.fromFirestore(doc);
        
        if (assignment.isCompleted) {
          completed++;
        } else if (assignment.currentReaderId != null &&
                   assignment.readingStartedAt != null &&
                   assignment.readingStartedAt!.isAfter(timeoutThreshold)) {
          inProgress++;
        }
      }

      return GlobalReadingStats(
        totalPages: AppConstants.totalQuranPages,
        completedPages: completed,
        inProgressPages: inProgress,
        availablePages: AppConstants.totalQuranPages - completed - inProgress,
      );
    });
  }
}
