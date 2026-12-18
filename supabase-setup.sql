-- Freedom Gurukul Learning Hub – run this once in Supabase → SQL Editor → New query → Run
create extension if not exists pgcrypto;

create table if not exists lms_users (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text not null unique,
  phone text,
  password_hash text not null,
  active boolean not null default true,
  level int not null default 1,
  session_version int not null default 1,
  login_fails int not null default 0,
  login_lock_until timestamptz,
  pass_fails int not null default 0,
  pass_lock_until timestamptz,
  last_login timestamptz,
  created_at timestamptz not null default now()
);

create table if not exists lms_passcodes (
  course_id text primary key,
  passcode text not null,
  updated_at timestamptz not null default now()
);

create table if not exists lms_progress (
  user_id uuid not null references lms_users(id) on delete cascade,
  course_id text not null,
  unlocked_at timestamptz,
  completed_at timestamptz,
  watched jsonb not null default '[]'::jsonb,
  completion_mail_sent boolean not null default false,
  primary key (user_id, course_id)
);

-- Lock the tables: only the website's server (service key) can read/write them.
alter table lms_users enable row level security;
alter table lms_passcodes enable row level security;
alter table lms_progress enable row level security;

-- Live Master Class registrations (from register.html)
create table if not exists lms_registrations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  mobile text not null,
  city text,
  email text not null,
  occupation text,
  source text,
  created_at timestamptz not null default now()
);
alter table lms_registrations enable row level security;

-- Partner category (1 Ninja, 2 Super Ninja, 3 Sherpa, 4 Master Sherpa, 5 Monk, 6 Zen Monk). Safe to re-run.
alter table lms_users add column if not exists level int not null default 1;

-- Wheel of Life assessments from the homepage — prospect list (12 Dec). Safe to re-run.
create table if not exists lms_wheel (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  mobile text not null,
  email text,
  city text,
  career numeric(4,1),
  wealth numeric(4,1),
  health numeric(4,1),
  purpose numeric(4,1),
  overall numeric(4,1),
  answers jsonb not null default '[]'::jsonb,
  status text not null default 'New',
  created_at timestamptz not null default now()
);
alter table lms_wheel enable row level security;
