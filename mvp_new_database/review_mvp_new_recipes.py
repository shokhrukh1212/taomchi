#!/usr/bin/env python3
"""
Interactive terminal editor for MVP recipe database files.

Walks recipe-by-recipe:
  1. Show recipe title → edit or press Enter to keep
  2. Show each ingredient one by one → edit or press Enter to keep
  3. Show each instruction one by one → edit or press Enter to keep
  4. Move to next recipe

Saves to disk after EVERY individual edit so nothing is ever lost.
Type '-' to delete an item. Type ':q' to save and quit.
Tracks progress so you can resume where you left off.
"""

import json
import shutil
import sys
import termios
import tty
from datetime import datetime
from pathlib import Path

# ── File paths ──────────────────────────────────────────────────────
BASE_DIR = Path(__file__).resolve().parent

RECIPES_FILE = BASE_DIR / "mvp_new_recipes.json"
INGREDIENTS_FILE = BASE_DIR / "mvp_new_ingredients.json"
RECIPE_INGREDIENTS_FILE = BASE_DIR / "mvp_new_recipe_ingredients.json"
INSTRUCTIONS_FILE = BASE_DIR / "mvp_new_instructions.json"
STATE_FILE = BASE_DIR / ".review_state.json"

DELETE_CMD = "-"
QUIT_CMD = ":q"

# ── Colors ──────────────────────────────────────────────────────────
BOLD = "\033[1m"
DIM = "\033[2m"
GREEN = "\033[32m"
YELLOW = "\033[33m"
CYAN = "\033[36m"
RED = "\033[31m"
RESET = "\033[0m"


# ── JSON helpers ────────────────────────────────────────────────────
def load_json(path: Path) -> list:
    with path.open("r", encoding="utf-8") as f:
        return json.load(f)


