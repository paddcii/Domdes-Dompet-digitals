# Dompetku — Personal Finance App (Flutter)

Fitur: Dashboard, Dompet, Transaksi (cari + filter), Scan Struk (OCR + parser + Review),
saran kategori otomatis, Budget (peringatan 80%), Statistik, Transaksi Berulang, PIN + biometrik, backup lokal.

## Cara menjalankan
Butuh Flutter >= 3.35 (memakai `initialValue` pada DropdownButtonFormField dan `Color.withValues`).

```bash
flutter create --org com.contoh --project-name dompetku dompetku_app
cd dompetku_app
# salin pubspec.yaml, folder lib/ dan test/ dari proyek ini (timpa yang ada)
flutter pub get
flutter run
```
Bila ada konflik versi paket: `flutter pub upgrade --major-versions`, lalu sesuaikan bila API paket berubah.

## Konfigurasi Android (wajib)
1. `android/app/build.gradle(.kts)`: set `minSdk = 23`.
2. `MainActivity` harus memakai `FlutterFragmentActivity` (syarat `local_auth`):
   ```kotlin
   package com.contoh.dompetku_app
   import io.flutter.embedding.android.FlutterFragmentActivity
   class MainActivity : FlutterFragmentActivity()
   ```
3. `android/app/src/main/AndroidManifest.xml`:
   ```xml
   <uses-permission android:name="android.permission.USE_BIOMETRIC"/>
   ```
   dan pada tag `<application>` tambahkan `android:allowBackup="false"` agar database/foto struk tidak ikut backup otomatis.

## Struktur
```
lib/
├── core/      constants, theme, routes, utils, state (FinanceProvider, AuthProvider)
├── data/      database (SQLite), models, repositories, services (OCR, parser, auth, recurring)
├── features/  dashboard, transactions, receipt_scanner, wallets, budgets, analytics, recurring, settings
├── shared/    widgets, components
└── main.dart
```

## Catatan
- Nominal disimpan sebagai integer rupiah.
- Saldo dompet dihitung dari saldo awal + total transaksi (tidak disimpan terpisah, jadi selalu konsisten).
- Parser struk berbasis heuristik; selalu lewat halaman Review sebelum disimpan.
- Foto struk disimpan di penyimpanan privat aplikasi. PIN disimpan sebagai hash + salt di Android Keystore.
- Cloud sync belum dibuat (sesuai rencana: setelah versi offline stabil).
