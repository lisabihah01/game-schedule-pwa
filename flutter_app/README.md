# 🎮 GameSchedule — Flutter App

Aplikasi kolaboratif pengurusan jadual permainan dengan sistem Track Changes, notifikasi tempatan, dan penyegerakan masa nyata Firebase Firestore.

---

## ✅ Features

- 🔔 **Local Notifications** — Peringatan sebelum game bermula
- 🔄 **Track Changes** — Sistem cadangan perubahan seperti Microsoft Word
- ✅ **Accept / Reject** — Owner luluskan atau tolak perubahan
- 📅 **Weekly Calendar** — Paparan kalendar mingguan
- 📋 **Activity History** — Log semua tindakan
- 🔥 **Real-time Firebase Sync** — Semua pengguna lihat jadual yang sama
- 🎮 **Dark Gaming UI** — Material 3 dengan tema Purple + Blue

---

## 🚀 Setup Firebase (Wajib)

### Langkah 1 — Buat Projek Firebase

1. Pergi ke [console.firebase.google.com](https://console.firebase.google.com)
2. Klik **"Add project"** → Namakan projek (contoh: `game-schedule-app`)
3. Aktifkan **Firestore Database** (Start in test mode)
4. Aktifkan **Analytics** (optional)

### Langkah 2 — Install FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
```

### Langkah 3 — Configure Firebase

Dalam folder `flutter_app/`:

```bash
flutterfire configure --project=schedule-947ed
```

Ini akan auto-generate `lib/firebase_options.dart` dengan config sebenar.

### Langkah 4 — Enable Firebase dalam kod

Dalam `lib/main.dart`, uncomment:

```dart
import 'firebase_options.dart';
// ...
options: DefaultFirebaseOptions.currentPlatform,
```

### Langkah 5 — Enable Google Services plugin

**`android/app/build.gradle.kts`** — uncomment:
```kotlin
id("com.google.gms.google-services")
```

**`android/settings.gradle.kts`** — uncomment:
```kotlin
id("com.google.gms.google-services") version "4.4.2" apply false
```

---

## 📱 Cara Run

```bash
cd flutter_app
flutter pub get
flutter run
```

---

## 🗄️ Firestore Rules

Salin kandungan `firestore.rules` ke Firebase Console → Firestore → Rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /schedules/{id} { allow read, write: if true; }
    match /changeRequests/{id} { allow read, create, update: if true; }
    match /activityLogs/{id} { allow read, create: if true; }
  }
}
```

---

## 📁 Struktur Projek

```
lib/
├── app/
│   └── main_shell.dart          # Bottom navigation shell
├── core/
│   ├── constants/               # AppColors, AppTheme, AppStrings
│   ├── extensions/              # BuildContext extensions
│   ├── providers/               # Riverpod providers
│   ├── services/                # NotificationService, UserService
│   ├── utils/                   # DateFormatter
│   └── widgets/                 # GlassCard, AppButton, AppTextField
├── features/
│   ├── auth/                    # Onboarding screen
│   ├── dashboard/               # Dashboard screen
│   ├── schedule/                # Schedule CRUD
│   ├── change_request/          # Track Changes workflow
│   └── activity/                # Activity history
└── main.dart                    # Entry point
```

---

## 🎨 Colour Palette

| Warna | Hex | Guna |
|---|---|---|
| Primary Purple | `#7C3AED` | Butang, accent utama |
| Secondary Blue | `#2563EB` | Gradient, secondary |
| Accent Cyan | `#06B6D4` | Highlights |
| Background | `#0F0F1A` | Latar belakang |
| Track Added | `#22C55E` | Nilai baru (hijau) |
| Track Removed | `#EF4444` | Nilai lama (merah) |
| Track Pending | `#EAB308` | Menunggu kelulusan (kuning) |

---

## 👥 Permission System

| Tindakan | Owner | Member |
|---|---|---|
| Buat jadual | ✅ | ❌ |
| Edit jadual | ✅ | ❌ |
| Padam jadual | ✅ | ❌ |
| Cadangkan perubahan | ✅ | ✅ |
| Terima / Tolak cadangan | ✅ | ❌ |
| Lihat jadual | ✅ | ✅ |
| Lihat sejarah | ✅ | ✅ |
