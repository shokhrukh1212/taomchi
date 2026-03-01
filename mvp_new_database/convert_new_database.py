"""
Convert the new scraped JSONL dataset into the old 4-file JSON export format.

Usage:
  python3 mvp_new_database/convert_new_database.py

Outputs:
  mvp_new_database/mvp_new_recipes.json
  mvp_new_database/mvp_new_ingredients.json
  mvp_new_database/mvp_new_recipe_ingredients.json
  mvp_new_database/mvp_new_instructions.json
  mvp_new_database/mvp_new_conversion_report.txt
"""

from __future__ import annotations

import html
import json
import re
import uuid
from collections import OrderedDict, defaultdict
from dataclasses import dataclass, field
from pathlib import Path
from typing import Any


SCRIPT_DIR = Path(__file__).resolve().parent

RECIPES_JSONL = SCRIPT_DIR / "recipes.jsonl"
RECIPE_INGREDIENTS_JSONL = SCRIPT_DIR / "recipe_ingredients.jsonl"
RECIPE_INSTRUCTIONS_JSONL = SCRIPT_DIR / "recipe_instructions.jsonl"

OUTPUT_RECIPES = SCRIPT_DIR / "mvp_new_recipes.json"
OUTPUT_INGREDIENTS = SCRIPT_DIR / "mvp_new_ingredients.json"
OUTPUT_RECIPE_INGREDIENTS = SCRIPT_DIR / "mvp_new_recipe_ingredients.json"
OUTPUT_INSTRUCTIONS = SCRIPT_DIR / "mvp_new_instructions.json"
OUTPUT_REPORT = SCRIPT_DIR / "mvp_new_conversion_report.txt"

UUID_NAMESPACE = uuid.UUID("18b7b0e2-ecb8-4c7e-b294-b9e7bf37a7e2")

UNIT_MAP = {
    "gramm": "g",
    "kilogramm": "kg",
    "millilitr": "ml",
    "litr": "l",
    "ta": "pcs",
    "dona": "pcs",
    "osh qoshiq": "tbsp",
    "choy qoshiq": "tsp",
    "stakan": "cup",
    "piyola": "cup",
    "chimdim": "pinch",
    "bog'": "pcs",
    "shoxcha": "pcs",
    "tishcha": "pcs",
}

PREFIX_SIZE_WORDS = {"katta", "kichkina"}
POSTFIX_NOTE_WORDS = {"iliq", "sovutilgan"}
POSTFIX_ATTACH_ONLY = {"quruq holatida", "uyniki"}
TASTE_WORDS = {"ta'bga qarab", "ta'bga ko'ra"}

PROMO_MARKERS = (
    "telegram",
    "instagram",
    "facebook",
    "reklama huquqi asosida",
    "kanalimizga",
    "a'zo bo'ling",
    "fb.com/",
    "t.me/",
)

LEADING_BRAND_RE = re.compile(r'^[\"“”«»](.+?)[\"“”«»]\s+', re.IGNORECASE)
LEADING_PERCENT_RE = re.compile(
    r"^(?P<number>\d+(?:[.,]\d+)?(?:-\d+(?:[.,]\d+)?)?)\s*%\s*(?:li)?\s*",
    re.IGNORECASE,
)
LEADING_BRAND_WORD_RE = re.compile(r"^(?:dr\. bakers|s\. marnino|creamix)\s+", re.IGNORECASE)
HTML_TAG_RE = re.compile(r"<[^>]+>")
SPACE_RE = re.compile(r"\s+")
DECIMAL_FRACTION_RE = re.compile(
    r"^(?P<whole>\d+)\s*$"
)
MEASURE_RE = re.compile(
    r"^(?P<amount>\d+(?:[.,]\d+)?(?:-\d+(?:[.,]\d+)?)?|yarim(?:ta)?)\s+"
    r"(?P<unit>osh qoshiq|choy qoshiq|kilogramm|millilitr|gramm|litr|stakan|piyola|ta|dona|bog'|shoxcha|chimdim)$",
    re.IGNORECASE,
)
SUSPICIOUS_CANONICAL_RE = re.compile(
    r"\d|\b(?:gramm|kilogramm|millilitr|litr|osh qoshiq|choy qoshiq|dona|bog'|shoxcha|chimdim)\b",
    re.IGNORECASE,
)

