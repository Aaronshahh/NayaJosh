-- Run this in the Supabase SQL Editor once.

create table if not exists public.rsvps (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  full_name text not null,
  email text not null,
  event_key text not null check (event_key in ('sangeet', 'wedding')),
  event_name text not null,
  attending boolean not null,
  guest_count integer not null default 0 check (guest_count >= 0 and guest_count <= 5),
  guest_names text[] not null default '{}'::text[],
  invitee_responses jsonb not null default '[]'::jsonb,
  message text,
  event_date text,
  event_time text,
  event_location text
);

-- Safe to run against an existing RSVP table.
alter table public.rsvps
  add column if not exists guest_names text[] not null default '{}'::text[],
  add column if not exists invitee_responses jsonb not null default '[]'::jsonb;

create index if not exists rsvps_created_at_idx on public.rsvps (created_at desc);
create index if not exists rsvps_event_key_idx on public.rsvps (event_key);
create index if not exists rsvps_email_idx on public.rsvps (email);

-- Server uses the service role key, so RLS can stay on with no public policies.
alter table public.rsvps enable row level security;

-- Invitation parties power the RSVP name search. party_size_limit includes
-- the named invitees, so the number of additional guests allowed is:
-- party_size_limit - cardinality(invited_names).
create table if not exists public.invite_parties (
  id uuid primary key default gen_random_uuid(),
  event_key text not null check (event_key in ('sangeet', 'wedding')),
  display_name text not null,
  invited_names text[] not null,
  party_size_limit integer not null check (party_size_limit > 0),
  sort_order integer not null check (sort_order > 0),
  constraint invite_parties_has_names check (cardinality(invited_names) > 0),
  constraint invite_parties_capacity_covers_invitees
    check (party_size_limit >= cardinality(invited_names)),
  constraint invite_parties_event_display_name_key unique (event_key, display_name),
  constraint invite_parties_event_sort_order_key unique (event_key, sort_order)
);

alter table public.rsvps
  add column if not exists invite_party_id uuid references public.invite_parties(id);

create index if not exists invite_parties_event_key_idx
  on public.invite_parties (event_key);
create index if not exists rsvps_invite_party_id_idx
  on public.rsvps (invite_party_id);

-- Server routes use the service role key; invite data should not be public.
alter table public.invite_parties enable row level security;

insert into public.invite_parties
  (event_key, sort_order, display_name, invited_names, party_size_limit)
