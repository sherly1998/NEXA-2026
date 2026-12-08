alter table players add column if not exists archived boolean not null default false;
alter table players add column if not exists partner_request text;
alter table players add column if not exists opponent_request text;

alter table attendance add column if not exists wait_started_at timestamptz;
update attendance
set wait_started_at = checked_in_at
where wait_started_at is null;

alter table sessions add column if not exists closed_at timestamptz;
alter table matches add column if not exists manual boolean not null default false;

create table if not exists player_grade_history (
  id uuid primary key default gen_random_uuid(),
  session_id uuid references sessions(id) on delete cascade,
  match_id uuid references matches(id) on delete cascade,
  player_id uuid references players(id) on delete cascade,
  grade_before text not null,
  grade_after text not null,
  rating_before integer not null default 0,
  rating_after integer not null default 0,
  rating_delta integer not null default 0,
  result text not null,
  opponent_grades text,
  created_at timestamptz not null default now()
);

alter table player_grade_history enable row level security;
drop policy if exists grade_history_select on player_grade_history;
drop policy if exists grade_history_insert on player_grade_history;
create policy grade_history_select on player_grade_history for select to anon, authenticated using (true);
create policy grade_history_insert on player_grade_history for insert to authenticated with check (true);
