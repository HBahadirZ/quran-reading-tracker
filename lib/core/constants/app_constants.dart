/// Uygulama sabitleri
class AppConstants {
  // Kuran sayfa sayısı
  static const int totalQuranPages = 579;

  // Kuran sayfa URL şablonu
  // Örnek: https://www.mp3quran.net/api/quran_pages_arabic/001.png
  static String getQuranPageUrl(int pageNumber) {
    final paddedNumber = pageNumber.toString().padLeft(3, '0');
    return 'https://www.mp3quran.net/api/quran_pages_arabic/$paddedNumber.png';
  }

  // Firestore koleksiyon isimleri
  static const String usersCollection = 'users';
  static const String housesCollection = 'houses';
  static const String readingLogsCollection = 'readingLogs';

  // Roller
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';

  // Animasyon süreleri
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
}

/// Firestore veri modeli açıklamaları
/// 
/// users/{userId}:
///   - email: String
///   - displayName: String
///   - role: String ('admin' | 'user')
///   - houseId: String (referans)
///   - currentPage: int (1-604)
///   - totalPagesRead: int
///   - createdAt: Timestamp
///   - lastReadAt: Timestamp?
/// 
/// houses/{houseId}:
///   - name: String
///   - description: String?
///   - color: String (hex renk kodu)
///   - iconName: String (material icon ismi)
///   - totalPoints: int (toplam puan - manuel düzeltmeler dahil)
///   - bonusPoints: int (admin tarafından eklenen bonus)
///   - createdAt: Timestamp
///   - memberCount: int
/// 
/// readingLogs/{logId}:
///   - userId: String
///   - houseId: String
///   - pageNumber: int
///   - timestamp: Timestamp
