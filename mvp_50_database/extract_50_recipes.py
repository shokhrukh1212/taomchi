"""
ReSIP — Extract & Clean 50 Recipes for MVP
============================================
Takes your translated_recipes.json (or final_translated_recipes.json)
and outputs 50 cleaned recipes matching the Supabase v2 schema.

Usage:
  python extract_50_recipes.py input.json

Output:
  mvp_50_recipes.json          — cleaned recipes (main table)
  mvp_50_ingredients.json      — master ingredient list
  mvp_50_recipe_ingredients.json — junction table rows
  mvp_50_instructions.json     — instruction rows
  mvp_50_cleanup_report.txt    — what needs manual fixing
"""

import json
import re
import sys
import uuid
from pathlib import Path
from typing import Optional


# ============================================
# CONFIG: How many per category
# ============================================
CATEGORY_TARGETS = {
    "asosiy_taomlar": 25,   # main meals
    "shirinliklar": 15,      # desserts
    "sho_rvalar": 10,        # soups
    "ichimliklar": 5,        # drinks
}
# Total should be ~55 to give us buffer, we'll cap at target
TOTAL_TARGET = sum(CATEGORY_TARGETS.values())  # 55

# ============================================
# Category mapping from raw data → our slugs
# ============================================
# Map Russian/English/Uzbek category names to our standardized slugs
CATEGORY_MAP = {
    # Main meals
    "asosiy taomlar": "asosiy_taomlar",
    "основные блюда": "asosiy_taomlar",
    "main": "asosiy_taomlar",
    "main course": "asosiy_taomlar",
    "второе": "asosiy_taomlar",
    "вторые блюда": "asosiy_taomlar",
    "горячее": "asosiy_taomlar",
    "плов": "asosiy_taomlar",
    "palov": "asosiy_taomlar",
    "meat": "boshqa",
    "chicken": "boshqa",
    "beef": "boshqa",
    "lamb": "boshqa",
    "pasta": "boshqa",
    "rice": "boshqa",
    "seafood": "boshqa",
    "miscellaneous": "boshqa",
    "goat": "boshqa",
    "vegan": "boshqa",
    "vegetarian": "boshqa",
    
    # Soups
    "sho'rvalar": "sho_rvalar",
    "супы": "sho_rvalar",
    "суп": "sho_rvalar",
    "soup": "sho_rvalar",
    "soups": "sho_rvalar",
    
    # Salads
    "salatlar": "salatlar",
    "салаты": "salatlar",
    "салат": "salatlar",
    "salad": "salatlar",
    "starter": "salatlar",
    "side": "salatlar",
    
    # Baked goods
    "pishiriqlar": "pishiriqlar",
    "выпечка": "pishiriqlar",
    "хлеб": "pishiriqlar",
    "bread": "pishiriqlar",
    "baking": "pishiriqlar",
    "non": "pishiriqlar",
    
    # Desserts
    "shirinliklar": "shirinliklar",
    "десерты": "shirinliklar",
    "десерт": "shirinliklar",
    "dessert": "shirinliklar",
    "сладкое": "shirinliklar",
    "торт": "shirinliklar",
    
    # Drinks
    "ichimliklar": "ichimliklar",
    "напитки": "ichimliklar",
    "напиток": "ichimliklar",
    "drink": "ichimliklar",
    "drinks": "ichimliklar",
    "beverage": "ichimliklar",
    "cocktail": "ichimliklar",
    
    # Breakfast
    "nonushta": "nonushta",
    "завтрак": "nonushta",
    "breakfast": "nonushta",
    
    # Other
    "boshqa": "boshqa",
    "другое": "boshqa",
    "other": "boshqa",
}

# ============================================
# Difficulty mapping
# ============================================
DIFFICULTY_MAP = {
    "легкий": "oson", "лёгкий": "oson", "easy": "oson", "oson": "oson", "простой": "oson",
    "средний": "o_rta", "medium": "o_rta", "o'rtacha": "o_rta", "o'rta": "o_rta",
    "сложный": "qiyin", "hard": "qiyin", "qiyin": "qiyin", "трудный": "qiyin",
}

