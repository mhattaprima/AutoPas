# AutoPas — Kasir Bengkel SMK Negeri Pasirian

Aplikasi mobile **AutoPas** (*Flutter + Supabase + `wa.me`*) dirancang khusus untuk **pegawai/kasir Teaching Factory TKRO SMK Negeri Pasirian** (*Widya Margatama*). Aplikasi pelanggan terpisah tidak digunakan—pelanggan cukup menerima nota digital dan pengingat ganti oli langsung lewat **WhatsApp (`wa.me`)**.

## Fitur Utama (Fokus Pegawai)

- **PIN Login Kasir (`P1`)**: akses cepat staf (demo: `123456`, Rizky Pratama).
- **Beranda Operasional (`P2`)**: omzet hari ini, tombol utama `+ Transaksi Baru` dan `Terima Mobil`, ringkasan antrian/stok tipis, serta **pengingat ganti oli dengan tombol `WA` 1-tap**.
- **Antrian Servis (`P3`) & Terima Mobil (`P3b`)**: filter `Menunggu / Dikerjakan / Selesai`, quick-pick pelanggan lama untuk isi form otomatis, tombol aksi jelas (`Mulai`, `Bayar →`, `Nota`, `WA`).
- **Kasir 2 Langkah (`P4` → `P5`)**:
  1. Pilih mobil pelanggan, cari layanan/oli/sparepart, tambah item dengan kontrol `− qty +`.
  2. Cek odometer, pilih preset ganti oli (muncul otomatis jika ada oli di keranjang), diskon opsional, bayar Tunai/QRIS statis, lalu hitung kembalian.
- **Nota & WhatsApp (`P7`, `P7b`, `ReceiptDetailScreen`)**: kirim nota dan pengingat ganti oli langsung ke `wa.me` (gratis) atau salin teks.
- **Katalog & Stok CRUD (`P8`, `P10`)**: pencarian, filter kategori/stok tipis, tambah/edit/hapus item (konfirmasi hapus), quick `− qty +` stok, **SKU opsional** (dibuat otomatis jika dikosongkan).
- **Laporan & Pengingat (`P9`)**: filter tanggal (`Semua`, `Hari Ini`, `7 Hari`, `Pilih Tanggal`), grafik rasio QRIS vs Tunai, riwayat transaksi lengkap dengan tanggal/jam & detail nota, serta tab `Perlu Diingatkan` dengan tombol `WA` 1-tap.

## Struktur Folder

- `autopas_app/` — proyek Flutter (`android`, `web`)
  - `lib/main.dart` — entrypoint tunggal **AutoPas** (langsung masuk layar PIN kasir)
  - `lib/features/pos/` — seluruh layar operasional pegawai
- `supabase/schema.sql` — 7 tabel PostgreSQL, constraint, index, RLS, dan RPC `complete_pos_transaction`
- `supabase/seed.sql` — data awal Teaching Factory SMKN Pasirian

## Menjalankan Aplikasi (Demo Lokal / Tanpa Supabase)

```powershell
cd autopas_app
flutter pub get
flutter run -d chrome -t lib/main.dart   # Pratinjau cepat (DevTools F12 → 390×844)
flutter run -t lib/main.dart             # Android / Emulator
```

PIN demo kasir: `123456`.

## Menghubungkan ke Supabase Live

1. Buat project baru di [Supabase](https://supabase.com).
2. Jalankan `supabase/schema.sql`, lalu `supabase/seed.sql` di **SQL Editor**.
3. Jalankan atau build APK dengan `--dart-define`:

```powershell
flutter run -t lib/main.dart `
  --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY

flutter build apk --release -t lib/main.dart `
  --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

## Pengujian

```powershell
cd autopas_app
flutter analyze
flutter test
```

## Arsitektur Database & Catatan Keamanan (MVP)

- **Skema PostgreSQL (`supabase/schema.sql`):** terdiri dari 7 tabel ternormalisasi dengan `CHECK` constraint (format nomor WhatsApp, tahun kendaraan, odometer non-negatif), indeks pencarian, relasi foreign key, serta fungsi transaksi atomik RPC `complete_pos_transaction`.
- **Row Level Security (RLS):** seluruh tabel sudah mengaktifkan RLS. Untuk tahap **MVP / demo lokal**, policy masih bersifat permisif (`using (true) with check (true)`) agar kasir dapat mencoba alur end-to-end tanpa setup akun staf. Untuk **deploy produksi**, policy wajib diperketat berbasis autentikasi staf (`auth.uid()`) dan pembagian peran (`kasir` / `admin`).
- **Kredensial:** gunakan `--dart-define` saat build/run; jangan commit `SUPABASE_URL` atau key sensitif ke repositori.
