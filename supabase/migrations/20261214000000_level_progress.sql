create table if not exists public.level_progress (
    user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
    course_id text not null,
    level_id text not null,
    completed_at timestamptz not null,
    created_at timestamptz not null default now(),
    primary key (user_id, level_id)
);

alter table public.level_progress enable row level security;

revoke all on public.level_progress from anon, authenticated;
grant select, insert on public.level_progress to authenticated;

create policy "Owners read their level progress"
    on public.level_progress for select
    to authenticated
    using ((select auth.uid()) = user_id);

create policy "Owners add their level progress"
    on public.level_progress for insert
    to authenticated
    with check ((select auth.uid()) = user_id);
