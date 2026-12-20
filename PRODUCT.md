# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

## Stack

Flutter 3.50.3 + Supabase PostgreSQL + `wa.me` deep links (free MVP WhatsApp delivery; no paid gateway).

## Users

- **Pegawai / Kasir Bengkel (satu-satunya pengguna aplikasi):** Siswa/petugas TKR/TKRO Teaching Factory SMK Negeri Pasirian (*Widya Margatama*). Menerima mobil pelanggan, mengelola antrian, melakukan transaksi kasir Tunai/QRIS statis, mengatur katalog jasa/oli/sparepart & stok, memantau laporan harian, dan mengirim nota serta pengingat ganti oli lewat WhatsApp (`wa.me`).
- **Pelanggan (tanpa aplikasi):** Tidak mengunduh aplikasi; cukup menerima nota dan pengingat ganti oli langsung di WhatsApp mereka.

## Product Purpose

Menggantikan pencatatan manual bengkel sekolah dengan **satu aplikasi kasir POS mobile yang sederhana dan cepat** bagi pegawai, dilengkapi pencatatan jadwal ganti oli dan pengingat 1-tap via WhatsApp (`628...`).

## Operating Context

- Ruang bengkel mobil sekolah semi-outdoor, terang di siang hari; layar kontras tinggi, cepat dipindai, nyaman satu tangan.
- Perangkat Android (`390×844` baseline); pratinjau cepat lewat Chrome Web (`390×844`).
- Pengiriman nota & pengingat memakai tautan gratis `wa.me`.
- Tidak ada aplikasi pelanggan terpisah, printer thermal Bluetooth, payment gateway dinamis, booking online, atau pemisahan peran mekanik/guru.

## Capabilities and Constraints

- 1 aplikasi terfokus: **AutoPas** (`P1` PIN, `P2` Beranda, `P3` Antrian, `P3b` Terima Mobil, `P4` Kasir 1/2, `P5` Bayar 2/2, `P7` Transaksi Berhasil, `P7b` Pratinjau WhatsApp, `P8` Katalog & Stok CRUD, `P9` Laporan & Pengingat, `P10` Tambah/Edit Item, `ReceiptDetailScreen`).
- Aturan pengingat oli: Semi-Sintetik/Mineral `+5.000 km / +6 bulan`, Full Sintetik `+10.000 km / +12 bulan` (mana tercapai lebih dulu). Status: `Aman` (`>1.000 km & >30 hari`), `Segera Ganti` (`1–1.000 km` atau `1–30 hari`), `Lewat Jadwal` (`≤0 km` atau `≤0 hari`).
- Pembayaran hanya **Tunai** dan **QRIS statis**.
- Bahasa seluruh antarmuka: **Bahasa Indonesia**.

## Brand Commitments

- **Nama & Institusi:** AutoPas — Bengkel Mobil TKR/TKRO, Teaching Factory SMK Negeri Pasirian (*Widya Margatama*).
- **Aset wajib:** Lambang resmi SMK Negeri Pasirian (`autopas_app/assets/images/smkn_pasirian.png`).
- **Aksen merah** (`#C81E24`) sebagai identitas sekolah/brand di atas kanvas terang *Papan Tarif & Jadwal Bengkel* (`#F7F6F2`).
