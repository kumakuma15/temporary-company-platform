-- 临时公司：Supabase 初始数据结构（MVP 示例）
-- 在 Supabase Dashboard -> SQL Editor 中以管理员身份执行。
-- 先在 Authentication 设置好 Email confirmation 与 CAPTCHA，再开放真实用户注册。

create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  bio text not null default '',
  skills text[] not null default '{}',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.companies (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references auth.users(id) on delete restrict,
  name text not null check (char_length(name) between 2 and 80),
  description text not null check (char_length(description) between 10 and 5000),
  category text not null default '其他',
  status text not null default 'recruiting' check (status in ('recruiting','active','completed','archived','dissolved')),
  max_members integer not null default 5 check (max_members between 1 and 100),
  deadline timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.company_roles (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  title text not null check (char_length(title) between 1 and 80),
  description text not null default '',
  slots integer not null default 1 check (slots between 1 and 50),
  created_at timestamptz not null default now()
);

create table if not exists public.applications (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  role_id uuid references public.company_roles(id) on delete set null,
  applicant_id uuid not null references auth.users(id) on delete cascade,
  introduction text not null default '' check (char_length(introduction) <= 2000),
  status text not null default 'pending' check (status in ('pending','accepted','rejected','withdrawn')),
  created_at timestamptz not null default now(),
  reviewed_at timestamptz,
  unique (company_id, applicant_id)
);

create table if not exists public.memberships (
  company_id uuid not null references public.companies(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role_title text not null default '成员',
  joined_at timestamptz not null default now(),
  primary key (company_id, user_id)
);

-- 文件只保存加密后的 IPFS CID 和最少元数据；不要把私钥、密码或明文隐私放入此表。
create table if not exists public.project_files (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  uploaded_by uuid not null references auth.users(id) on delete restrict,
  ipfs_cid text not null,
  encrypted boolean not null default true check (encrypted = true),
  filename_label text not null default 'encrypted-file',
  created_at timestamptz not null default now()
);

create index if not exists companies_status_created_idx on public.companies(status, created_at desc);
create index if not exists applications_company_status_idx on public.applications(company_id, status);
create index if not exists memberships_user_idx on public.memberships(user_id);
create index if not exists project_files_company_idx on public.project_files(company_id);

-- SECURITY DEFINER helper functions avoid policy recursion. They return only booleans.
create or replace function public.is_company_owner(p_company_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.companies c
    where c.id = p_company_id and c.owner_id = (select auth.uid())
  );
$$;

create or replace function public.is_company_member(p_company_id uuid)
returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.memberships m
    where m.company_id = p_company_id and m.user_id = (select auth.uid())
  );
$$;

alter table public.profiles enable row level security;
alter table public.companies enable row level security;
alter table public.company_roles enable row level security;
alter table public.applications enable row level security;
alter table public.memberships enable row level security;
alter table public.project_files enable row level security;

-- 个人资料：已登录用户可查看公开资料；只能修改自己的资料。
drop policy if exists "profiles_select_authenticated" on public.profiles;
create policy "profiles_select_authenticated" on public.profiles
for select to authenticated using (true);
drop policy if exists "profiles_insert_self" on public.profiles;
create policy "profiles_insert_self" on public.profiles
for insert to authenticated with check (id = (select auth.uid()));
drop policy if exists "profiles_update_self" on public.profiles;
create policy "profiles_update_self" on public.profiles
for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));

-- 招募中的公司可公开浏览；非公开团队只允许负责人和成员查看。
drop policy if exists "companies_read_visible" on public.companies;
create policy "companies_read_visible" on public.companies
for select to anon, authenticated
using (status = 'recruiting' or owner_id = (select auth.uid()) or public.is_company_member(id));
drop policy if exists "companies_insert_owner" on public.companies;
create policy "companies_insert_owner" on public.companies
for insert to authenticated with check (owner_id = (select auth.uid()));
drop policy if exists "companies_update_owner" on public.companies;
create policy "companies_update_owner" on public.companies
for update to authenticated using (owner_id = (select auth.uid())) with check (owner_id = (select auth.uid()));

-- 职位：招募中公开可见；只有团队负责人能管理职位。
drop policy if exists "roles_read_visible_company" on public.company_roles;
create policy "roles_read_visible_company" on public.company_roles
for select to anon, authenticated
using (exists (select 1 from public.companies c where c.id = company_id and (c.status = 'recruiting' or c.owner_id = (select auth.uid()) or public.is_company_member(c.id))));
drop policy if exists "roles_owner_manage" on public.company_roles;
create policy "roles_owner_manage" on public.company_roles
for all to authenticated
using (public.is_company_owner(company_id)) with check (public.is_company_owner(company_id));