POSSESSIVE_NORMALIZATION = {
    "kefiri": "kefir",
    "tuxumi": "tuxum",
    "shakari": "shakar",
    "uni": "un",
    "suti": "sut",
    "margarini": "margarin",
    "smetanasi": "smetana",
    "qaymog'i": "qaymoq",
    "qaymogi": "qaymoq",
    "yogurti": "yogurt",
    "tvorogi": "tvorog",
    "mayonezi": "mayonez",
    "jele": "jele",
    "pastasi": "pasta",
}

SYNONYM_NORMALIZATION = {
    "quritilgan qalampir": "paprika",
}

DROP_NOTE_VALUES = {
    "razrixlitel",
    "paprika",
    "myata",
    "tost",
}


@dataclass
class PendingModifier:
    amount: float | None = None
    unit: str | None = None
    display_prefixes: list[str] = field(default_factory=list)
    notes: list[str] = field(default_factory=list)

    def is_empty(self) -> bool:
        return self.amount is None and self.unit is None and not self.display_prefixes and not self.notes


def read_jsonl(path: Path) -> list[dict[str, Any]]:
    return [json.loads(line) for line in path.read_text(encoding="utf-8").splitlines() if line.strip()]


def deterministic_uuid(kind: str, value: str) -> str:
    return str(uuid.uuid5(UUID_NAMESPACE, f"{kind}:{value}"))


def normalize_whitespace(text: str | None) -> str | None:
    if text is None:
        return None
    cleaned = html.unescape(text)
    cleaned = cleaned.replace("\xa0", " ")
    cleaned = cleaned.replace("«", '"').replace("»", '"').replace("“", '"').replace("”", '"')
    cleaned = HTML_TAG_RE.sub(" ", cleaned)
    cleaned = SPACE_RE.sub(" ", cleaned).strip()
    return cleaned or None


def clean_recipe_text(text: str | None) -> str | None:
    return normalize_whitespace(text)


def clean_instruction_text(text: str | None) -> str | None:
    cleaned = normalize_whitespace(text)
    if not cleaned:
        return None
    lowered = cleaned.lower()
    cut_positions = [lowered.find(marker) for marker in PROMO_MARKERS if marker in lowered]
    cut_positions = [pos for pos in cut_positions if pos >= 0]
    if cut_positions:
        cleaned = cleaned[: min(cut_positions)].rstrip(" .,:;-")
    return cleaned or None


def normalize_number(value: float | int | None) -> float | int | None:
    if value is None:
        return None
    if int(value) == value:
        return int(value)
    return round(value, 3)


def merge_note(existing: str | None, extra: str | None) -> str | None:
    parts: list[str] = []
    for part in (existing, extra):
        cleaned = normalize_whitespace(part)
        if cleaned and cleaned not in parts:
            parts.append(cleaned)
    return "; ".join(parts) if parts else None


def parse_decimal_with_note(name: str, note: str | None) -> tuple[float | None, str | None] | None:
    note_clean = normalize_whitespace(note)
    if not note_clean:
        return None
    whole_match = DECIMAL_FRACTION_RE.match(name)
    note_match = re.match(
        r"^(?P<fraction>\d+)\s+(?P<unit>osh qoshiq|choy qoshiq|gramm|kilogramm|millilitr|litr)$",
        note_clean,
        re.IGNORECASE,
    )
    if not whole_match or not note_match:
        return None
    amount = float(f"{whole_match.group('whole')}.{note_match.group('fraction')}")
    unit = UNIT_MAP.get(note_match.group("unit").lower())
    return amount, unit


