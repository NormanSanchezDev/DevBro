create table if not exists public.developer_assessments (
    id uuid primary key,
    user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
    version text not null,
    completed_at timestamptz not null,
    level text not null check (level in ('beginner', 'junior', 'midLevel', 'senior')),
    overall_score integer not null check (overall_score between 0 and 100),
    payload jsonb not null,
    created_at timestamptz not null default now()
);

create index if not exists developer_assessments_user_completed_idx
    on public.developer_assessments (user_id, completed_at desc);

alter table public.developer_assessments enable row level security;

revoke all on public.developer_assessments from anon, authenticated;
grant select, insert on public.developer_assessments to authenticated;

create policy "Owners read their assessments"
    on public.developer_assessments for select
    to authenticated
    using ((select auth.uid()) = user_id);

create policy "Owners add their assessments"
    on public.developer_assessments for insert
    to authenticated
    with check ((select auth.uid()) = user_id);