def save_json(path: Path, data: list) -> None:
    """Atomic write: write to .tmp then rename."""
    tmp = path.with_suffix(path.suffix + ".tmp")
    with tmp.open("w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    tmp.replace(path)


def save_state(recipe_index: int, section: str, item_index: int) -> None:
    """Save exact position so we can resume mid-recipe."""
    save_json(STATE_FILE, {
        "recipe_index": recipe_index,
        "section": section,       # "title", "ingredients", "instructions"
        "item_index": item_index,  # which ingredient/instruction we're on
        "saved_at": datetime.now().isoformat(timespec="seconds"),
    })


def load_state():
    if not STATE_FILE.exists():
        return None
    try:
        with STATE_FILE.open("r", encoding="utf-8") as f:
            return json.load(f)
    except (json.JSONDecodeError, OSError):
        return None


def clear_state() -> None:
    if STATE_FILE.exists():
        STATE_FILE.unlink()


# ── Input helper ────────────────────────────────────────────────────
class QuitSession(Exception):
    pass


def editable_input(prompt: str) -> str:
    return editable_input_with_default(prompt, "")


def _redraw_input_line(prompt: str, buffer: list, cursor: int) -> None:
    text = "".join(buffer)
    sys.stdout.write("\r\033[2K")
    sys.stdout.write(prompt)
    sys.stdout.write(text)
    move_left = len(buffer) - cursor
    if move_left > 0:
        sys.stdout.write(f"\033[{move_left}D")
    sys.stdout.flush()


def editable_input_with_default(prompt: str, default: str = "") -> str:
    """Show the default text inside the input line and let the user edit it."""
    if not sys.stdin.isatty() or not sys.stdout.isatty():
        try:
            value = input(prompt)
        except EOFError:
            raise QuitSession
        if value.strip() == QUIT_CMD:
            raise QuitSession
        return value

    fd = sys.stdin.fileno()
    old_settings = termios.tcgetattr(fd)
    buffer = list(default)
    cursor = len(buffer)

    try:
        tty.setraw(fd)
        _redraw_input_line(prompt, buffer, cursor)

        while True:
            ch = sys.stdin.read(1)

            if ch in ("\r", "\n"):
                sys.stdout.write("\n")
                sys.stdout.flush()
                value = "".join(buffer)
                if value.strip() == QUIT_CMD or value == default + QUIT_CMD:
                    raise QuitSession
                return value

            if ch == "\x03":
                buffer = []
                cursor = 0
                _redraw_input_line(prompt, buffer, cursor)
                continue

            if ch == "\x04":
                raise QuitSession

            if ch in ("\x7f", "\b"):
                if cursor > 0:
                    del buffer[cursor - 1]
                    cursor -= 1
                    _redraw_input_line(prompt, buffer, cursor)
                continue

            if ch == "\x1b":
                seq1 = sys.stdin.read(1)
                if seq1 != "[":
                    continue
                seq2 = sys.stdin.read(1)

                if seq2 == "D":
                    if cursor > 0:
                        cursor -= 1
                        _redraw_input_line(prompt, buffer, cursor)
                elif seq2 == "C":
                    if cursor < len(buffer):
                        cursor += 1
                        _redraw_input_line(prompt, buffer, cursor)
                elif seq2 == "H":
                    cursor = 0
                    _redraw_input_line(prompt, buffer, cursor)
                elif seq2 == "F":
                    cursor = len(buffer)
                    _redraw_input_line(prompt, buffer, cursor)
                elif seq2 == "3":
                    tail = sys.stdin.read(1)
                    if tail == "~" and cursor < len(buffer):
                        del buffer[cursor]
                        _redraw_input_line(prompt, buffer, cursor)
                elif seq2 == "1":
                    tail = sys.stdin.read(1)
                    if tail == "~":
                        cursor = 0
                        _redraw_input_line(prompt, buffer, cursor)
                elif seq2 == "4":
                    tail = sys.stdin.read(1)
                    if tail == "~":
                        cursor = len(buffer)
                        _redraw_input_line(prompt, buffer, cursor)
                continue

            if ch == "\x01":
                cursor = 0
                _redraw_input_line(prompt, buffer, cursor)
                continue

            if ch == "\x05":
                cursor = len(buffer)
                _redraw_input_line(prompt, buffer, cursor)
                continue

            if ch.isprintable():
                buffer.insert(cursor, ch)
                cursor += 1
                _redraw_input_line(prompt, buffer, cursor)

    finally:
        termios.tcsetattr(fd, termios.TCSADRAIN, old_settings)


# ── Backup ──────────────────────────────────────────────────────────
def backup_once() -> None:
    """Create a timestamped backup of all JSON files (only once per session)."""
    timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
    backup_dir = BASE_DIR / "backups" / timestamp
    backup_dir.mkdir(parents=True, exist_ok=True)

    for path in [RECIPES_FILE, INGREDIENTS_FILE, RECIPE_INGREDIENTS_FILE, INSTRUCTIONS_FILE]:
        if path.exists():
            shutil.copy2(path, backup_dir / path.name)

    print(f"{DIM}Backup created: backups/{timestamp}/{RESET}")


# ── Display helpers ─────────────────────────────────────────────────
def clear_screen():
    print("\033c", end="")


def print_header(recipe_num: int, total: int, title: str):
    print()
    print(f"{BOLD}{'=' * 70}{RESET}")
    print(f"{BOLD}  [{recipe_num}/{total}]  {title}{RESET}")
    print(f"{BOLD}{'=' * 70}{RESET}")
    print(
        f"{DIM}  Enter = keep  |  edit text = replace  |  Cmd+C = clear line"
        f"  |  '-' = delete  |  ':q' = save & quit{RESET}"
    )


def format_ingredient(item: dict) -> str:
    """Build a readable string from an ingredient record."""
    parts = []

    # Amount + unit
    amount = item.get("amount")
    unit = item.get("unit")
    if amount is not None:
        # Show clean number: 500.0 → "500", 1.5 → "1.5"
        amt_str = str(int(amount)) if float(amount) == int(amount) else str(amount)
        if unit:
            parts.append(f"{amt_str} {unit}")
        else:
            parts.append(amt_str)

    # Name
    name = item.get("display_name_uz") or item.get("ingredient_canonical_name") or ""
    if name:
        parts.append(name)

    text = " ".join(parts)

    # Group key prefix
    group = item.get("group_key")
    if group:
        text = f"[{group}] {text}"

    # Note suffix
    note = item.get("note_uz")
    if note:
        text = f"{text} ({note})"

    # Optional marker
    if item.get("is_optional"):
        text = f"{text} [ixtiyoriy]"

    return text


# ── Main editor ─────────────────────────────────────────────────────
def main():
    # Load all data
    recipes = load_json(RECIPES_FILE)
    recipe_ingredients = load_json(RECIPE_INGREDIENTS_FILE)
    instructions = load_json(INSTRUCTIONS_FILE)

    total = len(recipes)
    if total == 0:
        print("No recipes found.")
        return

    # Build lookup: recipe_id → list index in recipes
    recipe_id_to_idx = {r["id"]: i for i, r in enumerate(recipes)}

    # Check for resume state
    state = load_state()
    start_recipe = 0
    start_section = "title"
    start_item = 0

    if state:
        start_recipe = state.get("recipe_index", 0)
        start_section = state.get("section", "title")
        start_item = state.get("item_index", 0)
        saved_at = state.get("saved_at", "unknown")
        print(f"{YELLOW}Resuming from recipe {start_recipe + 1}/{total}, "
              f"section: {start_section}, saved: {saved_at}{RESET}")
        print(f"{DIM}Use --restart to start from beginning{RESET}")
        print()
    else:
        # First run — create backup
        backup_once()

    # Handle --restart flag
    if "--restart" in sys.argv:
        start_recipe = 0
        start_section = "title"
        start_item = 0
        clear_state()
        print(f"{GREEN}Starting from recipe 1.{RESET}")

    # Handle --start-at N flag
    for i, arg in enumerate(sys.argv):
        if arg == "--start-at" and i + 1 < len(sys.argv):
            try:
                start_recipe = int(sys.argv[i + 1]) - 1  # 1-based → 0-based
                start_section = "title"
                start_item = 0
            except ValueError:
                pass

    try:
        for r_idx in range(start_recipe, total):
            recipe = recipes[r_idx]
            recipe_id = recipe["id"]
            title = recipe.get("title_uz") or recipe.get("title_ru") or "Untitled"

            # Get this recipe's ingredients and instructions
            r_ingredients = [ri for ri in recipe_ingredients if ri["recipe_id"] == recipe_id]
            r_ingredients.sort(key=lambda x: x.get("sort_order", 0))

            r_instructions = [ins for ins in instructions if ins["recipe_id"] == recipe_id]
            r_instructions.sort(key=lambda x: x.get("step_number", 0))

            # ── TITLE ───────────────────────────────────────────
            skip_title = (r_idx == start_recipe and start_section in ("ingredients", "instructions"))

            if not skip_title:
                clear_screen()
                print_header(r_idx + 1, total, title)

                print()
                print(f"  {CYAN}TITLE:{RESET}")
                new_title = editable_input_with_default(
                    "  Title: ",
                    recipe.get("title_uz") or "",
                )

                if new_title.strip() and new_title.strip() != recipe.get("title_uz"):
                    recipe["title_uz"] = new_title.strip()
                    # Clear translations since title changed
                    recipe["title_uz_cyr"] = None
                    save_json(RECIPES_FILE, recipes)
                    print(f"  {GREEN}✓ Title updated & saved{RESET}")
                else:
                    print(f"  {DIM}(kept){RESET}")

                save_state(r_idx, "ingredients", 0)

            # ── INGREDIENTS ─────────────────────────────────────
            skip_to_item = 0
            skip_ingredients = (r_idx == start_recipe and start_section == "instructions")

            if r_idx == start_recipe and start_section == "ingredients":
                skip_to_item = start_item

            if not skip_ingredients:
                print()
                print(f"  {CYAN}INGREDIENTS ({len(r_ingredients)}):{RESET}")
                print()

                ingredients_changed = False

                for ing_idx in range(len(r_ingredients)):
                    if ing_idx < skip_to_item:
                        continue

                    item = r_ingredients[ing_idx]
                    display = format_ingredient(item)

                    print(f"  {DIM}[{ing_idx + 1}/{len(r_ingredients)}]{RESET}")
                    new_val = editable_input_with_default(
                        "    Ingredient: ",
                        display,
                    )

                    if new_val.strip() == DELETE_CMD:
                        # Mark for deletion
                        r_ingredients[ing_idx] = None
                        ingredients_changed = True
                        print(f"    {RED}✗ Deleted{RESET}")
                    elif new_val.strip() and new_val.strip() != display:
                        # Parse the edited text back into the ingredient fields
                        _update_ingredient_from_text(item, new_val.strip())
                        ingredients_changed = True
                        print(f"    {GREEN}✓ Updated{RESET}")
                    else:
                        print(f"    {DIM}(kept){RESET}")

                    # Save after EVERY ingredient
                    if ingredients_changed:
                        # Remove deleted items (marked as None)
                        r_ingredients = [x for x in r_ingredients if x is not None]
                        # Re-number sort_order
                        for k, ing in enumerate(r_ingredients):
                            ing["sort_order"] = k + 1
                        # Update the master list
                        recipe_ingredients = [ri for ri in recipe_ingredients if ri["recipe_id"] != recipe_id]
                        recipe_ingredients.extend(r_ingredients)
                        save_json(RECIPE_INGREDIENTS_FILE, recipe_ingredients)
                        ingredients_changed = False

                    save_state(r_idx, "ingredients", ing_idx + 1)
                    print()

                # Prompt to add new ingredients
                print(f"  {DIM}Add new ingredients (press Enter with empty to stop):{RESET}")
                while True:
                    new_ing = editable_input(f"  {YELLOW}+ New:{RESET} ")
                    if not new_ing.strip():
                        break
                    if new_ing.strip() == DELETE_CMD:
                        continue
                    # Create a minimal new ingredient entry
                    import uuid
                    new_item = {
                        "id": str(uuid.uuid4()),
                        "recipe_id": recipe_id,
                        "ingredient_canonical_name": new_ing.strip(),
                        "ingredient_id": None,
                        "group_key": None,
                        "amount": None,
                        "unit": None,
                        "display_name_uz": new_ing.strip(),
                        "note_uz": None,
                        "sort_order": len(r_ingredients) + 1,
                        "is_optional": False,
                    }
                    r_ingredients.append(new_item)
                    recipe_ingredients.append(new_item)
                    save_json(RECIPE_INGREDIENTS_FILE, recipe_ingredients)
                    print(f"    {GREEN}✓ Added & saved{RESET}")

                save_state(r_idx, "instructions", 0)

            # ── INSTRUCTIONS ────────────────────────────────────
            skip_to_step = 0
            if r_idx == start_recipe and start_section == "instructions":
                skip_to_step = start_item

            print()
            print(f"  {CYAN}INSTRUCTIONS ({len(r_instructions)}):{RESET}")
            print()

            instructions_changed = False

            for step_idx in range(len(r_instructions)):
                if step_idx < skip_to_step:
                    continue

                item = r_instructions[step_idx]
                text = item.get("text_uz") or ""

                print(f"  {DIM}[Step {step_idx + 1}/{len(r_instructions)}]{RESET}")

                # Show the current text wrapped for readability
                if len(text) > 80:
                    print(f"    {DIM}Current:{RESET}")
                    # Wrap long text for display
                    words = text.split()
                    line = "      "
                    for word in words:
                        if len(line) + len(word) + 1 > 90:
                            print(line)
                            line = "      " + word
                        else:
                            line = line + " " + word if line.strip() else "      " + word
                    if line.strip():
                        print(line)
                    print()
                else:
                    pass  # short text will be shown pre-filled below

                new_val = editable_input_with_default(
                    "    Step: ",
                    text,
                )

                if new_val.strip() == DELETE_CMD:
                    r_instructions[step_idx] = None
                    instructions_changed = True
                    print(f"    {RED}✗ Deleted{RESET}")
                elif new_val.strip() and new_val.strip() != text:
                    item["text_uz"] = new_val.strip()
                    # Clear translations since text changed
                    item["text_uz_cyr"] = None
                    item["text_ru"] = None
                    instructions_changed = True
                    print(f"    {GREEN}✓ Updated{RESET}")
                else:
                    print(f"    {DIM}(kept){RESET}")

                # Save after EVERY instruction
                if instructions_changed:
                    r_instructions = [x for x in r_instructions if x is not None]
                    for k, ins in enumerate(r_instructions):
                        ins["step_number"] = k + 1
                    instructions = [ins for ins in instructions if ins["recipe_id"] != recipe_id]
                    instructions.extend(r_instructions)
                    save_json(INSTRUCTIONS_FILE, instructions)
                    instructions_changed = False

                save_state(r_idx, "instructions", step_idx + 1)
                print()

            # Prompt to add new instructions
            print(f"  {DIM}Add new steps (press Enter with empty to stop):{RESET}")
            while True:
                import uuid
                new_step = editable_input(f"  {YELLOW}+ Step {len(r_instructions) + 1}:{RESET} ")
                if not new_step.strip():
                    break
                if new_step.strip() == DELETE_CMD:
                    continue
                new_item = {
                    "id": str(uuid.uuid4()),
                    "recipe_id": recipe_id,
                    "step_number": len(r_instructions) + 1,
                    "text_uz": new_step.strip(),
                    "text_uz_cyr": None,
                    "text_ru": None,
                    "image_url": None,
                    "timer_seconds": None,
                }
                r_instructions.append(new_item)
                instructions.append(new_item)
                save_json(INSTRUCTIONS_FILE, instructions)
                print(f"    {GREEN}✓ Added & saved{RESET}")

            # Recipe done
            print()
            print(f"  {GREEN}✓ Recipe {r_idx + 1}/{total} done!{RESET}")
            save_state(r_idx + 1, "title", 0)

            # Brief pause before next recipe
            input(f"\n  {DIM}Press Enter for next recipe...{RESET}")

        # All done
        clear_state()
        print()
        print(f"{GREEN}{BOLD}All {total} recipes reviewed! Files saved.{RESET}")

    except (QuitSession, KeyboardInterrupt):
        print()
        print(f"\n{YELLOW}Session saved. Run again to resume where you left off.{RESET}")


def _update_ingredient_from_text(item: dict, text: str) -> None:
    """
    Parse a user-edited ingredient string back into the ingredient dict.
    Format: [group_key] amount unit name (note) [ixtiyoriy]

    This is best-effort — it updates display_name_uz with the full text
    so the data is never lost, even if parsing isn't perfect.
    """
    original = text

    # Extract [ixtiyoriy] flag
    if "[ixtiyoriy]" in text:
        item["is_optional"] = True
        text = text.replace("[ixtiyoriy]", "").strip()
    else:
        item["is_optional"] = False

    # Extract [group_key] prefix
    if text.startswith("[") and "]" in text:
        end = text.index("]")
        item["group_key"] = text[1:end].strip() or None
        text = text[end + 1:].strip()
    else:
        item["group_key"] = None

    # Extract (note) suffix
    if "(" in text and text.endswith(")"):
        paren_start = text.rfind("(")
        item["note_uz"] = text[paren_start + 1:-1].strip() or None
        text = text[:paren_start].strip()
    else:
        item["note_uz"] = None

    # Try to parse "amount unit name" — e.g. "500 g un"
    parts = text.split(None, 2)
    if len(parts) >= 2:
        try:
            amount = float(parts[0].replace(",", "."))
            # Check if second part is a unit
            known_units = {"g", "kg", "ml", "l", "pcs", "tbsp", "tsp", "cup", "pinch",
                           "ta", "dona", "bosh", "choy", "osh"}
            if parts[1].lower() in known_units and len(parts) >= 3:
                item["amount"] = amount
                item["unit"] = parts[1].lower()
                name = parts[2]
            else:
                # Second part might be part of the name
                item["amount"] = amount
                item["unit"] = None
                name = " ".join(parts[1:])
            item["display_name_uz"] = name
            item["ingredient_canonical_name"] = name.lower().strip()
            return
        except ValueError:
            pass

    # Fallback: store the whole text as the display name
    item["display_name_uz"] = text
    item["ingredient_canonical_name"] = text.lower().strip()
    item["amount"] = None
    item["unit"] = None


if __name__ == "__main__":
    main()