values
  ('sangeet', 1, 'Naya & Joshua', array['Naya', 'Joshua'], 2),
  ('sangeet', 2, 'Swati, Aaron & Rajiv Shah', array['Swati Shah', 'Aaron Shah', 'Rajiv Shah'], 3),
  ('sangeet', 3, 'Gita Saha', array['Gita Saha'], 1),
  ('sangeet', 4, 'Rameshwar Shah', array['Rameshwar Shah'], 1),
  ('sangeet', 5, 'Merlyn & Ted Saha', array['Merlyn Saha', 'Ted Saha'], 2),
  ('sangeet', 6, 'Mannie & Arnold Saha', array['Mannie Saha', 'Arnold Saha'], 2),
  ('sangeet', 7, 'Nikka & Alvin Saha', array['Nikka Saha', 'Alvin Saha'], 5),
  ('sangeet', 8, 'Sumedha & Manoj Sah', array['Sumedha Sah', 'Manoj Sah'], 4),
  ('sangeet', 9, 'Bandana & Sunil Shah', array['Bandana Shah', 'Sunil Shah'], 3),
  ('sangeet', 10, 'Binam & Pramod Mahaseth', array['Binam Mahaseth', 'Pramod Mahaseth'], 4),
  ('sangeet', 11, 'Mrs. & Mr. Hemchandra Mahaseth', array['Mrs. Hemchandra Mahaseth', 'Mr. Hemchandra Mahaseth'], 2),
  ('sangeet', 12, 'Mrs. & Mr. Hari Mahaseth', array['Mrs. Hari Mahaseth', 'Mr. Hari Mahaseth'], 5),
  ('sangeet', 13, 'Mrs. & Mr. Suresh Sah', array['Mrs. Suresh Sah', 'Mr. Suresh Sah'], 4),
  ('sangeet', 14, 'Moni & Amit Sah', array['Moni Sah', 'Amit Sah'], 3),
  ('sangeet', 15, 'Na Bee Na & Roshan Mahato', array['Na Bee Na', 'Roshan Mahato'], 3),
  ('sangeet', 16, 'Mrs. & Mr. Bigyan Sharma', array['Mrs. Bigyan Sharma', 'Mr. Bigyan Sharma'], 3),
  ('sangeet', 17, 'Anju & Abadesh Ja', array['Anju Ja', 'Abadesh Ja'], 6),
  ('sangeet', 18, 'Bhoomija Kannan & Srikanth Seshadri', array['Bhoomija Kannan', 'Srikanth Seshadri'], 2),
  ('sangeet', 19, 'Mrs. & Mr. Manpreet Kaur', array['Mrs. Manpreet Kaur', 'Mr. Manpreet Kaur'], 2),
  ('sangeet', 20, 'Molika & Subhash Thakur', array['Molika Thakur', 'Subhash Thakur'], 3),
  ('sangeet', 21, 'Sharin Khokar', array['Sharin Khokar'], 2),
  ('sangeet', 22, 'Jyoti & Prem Bairoliya', array['Jyoti Bairoliya', 'Prem Bairoliya'], 2),
  ('sangeet', 23, 'Renuka Singh', array['Renuka Singh'], 1),
  ('sangeet', 24, 'Madhu Singh', array['Madhu Singh'], 1),
  ('sangeet', 25, 'Arti & Murari Prasad', array['Arti Prasad', 'Murari Prasad'], 3),
  ('sangeet', 26, 'Chantal Richer', array['Chantal Richer'], 2),
  ('sangeet', 27, 'Dianne Brien', array['Dianne Brien'], 1),
  ('sangeet', 28, 'Amanda Hackett', array['Amanda Hackett'], 1),
  ('sangeet', 29, 'Sarah Parent & Jonathan Mendoza', array['Sarah Parent', 'Jonathan Mendoza'], 2),
  ('sangeet', 30, 'Joanne Richer', array['Joanne Richer'], 1),
  ('sangeet', 31, 'Katie Napper', array['Katie Napper'], 2),
  ('sangeet', 32, 'Ardele & Tom Mesman', array['Ardele Mesman', 'Tom Mesman'], 2),
  ('sangeet', 33, 'Christa Mesman & Travis Birtch', array['Christa Mesman', 'Travis Birtch'], 4),
  ('sangeet', 34, 'Megan Regimbald & Dj Parent', array['Megan Regimbald', 'Dj Parent'], 3),
  ('sangeet', 35, 'Tracey & Marcus Cantwell', array['Tracey Cantwell', 'Marcus Cantwell'], 5),
  ('sangeet', 36, 'Vivian & Dave Parent', array['Vivian Parent', 'Dave Parent'], 2),
  ('sangeet', 37, 'Connor Nicell', array['Connor Nicell'], 1),
  ('sangeet', 38, 'Bardia Parmoun', array['Bardia Parmoun'], 1),
  ('sangeet', 39, 'Matthew Reid', array['Matthew Reid'], 1),
  ('sangeet', 40, 'Maxwell Ernst', array['Maxwell Ernst'], 1),
  ('sangeet', 41, 'Max Godfrey', array['Max Godfrey'], 2),
  ('sangeet', 42, 'Lindsay Yhap & Thomas Godfrey', array['Lindsay Yhap', 'Thomas Godfrey'], 2),
  ('sangeet', 43, 'Vince Dastoli', array['Vince Dastoli'], 2),
  ('sangeet', 44, 'Jamie Drone', array['Jamie Drone'], 1),
  ('sangeet', 45, 'Bridge & Anand Mishra', array['Bridge Mishra', 'Anand Mishra'], 4),
  ('sangeet', 46, 'Manohar Mahaseth', array['Manohar Mahaseth'], 4),
  ('wedding', 1, 'Naya & Joshua', array['Naya', 'Joshua'], 2),
  ('wedding', 2, 'Chantal Richer', array['Chantal Richer'], 2),
  ('wedding', 3, 'Sarah Parent & Jonathan Mendoza', array['Sarah Parent', 'Jonathan Mendoza'], 2),
  ('wedding', 4, 'Joanne Richer', array['Joanne Richer'], 1),
  ('wedding', 5, 'Katie Napper', array['Katie Napper'], 2),
  ('wedding', 6, 'Megan Regimbald & Dj Parent', array['Megan Regimbald', 'Dj Parent'], 3),
  ('wedding', 7, 'Tracey & Marcus Cantwell', array['Tracey Cantwell', 'Marcus Cantwell'], 5),
  ('wedding', 8, 'Vivian & Dave Parent', array['Vivian Parent', 'Dave Parent'], 2),
  ('wedding', 9, 'Vivian & Sean Richer', array['Vivian Richer', 'Sean Richer'], 2),
  ('wedding', 10, 'Ardele & Tom Mesman', array['Ardele Mesman', 'Tom Mesman'], 2),
  ('wedding', 11, 'Christa Mesman & Travis Birtch', array['Christa Mesman', 'Travis Birtch'], 4),
  ('wedding', 12, 'Marian Scollan', array['Marian Scollan'], 2),
  ('wedding', 13, 'Reyna Tao & Daniel Dobre', array['Reyna Tao', 'Daniel Dobre'], 2),
  ('wedding', 14, 'Jamie Drone', array['Jamie Drone'], 2),
  ('wedding', 15, 'Connor Nicell', array['Connor Nicell'], 1),
  ('wedding', 16, 'Bardia Parmoun', array['Bardia Parmoun'], 1),
  ('wedding', 17, 'Matthew Reid', array['Matthew Reid'], 1),
  ('wedding', 18, 'Maxwell Ernst', array['Maxwell Ernst'], 1),
  ('wedding', 19, 'Max Godfrey', array['Max Godfrey'], 2),
  ('wedding', 20, 'Lindsay Yhap & Thomas Godfrey', array['Lindsay Yhap', 'Thomas Godfrey'], 2),
  ('wedding', 21, 'Vince Dastoli', array['Vince Dastoli'], 2),
  ('wedding', 22, 'Rilee & Connor Mozer', array['Rilee Mozer', 'Connor Mozer'], 2),
  ('wedding', 23, 'Meghan Brant & Andrew Racz', array['Meghan Brant', 'Andrew Racz'], 2),
  ('wedding', 24, 'Danielle Morel & Gaelan Moffat', array['Danielle Morel', 'Gaelan Moffat'], 2),
  ('wedding', 25, 'Dianne Brien', array['Dianne Brien'], 1),
  ('wedding', 26, 'Amanda Hackett', array['Amanda Hackett'], 1),
  ('wedding', 27, 'Swati & Rajiv Shah', array['Swati Shah', 'Rajiv Shah'], 2),
  ('wedding', 28, 'Aaron Shah', array['Aaron Shah'], 1),
  ('wedding', 29, 'Aaron Shah F1', array['Aaron Shah F1'], 1),
  ('wedding', 30, 'Aaron Shah F2', array['Aaron Shah F2'], 1),
  ('wedding', 31, 'Aaron Shah F3', array['Aaron Shah F3'], 1),
  ('wedding', 32, 'Gita Saha', array['Gita Saha'], 1),
  ('wedding', 33, 'Rameshwar Shah', array['Rameshwar Shah'], 1),
  ('wedding', 34, 'Merlyn & Ted Saha', array['Merlyn Saha', 'Ted Saha'], 2),
  ('wedding', 35, 'Mannie & Arnold Saha', array['Mannie Saha', 'Arnold Saha'], 2),
  ('wedding', 36, 'Nikka & Alvin Saha', array['Nikka Saha', 'Alvin Saha'], 5),
  ('wedding', 37, 'Sumedha & Manoj Sah', array['Sumedha Sah', 'Manoj Sah'], 4),
  ('wedding', 38, 'Bandana & Sunil Shah', array['Bandana Shah', 'Sunil Shah'], 3),
  ('wedding', 39, 'Binam & Pramod Mahaseth', array['Binam Mahaseth', 'Pramod Mahaseth'], 4),
  ('wedding', 40, 'Mrs. & Mr. Hemchandra Mahaseth', array['Mrs. Hemchandra Mahaseth', 'Mr. Hemchandra Mahaseth'], 2),
  ('wedding', 41, 'Mrs. & Mr. Hari Mahaseth', array['Mrs. Hari Mahaseth', 'Mr. Hari Mahaseth'], 5),
  ('wedding', 42, 'Mrs. & Mr. Suresh Sah', array['Mrs. Suresh Sah', 'Mr. Suresh Sah'], 4),
  ('wedding', 43, 'Moni & Amit Sah', array['Moni Sah', 'Amit Sah'], 3),
  ('wedding', 44, 'Anju & Abadesh Ja', array['Anju Ja', 'Abadesh Ja'], 6),
  ('wedding', 45, 'Bhoomija & Srikanth Seshadri', array['Bhoomija Seshadri', 'Srikanth Seshadri'], 2),
  ('wedding', 46, 'Mr. & Mrs. Manpreet Kaur', array['Mr. Manpreet Kaur', 'Mrs. Manpreet Kaur'], 2),
  ('wedding', 47, 'Molika & Subhash Thakur', array['Molika Thakur', 'Subhash Thakur'], 3),
  ('wedding', 48, 'Sharin Khokar & Bilal Khokar', array['Sharin Khokar', 'Bilal Khokar'], 5),
  ('wedding', 49, 'Jyoti & Prem Bairoliya', array['Jyoti Bairoliya', 'Prem Bairoliya'], 2),
  ('wedding', 50, 'Renuka Singh', array['Renuka Singh'], 1),
  ('wedding', 51, 'Madhu Singh & Rajesh Chaudhary', array['Madhu Singh', 'Rajesh Chaudhary'], 2),
  ('wedding', 52, 'Arti & Murari Prasad', array['Arti Prasad', 'Murari Prasad'], 3),
  ('wedding', 53, 'Sonia & Kamal Goyal', array['Sonia Goyal', 'Kamal Goyal'], 2),
  ('wedding', 54, 'Swapna & Vishwanath Reddy Bale', array['Swapna Reddy Bale', 'Vishwanath Reddy Bale'], 2),
  ('wedding', 55, 'Amtul Shakoor & Bruhan Ahmad', array['Amtul Shakoor', 'Bruhan Ahmad'], 2),
  ('wedding', 56, 'Ranju & Manohar Sah', array['Ranju Sah', 'Manohar Sah'], 2),
  ('wedding', 57, 'Mrs. & Mr. Satyendra Mandal', array['Mrs. Satyendra Mandal', 'Mr. Satyendra Mandal'], 2),
  ('wedding', 58, 'Bridge & Anand Mishra', array['Bridge Mishra', 'Anand Mishra'], 4),
  ('wedding', 59, 'Na Bee Na & Roshan Mahato', array['Na Bee Na', 'Roshan Mahato'], 3),
  ('wedding', 60, 'Mrs. & Mr. Bigyan Sharma', array['Mrs. Bigyan Sharma', 'Mr. Bigyan Sharma'], 3),
  ('wedding', 61, 'Camera Man + DJ', array['Camera Man', 'DJ'], 3),
  ('wedding', 62, 'Manohar Mahaseth', array['Manohar Mahaseth'], 4)
on conflict (event_key, display_name) do update set
  invited_names = excluded.invited_names,
  party_size_limit = excluded.party_size_limit,
  sort_order = excluded.sort_order;
