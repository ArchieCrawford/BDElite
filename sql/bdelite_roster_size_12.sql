-- BD Elite roster slots: 12 per age group, with safe add/remove from /admin.
-- Apply this on the TAYP Supabase project (ehxustkupuqwrxgflicm) after merge.
-- Live site tables: public.bdelite_teams.roster_size (not the unused bdelite.divisions schema).
--
-- Safe for existing players:
--   * 8U currently has 2 saved players and roster_size 10 → becomes 12
--   * 10U currently has 0 players and roster_size 10 → becomes 12
--   * 18U currently has 0 players and roster_size 17 → becomes 12
--   * If any team already has more than 12 players, roster_size stays at the player count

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