-- 申请：申请者创建和查看自己的申请；负责人查看及审核本团队申请。
drop policy if exists "applications_read_applicant_or_owner" on public.applications;
create policy "applications_read_applicant_or_owner" on public.applications
for select to authenticated
using (applicant_id = (select auth.uid()) or public.is_company_owner(company_id));
drop policy if exists "applications_insert_self_to_recruiting" on public.applications;
create policy "applications_insert_self_to_recruiting" on public.applications
for insert to authenticated
with check (
  applicant_id = (select auth.uid())
  and exists (select 1 from public.companies c where c.id = company_id and c.status = 'recruiting' and c.owner_id <> (select auth.uid()))
);
drop policy if exists "applications_owner_review" on public.applications;
create policy "applications_owner_review" on public.applications
for update to authenticated
using (public.is_company_owner(company_id))
with check (public.is_company_owner(company_id));

-- 成员名单：本人或负责人可查看；客户端不能自行加入，必须走审核 RPC。
drop policy if exists "memberships_read_self_or_owner" on public.memberships;
create policy "memberships_read_self_or_owner" on public.memberships
for select to authenticated
using (user_id = (select auth.uid()) or public.is_company_owner(company_id));
drop policy if exists "memberships_owner_insert" on public.memberships;
create policy "memberships_owner_insert" on public.memberships
for insert to authenticated
with check (public.is_company_owner(company_id));
drop policy if exists "memberships_owner_delete" on public.memberships;
create policy "memberships_owner_delete" on public.memberships
for delete to authenticated
using (public.is_company_owner(company_id));

-- 文件元数据只有团队成员/负责人可访问；CID 指向的文件必须先在客户端加密。
drop policy if exists "files_member_read" on public.project_files;
create policy "files_member_read" on public.project_files
for select to authenticated
using (public.is_company_owner(company_id) or public.is_company_member(company_id));
drop policy if exists "files_member_insert" on public.project_files;
create policy "files_member_insert" on public.project_files
for insert to authenticated
with check (
  uploaded_by = (select auth.uid())
  and (public.is_company_owner(company_id) or public.is_company_member(company_id))
  and encrypted = true
);
drop policy if exists "files_owner_delete" on public.project_files;
create policy "files_owner_delete" on public.project_files
for delete to authenticated
using (public.is_company_owner(company_id));

-- 负责人审核通过时，以原子操作创建正式成员记录；拒绝时只更新申请状态。
create or replace function public.review_company_application(p_application_id uuid, p_decision text)
returns void
language plpgsql security definer set search_path = ''
as $$
declare
  v_company_id uuid;
  v_applicant_id uuid;
  v_status text;
begin
  if p_decision not in ('accepted','rejected') then
    raise exception 'Invalid decision';
  end if;
  select a.company_id, a.applicant_id, a.status
    into v_company_id, v_applicant_id, v_status
  from public.applications a
  where a.id = p_application_id
  for update;
  if v_company_id is null then raise exception 'Application not found'; end if;
  if not public.is_company_owner(v_company_id) then raise exception 'Not company owner'; end if;
  if v_status <> 'pending' then raise exception 'Application is not pending'; end if;

  if p_decision = 'accepted' then
    insert into public.memberships(company_id, user_id, role_title)
    values (v_company_id, v_applicant_id, '成员')
    on conflict (company_id, user_id) do nothing;
  end if;
  update public.applications
  set status = p_decision, reviewed_at = now()
  where id = p_application_id;
end;
$$;
revoke all on function public.review_company_application(uuid, text) from public;
grant execute on function public.review_company_application(uuid, text) to authenticated;

-- 新用户注册后自动创建一条空白个人资料。
create or replace function public.handle_new_auth_user()
returns trigger
language plpgsql security definer set search_path = ''
as $$
begin
  insert into public.profiles(id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', ''))
  on conflict (id) do nothing;
  return new;
end;
$$;
drop trigger if exists on_auth_user_created_profile on auth.users;
create trigger on_auth_user_created_profile
after insert on auth.users
for each row execute procedure public.handle_new_auth_user();

-- 限制可执行函数的暴露面；不要将 service_role key 放到浏览器。
