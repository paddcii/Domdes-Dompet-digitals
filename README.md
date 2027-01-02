# 💰 Dompetku — Personal Finance App
#

**Dompetku** adalah aplikasi pengelola keuangan pribadi berbasis Android yang dikembangkan menggunakan **Flutter** dan dirancang untuk membantu pengguna mencatat, mengelola, serta memantau kondisi keuangan secara lebih praktis dan terorganisir.

Aplikasi ini mengusung konsep *offline-first*, sehingga data keuangan dapat dikelola langsung melalui perangkat tanpa memerlukan koneksi internet maupun akun cloud. Dengan berbagai fitur otomatisasi, Dompetku membantu menyederhanakan proses pencatatan pengeluaran, pengelolaan anggaran, hingga analisis kebiasaan finansial.

## ✨ Fitur Utama

### 📊 1. Dashboard
- Ringkasan kondisi keuangan secara keseluruhan.
- Informasi total saldo, pemasukan, dan pengeluaran.
- Ikhtisar aktivitas transaksi terbaru.
- Tampilan informasi keuangan yang mudah dipahami.

### 👛 2. Manajemen Dompet
- Membuat dan mengelola beberapa dompet keuangan.
- Menentukan saldo awal setiap dompet.
- Memantau saldo berdasarkan aktivitas transaksi.
- Memisahkan pencatatan keuangan berdasarkan dompet.

### 💳 3. Manajemen Transaksi
- Mencatat pemasukan dan pengeluaran.
- Pencarian transaksi berdasarkan informasi tertentu.
- Filter transaksi berdasarkan kategori dan jenis.
- Pengelompokan transaksi agar lebih terorganisir.

### 📸 4. Scan Struk Otomatis
- Memindai struk belanja menggunakan teknologi OCR.
- Mengekstrak informasi transaksi dari gambar struk.
- Memproses teks menggunakan parser berbasis heuristik.
- Memberikan rekomendasi kategori transaksi secara otomatis.
- Menyediakan halaman review untuk memeriksa dan mengoreksi hasil pemindaian sebelum disimpan.

### 🏷️ 5. Rekomendasi Kategori Otomatis
- Menganalisis informasi transaksi.
- Memberikan saran kategori berdasarkan deskripsi transaksi.
- Membantu mempercepat proses pencatatan keuangan.

### 🎯 6. Manajemen Budget
- Membuat anggaran berdasarkan kategori pengeluaran.
- Memantau penggunaan anggaran secara berkala.
- Memberikan peringatan ketika penggunaan budget mencapai 80%.
- Membantu mengontrol pengeluaran agar tetap sesuai rencana.

### 📈 7. Statistik dan Analisis Keuangan
- Visualisasi pemasukan dan pengeluaran.
- Analisis pengeluaran berdasarkan kategori.
- Ringkasan aktivitas keuangan berdasarkan periode.
- Membantu memahami pola dan kebiasaan pengeluaran.

### 🔄 8. Transaksi Berulang
- Mengelola transaksi rutin secara otomatis.
- Mendukung pencatatan pengeluaran atau pemasukan berulang.
- Membantu mengingat transaksi yang dilakukan secara berkala.

### 🔐 9. Keamanan Aplikasi
- Perlindungan aplikasi menggunakan PIN.
- Mendukung autentikasi biometrik.
- Penyimpanan PIN dalam bentuk hash dan salt.
- Memanfaatkan Android Keystore untuk perlindungan data autentikasi.

### 💾 10. Backup Lokal
- Mendukung pencadangan data secara lokal.
- Menyimpan data tanpa bergantung pada layanan cloud.
- Memberikan kontrol lebih besar kepada pengguna atas data keuangannya.

---

## 🛠️ Teknologi yang Digunakan

| Teknologi | Kegunaan |
|---|---|
| Flutter | Framework pengembangan aplikasi |
| Dart | Bahasa pemrograman utama |
| SQLite | Database lokal |
| OCR | Ekstraksi teks dari gambar struk |
| Local Authentication | Autentikasi PIN dan biometrik |
| Android Keystore | Perlindungan informasi autentikasi |

## 🏗️ Arsitektur dan Struktur Proyek

Proyek Dompetku menggunakan struktur modular untuk memisahkan logika bisnis, pengelolaan data, tampilan antarmuka, dan komponen pendukung.

```text
lib/
├── core/
│   ├── constants/
│   ├── theme/
│   ├── routes/
│   ├── utils/
│   └── state/
│
├── data/
│   ├── database/
│   ├── models/
│   ├── repositories/
│   └── services/
│
├── features/
│   ├── dashboard/
│   ├── transactions/
│   ├── receipt_scanner/
│   ├── wallets/
│   ├── budgets/
│   ├── analytics/
│   ├── recurring/
│   └── settings/
│
├── shared/
│   ├── widgets/
│   └── components/
│
└── main.dart
```

## 🔒 Prinsip Pengelolaan Data

Dompetku dirancang dengan beberapa prinsip utama dalam pengelolaan data:

- **Offline-First:** Seluruh aktivitas utama aplikasi dapat dilakukan tanpa koneksi internet.
- **Local Storage:** Data transaksi dan informasi keuangan disimpan menggunakan database SQLite.
- **Consistent Balance:** Saldo dompet dihitung berdasarkan saldo awal ditambah seluruh perubahan transaksi, sehingga tidak perlu menyimpan saldo secara terpisah.
- **Receipt Privacy:** Foto struk disimpan di penyimpanan privat aplikasi.
- **Secure Authentication:** Informasi PIN dilindungi menggunakan mekanisme hash dan salt.
- **Manual Review:** Hasil pemindaian struk harus melalui proses pemeriksaan sebelum masuk ke database.

## 🚀 Roadmap Pengembangan

Pengembangan Dompetku dilakukan secara bertahap dengan fokus pada stabilitas dan pengalaman pengguna.

- [x] Perancangan struktur aplikasi modular.
- [x] Konsep pengelolaan keuangan berbasis lokal.
- [x] Perancangan fitur pencatatan transaksi.
- [x] Perancangan sistem pemindaian struk dan review.
- [x] Perancangan sistem keamanan PIN dan biometrik.
- [ ] Penyempurnaan dan pengujian seluruh fitur.
- [ ] Optimasi performa dan pengalaman pengguna.
- [ ] Pengembangan sinkronisasi cloud.
- [ ] Pengembangan fitur ekspor laporan keuangan.

## 🎯 Tujuan Pengembangan

Dompetku dikembangkan sebagai solusi pengelolaan keuangan pribadi yang sederhana, praktis, dan terintegrasi. Melalui kombinasi pencatatan transaksi, pemindaian struk otomatis, pengelolaan anggaran, dan analisis keuangan, aplikasi ini diharapkan dapat membantu pengguna membangun kebiasaan finansial yang lebih teratur.

---

**Dompetku — Kelola Uang, Pahami Pengeluaran, Rencanakan Masa Depan.**