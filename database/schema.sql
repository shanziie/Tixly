-- ============================================
-- TIXLY DATABASE SCHEMA
-- Aplikasi Mobile E-Ticketing Helpdesk
-- Supabase (PostgreSQL)
-- ============================================

-- ============================================
-- TABEL
-- ============================================
create table public.profiles (
  id uuid references auth.users(id) primary key,
  email text not null,
  full_name text,
  role text not null default 'user' check (role in ('user', 'helpdesk', 'admin')),
  is_active boolean default true,
  created_at timestamptz default now()
);

create table public.tickets (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) not null,
  assigned_to uuid references public.profiles(id),
  title text not null,
  description text not null,
  status text not null default 'open' check (status in ('open', 'assigned', 'in_progress', 'closed')),
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create table public.ticket_attachments (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid references public.tickets(id) on delete cascade not null,
  file_url text not null,
  uploaded_by uuid references public.profiles(id),
  created_at timestamptz default now()
);

create table public.ticket_comments (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid references public.tickets(id) on delete cascade not null,
  user_id uuid references public.profiles(id) not null,
  comment text not null,
  created_at timestamptz default now()
);

create table public.ticket_history (
  id uuid primary key default gen_random_uuid(),
  ticket_id uuid references public.tickets(id) on delete cascade not null,
  old_status text,
  new_status text not null,
  changed_by uuid references public.profiles(id),
  changed_at timestamptz default now()
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) not null,
  ticket_id uuid references public.tickets(id) on delete cascade,
  message text not null,
  is_read boolean default false,
  created_at timestamptz default now()
);

-- ============================================
-- TRIGGER: AUTO INSERT PROFILE SAAT REGISTER
-- ============================================
create function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, email, full_name, role)
  values (
    new.id,
    new.email,
    new.raw_user_meta_data->>'full_name',
    coalesce(new.raw_user_meta_data->>'role', 'user')
  );
  return new;
end;
$$ language plpgsql security definer;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ============================================
-- TRIGGER: LOG HISTORY SAAT STATUS BERUBAH
-- ============================================
create function public.log_ticket_status_change()
returns trigger as $$
begin
  if old.status is distinct from new.status then
    insert into public.ticket_history (ticket_id, old_status, new_status, changed_by)
    values (new.id, old.status, new.status, new.assigned_to);
  end if;
  return new;
end;
$$ language plpgsql security definer;

create trigger on_ticket_status_change
  after update on public.tickets
  for each row execute function public.log_ticket_status_change();

-- ============================================
-- TRIGGER: AUTO NOTIFIKASI STATUS BERUBAH
-- ============================================
create function public.notify_ticket_status_change()
returns trigger as $$
begin
  if old.status is distinct from new.status then
    insert into public.notifications (user_id, ticket_id, message)
    values (new.user_id, new.id, 'Status tiket "' || new.title || '" berubah jadi ' || new.status);

    if new.assigned_to is not null then
      insert into public.notifications (user_id, ticket_id, message)
      values (new.assigned_to, new.id, 'Status tiket "' || new.title || '" berubah jadi ' || new.status);
    end if;
  end if;
  return new;
end;
$$ language plpgsql security definer;

create trigger on_ticket_status_notify
  after update on public.tickets
  for each row execute function public.notify_ticket_status_change();

-- ============================================
-- TRIGGER: AUTO NOTIFIKASI TIKET DI-ASSIGN
-- ============================================
create function public.notify_ticket_assigned()
returns trigger as $$
begin
  if (old.assigned_to is null and new.assigned_to is not null)
     or (old.assigned_to is distinct from new.assigned_to and new.assigned_to is not null) then
    insert into public.notifications (user_id, ticket_id, message)
    values (new.assigned_to, new.id, 'Kamu ditugaskan menangani tiket "' || new.title || '"');
  end if;
  return new;
end;
$$ language plpgsql security definer;

create trigger on_ticket_assigned_notify
  after update on public.tickets
  for each row execute function public.notify_ticket_assigned();

-- ============================================
-- TRIGGER: AUTO NOTIFIKASI KOMENTAR BARU
-- ============================================
create function public.notify_new_comment()
returns trigger as $$
declare
  v_ticket record;