# ============================================
# Unit standardization
# ============================================
UNIT_MAP = {
    # grams
    "gramm": "g", "грамм": "g", "граммов": "g", "г": "g", "g": "g", "gr": "g",
    # kilograms
    "kilogramm": "kg", "килограмм": "kg", "кг": "kg", "kg": "kg",
    # milliliters
    "millilitr": "ml", "миллилитр": "ml", "миллилитров": "ml", "мл": "ml", "ml": "ml",
    # liters
    "litr": "l", "литр": "l", "л": "l", "l": "l",
    # pieces
    "dona": "pcs", "ta": "pcs", "tadan": "pcs", "штук": "pcs", "штуки": "pcs",
    "штуке": "pcs", "шт": "pcs", "pcs": "pcs",
    # tablespoon
    "osh qoshiq": "tbsp", "столовая ложка": "tbsp", "столовых ложки": "tbsp",
    "столовой ложки": "tbsp", "ст.л.": "tbsp", "tbsp": "tbsp",
    # teaspoon
    "choy qoshiq": "tsp", "чайная ложка": "tsp", "чайной ложки": "tsp",
    "ч.л.": "tsp", "tsp": "tsp",
    # cup
    "stakan": "cup", "piyola": "cup", "стакан": "cup", "cup": "cup",
    # pinch
    "chimdim": "pinch", "щепотка": "pinch", "щепотки": "pinch", "pinch": "pinch",
    # bunch
    "dasta": "pcs", "bo'lak": "pcs", "пучок": "pcs", "зубчика": "pcs",
    "зубчик": "pcs", "dasta": "pcs", "novda": "pcs",
    # cloves
    "chinnigul": "pcs", "chinnigullar": "pcs",
}

# ============================================
# Patterns to detect NON-ingredient items
# ============================================
# These patterns in name/name_uz indicate this is NOT a real ingredient

GARBAGE_PATTERNS_RU = [
    r"^\d+\s*(минут|мин)",                    # "50 минут" — cooking time
    r"^\d+\s*(порций|порция)",                 # "12 Порций" — servings
    r"^\d+\s*C$",                              # "180 C" — temperature
    r"(легкий|средний|сложный|лёгкий)",        # difficulty
    r"(вегетарианск|веган)",                   # diet tags
    r"(блюдо|кухня|рецепт)",                   # generic tags
    r"(узбекская|русская|грузинская)",          # cuisine tags
    r"(овощная начинка|овощи$)",               # generic category tags
    r"(летние блюда|зимние блюда)",            # seasonal tags
    r"(узбекский суп|холодный суп$)",          # description tags
]

GARBAGE_PATTERNS_UZ = [
    r"^\d+\s*daqiqa",                          # "50 daqiqa"
    r"^\d+\s*porsiya",                         # "12 porsiya"
    r"^\d+\s*C$",                              # "180 C"
    r"^(Oson|O'rtacha|Qiyin)$",               # difficulty
    r"(vegetarian|vegan)",                     # diet tags
    r"(taomi$|oshxonasi$)",                    # cuisine tags
    r"(yozgi taomlar|qishki taomlar)",         # seasonal
    r"(O'zbekcha$)",                           # just "Uzbek"
]

# Detect if an ingredient name is actually a related recipe title
# These tend to be capitalized full phrases with no amounts
RELATED_RECIPE_PATTERNS = [
    r"^[A-ZА-ЯЁ][а-яё]+ [а-яё]+ [а-яё]+",  # "Спагетти с курицей в томатном соусе"
    r"(пирог|торт|кекс|салат\s+[«\"]|гренки|хлеб из)",  # recipe-like words
    r"(pirog|tort|keks|salati|noni$|pudingi$|sote$)",     # Uzbek recipe-like
]


def is_garbage_ingredient(item: dict) -> bool:
    """Check if this ingredient item is actually metadata/tag/garbage."""
    name_ru = item.get("name", "").strip()
    name_uz = item.get("name_uz", "").strip()
    
    # Empty
    if not name_ru and not name_uz:
        return True
    
    # Check if it matches the recipe title itself
    # (some scraped data includes the recipe title as first "ingredient")
    
    # Check Russian garbage patterns
    for pattern in GARBAGE_PATTERNS_RU:
        if re.search(pattern, name_ru, re.IGNORECASE):
            return True
    
    # Check Uzbek garbage patterns
    for pattern in GARBAGE_PATTERNS_UZ:
        if re.search(pattern, name_uz, re.IGNORECASE):
            return True
    
    # Check if it looks like a related recipe name
    for pattern in RELATED_RECIPE_PATTERNS:
        if re.search(pattern, name_ru):
            return True
        if re.search(pattern, name_uz):
            return True
    
    # Summary blobs — if name_uz contains "uchun:" it's a summary paragraph
    if "uchun:" in name_uz.lower() and len(name_uz) > 100:
        return True
    if "для " in name_ru.lower() and ":" in name_ru and len(name_ru) > 80:
        return True
    
    return False