def parse_pending_modifier(row: dict[str, Any]) -> PendingModifier | None:
    name = normalize_whitespace(row.get("ingredient_name_uz")) or ""
    note = normalize_whitespace(row.get("note_uz"))
    amount = row.get("amount")
    unit = row.get("unit")

    if name in PREFIX_SIZE_WORDS:
        modifier = PendingModifier(amount=normalize_number(float(amount)) if amount is not None else 1, unit=unit or "pcs")
        modifier.display_prefixes.append(name)
        return modifier

    if name in TASTE_WORDS:
        return PendingModifier(notes=[name])

    if name == "bir chimdim":
        return PendingModifier(amount=1, unit="pinch")

    if name == "tishcha":
        qty = None
        if note and note.isdigit():
            qty = int(note)
        return PendingModifier(amount=qty or 1, unit="pcs", notes=["tishcha"])

    if name.startswith("yoki "):
        return None

    decimal_measure = parse_decimal_with_note(name, note)
    if decimal_measure:
        amount_value, unit_value = decimal_measure
        return PendingModifier(amount=normalize_number(amount_value), unit=unit_value)

    measure_match = MEASURE_RE.match(name)
    if measure_match:
        raw_amount = measure_match.group("amount").lower()
        raw_unit = measure_match.group("unit").lower()
        modifier = PendingModifier()

        if "-" in raw_amount:
            lower_bound = raw_amount.split("-", 1)[0]
            modifier.amount = normalize_number(float(lower_bound))
            modifier.notes.append(name)
        elif raw_amount.startswith("yarim"):
            modifier.amount = 0.5
        else:
            modifier.amount = normalize_number(float(raw_amount.replace(",", ".")))

        modifier.unit = UNIT_MAP[raw_unit]

        if raw_unit in {"bog'", "shoxcha"} and raw_unit not in modifier.notes:
            modifier.notes.append(raw_unit)

        return modifier

    if name in {"yarim", "yarimta"}:
        return PendingModifier(amount=0.5, unit="pcs")

    if amount is not None and unit is not None and name in PREFIX_SIZE_WORDS:
        modifier = PendingModifier(amount=normalize_number(float(amount)), unit=unit)
        modifier.display_prefixes.append(name)
        return modifier

    return None


def should_attach_to_previous(name: str, row: dict[str, Any], previous_group: str | None, group_key: str | None) -> bool:
    if previous_group != group_key:
        return False
    if name in POSTFIX_NOTE_WORDS:
        return True
    if name in POSTFIX_ATTACH_ONLY:
        return True
    if name.startswith("yoki "):
        return True
    return False


def format_amount_with_unit(amount: float | int | None, unit: str | None) -> str | None:
    if amount is None:
        return None
    amount_text = str(normalize_number(float(amount)))
    return f"{amount_text} {unit}" if unit else amount_text


def postfix_note_from_row(name: str, row: dict[str, Any]) -> str:
    amount_text = format_amount_with_unit(row.get("amount"), row.get("unit"))
    if amount_text:
        return f"{amount_text} {name}"
    return name


def clean_display_name(name: str, note: str | None) -> tuple[str, str | None]:
    display_name = normalize_whitespace(name) or ""
    cleaned_note = normalize_whitespace(note)

    if cleaned_note and display_name.startswith("%"):
        display_name = f"{cleaned_note}%{display_name}"
        cleaned_note = None

    if display_name.isdigit() and cleaned_note and "%" in cleaned_note:
        display_name = f"{display_name}.{cleaned_note}"
        cleaned_note = None

    plus_water_match = re.match(r"^(?P<base>.+?)\s*\+\s*(?P<amount>\d+)\s*ch\.q\s*(?P<rest>.+)$", display_name, re.IGNORECASE)
    if plus_water_match:
        display_name = plus_water_match.group("base").strip()
        addition = f"{plus_water_match.group('amount')} choy qoshiq {plus_water_match.group('rest').strip()}"
        cleaned_note = merge_note(cleaned_note, addition)

    return display_name, cleaned_note


