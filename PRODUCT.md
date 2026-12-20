# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack

Flutter 3.50.3 + Supabase PostgreSQL + `wa.me` deep links (free MVP WhatsApp delivery; no paid gateway).

## Users

- **Pegawai / Kasir Bengkel (wajib):** Siswa/petugas TKR/TKRO Teaching Factory SMK Negeri Pasirian (*Widya Margatama*). Menginput antrian walk-in (termasuk pelanggan tanpa aplikasi), memilih jasa/oli/part, memproses pembayaran Tunai/QRIS statis, mengelola katalog & harga, dan mengirim nota/pengingat oli via WhatsApp.
- **Pelanggan Bengkel (opsional):** Pemilik mobil yang servis di SMKN Pasirian. Mungkin tidak pernah mengunduh aplikasi; jika mengunduh, memakai nama + nomor WhatsApp untuk melihat status pengingat ganti oli, memperbarui odometer manual, dan membuka nota digital.

## Product Purpose

Menggantikan pencatatan manual bengkel sekolah dengan kasir POS mobile yang cepat dan pengingat ganti oli otomatis yang tersinkron lewat nomor WhatsApp Indonesia (`628...`), tanpa mewajibkan pelanggan memasang aplikasi.

## Positioning

Satu ekosistem Teaching Factory SMK Negeri Pasirian di mana nota kasir dan jadwal ganti oli otomatis terhubung ke pelanggan lewat nomor WhatsApp saja—berfungsi penuh baik untuk walk-in tanpa aplikasi maupun pengguna aplikasi Customer.

## Operating Context

- Ruang bengkel mobil sekolah semi-outdoor, terang di siang hari; layar harus tetap sangat kontras, cepat dipindai, dan nyaman dioperasikan satu tangan.
- Perangkat Android (`390×844` baseline), sering berpindah cepat antara antrian fisik, pemeriksaan odometer di kabin, dan meja kasir.
- Pelanggan menerima nota & pengingat lewat tautan `wa.me` (gratis).
- Tidak ada printer thermal Bluetooth, payment gateway dinamis, booking online pelanggan, atau pemisahan peran mekanik/guru.

## Capabilities and Constraints

- 2 aplikasi terpisah berbagi satu design system & repositori Flutter: **AutoPas POS** (`P1`–`P10`, `P3b`, `P7b`) dan **AutoPas Customer** (`C1`–`C8`).
- Aturan pengingat oli: Semi-Sintetik/Mineral `+5.000 km / +6 bulan`, Full Sintetik `+10.000 km / +12 bulan` (mana tercapai lebih dulu). Status: `Aman` (`>1.000 km & >30 hari`), `Segera Ganti` (`1–1.000 km` atau `1–30 hari`), `Lewat Jadwal` (`≤0 km` atau `≤0 hari`).
- Pembayaran hanya **Tunai** dan **QRIS statis**.
- Bahasa seluruh antarmuka: **Bahasa Indonesia**.
- Cakupan redesign saat ini di FigCraft: 4 layar kunci (`C3`, `P2`, `P3`, `P4`) + Design System Board sebagai patokan sebelum diterapkan ke 16 layar sisanya.

## Brand Commitments

- **Nama & Institusi:** AutoPas — Bengkel Mobil TKR/TKRO, Teaching Factory SMK Negeri Pasirian (*Widya Margatama*).
- **Aset wajib:** Lambang resmi SMK Negeri Pasirian (`autopas_app/assets/images/smkn_pasirian.png`).
- **Aksen merah wajib dipertahankan** sebagai identitas sekolah/brand, namun komposisi warna dan permukaan terang bebas dirombak total (tidak lagi terikat header hitam pekat di semua layar).
- **Layar terang & kontras tinggi** untuk penggunaan siang hari di bengkel.

## Evidence on Hand

- Lambang transparan SMKN Pasirian: `autopas_app/assets/images/smkn_pasirian.png`.
- File desain FigCraft aktif: `C:\Users\Hatta\Autopas.figcraft` (4 halaman, 20 layar — menjadi referensi perilaku/isi sekaligus anti-reference visual).
- Aplikasi Flutter berjalan & teruji: `autopas_app/` (data sintetis Teaching Factory: Budi Santoso `N 1428 YF`, Brio `N 1752 YB`, Xpander `N 1089 YZ`, Innova `N 1190 ZA`, Pak Slamet `N 1604 YK`, omzet harian `Rp 1.485.000`).
- Tidak ada foto bengkel asli atau QRIS asli saat ini (gunakan label sintetis/placeholder yang jelas bila diperlukan).

## Product Principles

1. **Cepat dipindai di bawah cahaya siang:** Angka odometer, plat nomor, status oli, dan harga harus langsung terbaca dalam sekejap tanpa kontainer kartu berlebihan.
2. **Walk-in tanpa aplikasi setara dengan pengguna aplikasi:** Alur kasir tidak pernah memperlambat staf karena pelanggan tidak mengunduh aplikasi.
3. **Kejujuran mekanis, bebas hiasan:** Setiap warna, ikon, dan garis melayani status atau tindakan nyata—tidak ada dekorasi warna-warni yang saling berebut perhatian.
4. **Satu tangan, satu ritme:** Aksi utama konsisten di zona ibu jari; kontrol identik pada baris katalog/antrian punya bentuk yang selalu sama.
