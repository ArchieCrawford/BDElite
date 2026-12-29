-- Remove the mistaken 12U team from BD Elite.
-- 12 is the default roster size for each remaining age group, not a 12U division.
-- Apply on the TAYP Supabase project (ehxustkupuqwrxgflicm).
--
-- Safety:
--   * Touches only team id '12u'
--   * Deletes that team row only when it has 0 players
--   * Aborts without deleting if any bdelite_players row exists for 12u
--   * Does not change 8U, 10U, 18U, editors, or any player rows
--   * Leaves roster_size default 12 and the add/remove slot guards in place

do $$
declare
  twelve_u_players int;
  players_before int;
  editors_before int;
  other_teams_before int;
begin
  select count(*) into twelve_u_players
  from public.bdelite_players
  where team_id = '12u';

  if twelve_u_players > 0 then
    raise exception 'Aborting: 12U has % player row(s). Hide the team instead of deleting it.', twelve_u_players;
  end if;

  select count(*) into players_before from public.bdelite_players;
  select count(*) into editors_before from public.bdelite_editors;
  select count(*) into other_teams_before
  from public.bdelite_teams
  where id <> '12u';

  delete from public.bdelite_teams
  where id = '12u';

  if (select count(*) from public.bdelite_players) <> players_before then
    raise exception 'Aborting: bdelite_players row count changed while removing 12U.';
  end if;
  if (select count(*) from public.bdelite_editors) <> editors_before then
    raise exception 'Aborting: bdelite_editors row count changed while removing 12U.';
  end if;
  if (select count(*) from public.bdelite_teams where id <> '12u') <> other_teams_before then
    raise exception 'Aborting: another team row changed while removing 12U.';
  end if;
  if exists (select 1 from public.bdelite_teams where id = '12u') then
    raise exception 'Aborting: 12U team row is still present after delete.';
  end if;
end $$;
