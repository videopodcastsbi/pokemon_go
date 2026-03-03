-- ================================================
-- LKPD Sprint 2: Cards & Collections for Supabase
-- Jalankan SQL ini di Supabase Dashboard → SQL Editor
-- ================================================

-- Tabel harga berdasarkan rarity (statis)
CREATE TABLE IF NOT EXISTS card_prices (
  id SERIAL PRIMARY KEY,
  rarity TEXT UNIQUE NOT NULL,
  price INTEGER NOT NULL DEFAULT 100
);

-- Insert harga statis per rarity
INSERT INTO card_prices (rarity, price) VALUES
  ('Common', 100),
  ('Uncommon', 250),
  ('Rare', 500),
  ('Rare Holo', 1000),
  ('Rare Holo EX', 2000),
  ('Rare Holo GX', 2500),
  ('Rare Holo V', 2000),
  ('Rare VMAX', 3000),
  ('Rare Ultra', 3500),
  ('Rare Secret', 5000),
  ('Rare Holo VSTAR', 3000),
  ('Rare Shiny', 4000),
  ('Illustration Rare', 4500),
  ('Special Art Rare', 5000),
  ('Hyper Rare', 6000),
  ('Promo', 200),
  ('Amazing Rare', 3000)
ON CONFLICT (rarity) DO NOTHING;

-- Tabel koleksi user
CREATE TABLE IF NOT EXISTS user_collections (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  card_id_tcgdex TEXT NOT NULL,
  card_name TEXT,
  card_image TEXT,
  card_rarity TEXT,
  acquired_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, card_id_tcgdex)
);

-- Enable RLS
ALTER TABLE card_prices ENABLE ROW LEVEL SECURITY;
ALTER TABLE user_collections ENABLE ROW LEVEL SECURITY;

-- Policy: Allow service_role full access
CREATE POLICY "Service role full access on card_prices" ON card_prices
  FOR ALL USING (true) WITH CHECK (true);

CREATE POLICY "Service role full access on user_collections" ON user_collections
  FOR ALL USING (true) WITH CHECK (true);
