import 'package:cloud_firestore/cloud_firestore.dart';

/// Kullanıcı modeli
class AppUser {
  final String id;
  final String email;
  final String displayName;
  final String role; // 'admin' veya 'user'
  final String? houseId;
  final int currentPage;
  final int totalPagesRead;
  /// Toplam puan (sayfa × tekrar toplamı) - sıralama için
  final int totalPoints;
  final DateTime createdAt;
  final DateTime? lastReadAt;

  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
    this.houseId,
    this.currentPage = 1,
    this.totalPagesRead = 0,
    this.totalPoints = 0,
    required this.createdAt,
    this.lastReadAt,
  });

  bool get isAdmin => role == 'admin';
  bool get isUser => role == 'user';

  /// Firestore'dan okuma
  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final houseIdValue = data['houseId'];
    // Boş string, "null" string'i veya null'ı null'a çevir
    final houseId = (houseIdValue == null || 
                    houseIdValue == '' || 
                    houseIdValue == 'null' || 
                    houseIdValue.toString().toLowerCase() == 'null') 
        ? null 
        : houseIdValue as String?;
    
    return AppUser(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'] ?? 'Kullanıcı',
      role: data['role'] ?? 'user',
      houseId: houseId,
      currentPage: data['currentPage'] ?? 1,
      totalPagesRead: data['totalPagesRead'] ?? 0,
      totalPoints: data['totalPoints'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastReadAt: (data['lastReadAt'] as Timestamp?)?.toDate(),
    );
  }

  /// Firestore'a yazma
  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'role': role,
      'houseId': houseId,
      'currentPage': currentPage,
      'totalPagesRead': totalPagesRead,
      'totalPoints': totalPoints,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastReadAt': lastReadAt != null ? Timestamp.fromDate(lastReadAt!) : null,
    };
  }

  /// Kopyalama metodu
  AppUser copyWith({
    String? id,
    String? email,
    String? displayName,
    String? role,
    String? houseId,
    int? currentPage,
    int? totalPagesRead,
    int? totalPoints,
    DateTime? createdAt,
    DateTime? lastReadAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      role: role ?? this.role,
      houseId: houseId ?? this.houseId,
      currentPage: currentPage ?? this.currentPage,
      totalPagesRead: totalPagesRead ?? this.totalPagesRead,
      totalPoints: totalPoints ?? this.totalPoints,
      createdAt: createdAt ?? this.createdAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
    );
  }

  @override
  String toString() {
    return 'AppUser(id: $id, email: $email, displayName: $displayName, role: $role, houseId: $houseId, currentPage: $currentPage, totalPagesRead: $totalPagesRead, totalPoints: $totalPoints)';
  }
}
