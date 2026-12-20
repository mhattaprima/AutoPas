# AutoPas (Flutter + Supabase + wa.me) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the AutoPas mobile ecosystem (POS app for staff + optional Customer app) with Flutter, Supabase PostgreSQL schema/repository, and zero-cost `wa.me` WhatsApp delivery matching all 20 approved FigCraft screens.

**Architecture:** One clean Flutter project (`autopas_app/`) with two entrypoints (`main_pos.dart`, `main_customer.dart`) plus a shared demo switcher (`main.dart`). All screens read/write through an abstract `AutoPasRepository` backed by either `InMemoryAutoPasRepository` (default offline demo when no Supabase keys are passed) or `SupabaseAutoPasRepository` (live PostgreSQL via `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`).

**Tech Stack:** Flutter 3.50.3 / Dart 3.14.3, `flutter_riverpod`, `supabase_flutter`, `url_launcher`, `intl`, `google_fonts`, Supabase PostgreSQL (`supabase/schema.sql`, `supabase/seed.sql`).

**Spec:** Approved FigCraft design (`Autopas`, 4 pages / 20 screens) & [autopas_plan.md](file:///C:/Users/Hatta/.gemini/antigravity/brain/66eb5d36-cf8a-4aa6-868b-f2ed5c48cb21/autopas_plan.md).

## Global Constraints

- Domain: Mobil TKR/TKRO — Teaching Factory SMK Negeri Pasirian (*Widya Margatama*).
- Language: Bahasa Indonesia throughout UI labels, validation messages, WhatsApp templates, and README.
- Visual theme: Hybrid Merah–Hitam (`brand/crimson #D62828`, `brand/carbon #121318`, `brand/carbon-surface #1C1F26`, `brand/carbon-border #2B303B`, `bg/canvas #F5F6F8`, `bg/surface #FFFFFF`, `border/default #E2E5EB`, `school/gold #F2B01E`, `text/primary #111216`, `text/secondary #525866`, `text/muted #5B6270`).
- Status semantics (strict Red Anti-Collision Rule): Primary CTAs use solid `#D62828` + white text; Overdue oil alerts use tinted `#FEE2E2` + `#991B1B` text + left `#DC2626` stripe + triangle warning icon; Warn `#FEF3C7` / `#854D0E`; Safe `#DCFCE7` / `#15803D`; Working `#E0F2FE` / `#0369A1`.
- Typography: `Figtree` (headings/metrics/labels) + `Inter` (body/descriptions), tabular numerals (`FontFeature.tabularFigures()`) on all prices, odometers, dates, and invoice numbers.
- Radii: `6` (badges/plate), `10` (controls/buttons/inputs), `12` (cards); min button height `46–48`; spacing grid `4/8/12/16`.
- Oil reminder presets: Semi-Sintetik/Mineral `+5.000 km / +6 bulan`, Full Sintetik `+10.000 km / +12 bulan`; status thresholds: `Aman` (`remainingKm > 1000 && remainingDays > 30`), `Segera Ganti` (`remainingKm 1..1000 || remainingDays 1..30`), `Lewat Jadwal` (`remainingKm <= 0 || remainingDays <= 0`).
- Customer app is **optional**; WhatsApp delivery uses `wa.me` deep links (free, zero gateway API keys required in MVP). OTP in `C2` runs in labeled demo mode (`123456`) when no WA OTP gateway is configured.
- No payment gateway, no Bluetooth thermal printer, no online customer booking, no multi-role mechanic/teacher separation.

## Review Focus

1. **Indonesian WhatsApp number normalization** — inputs `0812-3456-7890`, `81234567890`, `+62 812 3456 7890`, `6281234567890` must all normalize to `6281234567890` for unique DB lookup and `https://wa.me/6281234567890`. (Pinned in Task 1.)
2. **Month-end target date arithmetic** — adding 6 months to `2026-08-31` must clamp safely to `2027-02-28`, never overflowing into March. (Pinned in Task 2.)
3. **Odometer rollback validation** — customer or cashier submitting an odometer lower than `last_odometer_km` must fail with a clear Indonesian error message and leave reminders untouched. (Pinned in Task 2 & Task 5.)
4. **Underpayment / over-discount guard** — cash received `< total` disables payment completion (no negative change), and discount `> subtotal` clamps final total to `0`. (Pinned in Task 3 & Task 7.)
5. **Non-oil service transactions** — completing a transaction containing only services/parts (e.g., Tune-Up or Rem) must still record the invoice, update `last_odometer_km`, mark queue `done`, and decrement part stock **without** creating or overwriting `oil_reminders`. (Pinned in Task 3.)

---

## File Map

```text
c:\AutoPas\
├── supabase\
│   ├── schema.sql
│   └── seed.sql
├── autopas_app\
│   ├── pubspec.yaml
│   ├── assets\images\smkn_pasirian.png
│   ├── lib\
│   │   ├── main.dart
│   │   ├── main_pos.dart
│   │   ├── main_customer.dart
│   │   ├── core\
│   │   │   ├── theme.dart
│   │   │   ├── format.dart
│   │   │   ├── wa.dart
│   │   │   └── widgets.dart
│   │   ├── data\
│   │   │   ├── models.dart
│   │   │   ├── oil_logic.dart
│   │   │   ├── seed_data.dart
│   │   │   ├── autopas_repository.dart
│   │   │   └── providers.dart
│   │   └── features\
│   │       ├── customer\ (customer_shell.dart, c1..c8)
│   │       └── pos\      (pos_shell.dart, p1..p10, p3b, p7b)
│   └── test\
│       ├── core_format_wa_test.dart
│       ├── oil_logic_test.dart
│       ├── repository_test.dart
│       ├── widgets_test.dart
│       ├── customer_flow_test.dart
│       └── pos_flow_test.dart
└── README.md
```

---

### Task 1: Project Scaffold, School Emblem Asset, Theme, Formatters & `wa.me` Builder

**Files:**
- Create: `autopas_app/` (via `flutter create`), `autopas_app/assets/images/smkn_pasirian.png` (copied from artifact scratch clean PNG)
- Create: `autopas_app/lib/core/theme.dart`, `autopas_app/lib/core/format.dart`, `autopas_app/lib/core/wa.dart`
- Modify: `autopas_app/pubspec.yaml` (add `flutter_riverpod`, `supabase_flutter`, `url_launcher`, `intl`, `google_fonts`, and register `assets/images/smkn_pasirian.png`)
- Test: `autopas_app/test/core_format_wa_test.dart`

**Interfaces:**
- Produces:
  - `AutoPasColors` static color constants (`crimson`, `crimsonDark`, `crimsonSoft`, `carbon`, `carbonSurface`, `carbonBorder`, `canvas`, `surface`, `border`, `borderStrong`, `textPrimary`, `textSecondary`, `textMuted`, `onDark`, `onDarkMuted`, `gold`, `safeFg`, `safeBg`, `warnFg`, `warnBg`, `dangerFg`, `dangerBg`, `infoFg`, `infoBg`) and `ThemeData buildAutoPasTheme()`.
  - `formatRupiah(int amount) -> String` (e.g. `"Rp 345.000"`), `formatKm(int km) -> String` (e.g. `"64.550 km"`), `formatDateId(DateTime d) -> String` (e.g. `"20 Jun 2027"`), `formatDateTimeId(DateTime d) -> String`.
  - `normalizeWaNumber(String raw) -> String` (returns `628...`), `buildWaUrl({required String phone, required String message}) -> Uri`, `buildReceiptWaMessage({required String customerName, required String invoiceNo, required String vehicleLabel, required String plateNo, required int odometerKm, required int total, required String paymentLabel, String? nextOilSummary, bool includeAppInvite = true}) -> String`, `buildOilReminderWaMessage({required String customerName, required String vehicleLabel, required String plateNo, required String oilStatusLabel, required String targetSummary, bool includeAppInvite = true}) -> String`.

- [ ] **Step 1:** Run `git init` in `c:\AutoPas` and `flutter create autopas_app --org id.sch.smknpasirian --platforms=android,web` (Android + Web makes local desktop/browser testing painless alongside APK builds). Copy SMKN Pasirian PNG asset to `autopas_app/assets/images/smkn_pasirian.png` and add dependencies to `pubspec.yaml`; run `flutter pub get`.
- [ ] **Step 2:** Write failing tests in `autopas_app/test/core_format_wa_test.dart` testing `formatRupiah(1485000) == 'Rp 1.485.000'`, `formatKm(64550) == '64.550 km'`, `formatDateId(DateTime(2027, 6, 20)) == '20 Jun 2027'`, `normalizeWaNumber` across `0812-3456-7890`, `81234567890`, `+62 812 3456 7890`, `6281234567890` all returning `'6281234567890'`, and `buildReceiptWaMessage` toggling `includeAppInvite`.
- [ ] **Step 3:** Run `flutter test test/core_format_wa_test.dart` (expect FAIL).
- [ ] **Step 4:** Implement `theme.dart`, `format.dart`, and `wa.dart` (use `Figtree`/`Inter` via `google_fonts` with safe system fallback).
- [ ] **Step 5:** Run `flutter test test/core_format_wa_test.dart` (expect PASS) and commit.

---

### Task 2: Domain Models, Oil-Change Logic & Seed Data

**Files:**
- Create: `autopas_app/lib/data/models.dart`, `autopas_app/lib/data/oil_logic.dart`, `autopas_app/lib/data/seed_data.dart`
- Test: `autopas_app/test/oil_logic_test.dart`

**Interfaces:**
- Produces:
  - Enums: `CatalogItemType { service, oil, part }`, `QueueStatus { waiting, working, done }`, `QueueSource { walkinNoApp, app }`, `PaymentMethod { cash, qris }`, `OilStatus { safe, warn, overdue }`.
  - Immutable model classes matching Page 4 schema: `Customer`, `Vehicle`, `OilReminder`, `CatalogItem`, `QueueItem`, `TransactionItem`, `TransactionRecord`.
  - `OilPreset` (`semiSynthetic`: `5000 km / 6 mo`, `fullSynthetic`: `10000 km / 12 mo`).
  - `DateTime addMonthsClamped(DateTime date, int months)`
  - `OilEvaluation evaluateOilReminder({required OilReminder reminder, required int currentOdometerKm, required DateTime today})` returning `{OilStatus status, int remainingKm, int remainingDays, double distanceProgress, double timeProgress, String label}` where `worst` of distance/time governs `status`.
  - `String? validateOdometerInput({required int inputKm, required int lastOdometerKm})` (returns Indonesian error string when `inputKm < lastOdometerKm`, else `null`).
  - `SeedData.initial()` containing exact FigCraft data (`Budi Santoso`, `Avanza N 1428 YF`, `Brio N 1752 YB`, `Xpander N 1089 YZ`, `Innova N 1190 ZA`, `Pak Slamet N 1604 YK`, 6 TKR services, oils, filters/parts, 5 sample transactions totalling `Rp 1.485.000` with `QRIS 810.000 / Tunai 675.000` split).

- [ ] **Step 1:** Write failing tests in `autopas_app/test/oil_logic_test.dart`:
  - `addMonthsClamped(DateTime(2026, 8, 31), 6) == DateTime(2027, 2, 28)`
  - `evaluateOilReminder`: `>1000 km && >30 days` → `safe`; `450 km` → `warn`; `15 days` (even with `3000 km` left) → `warn`; `-320 km` → `overdue`; `-1 day` → `overdue`.
  - `validateOdometerInput(inputKm: 59000, lastOdometerKm: 60000)` returns non-null Indonesian message; `inputKm: 64550` returns `null`.
- [ ] **Step 2:** Run `flutter test test/oil_logic_test.dart` (expect FAIL).
- [ ] **Step 3:** Implement `models.dart`, `oil_logic.dart`, `seed_data.dart`.
- [ ] **Step 4:** Run `flutter test test/oil_logic_test.dart` (expect PASS) and commit.

---

### Task 3: Supabase SQL Schema, Seed & Dual Repository + Riverpod Providers

**Files:**
- Create: `supabase/schema.sql`, `supabase/seed.sql`
- Create: `autopas_app/lib/data/autopas_repository.dart`, `autopas_app/lib/data/providers.dart`
- Test: `autopas_app/test/repository_test.dart`

**Interfaces:**
- Produces:
  - `supabase/schema.sql`: 7 tables (`customers`, `vehicles`, `oil_reminders`, `catalog_items`, `queue_items`, `transactions`, `transaction_items`), `CHECK` constraints, indexes on `phone_wa` / `plate_no` / `paid_at`, RLS policies, and `complete_pos_transaction(...)` Postgres RPC.
  - `AutoPasSnapshot` (immutable state snapshot of all lists).
  - `abstract class AutoPasRepository`: `loadAll()`, `loginOrRegisterCustomer({required String name, required String phoneWa})`, `addVehicle(...)`, `updateOdometer({required String vehicleId, required int odometerKm})`, `addWalkInQueue(...)`, `updateQueueStatus(String queueId, QueueStatus status)`, `saveCatalogItem(CatalogItem item)`, `adjustStock(String itemId, int delta)`, `completeTransaction(...) -> TransactionRecord`.
  - `InMemoryAutoPasRepository` (default offline demo) + `SupabaseAutoPasRepository` (using `Supabase.instance.client`).
  - `computeCashChange({required int total, required int cashReceived}) -> int?` (`null` if `< total`), `computeFinalTotal({required int subtotal, required int discount}) -> int` (clamped `>= 0`).
  - Riverpod providers: `repoProvider`, `appStateProvider`, `cartProvider`, `activeCustomerProvider`, `activeVehicleIdProvider`, `posCashierProvider`.

- [ ] **Step 1:** Write failing tests in `autopas_app/test/repository_test.dart`:
  - `loginOrRegisterCustomer` normalizes phone WA and preserves existing vehicles for `Budi Santoso` (`0812-3456-7890`).
  - `addWalkInQueue` creates a `no-app` customer (`hasAppAccount == false`) and queue item `waiting`.
  - `completeTransaction` with oil item decrements oil + filter stock, updates `lastOdometerKm`, marks queue `done`, and sets next `oil_reminders` (`64550 + 5000 = 69550 km`, `+6 bulan`).
  - `completeTransaction` with **only service items** (no oil) records invoice, updates `lastOdometerKm`, marks queue `done`, and leaves existing `oil_reminders` unchanged.
  - `computeFinalTotal(subtotal: 100000, discount: 150000) == 0`; `computeCashChange(total: 345000, cashReceived: 300000) == null`.
  - `saveCatalogItem` adds new `service` (`Rp 150.000`, `45 min`) visible to POS cart; `adjustStock` clamps stock `>= 0`.
- [ ] **Step 2:** Run `flutter test test/repository_test.dart` (expect FAIL).
- [ ] **Step 3:** Write `supabase/schema.sql`, `supabase/seed.sql`, `autopas_repository.dart`, and `providers.dart`.
- [ ] **Step 4:** Run `flutter test test/repository_test.dart` (expect PASS) and commit.

---

### Task 4: Shared Automotive UI Components (FigCraft Design System Parity)

**Files:**
- Create: `autopas_app/lib/core/widgets.dart`
- Test: `autopas_app/test/widgets_test.dart`

**Interfaces:**
- Produces: `AutoPasWordmark`, `DarkScreenHeader`, `PlateBadge`, `StatusPill` (`safe`, `warn`, `overdue`, `working`, `waiting`, `gold`), `OilProgressGauge`, `AutoPasButton` (`primary`, `carbon`, `outline`, `whatsapp`), `UrgentAlertCard`, `AutoPasBottomNav`, `AppInputField`.

- [ ] **Step 1:** Write failing widget test in `autopas_app/test/widgets_test.dart` confirming `PlateBadge('N 1428 YF')`, `StatusPill.overdue` renders warning triangle + tinted `#FEE2E2` background (NOT solid `#D62828`), and `AutoPasButton.primary` renders solid `#D62828` fill.
- [ ] **Step 2:** Run `flutter test test/widgets_test.dart` (expect FAIL).
- [ ] **Step 3:** Implement `widgets.dart` matching FigCraft Page 1 tokens, tabular figures, crisp `1 px` borders, and Lucide-style Material rounded/outlined icons.
- [ ] **Step 4:** Run `flutter test test/widgets_test.dart` (expect PASS) and commit.

---

### Task 5: AutoPas Customer App (`C1`–`C8`, Opsional)

**Files:**
- Create: `autopas_app/lib/features/customer/customer_shell.dart`
- Create: `autopas_app/lib/features/customer/c1_splash.dart`, `c2_login_wa.dart`, `c3_home.dart`, `c4_garage.dart`, `c5_oil_reminder.dart`, `c6_history.dart`, `c7_receipt_detail.dart`, `c8_workshop_info.dart`
- Test: `autopas_app/test/customer_flow_test.dart`

**Interfaces:**
- Consumes: Task 1–4 providers/widgets.
- Produces: `AutoPasCustomerApp` widget (starts at `C1` → `C2` with **`NAMA PELANGGAN` textfield** + **`+62` WA** + demo OTP `123456` → `CustomerShell` 4 tabs: Beranda, Garasi, Riwayat, Bengkel; `C5` update odometer, `C7` receipt detail with share/copy).

- [ ] **Step 1:** Write failing widget test in `autopas_app/test/customer_flow_test.dart`: tap `Masuk dengan WhatsApp` on `C1`, enter name `Budi Santoso` & WA `0812-3456-7890`, tap `Kirim Kode OTP`, enter `123456`, tap `Verifikasi & Masuk` → lands on `C3` displaying `N 1428 YF` and `450 km`; open `C5`, enter `59000` (lower than `64550`) → sees error; enter `65200` and save → status updates to `LEWAT JADWAL`.
- [ ] **Step 2:** Run `flutter test test/customer_flow_test.dart` (expect FAIL).
- [ ] **Step 3:** Implement `C1`–`C8` and `customer_shell.dart` with SMKN Pasirian emblem (`Image.asset('assets/images/smkn_pasirian.png')`) on `C1`/`C8`.
- [ ] **Step 4:** Run `flutter test test/customer_flow_test.dart` (expect PASS) and commit.

---

### Task 6: AutoPas POS Auth, Dashboard, Queue & No-App Walk-in (`P1`, `P2`, `P3`, `P3b`)

**Files:**
- Create: `autopas_app/lib/features/pos/pos_shell.dart`
- Create: `autopas_app/lib/features/pos/p1_pin_login.dart`, `p2_dashboard.dart`, `p3_queue.dart`, `p3b_walkin_form.dart`
- Test: `autopas_app/test/pos_queue_test.dart`

**Interfaces:**
- Consumes: Task 1–4 providers/widgets.
- Produces: `P1PinLogin` (demo PIN `123456`, keypad grid matching FigCraft `P1`), `P2Dashboard` (omzet hero, Tunai/QRIS split, KPI counts, overdue alert list with WA button opening `P7b`), `P3Queue` (tabs Menunggu/Dikerjakan/Selesai + `+ Walk-in` → `P3b`), `P3bWalkInForm` (no-app mode banner, name, WA, plate, odometer, brand/model, complaint, `sendWaReminder` toggle, buttons `Simpan ke Antrian` & `Langsung Kasir →`).

- [ ] **Step 1:** Write failing test `autopas_app/test/pos_queue_test.dart`: unlock `P1` with PIN `123456`, verify `P2` shows `Rp 1.485.000`, navigate to `P3` → tap `+ Walk-in` → fill `P3b` (`Pak Anton`, `082199998888`, `N 1999 AA`, `50000`, `Avanza`, `Ganti oli`) → save → verify `N 1999 AA` appears under `Menunggu`.
- [ ] **Step 2:** Run `flutter test test/pos_queue_test.dart` (expect FAIL).
- [ ] **Step 3:** Implement `pos_shell.dart` (4 tabs: Beranda, Antrian, Katalog, Laporan) and `p1`, `p2`, `p3`, `p3b`.
- [ ] **Step 4:** Run `flutter test test/pos_queue_test.dart` (expect PASS) and commit.

---

### Task 7: AutoPas POS Cashier Checkout & WhatsApp Delivery (`P4`, `P5`, `P6`, `P7`, `P7b`)

**Files:**
- Create: `autopas_app/lib/features/pos/p4_catalog_cart.dart`, `p5_vehicle_oil_preset.dart`, `p6_payment.dart`, `p7_success.dart`, `p7b_whatsapp_preview.dart`
- Test: `autopas_app/test/pos_checkout_test.dart`

**Interfaces:**
- Consumes: Task 1–4 providers/widgets + Task 6 `P3`/`P3b` queue selection.
- Produces: Focused full-screen checkout flow `P4 → P5 → P6 → P7 → P7b` (`P6` disables finish when cash `< total`, shows static QRIS placeholder card when QRIS selected; `P7b` lets staff toggle optional app-invite paragraph, copy text to clipboard, or open `wa.me` via `url_launcher`).

- [ ] **Step 1:** Write failing test `autopas_app/test/pos_checkout_test.dart`: select `Fastron Techno 10W-40` + `Filter Oli` + `Jasa Ganti Oli` (`Rp 345.000`) on `P4`, proceed to `P5` (`N 1428 YF`, odometer `64550`, preset `5.000 km / 6 bln`, preview `69.550 km`), proceed to `P6`, confirm `Rp 300.000` cash disables `Selesaikan Pembayaran`, tap `Rp 400rb` → shows `Rp 55.000` change, complete → `P7` → open `P7b` and verify WhatsApp preview contains `INV-`, `69.550 km`, and optional app-invite toggle.
- [ ] **Step 2:** Run `flutter test test/pos_checkout_test.dart` (expect FAIL).
- [ ] **Step 3:** Implement `p4`, `p5`, `p6`, `p7`, `p7b`.
- [ ] **Step 4:** Run `flutter test test/pos_checkout_test.dart` (expect PASS) and commit.

---

### Task 8: Katalog/Stok, Tambah Item & Layanan, Laporan, Entrypoints & README (`P8`, `P9`, `P10`, `main*.dart`)

**Files:**
- Create: `autopas_app/lib/features/pos/p8_catalog_stock.dart`, `p9_reports.dart`, `p10_add_item.dart`
- Create/Modify: `autopas_app/lib/main.dart` (dual-app demo launcher sharing one repository), `autopas_app/lib/main_pos.dart`, `autopas_app/lib/main_customer.dart`, `README.md`
- Test: `autopas_app/test/pos_catalog_report_test.dart`

**Interfaces:**
- Consumes: Task 1–7.
- Produces: `P8` (filter `Semua`/`Jasa`/`Oli/Part`/`Tipis`, restock `−/+`, `+ Tambah` → `P10`), `P10` (segmented `Jasa Servis`/`Oli Mesin`/`Sparepart`, SKU, price, conditional duration vs stock + default oil preset, `Tampilkan di Kasir POS`), `P9` (date pills, QRIS vs Tunai bar chart, transaksi + `Perlu Diingatkan` tab launching `P7b`), dual entrypoints, and Indonesian setup README (offline run, Supabase setup, flavor builds, upgrade path `wa.me` → Fonnte / Meta Cloud API).

- [ ] **Step 1:** Write failing test `autopas_app/test/pos_catalog_report_test.dart`: open `P8` → tap `+ Tambah` → fill `P10` (`Jasa Servis`, `Spooring 3D`, `SVC-SP-03`, `Rp 120.000`, `45 menit`) → save → verify `Spooring 3D` appears under `Jasa` filter in `P8` and `P9` shows `Perlu Diingatkan` overdue entries.
- [ ] **Step 2:** Run `flutter test test/pos_catalog_report_test.dart` (expect FAIL).
- [ ] **Step 3:** Implement `p8`, `p9`, `p10`, `main.dart`, `main_pos.dart`, `main_customer.dart`, and `README.md` (remove default unused `widget_test.dart` counter boilerplate).
- [ ] **Step 4:** Run `flutter analyze` and `flutter test` across `autopas_app/` (expect 0 analyze errors, all tests PASS).
- [ ] **Step 5:** Commit final working app scaffold and verify `git status` is clean.
