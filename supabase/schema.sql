-- ═══════════════════════════════════════════════════════════════════════════
-- KLiPD — Supabase schema (multi-tenant by shop_id)
-- Apply in the Supabase SQL editor or via migrations.
-- Includes shop_staff for mapping auth.users → shop roles (RLS).
-- ═══════════════════════════════════════════════════════════════════════════

-- ─── Helper functions (RLS) ───────────────────────────────────────────────────

create or replace function public.is_shop_admin(p_shop_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.shop_staff ss
    where ss.shop_id = p_shop_id
      and ss.user_id = (select auth.uid())
      and ss.role in ('owner', 'admin')
  );
$$;

create or replace function public.is_shop_customer_of(p_shop_id uuid)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.customers c
    where c.shop_id = p_shop_id
      and c.user_id = (select auth.uid())
  );
$$;

comment on function public.is_shop_admin(uuid) is 'True when the current user is owner/admin for the given shop.';
comment on function public.is_shop_customer_of(uuid) is 'True when the current user has a customer profile at the shop.';

-- ─── Tables ─────────────────────────────────────────────────────────────────

create table public.shops (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text not null unique,
  plan text not null default 'basic' check (plan in ('basic', 'premium')),
  primary_color text,
  secondary_color text,
  logo_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.shops is 'Each white-label barbershop tenant.';

-- Links Supabase auth users to a shop with a role (drives RLS for admins & barbers).
create table public.shop_staff (
  shop_id uuid not null references public.shops (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  role text not null check (role in ('owner', 'admin', 'barber')),
  created_at timestamptz not null default now(),
  primary key (shop_id, user_id)
);

create index shop_staff_user_id_idx on public.shop_staff (user_id);

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops (id) on delete cascade,
  user_id uuid references auth.users (id) on delete set null,
  email text,
  phone text,
  full_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index customers_shop_id_idx on public.customers (shop_id);
create index customers_user_id_idx on public.customers (user_id);

create table public.barbers (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops (id) on delete cascade,
  user_id uuid references auth.users (id) on delete set null,
  display_name text not null,
  bio text,
  avatar_url text,
  sort_order int not null default 0,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index barbers_shop_id_idx on public.barbers (shop_id);

create table public.services (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops (id) on delete cascade,
  name text not null,
  duration_minutes int not null check (duration_minutes > 0),
  price_cents int not null default 0 check (price_cents >= 0),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index services_shop_id_idx on public.services (shop_id);

create table public.barber_services (
  barber_id uuid not null references public.barbers (id) on delete cascade,
  service_id uuid not null references public.services (id) on delete cascade,
  shop_id uuid not null references public.shops (id) on delete cascade,
  primary key (barber_id, service_id)
);

create index barber_services_shop_id_idx on public.barber_services (shop_id);

create table public.barber_availability (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops (id) on delete cascade,
  barber_id uuid not null references public.barbers (id) on delete cascade,
  weekday smallint not null check (weekday >= 0 and weekday <= 6),
  start_local time not null,
  end_local time not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (start_local < end_local)
);

create index barber_availability_shop_id_idx on public.barber_availability (shop_id);
create index barber_availability_barber_id_idx on public.barber_availability (barber_id);

create table public.appointments (
  id uuid primary key default gen_random_uuid(),
  shop_id uuid not null references public.shops (id) on delete cascade,
  barber_id uuid not null references public.barbers (id) on delete restrict,
  customer_id uuid not null references public.customers (id) on delete restrict,
  service_id uuid not null references public.services (id) on delete restrict,
  starts_at timestamptz not null,
  ends_at timestamptz not null,
  status text not null default 'confirmed'
    check (status in ('pending', 'confirmed', 'cancelled', 'completed', 'no_show')),
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (starts_at < ends_at)
);

create index appointments_shop_id_idx on public.appointments (shop_id);
create index appointments_customer_id_idx on public.appointments (customer_id);
create index appointments_barber_id_idx on public.appointments (barber_id);
create index appointments_starts_at_idx on public.appointments (starts_at);

-- ─── Row level security ─────────────────────────────────────────────────────

alter table public.shops enable row level security;
alter table public.shop_staff enable row level security;
alter table public.customers enable row level security;
alter table public.barbers enable row level security;
alter table public.services enable row level security;
alter table public.barber_services enable row level security;
alter table public.barber_availability enable row level security;
alter table public.appointments enable row level security;

-- shops: admins see their shop; customers see the shop they belong to
create policy shops_select_admin
  on public.shops for select
  using (public.is_shop_admin (id));

create policy shops_select_customer
  on public.shops for select
  using (public.is_shop_customer_of (id));

create policy shops_update_admin
  on public.shops for update
  using (public.is_shop_admin (id))
  with check (public.is_shop_admin (id));

-- shop_staff: members see relevant rows; admins manage roster
create policy shop_staff_select
  on public.shop_staff for select
  using (
    user_id = (select auth.uid())
    or public.is_shop_admin (shop_id)
  );

create policy shop_staff_write_admin
  on public.shop_staff for all
  using (public.is_shop_admin (shop_id))
  with check (public.is_shop_admin (shop_id));

-- customers: admins manage; signed-in customers read/update only their row
create policy customers_select_admin
  on public.customers for select
  using (public.is_shop_admin (shop_id));

create policy customers_select_self
  on public.customers for select
  using (user_id = (select auth.uid()));

create policy customers_insert_admin
  on public.customers for insert
  with check (public.is_shop_admin (shop_id));

create policy customers_insert_self
  on public.customers for insert
  with check (
    user_id = (select auth.uid())
    and shop_id is not null
  );

create policy customers_update_admin
  on public.customers for update
  using (public.is_shop_admin (shop_id))
  with check (public.is_shop_admin (shop_id));

create policy customers_update_self
  on public.customers for update
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy customers_delete_admin
  on public.customers for delete
  using (public.is_shop_admin (shop_id));

-- barbers & services & join tables & availability: admin full CRUD; customers read their shop
create policy barbers_admin_all
  on public.barbers for all
  using (public.is_shop_admin (shop_id))
  with check (public.is_shop_admin (shop_id));

create policy barbers_select_customer
  on public.barbers for select
  using (public.is_shop_customer_of (shop_id));

create policy services_admin_all
  on public.services for all
  using (public.is_shop_admin (shop_id))
  with check (public.is_shop_admin (shop_id));

create policy services_select_customer
  on public.services for select
  using (public.is_shop_customer_of (shop_id));

create policy barber_services_admin_all
  on public.barber_services for all
  using (public.is_shop_admin (shop_id))
  with check (public.is_shop_admin (shop_id));

create policy barber_services_select_customer
  on public.barber_services for select
  using (public.is_shop_customer_of (shop_id));

create policy barber_availability_admin_all
  on public.barber_availability for all
  using (public.is_shop_admin (shop_id))
  with check (public.is_shop_admin (shop_id));

create policy barber_availability_select_customer
  on public.barber_availability for select
  using (public.is_shop_customer_of (shop_id));

-- appointments: admins full access; customers see/insert/update only their bookings
create policy appointments_admin_all
  on public.appointments for all
  using (public.is_shop_admin (shop_id))
  with check (public.is_shop_admin (shop_id));

create policy appointments_select_customer
  on public.appointments for select
  using (
    exists (
      select 1 from public.customers c
      where c.id = appointments.customer_id
        and c.user_id = (select auth.uid())
    )
  );

create policy appointments_insert_customer
  on public.appointments for insert
  with check (
    exists (
      select 1 from public.customers c
      where c.id = customer_id
        and c.user_id = (select auth.uid())
        and c.shop_id = appointments.shop_id
    )
    and exists (
      select 1 from public.barbers b
      where b.id = barber_id and b.shop_id = appointments.shop_id
    )
    and exists (
      select 1 from public.services s
      where s.id = service_id and s.shop_id = appointments.shop_id
    )
  );

create policy appointments_update_customer
  on public.appointments for update
  using (
    exists (
      select 1 from public.customers c
      where c.id = appointments.customer_id
        and c.user_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1 from public.customers c
      where c.id = customer_id
        and c.user_id = (select auth.uid())
        and c.shop_id = appointments.shop_id
    )
  );

-- ─── Grants (API roles) ──────────────────────────────────────────────────────
-- Adjust if your project uses custom roles.

grant usage on schema public to anon, authenticated, service_role;

grant select, insert, update, delete on public.shops to authenticated;
grant select, insert, update, delete on public.shop_staff to authenticated;
grant select, insert, update, delete on public.customers to authenticated;
grant select, insert, update, delete on public.barbers to authenticated;
grant select, insert, update, delete on public.services to authenticated;
grant select, insert, update, delete on public.barber_services to authenticated;
grant select, insert, update, delete on public.barber_availability to authenticated;
grant select, insert, update, delete on public.appointments to authenticated;
