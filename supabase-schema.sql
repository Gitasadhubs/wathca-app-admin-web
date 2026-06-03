-- ============================================================
-- Watcha IPTV Platform — Supabase Schema
-- Run this in: Supabase Dashboard > SQL Editor > New Query
-- ============================================================

-- 1. Categories table
CREATE TABLE IF NOT EXISTS public.categories (
  id          SERIAL PRIMARY KEY,
  name        TEXT NOT NULL,
  sport_type  TEXT NOT NULL DEFAULT 'other',
  icon        TEXT,
  description TEXT,
  sort_order  INTEGER NOT NULL DEFAULT 0,
  is_active   BOOLEAN NOT NULL DEFAULT true,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 2. Channels table
CREATE TABLE IF NOT EXISTS public.channels (
  id          SERIAL PRIMARY KEY,
  name        TEXT NOT NULL,
  stream_url  TEXT NOT NULL,
  category_id INTEGER REFERENCES public.categories(id) ON DELETE SET NULL,
  logo_url    TEXT,
  description TEXT,
  country     TEXT,
  language    TEXT,
  is_active   BOOLEAN NOT NULL DEFAULT true,
  is_featured BOOLEAN NOT NULL DEFAULT false,
  sort_order  INTEGER NOT NULL DEFAULT 0,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 3. Admin users table
CREATE TABLE IF NOT EXISTS public.admin_users (
  id            SERIAL PRIMARY KEY,
  username      TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. Insert default admin (username: admin, password: admin123)
INSERT INTO public.admin_users (username, password_hash)
VALUES ('admin', 'admin123')
ON CONFLICT (username) DO NOTHING;

-- 5. Sample sport categories
INSERT INTO public.categories (name, sport_type, icon, sort_order) VALUES
  ('Cricket',    'cricket',    '🏏', 1),
  ('Football',   'football',   '⚽', 2),
  ('Tennis',     'tennis',     '🎾', 3),
  ('Basketball', 'basketball', '🏀', 4)
ON CONFLICT DO NOTHING;

-- 6. Sample channels (replace stream_url with real IPTV m3u8 links)
INSERT INTO public.channels (name, stream_url, category_id, country, language, is_active, is_featured, sort_order)
SELECT 'Sky Sports Cricket', 'https://example.com/sky-sports-cricket.m3u8', c.id, 'UK', 'English', true, true, 1
FROM public.categories c WHERE c.name = 'Cricket' LIMIT 1;

INSERT INTO public.channels (name, stream_url, category_id, country, language, is_active, is_featured, sort_order)
SELECT 'ESPN Cricket', 'https://example.com/espn-cricket.m3u8', c.id, 'USA', 'English', true, false, 2
FROM public.categories c WHERE c.name = 'Cricket' LIMIT 1;

INSERT INTO public.channels (name, stream_url, category_id, country, language, is_active, is_featured, sort_order)
SELECT 'beIN Sports', 'https://example.com/bein-sports.m3u8', c.id, 'QAT', 'Arabic', true, true, 1
FROM public.categories c WHERE c.name = 'Football' LIMIT 1;

INSERT INTO public.channels (name, stream_url, category_id, country, language, is_active, is_featured, sort_order)
SELECT 'Fox Sports', 'https://example.com/fox-sports.m3u8', c.id, 'USA', 'English', true, false, 2
FROM public.categories c WHERE c.name = 'Football' LIMIT 1;

-- 7. Disable Row Level Security on all tables (for server-side access with service role)
ALTER TABLE public.categories DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.channels DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.admin_users DISABLE ROW LEVEL SECURITY;