def canonicalize_ingredient_name(display_name: str) -> str:
    canonical = normalize_whitespace(display_name) or ""
    canonical = canonical.lower()
    canonical = LEADING_BRAND_RE.sub("", canonical)
    canonical = LEADING_BRAND_WORD_RE.sub("", canonical)
    canonical = canonical.strip()

    percent_match = LEADING_PERCENT_RE.match(canonical)
    if percent_match:
        canonical = canonical[percent_match.end() :].strip()
        canonical = LEADING_BRAND_RE.sub("", canonical)
        canonical = LEADING_BRAND_WORD_RE.sub("", canonical)

    words = canonical.split()
    while words and words[0] in PREFIX_SIZE_WORDS | POSTFIX_NOTE_WORDS:
        words = words[1:]
    canonical = " ".join(words)

    if canonical in POSSESSIVE_NORMALIZATION:
        canonical = POSSESSIVE_NORMALIZATION[canonical]

    canonical = SYNONYM_NORMALIZATION.get(canonical, canonical)
    canonical = SPACE_RE.sub(" ", canonical).strip(" .,:;-")
    return canonical


def finalize_note(note: str | None) -> str | None:
    cleaned = normalize_whitespace(note)
    if cleaned and cleaned.lower() in DROP_NOTE_VALUES:
        return None
    return cleaned


def build_recipe_exports(recipes: list[dict[str, Any]]) -> tuple[list[dict[str, Any]], dict[str, str]]:
    exports: list[dict[str, Any]] = []
    recipe_id_by_slug: dict[str, str] = {}

    for recipe in recipes:
        slug = recipe["slug"]
        recipe_id = deterministic_uuid("recipe", slug)
        recipe_id_by_slug[slug] = recipe_id
        exports.append(
            {
                "id": recipe_id,
                "title_uz": clean_recipe_text(recipe.get("title_uz")),
                "title_uz_cyr": clean_recipe_text(recipe.get("title_uz_cyr")),
                "title_ru": clean_recipe_text(recipe.get("title_ru")),
                "slug": slug,
                "category_slug": recipe.get("category_slug"),
                "cuisine": recipe.get("cuisine"),
                "halal_status": recipe.get("halal_status"),
                "image_url": recipe.get("image_url"),
                "prep_time_min": recipe.get("prep_time_min"),
                "cook_time_min": recipe.get("cook_time_min"),
                "total_time_min": recipe.get("total_time_min"),
                "servings": recipe.get("servings"),
                "difficulty": recipe.get("difficulty"),
                "description_uz": clean_recipe_text(recipe.get("description_uz")),
                "description_uz_cyr": clean_recipe_text(recipe.get("description_uz_cyr")),
                "description_ru": clean_recipe_text(recipe.get("description_ru")),
                "is_published": recipe.get("is_published", False),
                "source": clean_recipe_text(recipe.get("source")),
                "source_url": recipe.get("source_url"),
            }
        )

    return exports, recipe_id_by_slug


