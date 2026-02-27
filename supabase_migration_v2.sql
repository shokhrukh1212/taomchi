-- ============================================
-- ReSIP Database Schema v2 — Supabase Migration
-- 
-- Changes from v1:
--   1. FIXED: recipe_ingredients UNIQUE constraint 
--      → removed (recipe_id, ingredient_id) unique
--      → added group_key for ingredient grouping
--   2. FIXED: unit standardization
--      → CHECK constraint with standard codes
--   3. ADDED: pg_trgm for typo-tolerant search
--   4. KEPT: column-based translations (fast MVP)
-- ============================================

-- Enable trigram extension for fuzzy/autocomplete search
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- ============================================
-- 1. Categories
-- ============================================
CREATE TABLE categories (
  id          UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  slug        TEXT UNIQUE NOT NULL,
  name_uz     TEXT NOT NULL,
  name_uz_cyr TEXT,
  name_ru     TEXT,
  sort_order  INT DEFAULT 0,
  created_at  TIMESTAMPTZ DEFAULT now()
);

INSERT INTO categories (slug, name_uz, name_uz_cyr, sort_order) VALUES
  ('asosiy_taomlar', 'Asosiy taomlar',  'Асосий таомлар',  1),
  ('sho_rvalar',     'Sho''rvalar',     'Шўрвалар',        2),
  ('salatlar',       'Salatlar',        'Салатлар',         3),
  ('pishiriqlar',    'Pishiriqlar',     'Пиширишлар',      4),
  ('shirinliklar',   'Shirinliklar',    'Ширинликлар',     5),
  ('ichimliklar',    'Ichimliklar',     'Ичимликлар',      6),
  ('nonushta',       'Nonushta',        'Нонушта',         7),
  ('boshqa',         'Boshqa',          'Бошқа',           8);

-- ============================================
-- 2. Recipes
-- ============================================
CREATE TABLE recipes (
  id              UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  
  -- Identity
  title_uz        TEXT NOT NULL,
  title_uz_cyr    TEXT,
  title_ru        TEXT,
  slug            TEXT UNIQUE NOT NULL,
  
  -- Classification
  category_id     UUID REFERENCES categories(id),
  cuisine         TEXT DEFAULT 'Uzbek',
  halal_status    TEXT DEFAULT 'halal'
                  CHECK (halal_status IN ('halal', 'haram', 'mushbooh', 'unknown')),
  
  -- Media
  image_url       TEXT,
  
  -- Timing
  prep_time_min   INT,
  cook_time_min   INT,
  total_time_min  INT,
  
  -- Metadata
  servings        INT,
  difficulty      TEXT DEFAULT 'oson'
                  CHECK (difficulty IN ('oson', 'o_rta', 'qiyin')),
  
  -- Description
  description_uz      TEXT,
  description_uz_cyr  TEXT,
  description_ru      TEXT,
  
  -- Admin
  is_published    BOOLEAN DEFAULT true,
  source          TEXT,
  source_url      TEXT,
  created_at      TIMESTAMPTZ DEFAULT now(),
  updated_at      TIMESTAMPTZ DEFAULT now()
);

-- Category browsing (home screen)
CREATE INDEX idx_recipes_category ON recipes(category_id) WHERE is_published = true;

-- Full-text search on title
CREATE INDEX idx_recipes_title_uz_fts ON recipes USING gin(to_tsvector('simple', title_uz));

-- Trigram index for typo-tolerant title search / autocomplete
CREATE INDEX idx_recipes_title_uz_trgm ON recipes USING gin(title_uz gin_trgm_ops);

-- Filter indexes
CREATE INDEX idx_recipes_published ON recipes(is_published);
CREATE INDEX idx_recipes_difficulty ON recipes(difficulty) WHERE is_published = true;

-- ============================================
-- 3. Ingredients (master list)
-- ============================================
CREATE TABLE ingredients (
  id              UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  name_uz         TEXT UNIQUE NOT NULL,       -- canonical: 'piyoz'
  name_uz_cyr     TEXT,                       -- 'пийоз'
  name_ru         TEXT,                       -- 'лук'
  group_name      TEXT,                       -- 'sabzavotlar', 'go''sht', 'ziravorlar'
  created_at      TIMESTAMPTZ DEFAULT now()
);

-- Full-text search
CREATE INDEX idx_ingredients_name_uz_fts ON ingredients USING gin(to_tsvector('simple', name_uz));

-- Trigram for autocomplete with typo tolerance
CREATE INDEX idx_ingredients_name_uz_trgm ON ingredients USING gin(name_uz gin_trgm_ops);

-- Group filtering
CREATE INDEX idx_ingredients_group ON ingredients(group_name);

