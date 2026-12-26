import 'package:cloud_firestore/cloud_firestore.dart';

/// Okuma logu modeli - Esnek kayıt: sayfa sayısı + tekrar çarpanı
/// Puan = pageCount * repeatCount
class ReadingLog {
  final String id;
  final String userId;
  final String houseId;
  /// Okunan sayfa sayısı (cüz/sure/aralık sonucu)
  final int pageCount;
  /// Tekrar sayısı (1-10)
  final int repeatCount;
  /// Hesaplanan puan: pageCount * repeatCount
  final int points;
  final DateTime timestamp;
  /// Eski format uyumluluğu: tek sayfa kaydı (opsiyonel)
  final int? pageNumber;

  const ReadingLog({
    required this.id,
    required this.userId,
    required this.houseId,
    required this.pageCount,
    required this.repeatCount,
    required this.points,
    required this.timestamp,
    this.pageNumber,
  });

  /// Firestore'dan okuma (eski format: sadece pageNumber varsa pageCount=1, repeatCount=1)
  factory ReadingLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final pageNum = data['pageNumber'] as int?;
    final pageCountVal = data['pageCount'] as int?;
    final repeatCountVal = data['repeatCount'] as int?;

    int pageCount = pageCountVal ?? 1;
    int repeatCount = repeatCountVal ?? 1;
    if (pageNum != null && pageCountVal == null) {
      pageCount = 1;
      repeatCount = 1;
    }
    final points = data['points'] as int? ?? (pageCount * repeatCount);

    return ReadingLog(
      id: doc.id,
      userId: data['userId'] ?? '',
      houseId: data['houseId'] ?? '',
      pageCount: pageCount,
      repeatCount: repeatCount,
      points: points,
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      pageNumber: pageNum,
    );
  }

  /// Firestore'a yazma
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'houseId': houseId,
      'pageCount': pageCount,
      'repeatCount': repeatCount,
      'points': points,
      'timestamp': Timestamp.fromDate(timestamp),
      if (pageNumber != null) 'pageNumber': pageNumber,
    };
  }

  @override
  String toString() {
    return 'ReadingLog(id: $id, userId: $userId, houseId: $houseId, pageCount: $pageCount, repeatCount: $repeatCount, points: $points, timestamp: $timestamp)';
  }
}
