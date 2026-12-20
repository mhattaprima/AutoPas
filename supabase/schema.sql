-- AutoPas (Bengkel Teaching Factory TKRO — SMK Negeri Pasirian)
-- Schema PostgreSQL untuk Supabase (7 tabel + constraints + RLS + RPC)

create extension if not exists pgcrypto;

create table if not exists public.customers (
  id text primary key,
  name text not null check (char_length(trim(name)) > 0),
  phone_wa text not null unique check (phone_wa ~ '^628[0-9]{7,13}$'),
  has_app_account boolean not null default false,
  notes text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists idx_customers_phone_wa on public.customers(phone_wa);

create table if not exists public.vehicles (
  id text primary key,
  customer_id text not null references public.customers(id) on delete cascade,
  plate_no text not null unique check (char_length(trim(plate_no)) >= 3),
  brand text not null,
  model text not null,
  year integer not null check (year between 1970 and 2100),
  last_odometer_km integer not null check (last_odometer_km >= 0),
  color text not null default '',
  created_at timestamptz not null default now()
);

create index if not exists idx_vehicles_plate_no on public.vehicles(plate_no);

create table if not exists public.oil_reminders (
  vehicle_id text primary key references public.vehicles(id) on delete cascade,
  oil_name text not null,
  preset_id text not null check (preset_id in ('semi', 'full')),
  last_service_date date not null,
  last_service_km integer not null check (last_service_km >= 0),
  target_km integer not null check (target_km > last_service_km),
  target_date date not null check (target_date >= last_service_date),
  updated_at timestamptz not null default now()
);

create table if not exists public.catalog_items (
  id text primary key,
  sku text not null unique,
  name text not null check (char_length(trim(name)) > 0),
  type text not null check (type in ('service', 'oil', 'part')),
  price integer not null check (price >= 0),
  stock integer not null default 0 check (stock >= 0),
  duration_min integer not null default 0 check (duration_min >= 0),
  default_oil_preset text check (default_oil_preset is null or default_oil_preset in ('semi', 'full')),
  is_active boolean not null default true,
  updated_at timestamptz not null default now()
);

create table if not exists public.queue_items (
  id text primary key,
  customer_id text not null references public.customers(id) on delete cascade,
  vehicle_id text not null references public.vehicles(id) on delete cascade,
  complaint text not null default '',
  status text not null default 'waiting' check (status in ('waiting', 'working', 'done')),
  source text not null default 'walkin_no_app' check (source in ('walkin_no_app', 'app')),
  send_wa_reminder boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.transactions (
  id text primary key,
  invoice_no text not null unique,
  customer_id text not null references public.customers(id),
  vehicle_id text not null references public.vehicles(id),
  odometer_km integer not null check (odometer_km >= 0),
  subtotal integer not null check (subtotal >= 0),
  discount integer not null default 0 check (discount >= 0),
  total integer not null check (total >= 0),
  payment_method text not null check (payment_method in ('cash', 'qris')),
  cash_received integer not null check (cash_received >= total),
  change_amount integer not null check (change_amount >= 0),
  cashier_name text not null,
  next_oil_target_km integer,
  next_oil_target_date date,
  paid_at timestamptz not null default now()
);

create index if not exists idx_transactions_paid_at on public.transactions(paid_at desc);

create table if not exists public.transaction_items (
  id bigserial primary key,
  transaction_id text not null references public.transactions(id) on delete cascade,
  catalog_item_id text not null references public.catalog_items(id),
  name text not null,
  type text not null check (type in ('service', 'oil', 'part')),
  unit_price integer not null check (unit_price >= 0),
  qty integer not null check (qty > 0)
);

-- RLS (Row Level Security)
alter table public.customers enable row level security;
alter table public.vehicles enable row level security;
alter table public.oil_reminders enable row level security;
alter table public.catalog_items enable row level security;
alter table public.queue_items enable row level security;
alter table public.transactions enable row level security;
alter table public.transaction_items enable row level security;

-- shortcut: permissive policies for MVP Teaching Factory demo; restrict by Supabase Auth roles before public rollout
create policy "mvp_all_customers" on public.customers for all using (true) with check (true);
create policy "mvp_all_vehicles" on public.vehicles for all using (true) with check (true);
create policy "mvp_all_oil_reminders" on public.oil_reminders for all using (true) with check (true);
create policy "mvp_all_catalog_items" on public.catalog_items for all using (true) with check (true);
create policy "mvp_all_queue_items" on public.queue_items for all using (true) with check (true);
create policy "mvp_all_transactions" on public.transactions for all using (true) with check (true);
create policy "mvp_all_transaction_items" on public.transaction_items for all using (true) with check (true);

-- Atomic POS checkout RPC
create or replace function public.complete_pos_transaction(
  p_id text,
  p_invoice_no text,
  p_customer_id text,
  p_vehicle_id text,
  p_queue_id text,
  p_odometer_km integer,
  p_discount integer,
  p_payment_method text,
  p_cash_received integer,
  p_cashier_name text,
  p_oil_preset_id text,
  p_next_oil_target_km integer,
  p_next_oil_target_date date,
  p_items jsonb
) returns jsonb
language plpgsql
security definer
as $$
declare
  v_last_odo integer;
  v_subtotal integer := 0;
  v_total integer;
  v_change integer;
  v_item jsonb;
  v_oil_name text;
begin
  select last_odometer_km into v_last_odo from public.vehicles where id = p_vehicle_id for update;
  if v_last_odo is null then
    raise exception 'Kendaraan tidak ditemukan';
  end if;
  if p_odometer_km < v_last_odo then
    raise exception 'Odometer tidak boleh lebih kecil dari % km', v_last_odo;
  end if;

  for v_item in select * from jsonb_array_elements(p_items) loop
    v_subtotal := v_subtotal + ((v_item->>'unit_price')::integer * (v_item->>'qty')::integer);
    if v_item->>'type' = 'oil' and v_oil_name is null then
      v_oil_name := v_item->>'name';
    end if;
  end loop;

  v_total := greatest(0, v_subtotal - greatest(0, coalesce(p_discount, 0)));
  if p_payment_method = 'cash' and p_cash_received < v_total then
    raise exception 'Uang tunai kurang dari total pembayaran';
  end if;
  v_change := case when p_payment_method = 'cash' then p_cash_received - v_total else 0 end;

  insert into public.transactions (
    id, invoice_no, customer_id, vehicle_id, odometer_km,
    subtotal, discount, total, payment_method, cash_received,
    change_amount, cashier_name, next_oil_target_km, next_oil_target_date
  ) values (
    p_id, p_invoice_no, p_customer_id, p_vehicle_id, p_odometer_km,
    v_subtotal, greatest(0, coalesce(p_discount, 0)), v_total, p_payment_method,
    case when p_payment_method = 'cash' then p_cash_received else v_total end,
    v_change, p_cashier_name,
    case when v_oil_name is not null then p_next_oil_target_km else null end,
    case when v_oil_name is not null then p_next_oil_target_date else null end
  );

  for v_item in select * from jsonb_array_elements(p_items) loop
    insert into public.transaction_items (transaction_id, catalog_item_id, name, type, unit_price, qty)
    values (
      p_id,
      v_item->>'catalog_item_id',
      v_item->>'name',
      v_item->>'type',
      (v_item->>'unit_price')::integer,
      (v_item->>'qty')::integer
    );

    if (v_item->>'type') in ('oil', 'part') then
      update public.catalog_items
      set stock = greatest(0, stock - (v_item->>'qty')::integer), updated_at = now()
      where id = v_item->>'catalog_item_id';
    end if;
  end loop;

  update public.vehicles set last_odometer_km = p_odometer_km where id = p_vehicle_id;

  if p_queue_id is not null then
    update public.queue_items set status = 'done' where id = p_queue_id;
  end if;

  -- Hanya update pengingat oli jika transaksi mengandung item oli
  if v_oil_name is not null and p_next_oil_target_km is not null and p_next_oil_target_date is not null then
    insert into public.oil_reminders (
      vehicle_id, oil_name, preset_id, last_service_date, last_service_km, target_km, target_date
    ) values (
      p_vehicle_id, v_oil_name, coalesce(p_oil_preset_id, 'semi'), current_date,
      p_odometer_km, p_next_oil_target_km, p_next_oil_target_date
    )
    on conflict (vehicle_id) do update set
      oil_name = excluded.oil_name,
      preset_id = excluded.preset_id,
      last_service_date = excluded.last_service_date,
      last_service_km = excluded.last_service_km,
      target_km = excluded.target_km,
      target_date = excluded.target_date,
      updated_at = now();
  end if;

  return jsonb_build_object('id', p_id, 'total', v_total, 'change_amount', v_change);
end;
$$;