-- ============================================
-- 4. Recipe ↔ Ingredient junction
-- ============================================
--
-- NO UNIQUE(recipe_id, ingredient_id) — same ingredient 
-- can appear multiple times in one recipe:
--   e.g., "tuxum" in "xamir uchun" AND "tuxum" for egg wash
--
CREATE TABLE recipe_ingredients (
  id              UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  recipe_id       UUID NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
  ingredient_id   UUID NOT NULL REFERENCES ingredients(id),
  
  -- Grouping: allows same ingredient in different sections
  group_key       TEXT,                       -- 'xamir_uchun', 'nachinka_uchun', 'bezash_uchun'
  
  -- Amount with standardized units
  amount          DECIMAL,                    -- nullable for "ta'bga ko'ra"
  unit            TEXT                        -- standardized codes only
                  CHECK (unit IS NULL OR unit IN (
                    'g',        -- gramm
                    'kg',       -- kilogramm
                    'ml',       -- millilitr
                    'l',        -- litr
                    'pcs',      -- dona (pieces)
                    'tbsp',     -- osh qoshiq
                    'tsp',      -- choy qoshiq
                    'cup',      -- stakan / piyola
                    'pinch'     -- chimchilash / bir chimdim
                  )),
  
  -- Display
  display_name_uz TEXT,                       -- override: 'qizil piyoz' when canonical is 'piyoz'
  note_uz         TEXT,                       -- 'mayda to''g''rash', 'yumshagincha'
  
  -- Ordering
  sort_order      INT DEFAULT 0,
  is_optional     BOOLEAN DEFAULT false
);

CREATE INDEX idx_ri_recipe ON recipe_ingredients(recipe_id);
CREATE INDEX idx_ri_ingredient ON recipe_ingredients(ingredient_id);
CREATE INDEX idx_ri_group ON recipe_ingredients(recipe_id, group_key);

-- ============================================
-- 5. Recipe instructions
-- ============================================
CREATE TABLE recipe_instructions (
  id              UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  recipe_id       UUID NOT NULL REFERENCES recipes(id) ON DELETE CASCADE,
  step_number     INT NOT NULL,
  text_uz         TEXT NOT NULL,
  text_uz_cyr     TEXT,
  text_ru         TEXT,
  image_url       TEXT,
  timer_seconds   INT,
  UNIQUE(recipe_id, step_number)
);

CREATE INDEX idx_instructions_recipe ON recipe_instructions(recipe_id);

-- ============================================
-- 6. Row Level Security
-- ============================================
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE recipe_ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE recipe_instructions ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Public read" ON categories FOR SELECT USING (true);
CREATE POLICY "Public read" ON recipes FOR SELECT USING (true);
CREATE POLICY "Public read" ON ingredients FOR SELECT USING (true);
CREATE POLICY "Public read" ON recipe_ingredients FOR SELECT USING (true);
CREATE POLICY "Public read" ON recipe_instructions FOR SELECT USING (true);

-- ============================================
-- 7. Auto-update timestamp trigger
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER recipes_updated_at
  BEFORE UPDATE ON recipes
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ============================================
-- 8. "Nima pishirsam?" query
-- ============================================
-- This query counts DISTINCT ingredients per recipe,
-- so if "tuxum" appears twice (dough + egg wash),
-- it only counts as 1 matched ingredient.
--
-- Replace the UUID array with actual ingredient IDs.
-- ============================================
/*
SELECT 
  r.id,
  r.title_uz,
  r.image_url,
  r.total_time_min,
  r.difficulty,
  COUNT(DISTINCT ri.ingredient_id) AS total_ingredients,
  COUNT(DISTINCT ri.ingredient_id) FILTER (
    WHERE ri.ingredient_id = ANY(ARRAY['uuid-1', 'uuid-2', 'uuid-3']::UUID[])
  ) AS matched,
  ROUND(
    100.0 * COUNT(DISTINCT ri.ingredient_id) FILTER (
      WHERE ri.ingredient_id = ANY(ARRAY['uuid-1', 'uuid-2', 'uuid-3']::UUID[])
    ) / COUNT(DISTINCT ri.ingredient_id)
  ) AS match_percent
FROM recipes r
JOIN recipe_ingredients ri ON ri.recipe_id = r.id
WHERE r.is_published = true
GROUP BY r.id
HAVING COUNT(DISTINCT ri.ingredient_id) FILTER (
  WHERE ri.ingredient_id = ANY(ARRAY['uuid-1', 'uuid-2', 'uuid-3']::UUID[])
) > 0
ORDER BY match_percent DESC, matched DESC;
*/

-- ============================================
-- 9. Trigram search examples
-- ============================================
/*
-- Autocomplete: find ingredients matching "piyo" (or typo "pioz")
SELECT name_uz, similarity(name_uz, 'pioz') AS sim
FROM ingredients
WHERE name_uz % 'pioz'    -- % = trigram similarity operator
ORDER BY sim DESC
LIMIT 10;

-- Recipe title search with typo tolerance
SELECT title_uz, similarity(title_uz, 'palov') AS sim
FROM recipes
WHERE title_uz % 'palov' AND is_published = true
ORDER BY sim DESC
LIMIT 20;
*/

-- ============================================
-- Unit reference (for your cleanup work)
-- ============================================
/*
  Code    | Uzbek          | Russian           | Usage
  --------|----------------|-------------------|------------------
  g       | gramm          | грамм             | un, shakar, go'sht
  kg      | kilogramm      | килограмм         | katta miqdor
  ml      | millilitr      | миллилитр         | suv, yog', sut
  l       | litr           | литр              | katta suyuqlik
  pcs     | dona           | штук              | tuxum, piyoz, pomidor
  tbsp    | osh qoshiq     | столовая ложка    | yog', tuz, ziravorlar
  tsp     | choy qoshiq    | чайная ложка      | ziravorlar, vanil
  cup     | stakan/piyola  | стакан            | un, guruch, suv
  pinch   | bir chimdim    | щепотка           | tuz, zira, murch
*/