def extract_metadata_from_ingredients(ingredients: list) -> dict:
    """Extract time, servings, difficulty, temperature from garbage ingredient items."""
    meta = {
        "total_time_min": None,
        "servings": None,
        "difficulty": "oson",
        "temperature_c": None,
    }
    
    for item in ingredients:
        name_ru = item.get("name", "").strip().lower()
        name_uz = item.get("name_uz", "").strip().lower()
        
        # Time: "50 минут" or "50 daqiqa"
        time_match = re.search(r"(\d+)\s*(минут|мин|daqiqa)", name_ru + " " + name_uz)
        if time_match:
            meta["total_time_min"] = int(time_match.group(1))
        
        # Servings: "12 Порций" or "12 porsiya"
        serv_match = re.search(r"(\d+)\s*(порций|порция|porsiya)", name_ru + " " + name_uz, re.IGNORECASE)
        if serv_match:
            meta["servings"] = int(serv_match.group(1))
        
        # Difficulty
        for key, val in DIFFICULTY_MAP.items():
            if key in name_ru or key in name_uz:
                meta["difficulty"] = val
                break
        
        # Temperature: "180 C"
        temp_match = re.search(r"(\d+)\s*C$", item.get("name", "").strip())
        if temp_match:
            meta["temperature_c"] = int(temp_match.group(1))
    
    return meta


def parse_amount_unit_name(name_uz: str) -> tuple[Optional[float], Optional[str], str]:
    """
    Parse strings like '200 gramm kartoshka' → (200.0, 'g', 'kartoshka')
    or '3 osh qoshiq tuz' → (3.0, 'tbsp', 'tuz')
    or 'ta\'bga ko\'ra tuz va murch' → (None, None, 'tuz va murch')
    """
    text = name_uz.strip()
    
    # Handle "ta'bga ko'ra" (to taste) — no amount
    if "ta'bga ko'ra" in text.lower() or "ta'bga ko'ra" in text.lower():
        remainder = re.sub(r"ta'bga ko'ra:?\s*", "", text, flags=re.IGNORECASE).strip()
        return (None, None, remainder if remainder else text)
    
    # Handle "moylash uchun" / "sepish uchun" patterns
    if re.search(r"(moylash|sepish|qo'shish)\s+uchun$", text, re.IGNORECASE):
        # e.g., "tuxumni moylash uchun" → name is "tuxum", note is "moylash uchun"
        return (None, None, text)
    
    # Try to match: NUMBER UNIT REST
    # e.g., "200 gramm kartoshka", "3 osh qoshiq o'simlik yog'i"
    
    # First try compound units like "osh qoshiq", "choy qoshiq"
    compound_match = re.match(
        r"^(\d+(?:[.,]\d+)?)\s+(osh qoshiq|choy qoshiq)\s+(.+)$", 
        text, re.IGNORECASE
    )
    if compound_match:
        amount = float(compound_match.group(1).replace(",", "."))
        unit = UNIT_MAP.get(compound_match.group(2).lower(), compound_match.group(2))
        name = compound_match.group(3).strip()
        return (amount, unit, name)
    
    # Simple: NUMBER UNIT NAME
    simple_match = re.match(
        r"^(\d+(?:[.,]\d+)?)\s+(\S+)\s+(.+)$",
        text
    )
    if simple_match:
        amount = float(simple_match.group(1).replace(",", "."))
        raw_unit = simple_match.group(2).lower()
        name = simple_match.group(3).strip()
        
        if raw_unit in UNIT_MAP:
            return (amount, UNIT_MAP[raw_unit], name)
        else:
            # The "unit" might actually be part of the name
            # e.g., "1 ta tuxum" → amount=1, unit=pcs, name=tuxum
            if raw_unit in ("ta", "dona", "tadan", "bo'lak"):
                return (amount, "pcs", name)
            # Unknown unit — might be "1 chimdim tuz"
            if raw_unit in ("chimdim",):
                return (amount, "pinch", name)
            # Otherwise treat whole thing as name
            return (amount, None, raw_unit + " " + name)
    
    # Just a number + name: "1 tuxum" style (Uzbek often skips unit)
    num_name_match = re.match(r"^(\d+(?:[.,]\d+)?)\s+(.+)$", text)
    if num_name_match:
        amount = float(num_name_match.group(1).replace(",", "."))
        name = num_name_match.group(2).strip()
        return (amount, "pcs", name)
    
    # No amount at all
    return (None, None, text)


