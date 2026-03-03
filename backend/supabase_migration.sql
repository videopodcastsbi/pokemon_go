-- ================================================
-- LKPD Sprint 1: Users Table for Supabase
-- Jalankan SQL ini di Supabase Dashboard → SQL Editor
-- ================================================

CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  username TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  saldo_uang INTEGER DEFAULT 10000,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable Row Level Security (RLS) - required by Supabase
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Policy: Allow service_role (backend) full access
CREATE POLICY "Service role full access" ON users
  FOR ALL
  USING (true)
  WITH CHECK (true);
