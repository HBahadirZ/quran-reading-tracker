# Firebase ile Deploy Rehberi

Bu rehber, Kuran Okuma Takip uygulamasını Firebase Hosting üzerinden yayınlamak için adım adım talimatları içerir.

---

## 1. Gereksinimler

- **Node.js** (v14+) — [nodejs.org](https://nodejs.org)
- **Flutter SDK** — `flutter --version` ile kontrol edin
- **Firebase hesabı** — [console.firebase.google.com](https://console.firebase.google.com)

---

## 2. Firebase CLI Kurulumu

PowerShell veya CMD açın:

```powershell
npm install -g firebase-tools
```

Kurulumu kontrol edin:

```powershell
firebase --version
```

---

## 3. Firebase'e Giriş ve Proje Seçimi

### Giriş yapın

```powershell
firebase login
```

Tarayıcı açılacak; Google hesabınızla giriş yapın.

> Oturum süresi dolduysa: `firebase login --reauth`

### Projeyi seçin

Proje klasörüne gidin ve Firebase projesini atayın:

```powershell
cd D:\Projects\Ramazan

firebase use ramazan-53030
```

İlk kez kullanıyorsanız:

```powershell
firebase use --add
```

Listeden `ramazan-53030` seçin; bu işlem `.firebaserc` dosyasını oluşturur.

---

## 4. Flutter Web Build

Uygulamayı production için derleyin:

```powershell
cd D:\Projects\Ramazan

flutter clean
flutter pub get
flutter build web
```

Build tamamlandığında `build/web` klasörü oluşur. `firebase.json` bu klasörü zaten `public` olarak kullanacak şekilde ayarlı.

---

## 5. Firebase'e Deploy

### Sadece Hosting (Web uygulaması)

```powershell
firebase deploy --only hosting
```

### Hosting + Firestore Kuralları

```powershell
firebase deploy --only hosting,firestore:rules
```

### Sadece Firestore kuralları

**Doğru komut** (tek `rules` yetmez):

```powershell
firebase deploy --only firestore:rules
```

> **Not:** `firebase deploy --only rules` çalışmaz; hedef `firestore:rules` olmalı.

### Firestore indeksleri ("the query requires an index")

Bu hata, bileşik sorgular için indeks tanımlı olmadığında çıkar. Projede `firestore.indexes.json` tanımlı; indeksleri deploy edin:

```powershell
firebase deploy --only firestore:indexes
```

İndekslerin oluşması birkaç dakika sürebilir. Kurallar ve indeksleri birlikte deploy etmek için:

```powershell
firebase deploy --only firestore
```

### Tüm servisler (hosting, firestore, vb.)

```powershell
firebase deploy
```

---

## 6. Deploy Sonrası

Komutlar bittikten sonra örneğe benzer bir çıktı görürsünüz:

```
✔  Deploy complete!

Hosting URL:
```

Bu URL’den uygulamanıza erişebilirsiniz. Özel domain kullanmak isterseniz Firebase Console → Hosting → “Add custom domain” adımlarını takip edin.

---

## 7. Hızlı Deploy (Tek Komut)

Tüm süreci tek seferde çalıştırmak için:

```powershell
cd D:\Projects\Ramazan
flutter build web
firebase deploy --only hosting
```

---

## 8. Olası Sorunlar ve Çözümler

### "No currently active project"

```powershell
firebase use ramazan-53030
```

### "Your credentials are no longer valid"

```powershell
firebase login --reauth
firebase use ramazan-53030
```

### "The query requires an index" (Firestore)

Firestore bileşik sorguları için indeks gerekir. Projede `firestore.indexes.json` dosyası var. Deploy edin:

```powershell
firebase deploy --only firestore:indexes
```

Birkaç dakika sonra indeksler hazır olur; uygulamayı yenileyin.

### "firebase deploy --only rules" çalışmıyor

Sadece kuralları deploy etmek için doğru komut:

```powershell
firebase deploy --only firestore:rules
```

### "LegacyJavaScriptObject is not a subtype of type DiagnosticsNode" (Flutter web)

Bu hata Flutter web’de widget inspector ile ilgili bilinen bir uyumsuzluktan kaynaklanır. Uygulama çalışıyor olsa bile konsolda görünebilir.

**Çözümler:**

1. **Profile veya release modda çalıştırın** (inspector kapalı olur, hata genelde kaybolur):
   ```powershell
   flutter run -d chrome --profile
   ```
   veya
   ```powershell
   flutter run -d chrome --release
   ```

2. **Web’i release modda test edin:**
   ```powershell
   flutter build web
   ```
   Sonra `build/web` içeriğini yerel bir sunucu ile açın veya deploy edip canlıda deneyin.

3. Flutter’ı güncel sürüme yükseltin: `flutter upgrade`

### "build/web bulunamadı"

Önce Flutter web build alın:

```powershell
flutter build web
```

### Sayfa yenileyince 404

`firebase.json` içinde `rewrites` zaten tanımlı. Deploy’u tekrarlayın:

```powershell
firebase deploy --only hosting
```

### Flutter build hataları

```powershell
flutter clean
flutter pub get
flutter build web
```

---

## 9. Firebase Console Kontrolleri

Deploy sonrası Firebase Console’da şunları kontrol edin:

1. **Hosting**  
   [Firebase Console → Hosting](https://console.firebase.google.com)  
   - Yayınlanan sürüm ve domain’ler

2. **Authentication → Authorized domains**  
   - `ramazan-53030.web.app` ve `ramazan-53030.firebaseapp.com` ekli olmalı  
   - Özel domain kullanıyorsanız onu da ekleyin

3. **Firestore → Rules**  
   - Kuralların deploy edildiğinden emin olun:  
     `firebase deploy --only firestore:rules`

---

## 10. Özet Komut Listesi

| Adım | Komut |
|------|--------|
| Giriş | `firebase login` |
| Proje seç | `firebase use ramazan-53030` |
| Build | `flutter build web` |
| Hosting deploy | `firebase deploy --only hosting` |
| Firestore kuralları | `firebase deploy --only firestore:rules` |

---

**Uygulama URL’i:** `https://ramazan-53030.web.app`  
(Proje adına göre Firebase’in verdiği URL değişebilir; deploy çıktısındaki “Hosting URL” satırına bakın.)