def detect_group_key(item: dict) -> Optional[str]:
    """Try to detect ingredient group from context."""
    name_ru = item.get("name", "").lower()
    name_uz = item.get("name_uz", "").lower()
    
    # Check for explicit group markers
    if "для теста" in name_ru or "xamir uchun" in name_uz:
        return "xamir_uchun"
    if "для начинки" in name_ru or "nachinka uchun" in name_uz:
        return "nachinka_uchun"
    if "для смазывания" in name_ru or "moylash uchun" in name_uz:
        return "bezash_uchun"
    if "для посыпки" in name_ru or "sepish uchun" in name_uz:
        return "bezash_uchun"
    if "для соуса" in name_ru or "sous uchun" in name_uz:
        return "sous_uchun"
    if "для крема" in name_ru or "krem uchun" in name_uz:
        return "krem_uchun"
    
    return None


def normalize_ingredient_name(name: str) -> str:
    """Normalize to canonical form for the master ingredients table."""
    name = name.lower().strip()
    # Remove common prefixes/suffixes
    name = re.sub(r"\s*\(ixtiyoriy\)\s*$", "", name)  # remove "(optional)"
    name = re.sub(r"\s*\(.*?\)\s*$", "", name)         # remove any parenthetical
    name = name.strip()
    return name


def slugify(text: str) -> str:
    """Create a URL-friendly slug from text."""
    text = text.lower().strip()
    # Replace Uzbek special chars
    text = text.replace("'", "").replace("ʻ", "").replace("ʼ", "")
    text = text.replace("'", "").replace("'", "")
    # Replace spaces and special chars with hyphens
    text = re.sub(r"[^a-z0-9\-]", "-", text)
    text = re.sub(r"-+", "-", text)
    text = text.strip("-")
    return text


# Uzbek main meal keywords — checked against title
UZBEK_MAIN_MEAL_KEYWORDS = [
    "palov", "osh", "plov", "плов",
    "manti", "манти",
    "kabob", "кабоб", "шашлык",
    "dimlama", "димлама",
    "norin", "норин",
    "lag'mon", "лагман", "lagmon",
    "mastava", "мастава",
    "moshxo'rda", "мошхурда", "moshkichiri",
    "chuchvara", "чучвара",
    "somsa", "samsa", "самса",
    "qatlama", "қатлама", "катлама",
    "halim", "халим",
    "shurpa", "шурпа", "sho'rva",
    "narxat", "beshbarmak", "бешбармак",
    "tukhum barak", "tuxum barak",
    "qovurdoq", "ковурдок", "qovurma",
    "do'lma", "долма", "dolma",
    "guruch", "шавля", "shavla",
    "bo'g'irsoq", "бугирсок",
    "tandir", "тандир",
    "kuurdak",
    "hasip", "хасип",
]

def map_category(raw_category: str, title_ru: str = "", title_uz: str = "") -> str:
    """Map raw category string to our standardized slug."""
    raw = raw_category.strip().lower()
    
    if raw in CATEGORY_MAP:
        mapped = CATEGORY_MAP[raw]
    else:
        mapped = "boshqa"
    
    # Override: check if title matches known Uzbek main meals
    title_lower = (title_ru + " " + title_uz).lower()
    
    for keyword in UZBEK_MAIN_MEAL_KEYWORDS:
        if keyword in title_lower:
            return "asosiy_taomlar"
    
    # Infer from Russian title keywords
    if any(w in title_lower for w in ["суп", "бульон", "чалоп", "окрошка"]):
        return "sho_rvalar"
    if any(w in title_lower for w in ["торт", "пирог", "кекс", "пудинг", "десерт", "халва", "печенье", "варенье"]):
        return "shirinliklar"
    if any(w in title_lower for w in ["компот", "напиток", "чай", "сок", "шербет", "айран", "морс"]):
        return "ichimliklar"
    if any(w in title_lower for w in ["салат"]):
        return "salatlar"
    if any(w in title_lower for w in ["хлеб", "лепёшка", "лепешка", "нон ", "patir"]):
        return "pishiriqlar"
    
    return mapped

