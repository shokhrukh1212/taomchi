"""
Post-process the generated new database exports for display-friendly text.

Usage:
  python3 mvp_new_database/postprocess_new_database.py

What it changes:
  - mvp_new_recipes.json:
      * removes the "Videoretsept: " prefix from title_uz
      * capitalizes the next first letter
  - mvp_new_recipe_ingredients.json:
      * rewrites unit values in place:
          pcs -> dona
          g -> gr
          tsp -> choy qoshiq
          pinch -> chimdin
          tbsp -> osh qoshiq
      * fixes text patterns such as "25%%" -> "25 %"
      * adds display_text_uz, a readable ingredient string built from the row
"""

from __future__ import annotations

import json
import re
from pathlib import Path
from typing import Any


SCRIPT_DIR = Path(__file__).resolve().parent
RECIPES_PATH = SCRIPT_DIR / "mvp_new_recipes.json"
RECIPE_INGREDIENTS_PATH = SCRIPT_DIR / "mvp_new_recipe_ingredients.json"

VIDEO_PREFIX_RE = re.compile(r"^videoretsept:\s*", re.IGNORECASE)
DOUBLE_PERCENT_RE = re.compile(r"(\d+(?:[.,]\d+)?)%%")
MULTISPACE_RE = re.compile(r"\s+")

UNIT_LABELS = {
    "pcs": "dona",
    "g": "gr",
    "kg": "kg",
    "ml": "ml",
    "l": "l",
    "tsp": "choy qoshiq",
    "tbsp": "osh qoshiq",
    "cup": "stakan",
    "pinch": "chimdin",
}


def load_json(path: Path) -> list[dict[str, Any]]:
    return json.loads(path.read_text(encoding="utf-8"))


def write_json(path: Path, data: list[dict[str, Any]]) -> None:
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def normalize_spaces(text: str) -> str:
    return MULTISPACE_RE.sub(" ", text).strip()


def cleanup_text(text: str | None) -> str | None:
    if text is None:
        return None
    cleaned = DOUBLE_PERCENT_RE.sub(r"\1 %", text)
    cleaned = cleaned.replace("%%", "%")
    cleaned = normalize_spaces(cleaned)
    return cleaned or None


def capitalize_first_letter(text: str) -> str:
    for index, char in enumerate(text):
        if char.isalpha():
            return text[:index] + char.upper() + text[index + 1 :]
    return text


def cleanup_title(title: str | None) -> str | None:
    if not title:
        return title
    cleaned = VIDEO_PREFIX_RE.sub("", title).strip()
    cleaned = cleanup_text(cleaned)
    return capitalize_first_letter(cleaned) if cleaned else cleaned


def format_amount(amount: Any) -> str | None:
    if amount is None:
        return None
    if isinstance(amount, float):
        return format(amount, "g")
    return str(amount)


def build_display_text(row: dict[str, Any]) -> str | None:
    amount = format_amount(row.get("amount"))
    unit = UNIT_LABELS.get(row.get("unit"), row.get("unit"))
    name = cleanup_text(row.get("display_name_uz") or row.get("ingredient_canonical_name"))

    parts = [part for part in (amount, unit, name) if part]
    if not parts:
        return None
    return normalize_spaces(" ".join(parts))


def process_recipes(recipes: list[dict[str, Any]]) -> int:
    changes = 0
    for recipe in recipes:
        original = recipe.get("title_uz")
        cleaned = cleanup_title(original)
        if cleaned != original:
            recipe["title_uz"] = cleaned
            changes += 1
    return changes


def process_recipe_ingredients(rows: list[dict[str, Any]]) -> int:
    changes = 0
    for row in rows:
        for key in ("ingredient_canonical_name", "display_name_uz", "note_uz"):
            original = row.get(key)
            cleaned = cleanup_text(original)
            if cleaned != original:
                row[key] = cleaned
                changes += 1

        original_unit = row.get("unit")
        cleaned_unit = UNIT_LABELS.get(original_unit, original_unit)
        if cleaned_unit != original_unit:
            row["unit"] = cleaned_unit
            changes += 1

        display_text = build_display_text(row)
        if row.get("display_text_uz") != display_text:
            row["display_text_uz"] = display_text
            changes += 1
    return changes


def main() -> None:
    recipes = load_json(RECIPES_PATH)
    recipe_ingredients = load_json(RECIPE_INGREDIENTS_PATH)

    recipe_changes = process_recipes(recipes)
    ingredient_changes = process_recipe_ingredients(recipe_ingredients)

    write_json(RECIPES_PATH, recipes)
    write_json(RECIPE_INGREDIENTS_PATH, recipe_ingredients)

    print(f"Updated {RECIPES_PATH} ({recipe_changes} title changes)")
    print(f"Updated {RECIPE_INGREDIENTS_PATH} ({ingredient_changes} ingredient changes)")


if __name__ == "__main__":
    main()