def build_ingredient_exports(
    ingredient_rows: list[dict[str, Any]],
    recipe_id_by_slug: dict[str, str],
) -> tuple[list[dict[str, Any]], list[dict[str, Any]], list[str]]:
    rows_by_recipe: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for row in ingredient_rows:
        rows_by_recipe[row["recipe_slug"]].append(row)

    master_ingredients: OrderedDict[str, dict[str, Any]] = OrderedDict()
    recipe_ingredient_exports: list[dict[str, Any]] = []
    report_lines: list[str] = []

    for recipe_slug, recipe_id in recipe_id_by_slug.items():
        rows = sorted(rows_by_recipe.get(recipe_slug, []), key=lambda item: item["sort_order"])
        pending = PendingModifier()
        cleaned_entries: list[dict[str, Any]] = []

        for row in rows:
            group_key = row.get("group_key")
            name = normalize_whitespace(row.get("ingredient_name_uz")) or ""

            if cleaned_entries and should_attach_to_previous(name, row, cleaned_entries[-1]["group_key"], group_key):
                cleaned_entries[-1]["note_uz"] = merge_note(
                    cleaned_entries[-1]["note_uz"],
                    postfix_note_from_row(name, row),
                )
                continue

            modifier = parse_pending_modifier(row)
            if modifier is not None:
                pending.amount = modifier.amount if modifier.amount is not None else pending.amount
                pending.unit = modifier.unit or pending.unit
                for prefix in modifier.display_prefixes:
                    if prefix not in pending.display_prefixes:
                        pending.display_prefixes.append(prefix)
                for note in modifier.notes:
                    if note not in pending.notes:
                        pending.notes.append(note)
                continue

            raw_display_name, raw_note = clean_display_name(name, row.get("note_uz"))
            if pending.display_prefixes:
                raw_display_name = " ".join([*pending.display_prefixes, raw_display_name])

            canonical_name = canonicalize_ingredient_name(raw_display_name)
            if not canonical_name:
                report_lines.append(f"[skip] {recipe_slug}: empty canonical ingredient for '{name}'")
                pending = PendingModifier()
                continue

            ingredient_id = deterministic_uuid("ingredient", canonical_name)
            if canonical_name not in master_ingredients:
                master_ingredients[canonical_name] = {
                    "id": ingredient_id,
                    "name_uz": canonical_name,
                    "name_uz_cyr": None,
                    "name_ru": None,
                    "group_name": None,
                }

            amount = row.get("amount")
            unit = row.get("unit")
            if amount is None and pending.amount is not None:
                amount = pending.amount
            if unit is None and pending.unit is not None:
                unit = pending.unit

            note = finalize_note(raw_note)
            for pending_note in pending.notes:
                note = merge_note(note, pending_note)

            display_name = raw_display_name if raw_display_name != canonical_name else None
            if display_name and normalize_whitespace(display_name.lower()) == canonical_name:
                display_name = None

            cleaned_entries.append(
                {
                    "id": deterministic_uuid(
                        "recipe_ingredient",
                        f"{recipe_slug}:{group_key or '-'}:{len(cleaned_entries) + 1}:{canonical_name}:{display_name or '-'}",
                    ),
                    "recipe_id": recipe_id,
                    "ingredient_canonical_name": canonical_name,
                    "ingredient_id": ingredient_id,
                    "group_key": group_key,
                    "amount": normalize_number(float(amount)) if amount is not None else None,
                    "unit": unit,
                    "display_name_uz": display_name,
                    "note_uz": note,
                    "sort_order": 0,
                    "is_optional": bool(row.get("is_optional", False)),
                }
            )
            pending = PendingModifier()

            if SUSPICIOUS_CANONICAL_RE.search(canonical_name):
                report_lines.append(
                    f"[review] {recipe_slug}: suspicious canonical ingredient '{canonical_name}' from '{raw_display_name}'"
                )

        if not pending.is_empty():
            leftovers = []
            if pending.amount is not None:
                leftovers.append(f"amount={pending.amount}")
            if pending.unit:
                leftovers.append(f"unit={pending.unit}")
            leftovers.extend(f"prefix={value}" for value in pending.display_prefixes)
            leftovers.extend(f"note={value}" for value in pending.notes)
            report_lines.append(f"[leftover] {recipe_slug}: {'; '.join(leftovers)}")

        for index, entry in enumerate(cleaned_entries, start=1):
            entry["sort_order"] = index
            recipe_ingredient_exports.append(entry)

    return list(master_ingredients.values()), recipe_ingredient_exports, report_lines


