import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';
import '../../core/constants/app_constants.dart';
import '../../firebase_options.dart';

/// Authentication servisi
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Mevcut kullanıcı stream'i
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Mevcut Firebase kullanıcısı
  User? get currentFirebaseUser => _auth.currentUser;

  /// Email/şifre ile giriş
  Future<AppUser?> signInWithEmail(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user != null) {
        return await getUserData(credential.user!.uid);
      }
      return null;
    } on FirebaseException catch (e) {
      throw Exception(_handleAuthError(e));
    }
  }

  /// Kullanıcı verilerini Firestore'dan al
  Future<AppUser?> getUserData(String userId) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .get();

      if (doc.exists) {
        return AppUser.fromFirestore(doc);
      }
      // Kullanıcı kaydı yoksa null döndür (hata değil)
      debugPrint('Kullanıcı kaydı bulunamadı: $userId');
      return null;
    } catch (e) {
      debugPrint('Kullanıcı verileri alınırken hata: $e');
      // Hata durumunda da null döndür, uygulama çalışmaya devam etsin
      return null;
    }
  }

  /// Kullanıcı stream'i (gerçek zamanlı)
  Stream<AppUser?> userStream(String userId) {
    return _firestore
        .collection(AppConstants.usersCollection)
        .doc(userId)
        .snapshots()
        .map((doc) => doc.exists ? AppUser.fromFirestore(doc) : null);
  }

  /// Çıkış yap
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// Admin tarafından yeni kullanıcı oluşturma
  /// İkinci bir Firebase App instance kullanarak admin oturumunu bozmadan kullanıcı oluşturur.
  Future<String?> createUserByAdmin({
    required String email,
    required String password,
    required String displayName,
    required String houseId,
    String role = 'user',
  }) async {
    FirebaseApp? tempApp;
    try {
      // Geçici bir Firebase App oluştur (admin oturumu bozulmasın)
      tempApp = await Firebase.initializeApp(
        name: 'tempUserCreation',
        options: DefaultFirebaseOptions.currentPlatform,
      );
      final tempAuth = FirebaseAuth.instanceFor(app: tempApp);

      // Yeni kullanıcı oluştur (geçici app üzerinden)
      final credential = await tempAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final newUserId = credential.user?.uid;

      if (newUserId != null) {
        // Kullanıcı verilerini Firestore'a kaydet (ana firestore instance ile, admin oturumunda)
        final newUser = AppUser(
          id: newUserId,
          email: email,
          displayName: displayName,
          role: role,
          houseId: houseId,
          currentPage: 1,
          totalPagesRead: 0,
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection(AppConstants.usersCollection)
            .doc(newUserId)
            .set(newUser.toFirestore());

        // Evin üye sayısını artır
        await _firestore
            .collection(AppConstants.housesCollection)
            .doc(houseId)
            .update({'memberCount': FieldValue.increment(1)});
      }

      // Geçici app'ten çıkış yap ve sil
      await tempAuth.signOut();
      await tempApp.delete();
      tempApp = null;

      return newUserId;
    } on FirebaseException catch (e) {
      // Hata durumunda geçici app'i temizle
      if (tempApp != null) {
        try {
          await tempApp.delete();
        } catch (_) {}
      }
      throw Exception(_handleAuthError(e));
    }
  }

  /// Auth hatalarını işle
  String _handleAuthError(FirebaseException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Bu email adresiyle kayıtlı kullanıcı bulunamadı.';
      case 'wrong-password':
        return 'Şifre hatalı.';
      case 'email-already-in-use':
        return 'Bu email adresi zaten kullanımda.';
      case 'weak-password':
        return 'Şifre çok zayıf. En az 6 karakter kullanın.';
      case 'invalid-email':
        return 'Geçersiz email adresi.';
      case 'user-disabled':
        return 'Bu hesap devre dışı bırakılmış.';
      case 'too-many-requests':
        return 'Çok fazla deneme yaptınız. Lütfen daha sonra tekrar deneyin.';
      default:
        return 'Bir hata oluştu: ${e.message}';
    }
  }
}