def process_recipe(raw: dict, master_ingredients: dict) -> dict:
    """
    Process one raw recipe into schema-ready format.
    Returns dict with recipe data + lists of ingredients and instructions.
    Also updates master_ingredients dict.
    """
    recipe_id = str(uuid.uuid4())
    
    # Extract metadata from garbage ingredients
    meta = extract_metadata_from_ingredients(raw.get("ingredients", []))
    
    # Map category
    category_slug = map_category(
        raw.get("category", "boshqa"),
        raw.get("title", ""),
        raw.get("title_uz", "")
    )
    
    # Build recipe record
    recipe = {
        "id": recipe_id,
        "title_uz": raw.get("title_uz", "").strip(),
        "title_uz_cyr": raw.get("title_uz_cyrillic", "").strip() or None,
        "title_ru": raw.get("title", "").strip() or None,
        "slug": slugify(raw.get("title_uz", "") or raw.get("title", "")),
        "category_slug": category_slug,  # will be replaced with UUID later
        "cuisine": raw.get("cuisine", "Uzbek"),
        "halal_status": raw.get("halal_status", "halal"),
        "image_url": raw.get("image_url") if raw.get("image_url", "").startswith("http") and "gravatar" not in raw.get("image_url", "") else None,
        "prep_time_min": None,
        "cook_time_min": None,
        "total_time_min": meta["total_time_min"],
        "servings": meta["servings"],
        "difficulty": meta["difficulty"],
        "description_uz": None,
        "description_uz_cyr": None,
        "description_ru": None,
        "is_published": False,  # IMPORTANT: starts unpublished until manually reviewed
        "source": raw.get("source", None),
        "source_url": raw.get("source_url", None),
    }
    
    # Process ingredients — filter garbage, parse amounts
    recipe_ingredients = []
    current_group = None
    sort_order = 0
    seen_ingredients_in_recipe = set()  # track (ingredient_name, group) to avoid true dupes
    
    for item in raw.get("ingredients", []):
        # Skip garbage
        if is_garbage_ingredient(item):
            # But check if it hints at a group change
            detected_group = detect_group_key(item)
            if detected_group:
                current_group = detected_group
            continue
        
        name_uz = item.get("name_uz", "").strip()
        if not name_uz:
            continue
        
        # Detect group from this item itself
        detected_group = detect_group_key(item)
        if detected_group:
            current_group = detected_group
        
        # Parse amount, unit, name
        amount, unit, parsed_name = parse_amount_unit_name(name_uz)
        
        # Detect notes
        note = None
        if "moylash uchun" in name_uz.lower():
            note = "moylash uchun"
            parsed_name = re.sub(r"(?:ni)?\s+moylash uchun$", "", parsed_name, flags=re.IGNORECASE).strip()
            canonical_name = normalize_ingredient_name(parsed_name)
        elif "sepish uchun" in name_uz.lower():
            note = "sepish uchun"
            parsed_name = re.sub(r"(?:ni)?\s+sepish uchun$", "", parsed_name, flags=re.IGNORECASE).strip()
            canonical_name = normalize_ingredient_name(parsed_name)
        else:
            canonical_name = normalize_ingredient_name(parsed_name)
        
        if not canonical_name or len(canonical_name) < 2:
            continue
        
        # Skip if it's a duplicate in same group
        dedup_key = (canonical_name, current_group)
        if dedup_key in seen_ingredients_in_recipe:
            continue
        seen_ingredients_in_recipe.add(dedup_key)
        
        # Add to master ingredients if new (after canonical cleanup)
        if canonical_name not in master_ingredients:
            master_ingredients[canonical_name] = {
                "id": str(uuid.uuid4()),
                "name_uz": canonical_name,
                "name_uz_cyr": item.get("name_uz_cyrillic", "").strip() or None,
                "name_ru": None,  # could try to extract from Russian name
                "group_name": None,  # needs manual categorization
            }
        
        is_optional = "(ixtiyoriy)" in name_uz.lower() or "по желанию" in item.get("name", "").lower()
        
        sort_order += 1
        recipe_ingredients.append({
            "id": str(uuid.uuid4()),
            "recipe_id": recipe_id,
            "ingredient_canonical_name": canonical_name,
            "ingredient_id": master_ingredients[canonical_name]["id"],
            "group_key": current_group,
            "amount": amount,
            "unit": unit,
            "display_name_uz": parsed_name if parsed_name != canonical_name else None,
            "note_uz": note,
            "sort_order": sort_order,
            "is_optional": is_optional,
        })
    
    # Process instructions
    instructions = []
    for inst in raw.get("instructions", []):
        text_uz = inst.get("text_uz", "").strip()
        if not text_uz:
            continue
        instructions.append({
            "id": str(uuid.uuid4()),
            "recipe_id": recipe_id,
            "step_number": inst.get("step_number", 1),
            "text_uz": text_uz,
            "text_uz_cyr": inst.get("text_uz_cyrillic", "").strip() or None,
            "text_ru": inst.get("text", "").strip() or None,
            "image_url": None,
            "timer_seconds": None,
        })
    
    return {
        "recipe": recipe,
        "ingredients": recipe_ingredients,
        "instructions": instructions,
    }


