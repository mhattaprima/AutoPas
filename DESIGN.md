# Design System — AutoPas v2 (Papan Tarif & Jadwal Bengkel)

Status: **AutoPas v3 (fokus pegawai, tanpa aplikasi pelanggan) aktif di kode Flutter (`autopas_app/`) dan FigCraft Page 6 (`06 · AutoPas Staff v3`).** Page 5 (`05 · Redesign v2 · Papan Tarif`) dipertahankan sebagai arsip referensi.

## Visual Direction

Terang, kontras tinggi untuk ruang bengkel semi-outdoor siang hari (SMKN Pasirian, TKRO). Mengganti header hitam tebal + tumpukan kartu kotak dengan tata letak kolom lurus ber-hairline seperti papan jadwal & daftar harga bengkel Indonesia.

## Color Tokens

| Token | Hex | Peran |
|---|---|---|
| `ground` | `#F7F6F2` | Latar kanvas utama (kertas kapur terang) |
| `tonal` | `#EFECE5` | Baris terpilih (`P4`), strip ringkasan KPI (`P2`), footer bengkel (`C3`), header band sekunder (`P3`) |
| `surface` | `#FFFFFF` | Bottom navigation bar, bilah keranjang bawah (`P4`), kolom pencarian, tombol sekunder |
| `hairline` | `#D8D6CE` | Garis pemisah horizontal `1px` antarbaris & border kontrol halus |
| `anchor` | `#141619` | Garis jangkar `1px` di bawah blok hero / tab aktif |
| `ink.primary` | `#141619` | Teks utama, angka hero, plat nomor |
| `ink.secondary` | `#3D3D38` | Teks pendukung (`QRIS/Tunai`, nomor telepon, aturan) |
| `ink.muted` | `#5C5B55` | Meta baris, tanggal, tab tidak aktif (`>=6:1` di `#F7F6F2`) |
| `accent.crimson` | `#C81E24` | Aksi utama (CTA), tab & nav aktif, status lewat jadwal oli |
| `state.warn` | `#92400E` | Segera ganti oli (`1–1.000 km` / `1–30 hari`), stok tipis (`>=5.9:1` di `#EFECE5`) |
| `state.safe` | `#166534` | Lunas, aman, aksi WhatsApp (`>=6.0:1` di `#EFECE5`) |

## Typography

- **Display / Angka / Plat / Nota:** `Bahnschrift` (`Bold` / `SemiBold` / `Regular`), `features: { tnum: true }` di seluruh harga, odometer, plat nomor, tanggal, dan jam.
- **UI & Body:** `Figtree` (`Regular` / `Medium` / `SemiBold` / `Bold`).
- Skala utama:
  - Hero metric: `48–54px` Bold (`letterSpacing: -1.0..-1.2`)
  - Top bar / Screen title: `20–22px` Bold
  - Plat nomor baris utama: `15–19px` Bold
  - Judul baris / Nama item: `13.5–14px` SemiBold
  - Meta / subtitle: `11.5–12.5px` Regular/Medium
  - Bottom nav label: `11px` Bold (aktif) / Medium (inaktif)

## Shape & Layout Rules

- **Radius:** `8px` (CTA utama 48px, search input, cart button), `6px` (tombol baris `Kasir →`, `Mulai`, stepper `− / +`, `+ Tambah`), `4px` (vehicle plate switcher), `0px` (baris ledger full-bleed ber-hairline).
- **Touch targets:** Minimal `48px` untuk aksi utama dan zona nav (`64px` tinggi bottom nav).
- **Anti-AI-Slop Guards:**
  1. Tanpa header hitam pekat di tiap layar.
  2. Tanpa tumpukan kartu ber-border dan tanpa kotak peringatan duplikat di bawah hero (`C3`).
  3. Tanpa garis warna vertikal di sisi kiri kotak dan tanpa label eyebrow kapital di atas heading.
  4. Tanpa pil status warna-warni berlomba—gunakan titik status `7px` + teks semantik.
  5. Kontrol identik di seluruh baris katalog (`P4`: stepper `− qty +` saat dipilih, `+ Tambah` pada jalur kanan yang sama saat belum dipilih).
  6. Filter tab `P3` akurat (`Dikerjakan (2)` hanya menampilkan mobil yang sedang dikerjakan).
  7. Tanpa istilah aplikasi pelanggan (`AutoPas Customer`, `Tanpa App`, `Ganti Mode`).
