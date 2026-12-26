import 'package:cloud_firestore/cloud_firestore.dart';

/// Sayfa durumu - ortak okuma sistemi için
class PageAssignment {
  final int pageNumber;
  final bool isCompleted;
  final String? completedByUserId;
  final String? completedByHouseId;
  final DateTime? completedAt;
  final String? currentReaderId;
  final String? currentReaderHouseId;
  final DateTime? readingStartedAt;

  const PageAssignment({
    required this.pageNumber,
    this.isCompleted = false,
    this.completedByUserId,
    this.completedByHouseId,
    this.completedAt,
    this.currentReaderId,
    this.currentReaderHouseId,
    this.readingStartedAt,
  });

  /// 15 dakikalık timeout süresi
  static const Duration lockTimeout = Duration(minutes: 15);

  /// Sayfa şu anda müsait mi?
  bool get isAvailable {
    if (isCompleted) return false;
    if (currentReaderId == null) return true;
    if (readingStartedAt == null) return true;
    
    // 15 dk geçtiyse müsait
    final elapsed = DateTime.now().difference(readingStartedAt!);
    return elapsed > lockTimeout;
  }

  /// Sayfa şu anda okunuyor mu (ve timeout olmamış)?
  bool get isBeingRead {
    if (isCompleted) return false;
    if (currentReaderId == null) return false;
    if (readingStartedAt == null) return false;
    
    final elapsed = DateTime.now().difference(readingStartedAt!);
    return elapsed <= lockTimeout;
  }

  /// Kalan süre (saniye)
  int get remainingSeconds {
    if (readingStartedAt == null) return 0;
    final elapsed = DateTime.now().difference(readingStartedAt!);
    final remaining = lockTimeout - elapsed;
    return remaining.isNegative ? 0 : remaining.inSeconds;
  }

  factory PageAssignment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;
    if (data == null) {
      return PageAssignment(pageNumber: int.parse(doc.id));
    }
    
    return PageAssignment(
      pageNumber: data['pageNumber'] ?? int.parse(doc.id),
      isCompleted: data['isCompleted'] ?? false,
      completedByUserId: data['completedByUserId'],
      completedByHouseId: data['completedByHouseId'],
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      currentReaderId: data['currentReaderId'],
      currentReaderHouseId: data['currentReaderHouseId'],
      readingStartedAt: (data['readingStartedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'pageNumber': pageNumber,
      'isCompleted': isCompleted,
      'completedByUserId': completedByUserId,
      'completedByHouseId': completedByHouseId,
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'currentReaderId': currentReaderId,
      'currentReaderHouseId': currentReaderHouseId,
      'readingStartedAt': readingStartedAt != null ? Timestamp.fromDate(readingStartedAt!) : null,
    };
  }

  PageAssignment copyWith({
    int? pageNumber,
    bool? isCompleted,
    String? completedByUserId,
    String? completedByHouseId,
    DateTime? completedAt,
    String? currentReaderId,
    String? currentReaderHouseId,
    DateTime? readingStartedAt,
    bool clearCurrentReader = false,
  }) {
    return PageAssignment(
      pageNumber: pageNumber ?? this.pageNumber,
      isCompleted: isCompleted ?? this.isCompleted,
      completedByUserId: completedByUserId ?? this.completedByUserId,
      completedByHouseId: completedByHouseId ?? this.completedByHouseId,
      completedAt: completedAt ?? this.completedAt,
      currentReaderId: clearCurrentReader ? null : (currentReaderId ?? this.currentReaderId),
      currentReaderHouseId: clearCurrentReader ? null : (currentReaderHouseId ?? this.currentReaderHouseId),
      readingStartedAt: clearCurrentReader ? null : (readingStartedAt ?? this.readingStartedAt),
    );
  }
}

/// Global okuma durumu özeti
class GlobalReadingStats {
  final int totalPages;
  final int completedPages;
  final int inProgressPages;
  final int availablePages;

  const GlobalReadingStats({
    this.totalPages = 604,
    this.completedPages = 0,
    this.inProgressPages = 0,
    this.availablePages = 604,
  });

  double get progressPercentage => (completedPages / totalPages) * 100;
  int get completedHatims => completedPages ~/ totalPages;
}
