# 📦 Stok Plus - Manajemen Stok Cerdas

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.16+-blue.svg" alt="Flutter">
  <img src="https://img.shields.io/badge/Firebase-10.0+-orange.svg" alt="Firebase">
  <img src="https://img.shields.io/badge/Platform-Android-green.svg" alt="Platform">
  <img src="https://img.shields.io/badge/Version-1.0.0-brightgreen.svg" alt="Version">
</p>

**Stok Plus** - Aplikasi manajemen stok dengan Fitur scan barcode, prediksi stok habis, notifikasi, dan analisis penjualan.

---

## ✨ Fitur Utama

| Fitur | Deskripsi |
|-------|-----------|
| Dashboard | Total produk, stok, status online/offline |
| Produk Terlaris | 5 produk dengan penjualan tertinggi |
| Grafik Penjualan | Filter: Hari Ini, 7 Hari, 30 Hari, Bulan Ini |
| CRUD Produk | Tambah, edit, hapus, detail produk |
| Scan Barcode | Transaksi cepat dengan scan |
| 2 Mode Perhitungan | Akumulasi Total & Window 7 Hari |
| Prediksi Stok Habis | Perhitungan otomatis |
| Status Peringatan | Peringatan stok kritis (≤ 3 hari) |

---

## 🧪 Hasil Pengujian (50 Test Case)

| Modul | Test | Pass | % |
|-------|------|------|---|
| Koneksi Firebase | 4 | 4 | 100% |
| CRUD Produk | 5 | 5 | 100% |
| Transaksi | 5 | 5 | 100% |
| Perhitungan & Prediksi | 6 | 6 | 100% |
| Dashboard & Grafik | 7 | 7 | 100% |
| Grafik Per Produk | 5 | 5 | 100% |
| Notifikasi | 3 | 3 | 100% |
| UI/UX | 5 | 5 | 100% |
| Form | 4 | 4 | 100% |
| Performa | 6 | 6 | 100% |
| **TOTAL** | **50** | **50** | **100%** |

### ✅ Kesimpulan: Aplikasi SIAP DIGUNAKAN

---

## 📋 Detail Pengujian

### 1. Koneksi & Firebase (4/4 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-01 | Inisialisasi Firebase | ✅ |
| TC-02 | Mode Online | ✅ |
| TC-03 | Mode Offline | ✅ |
| TC-04 | Sinkronisasi Offline | ✅ |

### 2. CRUD Produk (5/5 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-05 | Tambah Produk | ✅ |
| TC-06 | Validasi Field Kosong | ✅ |
| TC-07 | Edit Produk | ✅ |
| TC-08 | Hapus Produk | ✅ |
| TC-09 | Detail Produk | ✅ |

### 3. Transaksi (5/5 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-10 | Transaksi Manual | ✅ |
| TC-11 | Scan Barcode (Produk Ada) | ✅ |
| TC-12 | Scan Barcode (Produk Tidak Ada) | ✅ |
| TC-13 | Riwayat Transaksi | ✅ |
| TC-14 | Stok Kritis Transaksi | ✅ |

### 4. Perhitungan & Prediksi (6/6 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-15 | Mode Akumulasi | ✅ |
| TC-16 | Mode Window 7H | ✅ |
| TC-17 | Prediksi Habis Akurat | ✅ |
| TC-18 | Status Stok Aman | ✅ |
| TC-19 | Status Hampir Habis | ✅ |
| TC-20 | Status Stok Kritis | ✅ |

### 5. Dashboard & Grafik (7/7 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-21 | Total Produk | ✅ |
| TC-22 | Total Stok | ✅ |
| TC-23 | Produk Terlaris | ✅ |
| TC-24 | Filter "Hari Ini" | ✅ |
| TC-25 | Filter "7 Hari" | ✅ |
| TC-26 | Filter "30 Hari" | ✅ |
| TC-27 | Filter "Bulan Ini" | ✅ |

### 6. Grafik Per Produk (5/5 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-28 | Buka Grafik | ✅ |
| TC-29 | Total Penjualan | ✅ |
| TC-30 | Rata-rata/hari | ✅ |
| TC-31 | Penjualan Tertinggi | ✅ |
| TC-32 | Data Transaksi | ✅ |

### 7. Notifikasi (3/3 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-33 | Stok Kritis | ✅ |
| TC-34 | Tidak Spam | ✅ |

### 8. UI/UX (5/5 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-35 | Bottom Navigation | ✅ |
| TC-36 | Responsif Landscape | ✅ |
| TC-37 | Overflow Teks | ✅ |
| TC-38 | Tema Warna | ✅ |
| TC-39 | Dark Mode | ✅ |

### 9. Form (4/4 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-41 | Input Nominal | ✅ |
| TC-42 | Validasi Field Kosong | ✅ |
| TC-43 | Reset Form | ✅ |
| TC-44 | Auto Pindah Tab | ✅ |

### 10. Performa (6/6 ✅)

| ID | Skenario | Status |
|----|----------|--------|
| TC-45 | Loading < 3 detik | ✅ |
| TC-46 | Scroll Lancar | ✅ |
| TC-47 | Memory Usage | ✅ |
| TC-48 | Crash Handling | ✅ |
| TC-49 | Data Persistence | ✅ |
| TC-50 | Splash Screen | ✅ |

---

## 🛠️ Teknologi

| Teknologi | Fungsi |
|-----------|--------|
| Flutter | UI Framework |
| Firebase Firestore | Database |
| Mobile Scanner | Scan barcode |
| FL Chart | Grafik |
| Connectivity Plus | Deteksi koneksi |
| Local Notifications | Notifikasi |

---

## 📁 Struktur Project
