# MVP New Database

This folder contains the newer scraped recipe dataset and the scripts that turn it into app-ready JSON files.

## Flow

1. Scrape recipes into the raw JSONL files:
   - `recipes.jsonl`
   - `ingredients.jsonl`
   - `recipe_ingredients.jsonl`
   - `recipe_instructions.jsonl`

2. Convert the raw JSONL data into the split JSON export that follows the app/database shape:

   ```bash
   python3 mvp_new_database/convert_new_database.py
   ```

3. Post-process the converted JSON to clean some display details:

   ```bash
   python3 mvp_new_database/postprocess_new_database.py
   ```

## What Each Script Does

### `convert_new_database.py`

Reads the raw JSONL files and creates the main split export:

- `mvp_new_recipes.json`
- `mvp_new_ingredients.json`
- `mvp_new_recipe_ingredients.json`
- `mvp_new_instructions.json`
- `mvp_new_conversion_report.txt`

Main responsibilities:

- assigns deterministic IDs
- converts the JSONL set into the old split-JSON structure
- cleans many broken ingredient rows from the scrape
- removes obvious promo text from instructions
- writes a conversion report for leftovers that still need review

### `postprocess_new_database.py`

Runs after `convert_new_database.py` and updates the converted JSON files in place.

Main responsibilities:

- removes the `Videoretsept:` prefix from `title_uz` in `mvp_new_recipes.json`
- capitalizes the first letter after that prefix is removed
- rewrites ingredient `unit` values in `mvp_new_recipe_ingredients.json`
  - `pcs` -> `dona`
  - `g` -> `gr`
  - `tsp` -> `choy qoshiq`
  - `pinch` -> `chimdin`
  - `tbsp` -> `osh qoshiq`
- fixes text issues like `25%%` -> `25 %`
- adds `display_text_uz` to each row in `mvp_new_recipe_ingredients.json`

`display_text_uz` is a readable string built from the structured ingredient fields.  
Examples:

- `3 dona tuxumi`
- `100 gr nut no'xati`
- `0.5 choy qoshiq tuz`
- `1 chimdin qora murch`
- `1 osh qoshiq zaytun yog'i`

The structured fields are still kept, but `unit` is rewritten into the localized text form during this cleanup step.

## How The Files Connect

```text
recipes.jsonl
recipe_ingredients.jsonl
recipe_instructions.jsonl
ingredients.jsonl
        |
        v
convert_new_database.py
        |
        v
mvp_new_recipes.json
mvp_new_ingredients.json
mvp_new_recipe_ingredients.json
mvp_new_instructions.json
mvp_new_conversion_report.txt
        |
        v
postprocess_new_database.py
        |
        v
cleaned title_uz values in mvp_new_recipes.json
display_text_uz values in mvp_new_recipe_ingredients.json
```

## Recommended Order

Whenever you refresh the raw scraped data, run:

```bash
python3 mvp_new_database/convert_new_database.py
python3 mvp_new_database/postprocess_new_database.py
```
