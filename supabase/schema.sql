create extension if not exists pgcrypto;

create table if not exists public.schools (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  school_code varchar(8) unique not null check (school_code ~ '^[A-Z0-9]{6,8}$'),
  status text not null default 'active' check (status in ('active','suspended')),
  base_price_per_student numeric(10,2) not null default 4.00,
  created_at timestamptz not null default now()
);

create table if not exists public.roles (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, name text not null check (name in ('super_admin','principal','teacher','student','parent')), unique(school_id,name));
create table if not exists public.users (id uuid primary key references auth.users(id), school_id uuid not null references schools(id) on delete cascade, role_id uuid not null references roles(id), email text, phone text, full_name text not null, is_active boolean not null default true, created_at timestamptz default now());
create table if not exists public.classes (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, name text not null, class_teacher_id uuid);
create table if not exists public.sections (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, class_id uuid references classes(id), name text not null);
create table if not exists public.students (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, user_id uuid unique references users(id), admission_no text, class_id uuid references classes(id), section_id uuid references sections(id), is_active boolean default true);
create table if not exists public.parents (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, user_id uuid unique references users(id), student_id uuid references students(id));
create table if not exists public.teachers (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, user_id uuid unique references users(id), employee_code text);
create table if not exists public.attendance (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, student_id uuid not null references students(id), date date not null, status text not null check(status in ('present','absent','late')), marked_by uuid references users(id));
create table if not exists public.fees (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, student_id uuid not null references students(id), term text, amount numeric(10,2), due_date date, status text default 'pending' check(status in ('pending','partial','paid')));
create table if not exists public.fee_payments (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, fee_id uuid not null references fees(id), amount numeric(10,2), paid_on date);
create table if not exists public.subjects (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, class_id uuid references classes(id), name text not null);
create table if not exists public.marks (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, student_id uuid references students(id), subject_id uuid references subjects(id), exam_name text, marks_obtained numeric(5,2), max_marks numeric(5,2));
create table if not exists public.homework (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, class_id uuid references classes(id), title text, description text, due_date date, created_by uuid references users(id));
create table if not exists public.notices (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, title text, body text, audience text, created_by uuid references users(id), created_at timestamptz default now());
create table if not exists public.pricing_rules (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, custom_price_per_student numeric(10,2), discount_percent numeric(5,2), is_trial boolean default false, effective_from date not null default current_date);
create table if not exists public.subscriptions (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, plan_name text default 'Standard', status text default 'active', current_period_start date, current_period_end date);
create table if not exists public.invoices (id uuid primary key default gen_random_uuid(), school_id uuid not null references schools(id) on delete cascade, billing_month date not null, active_students int not null, unit_price numeric(10,2) not null, total_amount numeric(10,2) not null, status text default 'unpaid' check(status in ('unpaid','paid','overdue')));

create or replace function public.current_school_id() returns uuid language sql stable as $$ select school_id from public.users where id = auth.uid() $$;
create or replace function public.has_role(role_name text) returns boolean language sql stable as $$ select exists(select 1 from public.users u join public.roles r on r.id=u.role_id where u.id=auth.uid() and r.name=role_name) $$;

create or replace function public.generate_school_code() returns text language plpgsql as $$
declare code text;
begin
  loop
    code := upper(substr(md5(random()::text),1,3)) || (1000 + floor(random()*9000))::int::text;
    exit when not exists (select 1 from public.schools where school_code = code);
  end loop;
  return code;
end $$;

create or replace function public.calculate_monthly_bill(target_school uuid, target_month date)
returns table(active_students int, unit_price numeric, total_amount numeric)
language sql stable as $$
  with st as (
    select count(*)::int as cnt from public.students where school_id = target_school and is_active = true
  ), pr as (
    select coalesce((select custom_price_per_student from public.pricing_rules where school_id = target_school and effective_from <= target_month order by effective_from desc limit 1),(select base_price_per_student from public.schools where id = target_school),4.00) as p
  )
  select st.cnt, pr.p, round(st.cnt * pr.p, 2) from st, pr
$$;

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['schools','roles','users','students','parents','teachers','classes','sections','attendance','fees','fee_payments','subjects','marks','homework','notices','subscriptions','invoices','pricing_rules']
  LOOP
    EXECUTE format('alter table public.%I enable row level security', t);
  END LOOP;
END $$;

create policy if not exists school_isolation_schools on public.schools for select using (id = public.current_school_id() or public.has_role('super_admin'));
create policy if not exists school_isolation_students on public.students for all using (school_id = public.current_school_id() or public.has_role('super_admin')) with check (school_id = public.current_school_id() or public.has_role('super_admin'));

DO $$
DECLARE t text;
BEGIN
  FOREACH t IN ARRAY ARRAY['roles','users','parents','teachers','classes','sections','attendance','fees','fee_payments','subjects','marks','homework','notices','subscriptions','invoices','pricing_rules']
  LOOP
    EXECUTE format('create policy if not exists school_isolation_%s on public.%I for all using (school_id = public.current_school_id() or public.has_role(''super_admin'')) with check (school_id = public.current_school_id() or public.has_role(''super_admin''))', t, t);
  END LOOP;
END $$;
