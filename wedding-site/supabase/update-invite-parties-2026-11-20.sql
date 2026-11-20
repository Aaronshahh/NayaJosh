-- Add Manohar Mahaseth (plus up to 3 additional guests) to both the
-- Mehndi (event_key 'sangeet') and the Wedding invite lists.
-- Generated 2026-11-20. Run in the Supabase SQL editor.

insert into public.invite_parties
  (event_key, sort_order, display_name, invited_names, party_size_limit)
values
  (
    'sangeet',
    (select coalesce(max(sort_order), 0) + 1 from public.invite_parties where event_key = 'sangeet'),
    'Manohar Mahaseth',
    array['Manohar Mahaseth'],
    4
  ),
  (
    'wedding',
    (select coalesce(max(sort_order), 0) + 1 from public.invite_parties where event_key = 'wedding'),
    'Manohar Mahaseth',
    array['Manohar Mahaseth'],
    4
  );
