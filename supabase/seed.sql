-- Seed data Teaching Factory SMKN Pasirian (selaras dengan SeedData.initial)

insert into public.customers (id, name, phone_wa, has_app_account, notes) values
  ('cust-budi', 'Budi Santoso', '6281234567890', true, 'Pelanggan tetap Teaching Factory'),
  ('cust-hendra', 'Hendra Wijaya', '6281355214400', true, ''),
  ('cust-agus', 'Agus Salim', '6285299101212', true, ''),
  ('cust-slamet', 'Pak Slamet Riyadi', '6282144021988', false, 'Walk-in tanpa aplikasi, kirim nota via WA')
on conflict (id) do nothing;

insert into public.vehicles (id, customer_id, plate_no, brand, model, year, last_odometer_km, color) values
  ('veh-avanza', 'cust-budi', 'N 1428 YF', 'Toyota', 'Avanza 1.5 G AT', 2021, 64550, 'Putih'),
  ('veh-brio', 'cust-budi', 'N 1752 YB', 'Honda', 'Brio Satya E MT', 2022, 31200, 'Merah'),
  ('veh-xpander', 'cust-hendra', 'N 1089 YZ', 'Mitsubishi', 'Xpander Ultimate', 2020, 58320, 'Hitam'),
  ('veh-innova', 'cust-agus', 'N 1190 ZA', 'Toyota', 'Innova Reborn 2.4 G', 2021, 74900, 'Silver'),
  ('veh-xenia', 'cust-slamet', 'N 1604 YK', 'Daihatsu', 'Xenia 1.3 R MT', 2019, 52100, 'Abu-abu')
on conflict (id) do nothing;

insert into public.oil_reminders (vehicle_id, oil_name, preset_id, last_service_date, last_service_km, target_km, target_date) values
  ('veh-avanza', 'Fastron Techno 10W-40', 'semi', current_date - 135, 60000, 65000, current_date + 45),
  ('veh-brio', 'Castrol Magnatec 0W-20', 'full', current_date - 65, 30000, 40000, current_date + 300),
  ('veh-xpander', 'Fastron Techno 10W-40', 'semi', current_date - 192, 53000, 58000, current_date - 12),
  ('veh-innova', 'Castrol Magnatec 0W-20', 'full', current_date - 345, 65000, 75000, current_date + 20),
  ('veh-xenia', 'Fastron Techno 10W-40', 'semi', current_date, 52100, 57100, (current_date + interval '6 months')::date)
on conflict (vehicle_id) do nothing;

insert into public.catalog_items (id, sku, name, type, price, stock, duration_min, default_oil_preset, is_active) values
  ('svc-oil', 'SVC-OL-01', 'Jasa Ganti Oli', 'service', 65000, 0, 30, null, true),
  ('svc-tuneup', 'SVC-TU-01', 'Tune-Up Injeksi', 'service', 185000, 0, 60, null, true),
  ('svc-brake', 'SVC-RM-01', 'Servis Rem 4 Roda', 'service', 150000, 0, 45, null, true),
  ('svc-ac', 'SVC-AC-01', 'Servis & Cek AC', 'service', 140000, 0, 45, null, true),
  ('svc-elec', 'SVC-EL-01', 'Cek Kelistrikan & Aki', 'service', 75000, 0, 25, null, true),
  ('svc-balance', 'SVC-BL-01', 'Balancing 2 Roda', 'service', 60000, 0, 20, null, true),
  ('oil-fastron', 'OIL-FT-1040', 'Fastron Techno 10W-40', 'oil', 235000, 14, 0, 'semi', true),
  ('oil-castrol', 'OIL-CM-0020', 'Castrol Magnatec 0W-20', 'oil', 420000, 8, 0, 'full', true),
  ('part-filter', 'PRT-FO-TYT', 'Filter Oli Toyota Original', 'part', 45000, 3, 0, null, true),
  ('part-busi', 'PRT-BS-04', 'Busi Iridium (Set 4)', 'part', 95000, 10, 0, null, true),
  ('part-brakefluid', 'PRT-MR-04', 'Minyak Rem DOT-4', 'part', 45000, 7, 0, null, true)
on conflict (id) do nothing;

insert into public.queue_items (id, customer_id, vehicle_id, complaint, status, source, send_wa_reminder) values
  ('q-1', 'cust-budi', 'veh-avanza', 'Ganti oli berkala & cek filter oli', 'waiting', 'app', true),
  ('q-2', 'cust-hendra', 'veh-xpander', 'Oli lewat jadwal 320 km, cek bunyi mesin', 'working', 'walkin_no_app', true),
  ('q-3', 'cust-agus', 'veh-innova', 'Tune-up ringan & cek rem depan', 'waiting', 'app', true),
  ('q-4', 'cust-slamet', 'veh-xenia', 'Ganti oli Fastron Techno (tanpa aplikasi)', 'done', 'walkin_no_app', true)
on conflict (id) do nothing;
