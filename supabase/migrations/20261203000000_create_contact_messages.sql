create table if not exists public.contact_messages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users (id) on delete set null,
  name text not null check (char_length(btrim(name)) between 1 and 80),
  email text not null check (
    char_length(btrim(email)) between 3 and 254
    and email ~* '^[^[:space:]@]+@[^[:space:]@]+\.[^[:space:]@]+$'
  ),
  subject text not null check (char_length(btrim(subject)) between 1 and 120),
  message text not null check (char_length(btrim(message)) between 10 and 3000),
  created_at timestamptz not null default now()
);

create index if not exists contact_messages_user_id_idx
  on public.contact_messages (user_id)
  where user_id is not null;

alter table public.contact_messages enable row level security;

revoke all on table public.contact_messages from public;
grant insert on table public.contact_messages to anon, authenticated;
grant all on table public.contact_messages to service_role;

create policy "Anyone can submit a contact message"
  on public.contact_messages for insert
  to anon, authenticated
  with check (user_id is null or (select auth.uid()) = user_id);