def select_recipes(all_recipes: list) -> list:
    """Select recipes to meet category targets."""
    # First, categorize all recipes
    by_category: dict[str, list] = {slug: [] for slug in CATEGORY_TARGETS}
    
    for raw in all_recipes:
        cat = map_category(raw.get("category", "boshqa"), raw.get("title", ""))
        if cat in by_category:
            by_category[cat].append(raw)
    
    selected = []
    for cat_slug, target in CATEGORY_TARGETS.items():
        available = by_category.get(cat_slug, [])
        
        # Prefer recipes with more ingredients (likely better data quality)
        available.sort(key=lambda r: len(r.get("ingredients", [])), reverse=True)
        
        # Take up to target
        count = min(target, len(available))
        selected.extend(available[:count])
        
        print(f"  {cat_slug}: wanted {target}, found {len(available)}, selected {count}")
    
    return selected


def generate_cleanup_report(results: list) -> str:
    """Generate a report of what needs manual attention."""
    lines = [
        "=" * 60,
        "MVP 50 RECIPES — CLEANUP REPORT",
        "=" * 60,
        "",
        "⚠️  ALL recipes start with is_published=false",
        "    Review each one and set is_published=true when ready.",
        "",
        "=" * 60,
        "",
    ]
    
    for r in results:
        recipe = r["recipe"]
        ingredients = r["ingredients"]
        instructions = r["instructions"]
        
        issues = []
        
        # Check for missing data
        if not recipe["image_url"]:
            issues.append("❌ No image — needs a photo")
        if not recipe["total_time_min"]:
            issues.append("❌ No cooking time")
        if not recipe["servings"]:
            issues.append("❌ No servings count")
        if len(ingredients) < 3:
            issues.append(f"⚠️  Only {len(ingredients)} ingredients — likely bad scrape")
        if len(instructions) == 0:
            issues.append("❌ No instructions at all")
        elif len(instructions) == 1:
            # Check if the single instruction looks like a comment
            text = instructions[0]["text_uz"].lower()
            if any(w in text for w in ["rahmat", "retsept uchun", "juda mazali", "qilsam"]):
                issues.append("❌ Instructions are a USER COMMENT, not real steps — MUST REWRITE")
            else:
                issues.append("⚠️  Only 1 instruction step — likely needs expansion")
        
        # Check for unparsed ingredients
        for ing in ingredients:
            if ing["amount"] is None and ing["note_uz"] is None:
                if "ta'bga ko'ra" not in (ing.get("display_name_uz") or ing.get("ingredient_canonical_name") or "").lower():
                    issues.append(f"⚠️  No amount for: {ing['ingredient_canonical_name']}")
        
        lines.append(f"📝 {recipe['title_uz']} ({recipe['category_slug']})")
        lines.append(f"   ID: {recipe['id']}")
        lines.append(f"   Ingredients: {len(ingredients)} | Instructions: {len(instructions)}")
        
        if issues:
            for issue in issues:
                lines.append(f"   {issue}")
        else:
            lines.append("   ✅ Looks good — just needs manual review")
        
        lines.append("")
    
    # Summary
    total = len(results)
    no_instructions = sum(1 for r in results if len(r["instructions"]) == 0)
    bad_instructions = sum(1 for r in results if len(r["instructions"]) == 1 and 
                          any(w in r["instructions"][0]["text_uz"].lower() for w in ["rahmat", "retsept uchun"]))
    no_image = sum(1 for r in results if not r["recipe"]["image_url"])
    
    lines.extend([
        "=" * 60,
        "SUMMARY",
        "=" * 60,
        f"Total recipes: {total}",
        f"Missing instructions: {no_instructions}",
        f"Instructions are user comments (MUST REWRITE): {bad_instructions}",
        f"Missing images: {no_image}",
        "",
        "NEXT STEPS:",
        "1. Open mvp_50_recipes.json and review each recipe",
        "2. Rewrite instructions that are user comments",
        "3. Add missing images (take photos or find CC-licensed ones)",
        "4. Fill in missing cooking times and servings",
        "5. Review ingredient parsing — fix any wrong amount/unit splits",
        "6. Set is_published=true for each reviewed recipe",
        "7. Import into Supabase",
    ])
    
    return "\n".join(lines)


