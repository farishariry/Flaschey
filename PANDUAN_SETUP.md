# 🌊 Flaschey — Panduan Setup untuk Pemula

## Apa yang sudah dibuat?

Project Flutter lengkap dengan semua screen utama:
- ✅ Splash Screen & Onboarding
- ✅ Login & Register
- ✅ Home Feed (BeReal-style)
- ✅ Kamera Trink
- ✅ Leaderboard
- ✅ Profil + Badge
- ✅ Tumbler Gallery
- ✅ Notifikasi
- ✅ Bottom Navigation
- ✅ Theme system (gampang ganti warna & font)

---

## Langkah 1 — Install Flutter

1. Buka https://flutter.dev/docs/get-started/install
2. Pilih sistem operasimu (Windows / Mac / Linux)
3. Ikuti panduan instalasi sampai `flutter doctor` tidak ada error merah

> **Cek apakah sudah terinstall:** buka terminal/command prompt, ketik `flutter doctor`

---

## Langkah 2 — Install Android Studio / VS Code

Pilih salah satu:

**Option A: VS Code (Lebih ringan, direkomendasikan)**
1. Download VS Code: https://code.visualstudio.com
2. Install extension "Flutter" dari marketplace VS Code
3. Install extension "Dart"

**Option B: Android Studio**
1. Download: https://developer.android.com/studio
2. Install plugin Flutter dari Settings > Plugins

---

## Langkah 3 — Buka project

```bash
# Di terminal, masuk ke folder project
cd flaschey

# Install semua package yang dibutuhkan
flutter pub get
```

---

## Langkah 4 — Copy font kamu

1. Buka folder `flaschey/assets/fonts/`
2. Copy file `.ttf` font kamu ke sana
3. Rename file sesuai nama di `pubspec.yaml`:
   - `AppFont-Regular.ttf`
   - `AppFont-Medium.ttf`
   - `AppFont-SemiBold.ttf`
   - `AppFont-Bold.ttf`

> Kalau font kamu cuma satu file, copy saja semua nama di atas dengan file yang sama.

**Atau ganti nama fontnya:**
Buka `lib/theme/app_text_styles.dart` → ganti `'AppFont'` dengan nama font kamu.

---

## Langkah 5 — Pasang warna brand kamu

Buka `lib/theme/app_colors.dart`, cari bagian:

```dart
static const Color primary = Color(0xFF1E90FF);
static const Color secondary = Color(0xFF00D4AA);
static const Color background = Color(0xFF0A0A0F);
```

Ganti nilai HEX dengan warna dari color palette kamu.

**Cara baca HEX:** Kalau warna kamu `#FF6B35`, maka tulis `Color(0xFFFF6B35)`.

---

## Langkah 6 — Pasang logo

Buka `lib/screens/auth/splash_screen.dart`, cari bagian:

```dart
// Uncomment baris di bawah setelah logo siap:
// child: ClipRRect(
//   borderRadius: BorderRadius.circular(28),
//   child: Image.asset('assets/images/logo.png'),
// ),
```

Hapus `//` di depan 3 baris tersebut, lalu copy logo kamu ke `assets/images/logo.png`.

---

## Langkah 7 — Jalankan app

```bash
# Pastikan ada emulator/device aktif (buka Android Studio > AVD Manager)
# Atau hubungkan HP Android dengan USB debugging aktif

flutter run
```

Kalau muncul list device, pilih yang kamu mau.

---

## Struktur folder

```
flaschey/
├── lib/
│   ├── main.dart              # Entry point
│   ├── theme/
│   │   ├── app_colors.dart    # ← GANTI WARNAMU DI SINI
│   │   ├── app_text_styles.dart # ← GANTI FONT DI SINI
│   │   └── app_theme.dart     # Konfigurasi theme Material
│   ├── routes/
│   │   └── app_router.dart    # Semua routing/navigasi
│   ├── screens/
│   │   ├── auth/              # Splash, Onboarding, Login, Register
│   │   ├── home/              # Feed utama
│   │   ├── trink/             # Kamera Trink
│   │   ├── leaderboard/       # Leaderboard harian
│   │   ├── profile/           # Profil + badge
│   │   ├── tumbler/           # Galeri tumbler
│   │   └── notifications/     # Notifikasi
│   └── widgets/
│       └── main_shell.dart    # Bottom navigation bar
├── assets/
│   ├── fonts/                 # ← Copy font kamu ke sini
│   └── images/                # ← Copy logo & gambar ke sini
└── pubspec.yaml               # Dependencies
```

---

## Next steps (backend Laravel)

Setelah UI selesai, kita akan:
1. Setup Laravel + MySQL di server/lokal
2. Buat endpoint API (login, register, post trink, feed, dll)
3. Connect Flutter ke API dengan package `dio`

---

## Pertanyaan?

Tanya ke Claude kapan saja! Sebutkan file mana yang ingin kamu ubah atau fitur apa yang ingin ditambahkan. 🚀