def build_instruction_exports(
    instructions: list[dict[str, Any]],
    recipe_id_by_slug: dict[str, str],
) -> tuple[list[dict[str, Any]], list[str]]:
    exports: list[dict[str, Any]] = []
    report_lines: list[str] = []

    for row in instructions:
        recipe_slug = row["recipe_slug"]
        recipe_id = recipe_id_by_slug.get(recipe_slug)
        if not recipe_id:
            report_lines.append(f"[skip] missing recipe for instruction: {recipe_slug} step {row.get('step_number')}")
            continue

        text_uz = clean_instruction_text(row.get("text_uz"))
        if not text_uz:
            report_lines.append(f"[skip] empty instruction after cleanup: {recipe_slug} step {row.get('step_number')}")
            continue

        exports.append(
            {
                "id": deterministic_uuid("instruction", f"{recipe_slug}:{row['step_number']}"),
                "recipe_id": recipe_id,
                "step_number": row["step_number"],
                "text_uz": text_uz,
                "text_uz_cyr": clean_instruction_text(row.get("text_uz_cyr")),
                "text_ru": clean_instruction_text(row.get("text_ru")),
                "image_url": row.get("image_url"),
                "timer_seconds": row.get("timer_seconds"),
            }
        )

    return exports, report_lines


def write_json(path: Path, data: list[dict[str, Any]]) -> None:
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def write_report(path: Path, recipes: list[dict[str, Any]], ingredients: list[dict[str, Any]], recipe_ingredients: list[dict[str, Any]], instructions: list[dict[str, Any]], notes: list[str]) -> None:
    suspicious_count = sum(1 for note in notes if note.startswith("[review]"))
    leftover_count = sum(1 for note in notes if note.startswith("[leftover]"))
    skipped_count = sum(1 for note in notes if note.startswith("[skip]"))

    lines = [
        "MVP New Database Conversion Report",
        "=================================",
        "",
        f"Recipes: {len(recipes)}",
        f"Ingredients: {len(ingredients)}",
        f"Recipe ingredient rows: {len(recipe_ingredients)}",
        f"Instructions: {len(instructions)}",
        "",
        f"Review flags: {suspicious_count}",
        f"Leftover pending tokens: {leftover_count}",
        f"Skipped rows: {skipped_count}",
        "",
        "Notes",
        "-----",
    ]
    lines.extend(notes or ["No issues detected."])
    path.write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> None:
    recipes = read_jsonl(RECIPES_JSONL)
    ingredient_rows = read_jsonl(RECIPE_INGREDIENTS_JSONL)
    instruction_rows = read_jsonl(RECIPE_INSTRUCTIONS_JSONL)

    recipe_exports, recipe_id_by_slug = build_recipe_exports(recipes)
    ingredient_exports, recipe_ingredient_exports, ingredient_notes = build_ingredient_exports(
        ingredient_rows,
        recipe_id_by_slug,
    )
    instruction_exports, instruction_notes = build_instruction_exports(instruction_rows, recipe_id_by_slug)

    write_json(OUTPUT_RECIPES, recipe_exports)
    write_json(OUTPUT_INGREDIENTS, ingredient_exports)
    write_json(OUTPUT_RECIPE_INGREDIENTS, recipe_ingredient_exports)
    write_json(OUTPUT_INSTRUCTIONS, instruction_exports)
    write_report(
        OUTPUT_REPORT,
        recipe_exports,
        ingredient_exports,
        recipe_ingredient_exports,
        instruction_exports,
        [*ingredient_notes, *instruction_notes],
    )

    print(f"Wrote {OUTPUT_RECIPES}")
    print(f"Wrote {OUTPUT_INGREDIENTS}")
    print(f"Wrote {OUTPUT_RECIPE_INGREDIENTS}")
    print(f"Wrote {OUTPUT_INSTRUCTIONS}")
    print(f"Wrote {OUTPUT_REPORT}")


if __name__ == "__main__":
    main()