def main():
    if len(sys.argv) < 2:
        print("Usage: python extract_50_recipes.py <input.json>")
        print("  e.g.: python extract_50_recipes.py final_translated_recipes.json")
        sys.exit(1)
    
    input_file = Path(sys.argv[1])
    if not input_file.exists():
        print(f"Error: {input_file} not found")
        sys.exit(1)
    
    print(f"Loading {input_file}...")
    with open(input_file, "r", encoding="utf-8") as f:
        all_recipes = json.load(f)
    
    print(f"Total recipes in file: {len(all_recipes)}")
    print()
    
    # Filter out haram recipes
    all_recipes = [r for r in all_recipes if r.get("halal_status") != "haram"]
    print(f"After halal filter: {len(all_recipes)}")
    print()
    
    # Select 50 recipes by category
    print("Selecting recipes by category:")
    selected = select_recipes(all_recipes)
    print(f"\nTotal selected: {len(selected)}")
    print()
    
    # Process each recipe
    master_ingredients: dict[str, dict] = {}
    results = []
    
    print("Processing recipes...")
    for raw in selected:
        result = process_recipe(raw, master_ingredients)
        results.append(result)
    
    print(f"Processed {len(results)} recipes")
    print(f"Unique ingredients found: {len(master_ingredients)}")
    print()
    
    # Output files
    output_dir = Path(".")
    
    # 1. Recipes
    recipes_out = [r["recipe"] for r in results]
    with open(output_dir / "mvp_50_recipes.json", "w", encoding="utf-8") as f:
        json.dump(recipes_out, f, ensure_ascii=False, indent=2)
    
    # 2. Master ingredients
    ingredients_out = list(master_ingredients.values())
    with open(output_dir / "mvp_50_ingredients.json", "w", encoding="utf-8") as f:
        json.dump(ingredients_out, f, ensure_ascii=False, indent=2)
    
    # 3. Recipe ingredients (junction)
    ri_out = []
    for r in results:
        ri_out.extend(r["ingredients"])
    with open(output_dir / "mvp_50_recipe_ingredients.json", "w", encoding="utf-8") as f:
        json.dump(ri_out, f, ensure_ascii=False, indent=2)
    
    # 4. Instructions
    instr_out = []
    for r in results:
        instr_out.extend(r["instructions"])
    with open(output_dir / "mvp_50_instructions.json", "w", encoding="utf-8") as f:
        json.dump(instr_out, f, ensure_ascii=False, indent=2)
    
    # 5. Cleanup report
    report = generate_cleanup_report(results)
    with open(output_dir / "mvp_50_cleanup_report.txt", "w", encoding="utf-8") as f:
        f.write(report)
    
    print("Output files:")
    print(f"  mvp_50_recipes.json            ({len(recipes_out)} recipes)")
    print(f"  mvp_50_ingredients.json         ({len(ingredients_out)} unique ingredients)")
    print(f"  mvp_50_recipe_ingredients.json  ({len(ri_out)} ingredient rows)")
    print(f"  mvp_50_instructions.json        ({len(instr_out)} instruction steps)")
    print(f"  mvp_50_cleanup_report.txt       (review this first!)")
    print()
    print("⚠️  READ mvp_50_cleanup_report.txt before importing anything!")


if __name__ == "__main__":
    main()