begin
  select * into v_ticket from public.tickets where id = new.ticket_id;

  if v_ticket.user_id != new.user_id then
    insert into public.notifications (user_id, ticket_id, message)
    values (v_ticket.user_id, new.ticket_id, 'Ada balasan baru di tiket "' || v_ticket.title || '"');
  end if;

  if v_ticket.assigned_to is not null and v_ticket.assigned_to != new.user_id then
    insert into public.notifications (user_id, ticket_id, message)
    values (v_ticket.assigned_to, new.ticket_id, 'Ada balasan baru di tiket "' || v_ticket.title || '"');
  end if;

  return new;
end;
$$ language plpgsql security definer;

create trigger on_new_comment_notify
  after insert on public.ticket_comments
  for each row execute function public.notify_new_comment();

-- ============================================
-- ENABLE RLS
-- ============================================
alter table public.profiles enable row level security;
alter table public.tickets enable row level security;
alter table public.ticket_attachments enable row level security;
alter table public.ticket_comments enable row level security;
alter table public.ticket_history enable row level security;
alter table public.notifications enable row level security;

-- ============================================
-- RLS: PROFILES
-- ============================================
create policy "Users can view own profile"
  on public.profiles for select using (auth.uid() = id);

create policy "Admin can view all profiles"
  on public.profiles for select
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

create policy "Users can update own profile"
  on public.profiles for update using (auth.uid() = id);

create policy "Admin can update any profile"
  on public.profiles for update
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

-- ============================================
-- RLS: TICKETS
-- ============================================
create policy "Users can view own tickets"
  on public.tickets for select using (auth.uid() = user_id);

create policy "Helpdesk can view assigned tickets"
  on public.tickets for select using (auth.uid() = assigned_to);

create policy "Admin can view all tickets"
  on public.tickets for select
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

create policy "Users can create tickets"
  on public.tickets for insert with check (auth.uid() = user_id);

create policy "Admin can create ticket for anyone"
  on public.tickets for insert
  with check (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

create policy "Helpdesk can update assigned tickets"
  on public.tickets for update using (auth.uid() = assigned_to);

create policy "Admin can update any ticket"
  on public.tickets for update
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

create policy "Admin can delete ticket"
  on public.tickets for delete
  using (exists (select 1 from public.profiles where id = auth.uid() and role = 'admin'));

-- ============================================
-- RLS: COMMENTS
-- ============================================
create policy "Related users can view comments"
  on public.ticket_comments for select
  using (
    exists (select 1 from public.tickets
      where tickets.id = ticket_comments.ticket_id
      and (tickets.user_id = auth.uid() or tickets.assigned_to = auth.uid()))
    or exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

create policy "Related users can add comments"
  on public.ticket_comments for insert with check (auth.uid() = user_id);

-- ============================================
-- RLS: ATTACHMENTS
-- ============================================
create policy "Related users can view attachments"
  on public.ticket_attachments for select
  using (
    exists (select 1 from public.tickets
      where tickets.id = ticket_attachments.ticket_id
      and (tickets.user_id = auth.uid() or tickets.assigned_to = auth.uid()))
    or exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

create policy "Related users can upload attachments"
  on public.ticket_attachments for insert with check (auth.uid() = uploaded_by);

-- ============================================
-- RLS: HISTORY & NOTIFICATIONS
-- ============================================
create policy "Related users can view history"
  on public.ticket_history for select
  using (
    exists (select 1 from public.tickets
      where tickets.id = ticket_history.ticket_id
      and (tickets.user_id = auth.uid() or tickets.assigned_to = auth.uid()))
    or exists (select 1 from public.profiles where id = auth.uid() and role = 'admin')
  );

create policy "System can insert history"
  on public.ticket_history for insert with check (true);

create policy "Users can view own notifications"
  on public.notifications for select using (auth.uid() = user_id);

create policy "Users can mark own notifications read"
  on public.notifications for update using (auth.uid() = user_id);

create policy "System can insert notifications"
  on public.notifications for insert with check (true);

-- ============================================
-- INDEX (buat lazy loading / performance)
-- ============================================
create index idx_tickets_user_id on public.tickets(user_id);
create index idx_tickets_assigned_to on public.tickets(assigned_to);
create index idx_tickets_status on public.tickets(status);
create index idx_tickets_created_at on public.tickets(created_at desc);
create index idx_comments_ticket_id on public.ticket_comments(ticket_id);
create index idx_history_ticket_id on public.ticket_history(ticket_id);
create index idx_notifications_user_id on public.notifications(user_id, is_read);
