# MVP 50 Recipes — README

## What is this?

We have 500+ scraped recipes in a big JSON file. Most of them have messy data — wrong ingredients, missing instructions, metadata mixed in with ingredients, etc.

This folder contains **50 selected recipes** that have been cleaned by a Python script and split into 4 data files that match our Supabase database tables. There is also 1 report file that tells you what still needs fixing by hand.

---

## The 5 Files

### 1. `mvp_50_recipes.json`

**What:** The main recipe list. One object per recipe.  
**Contains:** Title, category, cooking time, servings, difficulty, halal status, image URL.  
**Maps to:** `recipes` table in Supabase.

### 2. `mvp_50_ingredients.json`

**What:** A list of all unique ingredients found across the 50 recipes.  
**Example:** "piyoz", "kartoshka", "tuxum", "un" — each ingredient appears only once.  
**Maps to:** `ingredients` table in Supabase.  
**Why separate?** This powers the "Nima pishirsam?" feature — users pick from this list to find recipes.

### 3. `mvp_50_recipe_ingredients.json`

**What:** Connects recipes to ingredients. Says "Recipe X uses Ingredient Y, 200 grams."  
**Contains:** recipe_id, ingredient_id, amount, unit, group (like "xamir_uchun" or "nachinka_uchun"), notes.  
**Maps to:** `recipe_ingredients` table in Supabase.

### 4. `mvp_50_instructions.json`

**What:** Step-by-step cooking instructions for each recipe.  
**Contains:** recipe_id, step number, instruction text in Uzbek.  
**Maps to:** `recipe_instructions` table in Supabase.

### 5. `mvp_50_cleanup_report.txt`

**What:** A checklist that shows problems in each recipe. Read this FIRST before doing anything else.  
**Shows:** Missing images, missing instructions, user comments instead of real steps, unparsed ingredients.

---

## Terminal review editor

To clean the split files without opening JSON manually, run:

```bash
cd mvp_50_database
python3 review_mvp_50_recipes.py
```

What it does:
- Opens one recipe at a time
- Shows recipe fields, ingredients, and instructions together
- `Enter` keeps the current value
- `-` clears a field or deletes an ingredient/instruction
- Saves after every recipe and resumes from where you stopped

Useful options:
- `python3 review_mvp_50_recipes.py --check` — quick summary only
- `python3 review_mvp_50_recipes.py --limit 5` — review only 5 recipes this run
- `python3 review_mvp_50_recipes.py --start-at 12` — start from recipe 12
- `python3 review_mvp_50_recipes.py --restart` — ignore saved progress and start from the beginning

---

## How these files connect

```
mvp_50_recipes.json (50 recipes)
    │
    ├── mvp_50_recipe_ingredients.json (links recipes → ingredients)
    │       │
    │       └── mvp_50_ingredients.json (unique ingredient names)
    │
    └── mvp_50_instructions.json (cooking steps per recipe)
```

---

## What to do now

### Step 1: Read the cleanup report

Open `mvp_50_cleanup_report.txt`. It tells you exactly what is wrong with each recipe.

### Step 2: Fix instructions (biggest problem)

Many recipes have user comments instead of real cooking steps. For example, "Retsept uchun rahmat" is not a cooking instruction. You need to write real steps for these recipes. You can look at the original recipe source or write them yourself.

### Step 3: Fix ingredients

Check that the script parsed ingredients correctly. Make sure amounts and units look right. For example, "200 g kartoshka" should be amount=200, unit=g, name=kartoshka.

### Step 4: Add missing data

Some recipes are missing cooking time, servings, or images. Fill these in.

### Step 5: Mark recipes as ready

Every recipe starts with `is_published: false`. When you finish reviewing a recipe, change it to `true`.

### Step 6: Import to Supabase

Once your 50 recipes are clean and `is_published: true`, import the 4 data files into your Supabase tables:

1. First: `mvp_50_ingredients.json` → `ingredients` table
2. Then: `mvp_50_recipes.json` → `recipes` table
3. Then: `mvp_50_recipe_ingredients.json` → `recipe_ingredients` table
4. Last: `mvp_50_instructions.json` → `recipe_instructions` table

Order matters — recipes reference ingredients, so ingredients must go in first.

---

## Quick summary

| What                                       | Status                          |
| ------------------------------------------ | ------------------------------- |
| Recipe selection (50 recipes, by category) | ✅ Done by script               |
| Ingredient parsing (amount, unit, name)    | ✅ Done by script, needs review |
| Garbage filtering (tags, metadata removed) | ✅ Done by script               |
| Real cooking instructions                  | ❌ Most need manual writing     |
| Recipe images                              | ❌ Many are missing             |
| Supabase import                            | ❌ Do this after cleanup        |
