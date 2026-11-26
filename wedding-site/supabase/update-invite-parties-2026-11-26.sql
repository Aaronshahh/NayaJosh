-- Raise Molika & Subhash Thakur's party size from 3 to 5 (two more guests)
-- for both the Mehndi (event_key 'sangeet') and the Wedding invite lists.
-- Generated 2026-11-26. Already applied to production via the REST API;
-- kept here so the SQL history matches the live data.

update public.invite_parties
set party_size_limit = 5
where display_name = 'Molika & Subhash Thakur'
  and event_key in ('sangeet', 'wedding');
