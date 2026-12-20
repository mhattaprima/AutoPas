# AutoPas — Teaching Factory TKRO SMK Negeri Pasirian

Ekosistem mobile app **AutoPas** (*Flutter + Supabase + `wa.me`*) terdiri dari dua aplikasi terpisah dalam satu basis kode:

- **AutoPas POS** (wajib pegawai): antrian walk-in termasuk pelanggan **tanpa aplikasi**, kasir checkout Tunai/QRIS statis, manajemen katalog jasa/oli/sparepart beserta harga, laporan harian, dan pengiriman nota/pengingat oli lewat `wa.me`.
- **AutoPas Customer** (opsional pelanggan): login nama + nomor WhatsApp, pengingat ganti oli (`+5.000 km / 6 bln` atau `+10.000 km / 12 bln`), update odometer manual, dan riwayat nota digital.

## Struktur Folder

- `autopas_app/` — proyek Flutter (`android`, `web`)
  - `lib/main.dart` — launcher demo gabungan (berbagi satu state POS & Customer)
  - `lib/main_pos.dart` — entrypoint khusus APK/Web **AutoPas POS**
  - `lib/main_customer.dart` — entrypoint khusus APK/Web **AutoPas Customer**
- `supabase/schema.sql` — 7 tabel PostgreSQL, constraint, index, RLS, dan RPC `complete_pos_transaction`
- `supabase/seed.sql` — data awal Teaching Factory SMKN Pasirian

## Menjalankan Aplikasi (Mode Demo Lokal / Tanpa Supabase)

```powershell
cd c:\AutoPas\autopas_app
flutter pub get
flutter run -t lib/main.dart         # Launcher POS + Customer
flutter run -t lib/main_pos.dart     # Khusus POS
flutter run -t lib/main_customer.dart # Khusus Customer
```

Kredensial demo:
- **PIN Kasir POS (`P1`)**: `123456` (Rizky Pratama · Kasir TKR)
- **OTP Customer (`C2`)**: `123456` (contoh akun tersambung: Budi Santoso, `0812-3456-7890`)

## Menghubungkan ke Supabase Live

1. Buat project baru di [Supabase](https://supabase.com).
2. Jalankan `supabase/schema.sql`, lalu `supabase/seed.sql` di **SQL Editor**.
3. Jalankan Flutter dengan `--dart-define`:

```powershell
flutter run -t lib/main.dart `
  --dart-define=SUPABASE_URL=https://PROJECT_ID.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Untuk build APK terpisah:

```powershell
flutter build apk -t lib/main_pos.dart --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
flutter build apk -t lib/main_customer.dart --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## Jalur Upgrade WhatsApp (`wa.me` → Gateway Otomatis)

Saat ini MVP memakai tautan gratis `https://wa.me/628...` (`Rp 0/bulan`) sehingga tidak butuh API key. Jika nanti ingin kirim OTP & pengingat oli otomatis dari server:

1. Buat Supabase Edge Function `send-wa` yang memanggil **Fonnte** (murah/unofficial) atau **Meta WhatsApp Cloud API** (resmi).
2. Ganti kode OTP demo di `lib/features/customer/c2_login_wa.dart` dengan pemanggilan Edge Function tersebut.
3. Ganti kebijakan RLS demo di `supabase/schema.sql` dengan kebijakan berbasis `auth.uid()` / peran kasir.

## Pengujian

```powershell
cd c:\AutoPas\autopas_app
flutter analyze
flutter test
```
