-- BD Elite roster slots: 12 per age group, with safe add/remove from /admin.
-- Apply this on the TAYP Supabase project (ehxustkupuqwrxgflicm) after merge.
-- Live site tables: public.bdelite_teams.roster_size (not the unused bdelite.divisions schema).
--
-- Non-destructive:
--   * Does not DELETE, TRUNCATE, or DROP player, editor, or team rows
--   * Does not rewrite names, numbers, positions, notes, or editor emails
--   * Only updates bdelite_teams.roster_size (and adds a default, check, and guard trigger)
--   * Target size is GREATEST(12, current player count), so filled rosters stay intact
--   * Aborts if the player, editor, or team row count changes while this script runs
--
-- Current live snapshot at script authoring (re-check before applying):
--   * 8U: 3 saved players, roster_size 10 → 12
--   * 10U: 0 players, roster_size 10 → 12
--   * 18U: 0 players, roster_size 17 → 12
--   * If any team already has more than 12 players, roster_size stays at the player count

create temporary table if not exists bdelite_roster_size_guard (
  players_before int not null,
  editors_before int not null,
  teams_before int not null
);

delete from bdelite_roster_size_guard;
insert into bdelite_roster_size_guard (players_before, editors_before, teams_before)
select
  (select count(*) from public.bdelite_players),
  (select count(*) from public.bdelite_editors),
  (select count(*) from public.bdelite_teams);

alter table public.bdelite_teams
  alter column roster_size set default 12;

update public.bdelite_teams t
set roster_size = greatest(
  12,
  (select count(*)::int from public.bdelite_players p where p.team_id = t.id)
);

alter table public.bdelite_teams
  drop constraint if exists bdelite_teams_roster_size_range;

alter table public.bdelite_teams
  add constraint bdelite_teams_roster_size_range
  check (roster_size between 1 and 40);

do $$
declare
  g bdelite_roster_size_guard%rowtype;
begin
  select * into g from bdelite_roster_size_guard;
  if (select count(*) from public.bdelite_players) <> g.players_before then
    raise exception 'Aborting: bdelite_players row count changed during roster-size update.';
  end if;
  if (select count(*) from public.bdelite_editors) <> g.editors_before then
    raise exception 'Aborting: bdelite_editors row count changed during roster-size update.';
  end if;
  if (select count(*) from public.bdelite_teams) <> g.teams_before then
    raise exception 'Aborting: bdelite_teams row count changed during roster-size update.';
  end if;
end $$;

-- Editors may change roster_size from /admin, but never below the filled player count
-- and never outside 1–40. Players themselves are never deleted by this rule.
create or replace function public.bdelite_guard_roster_size()
returns trigger
language plpgsql
set search_path = public
as $$
declare
  filled int;
begin
  if new.roster_size is null or new.roster_size < 1 or new.roster_size > 40 then
    raise exception 'Roster size must be between 1 and 40.';
  end if;

  select count(*)::int into filled
  from public.bdelite_players
  where team_id = new.id;

  if new.roster_size < filled then
    raise exception 'Cannot drop roster size below the % filled player slot(s). Remove a player first.', filled;
  end if;

  return new;
end;
$$;

drop trigger if exists bdelite_teams_guard_roster_size on public.bdelite_teams;
create trigger bdelite_teams_guard_roster_size
  before insert or update of roster_size on public.bdelite_teams
  for each row execute function public.bdelite_guard_roster_size();

comment on column public.bdelite_teams.roster_size is
  'Number of roster slots shown for this age group on bdel1te.com. Default 12; editors can add or remove slots from /admin.';

drop table if exists bdelite_roster_size_guard;
