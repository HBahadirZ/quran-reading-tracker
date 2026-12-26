# Kuran Okuma Takip Uygulaması 📖

Firebase (Auth & Firestore) tabanlı, Flutter Web ile geliştirilmiş Kuran okuma takip uygulaması.

## 🌟 Özellikler

### Kullanıcı Özellikleri
- 📚 Kuran sayfalarını görüntüleme (1-604 arası)
- ✅ Sayfa tamamlama ve ilerleme takibi
- 🏠 Ev (Takım) sistemi ile grup ilerlemesi
- 🏆 Gerçek zamanlı sıralama tablosu
- 📊 Kişisel istatistikler (okunan sayfa, hatim sayısı)

### Admin Özellikleri
- 🏠 Ev oluşturma ve yönetimi
- 👥 Kullanıcı ekleme ve yönetimi
- ⚙️ Ev puanlarını manuel ayarlama
- 📈 Global istatistikleri görüntüleme

## 🛠️ Teknolojiler

- **Flutter 3.x** - Cross-platform UI framework
- **Firebase Auth** - Kimlik doğrulama
- **Cloud Firestore** - Gerçek zamanlı veritabanı
- **Riverpod** - State management
- **GoRouter** - Navigasyon
- **Google Fonts** - Tipografi (Amiri & Cairo)

## 📁 Proje Yapısı

```
lib/
├── core/
│   ├── constants/       # Sabitler
│   ├── router/          # Navigasyon
│   └── theme/           # Tema ve renkler
├── data/
│   ├── models/          # Veri modelleri
│   ├── providers/       # Riverpod providers
│   └── services/        # Firebase servisleri
└── presentation/
    ├── screens/         # Ekranlar
    │   ├── admin/       # Admin paneli
    │   ├── auth/        # Giriş ekranı
    │   ├── leaderboard/ # Sıralama
    │   └── user/        # Kullanıcı ekranları
    └── widgets/         # Ortak widgetlar
```

## 🚀 Kurulum

### 1. Gereksinimler
- Flutter SDK (3.0 veya üzeri)
- Firebase projesi

### 2. Firebase Kurulumu

```bash
# Firebase CLI kurulumu
npm install -g firebase-tools

# Firebase'e giriş
firebase login

# FlutterFire CLI kurulumu
dart pub global activate flutterfire_cli

# Firebase yapılandırması
flutterfire configure
```

### 3. Bağımlılıkları Yükleme

```bash
flutter pub get
```

### 4. Uygulamayı Çalıştırma

```bash
# Web için
flutter run -d chrome

# Debug modunda
flutter run -d chrome --web-renderer html
```

## 🔥 Firestore Veri Yapısı

### Users Collection (`users/{userId}`)
```javascript
{
  email: string,
  displayName: string,
  role: 'admin' | 'user',
  houseId: string,
  currentPage: number,      // 1-604
  totalPagesRead: number,
  createdAt: timestamp,
  lastReadAt: timestamp | null
}
```

### Houses Collection (`houses/{houseId}`)
```javascript
{
  name: string,
  description: string | null,
  colorHex: string,         // '#1B5E20'
  iconName: string,         // 'mosque', 'star', etc.
  totalPoints: number,      // Okumadan gelen puanlar
  bonusPoints: number,      // Admin tarafından eklenen
  memberCount: number,
  createdAt: timestamp
}
```

### Reading Logs Collection (`readingLogs/{logId}`)
```javascript
{
  userId: string,
  houseId: string,
  pageNumber: number,
  timestamp: timestamp
}
```

## 🔒 Firestore Güvenlik Kuralları

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Kullanıcı kendi verisini okuyabilir
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        (request.auth.uid == userId || 
         get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin');
    }
    
    // Evler herkes tarafından okunabilir, sadece admin yazabilir
    match /houses/{houseId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Okuma logları
    match /readingLogs/{logId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
    }
  }
}
```

## 🎨 Tema

Uygulama yeşil ve altın tonlarında modern bir tasarıma sahiptir:

- **Ana Renk:** `#1B5E20` (Koyu Yeşil)
- **Vurgu Renk:** `#D4AF37` (Altın)
- **Font:** Amiri (başlıklar), Cairo (içerik)

## 📱 Ekran Görüntüleri

### Kullanıcı Dashboard
- Kişisel istatistikler
- Okumaya devam butonu
- İlerleme çubuğu
- Ev rozeti

### Okuma Ekranı
- Kuran sayfası görüntüleyici
- Sayfa navigasyonu
- "Sayfayı Tamamladım" butonu
- Slider ile hızlı sayfa geçişi

### Sıralama Tablosu
- Podyum görünümü (ilk 3)
- Tüm evlerin sıralaması
- Ev detayları

### Admin Paneli
- Global istatistikler
- Ev yönetimi
- Kullanıcı yönetimi
- Puan ayarlama

## 🤝 Katkıda Bulunma

1. Fork yapın
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit yapın (`git commit -m 'Add amazing feature'`)
4. Push yapın (`git push origin feature/amazing-feature`)
5. Pull Request açın

## 📝 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 🙏 Teşekkürler

- Kuran sayfaları için: [MP3Quran.net](https://mp3quran.net)
- Tasarım ilhamı: [Herkul.app](https://herkul.app/ortak-kuran)
