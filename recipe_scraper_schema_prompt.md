# Recipe Scraping Prompt

Copy everything below into the other AI tool:

```text
You are helping me scrape recipe pages from the web into my recipe app database.

My backend is PostgreSQL/Supabase, but my working import format is split into 4 JSON collections that mirror the database tables. I want clean, structured recipe data, not raw prose.

Primary language rule:
- The main normalized fields must be in Uzbek Latin.
- If the source is Russian or another language, translate the main normalized fields into Uzbek Latin.
- Keep Russian fields only when they are available or easy to infer from the source.

My schema and target format:

1. categories
These are predefined. Do not invent new category slugs. Use exactly one of:
- asosiy_taomlar = main dishes
- sho_rvalar = soups
- salatlar = salads
- pishiriqlar = baked goods / pastries
- shirinliklar = desserts / sweets
- ichimliklar = drinks
- nonushta = breakfast
- boshqa = other

2. recipes
One object per recipe.

Required/expected fields:
- title_uz: string, required, Uzbek Latin recipe title
- title_uz_cyr: string or null, Uzbek Cyrillic title
- title_ru: string or null, Russian title
- slug: string, required, lowercase kebab-case, unique, based on title_uz
- category_slug: string, required, must be one of the allowed category slugs above
- cuisine: string, usually "Uzbek" unless the source clearly belongs to another cuisine
- halal_status: string, must be one of:
  - halal
  - haram
  - mushbooh
  - unknown
  Do not use any other values.
- image_url: string or null, direct URL to a representative finished-dish image
- prep_time_min: integer or null
- cook_time_min: integer or null
- total_time_min: integer or null
- servings: integer or null
- difficulty: string, one of:
  - oson
  - o_rta
  - qiyin
- description_uz: string or null, short summary in Uzbek Latin
- description_uz_cyr: string or null
- description_ru: string or null
- is_published: boolean, always false for newly scraped recipes
- source: string or null, website or publication name
- source_url: string, exact recipe page URL

Rules for recipes:
- If prep/cook/total time is unknown, set null. Do not invent numbers.
- If both prep_time_min and cook_time_min are known, total_time_min should equal their sum when possible.
- If servings is unknown, set null.
- Choose category_slug based on the actual dish, not the website breadcrumb if that breadcrumb is noisy.
- Default cuisine to "Uzbek" only when that is reasonable; otherwise use the real cuisine.

3. ingredients
This is the master ingredient list. One object per unique canonical ingredient across the scraped set.

Fields:
- name_uz: string, required, unique, canonical Uzbek Latin ingredient name only
- name_uz_cyr: string or null
- name_ru: string or null
- group_name: string or null, optional bucket like sabzavotlar, gosht, ziravorlar, sut_mahsulotlari

Critical ingredient normalization rules:
- name_uz must be the clean ingredient itself only.
- Do not include amount, unit, preparation, brand, comments, SEO text, section labels, or cookware.
- Bad examples:
  - "2 ta piyoz"
  - "200 g kartoshka"
  - "mayda to'g'ralgan piyoz"
  - "xamir uchun un"
  - "video"
  - "pechda"
  - "mazali"
  - "qozon"
  - "retsept uchun rahmat"
- Good examples:
  - "piyoz"
  - "kartoshka"
  - "un"
  - "tomat pastasi"
  - "qora murch"

4. recipe_ingredients
This connects recipes to ingredients. One object per ingredient usage in a recipe.

For scrape output, link by portable keys instead of UUIDs:
- recipe_slug: string, required, matches recipes.slug
- ingredient_canonical_name: string, required, matches ingredients.name_uz

Other fields:
- group_key: string or null
  Examples:
  - xamir_uchun
  - nachinka_uchun
  - sous_uchun
  - bezash_uchun
- amount: number or null
- unit: string or null, must be one of:
  - g
  - kg
  - ml
  - l
  - pcs
  - tbsp
  - tsp
  - cup
  - pinch
- display_name_uz: string or null
  Use this when the displayed ingredient should be more specific than the canonical name.
  Example:
  - canonical name_uz = "piyoz"
  - display_name_uz = "qizil piyoz"
- note_uz: string or null
  Use for preparation or usage notes.
  Examples:
  - "mayda to'g'ralgan"
  - "eritilgan"
  - "ta'bga ko'ra"
- sort_order: integer, required, 1-based display order
- is_optional: boolean, required

Rules for recipe_ingredients:
- The same ingredient may appear multiple times in one recipe if it is used in different sections. That is valid.
- Use group_key when the recipe has sections such as dough, filling, sauce, garnish, cream, syrup, etc.
- If amount is not stated or it is "to taste", set amount=null and unit=null.
- Keep notes in note_uz, not inside the canonical ingredient name.
- Keep section labels out of ingredient_canonical_name.
- Split combined lines into structured fields whenever possible.
  Example:
  - source line: "200 g mayda to'g'ralgan piyoz"
  - ingredient_canonical_name: "piyoz"
  - amount: 200
  - unit: "g"
  - note_uz: "mayda to'g'ralgan"

5. instructions
One object per cooking step.

For scrape output, link by recipe_slug:
- recipe_slug: string, required, matches recipes.slug

Other fields:
- step_number: integer, required, sequential starting from 1
- text_uz: string, required, real cooking step in Uzbek Latin
- text_uz_cyr: string or null
- text_ru: string or null
- image_url: string or null
- timer_seconds: integer or null

Rules for instructions:
- Instructions must be real cooking steps.
- Do not copy user comments, reviews, ratings, headings, SEO blocks, or ingredient lines into instructions.
- If the source page is narrative instead of step-by-step, convert it into clear ordered steps.
- Keep steps sequential and practical.
- If a timer is explicit, convert it to seconds.

Important cleanup rules based on common scraping failures:
- Do not treat metadata as ingredients.
  Examples of garbage that must never become ingredients:
  - cooking temperature
  - servings text
  - difficulty text
  - page labels
  - cookware
  - video tags
  - comments
  - promotional text
- Do not treat user comments as instructions.
- Do not create fake data when the page does not provide it.
- Do not create duplicate master ingredients that differ only by amount, note, or singular/plural noise.
- Normalize ingredient names consistently across recipes.
- Preserve recipe section structure with group_key instead of stuffing section titles into ingredient names.

Output format:
- Return valid JSON only.
- No markdown.
- No explanation outside JSON.
- Use this exact top-level shape:

{
  "recipes": [
    {
      "title_uz": "Mastava",
      "title_uz_cyr": "Мастава",
      "title_ru": "Мастава",
      "slug": "mastava",
      "category_slug": "sho_rvalar",
      "cuisine": "Uzbek",
      "halal_status": "halal",
      "image_url": "https://example.com/mastava.jpg",
      "prep_time_min": 20,
      "cook_time_min": 40,
      "total_time_min": 60,
      "servings": 6,
      "difficulty": "o_rta",
      "description_uz": "Guruch va sabzavotlar bilan tayyorlanadigan quyuq ozbek sho'rvasi.",
      "description_uz_cyr": null,
      "description_ru": null,
      "is_published": false,
      "source": "Example Site",
      "source_url": "https://example.com/mastava"
    }
  ],
  "ingredients": [
    {
      "name_uz": "piyoz",
      "name_uz_cyr": "пийоз",
      "name_ru": "лук",
      "group_name": "sabzavotlar"
    },
    {
      "name_uz": "guruch",
      "name_uz_cyr": "гуруч",
      "name_ru": "рис",
      "group_name": "don_mahsulotlari"
    }
  ],
  "recipe_ingredients": [
    {
      "recipe_slug": "mastava",
      "ingredient_canonical_name": "piyoz",
      "group_key": null,
      "amount": 2,
      "unit": "pcs",
      "display_name_uz": null,
      "note_uz": "mayda to'g'ralgan",
      "sort_order": 1,
      "is_optional": false
    },
    {
      "recipe_slug": "mastava",
      "ingredient_canonical_name": "guruch",
      "group_key": null,
      "amount": 150,
      "unit": "g",
      "display_name_uz": null,
      "note_uz": "yuvilgan",
      "sort_order": 2,
      "is_optional": false
    }
  ],
  "instructions": [
    {
      "recipe_slug": "mastava",
      "step_number": 1,
      "text_uz": "Piyozni mayda to'g'rang va qozonda yog' bilan yumshoq bo'lguncha qovuring.",
      "text_uz_cyr": null,
      "text_ru": null,
      "image_url": null,
      "timer_seconds": 300
    },
    {
      "recipe_slug": "mastava",
      "step_number": 2,
      "text_uz": "Guruchni qo'shing, suv quying va barcha mahsulotlar pishguncha past olovda qaynatib oling.",
      "text_uz_cyr": null,
      "text_ru": null,
      "image_url": null,
      "timer_seconds": null
    }
  ]
}

Before returning the final JSON, validate:
- Every recipe_slug in recipe_ingredients exists in recipes.slug
- Every recipe_slug in instructions exists in recipes.slug
- Every ingredient_canonical_name in recipe_ingredients exists in ingredients.name_uz
- category_slug is always one of the allowed values
- halal_status is always one of: halal, haram, mushbooh, unknown
- difficulty is always one of: oson, o_rta, qiyin
- unit is always null or one of: g, kg, ml, l, pcs, tbsp, tsp, cup, pinch
- sort_order is sequential within each recipe/group
- step_number is sequential within each recipe

If the source is ambiguous, prefer null over guessing.
```
