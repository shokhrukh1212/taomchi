# 🍲 UZBEK RECIPE APP — MVP PLANNING DOCUMENT

---

## App Overview (Copy-Paste Prompt for AI Design Tools)

> This is a mobile recipe app built for Uzbekistan. It helps users find and cook meals in Uzbek Latin. The killer feature is "Nima pishirsam?" — users pick ingredients they have at home and the app shows matching recipes ranked by match percentage. Users can also browse recipes by category, search by name, view step-by-step cooking instructions, and save favorites locally. All recipes are 100% halal-filtered. There are no accounts, no login, no cloud sync, no AI. The design should feel warm, clean, modern, and culturally Uzbek. Target users: families, housewives, students, and anyone who wants simple cooking help. Tone: minimal, kitchen-friendly, culturally relevant.

---

## Product Identity

Core differentiator: **"Nima pishirsam?"** (Cook from what you have)

Home is for browsing. Search is a utility. Favorites is for retention.
The ingredient search tab is the heart of this app and should feel visually important in the navigation.

---

## MVP Hard Boundaries

These are NOT in v1:

❌ Multi-language ❌ Advanced filters ❌ Cuisine filter ❌ AI recommendations ❌ Meal planner ❌ Shopping list ❌ Accounts ❌ Cloud sync ❌ Recipe rating ❌ Comments ❌ Social sharing ❌ Dynamic serving scaling

If you add one, MVP is broken.

---

## Total Screens: 6

| # | Screen | Purpose |
|---|--------|---------|
| 1 | Home | Browse recipes by category |
| 2 | Search | Find recipes by name |
| 3 | Ingredient Selection | Pick ingredients you have |
| 4 | Ingredient Results | See matching recipes |
| 5 | Recipe Detail | Full recipe with steps |
| 6 | Favorites | Saved recipes list |

Total states to design: ~15

---

## Bottom Navigation Bar (4 Tabs)

| Position | Icon | Label (Uzbek) | Goes To |
|----------|------|---------------|---------|
| Left | 🏠 | Bosh sahifa | Home |
| Center-left | 🔍 | Qidirish | Search |
| Center-right | 🥕 | Nima pishirsam? | Ingredient Selection |
| Right | ❤️ | Sevimlilar | Favorites |

The "Nima pishirsam?" tab should be visually highlighted — larger icon, accent color, or center-floating button — to signal it as the core feature.

Recipe Detail is not a tab. It opens on top of any tab as a pushed screen. Back button always returns the user to whatever screen they came from.

---

## Screen 1 — Home

**Purpose:** Let users browse recipes by mood or category.

**User Story:** The user opens the app and sees recipe categories. They scroll through categories, each showing a horizontal row of recipe cards. They tap a card to open the full recipe.

**Layout:**
- Header: app name/logo + search icon
- Vertical scroll of category sections
- Each category section: title + horizontal scroll of recipe cards

**Categories:**
- Asosiy taomlar (Main dishes)
- Sho'rvalar (Soups)
- Salatlar (Salads)
- Pishiriqlar (Baked goods)
- Shirinliklar (Desserts)
- Ichimliklar (Drinks)
- Nonushta (Breakfast)

**Recipe Card:**
- Small image (or placeholder)
- Recipe name
- Cooking time
- Difficulty badge (Oson / O'rta / Qiyin)

**States:**
1. Normal (loaded with recipes)
2. Empty database (edge case — show friendly message)

**User Actions:**
- Tap recipe card → Recipe Detail
- Tap search icon → Search screen
- Switch tabs via bottom nav

---

## Screen 2 — Search (By Name)

**Purpose:** Fast lookup when the user already knows what they want.

**User Story:** The user wants to cook "Palov." They go to the Search tab, type the name, and results appear instantly. They tap a result to open the recipe.

**Layout:**
- Search input at top
- Results list below (same card style as Home)

**Rules:**
- Uzbek Latin only
- Local search only
- Instant results as the user types
- No filters

**States:**
1. Empty input (placeholder text, e.g., "Retsept nomini yozing...")
2. Typing (results updating live)
3. Results found
4. No results (friendly message, e.g., "Hech narsa topilmadi")

**User Actions:**
- Type recipe name
- Tap result → Recipe Detail
- Clear search input

---

## Screen 3 — Ingredient Selection ("Nima pishirsam?")

**Purpose:** The core feature entry point. Users select ingredients they have at home.

**User Story:** The user doesn't know what to cook. They open this tab, start typing ingredient names, select from autocomplete suggestions, and build a list. When ready, they tap "Topish" to see what they can cook.

**Layout:**
- Title: "Nima pishirsam?"
- Input field with autocomplete dropdown
- Selected ingredients shown as removable chips/tags
- "Topish" (Find) button at bottom

**States:**
1. Empty (no ingredients selected — "Topish" button disabled)
2. Typing (autocomplete dropdown active)
3. Ingredients selected (chips visible, "Topish" enabled)
4. Max selection reached (optional cap, e.g., 15 ingredients)

**User Actions:**
- Type ingredient name
- Select from autocomplete
- Remove ingredient chip
- Tap "Topish" → Ingredient Results screen

No voice input. No scanning. No AI suggestions.

---

## Screen 4 — Ingredient Results

**Purpose:** Show recipes the user can make, ranked by ingredient match.

**User Story:** The user selected their ingredients and tapped "Topish." They now see recipes sorted by match percentage. They can see what's missing and decide what to cook. They tap a recipe to see full details.

**Layout:**
- Results list sorted by match % (highest first)
- Each result card shows:
  - Recipe name
  - Match percentage (e.g., "85% mos keladi")
  - Missing ingredients count (e.g., "2 ta yetishmaydi")

**States:**
1. Results found
2. No results (friendly message, e.g., "Mos retsept topilmadi. Boshqa masalliqlar qo'shib ko'ring.")

**User Actions:**
- Tap recipe → Recipe Detail (matched ingredients highlighted)
- Back → return to Ingredient Selection (selected ingredients preserved)

---

## Screen 5 — Recipe Detail

**Purpose:** The cooking screen. Must be clean and kitchen-friendly.

**User Story:** The user taps any recipe card from any screen. They see the full recipe — image, info, ingredients, and step-by-step instructions. They can save it to favorites with the heart icon. If they came from Ingredient Results, matched ingredients are highlighted.

**Layout (top to bottom):**
1. Recipe image
2. Recipe title
3. Halal badge (small, subtle)
4. Info row: prep time, cook time, difficulty, servings
5. Ingredients list with amounts
6. Numbered step-by-step instructions
7. Favorite heart button (floating or fixed)

**States:**
1. Opened normally (from Home, Search, or Favorites)
2. Opened from Ingredient Results (matched ingredients highlighted in green or similar)

**Back Navigation:**
- Back always returns to the screen the user came from
- From Home → back to Home
- From Search → back to Search results
- From Ingredient Results → back to Ingredient Results
- From Favorites → back to Favorites

**User Actions:**
- Scroll to read
- Tap heart → save/remove from favorites
- Tap back → return to previous screen

No scaling. No timers. No comments. No sharing.

---

## Screen 6 — Favorites

**Purpose:** Let users quickly return to recipes they liked. Drives retention.

**User Story:** The user opens the Favorites tab to see all saved recipes. They tap one to cook it again. They can also remove recipes they no longer want.

**Layout:**
- Title: "Sevimlilar"
- List of saved recipe cards (same style as Home)

**States:**
1. Has favorites (list of cards)
2. Empty (friendly message: "Hali sevimlilar yo'q")

**Storage:** Local only. No cloud. No sync.

**User Actions:**
- Tap recipe → Recipe Detail
- Tap heart to remove from favorites

---

## Navigation Flow Summary

```
Home ──────────────────→ Recipe Detail
Search ────────────────→ Recipe Detail
Ingredient Selection ──→ Ingredient Results ──→ Recipe Detail
Favorites ─────────────→ Recipe Detail
```

Recipe Detail always pushes on top. Back always returns to the previous screen.

---

## Design Notes for AI Tools

- All text is in Uzbek Latin. No Russian, no English in the UI.
- Mobile-first. Design for phones only.
- Use warm, culturally Uzbek colors — earth tones, warm yellows, soft greens, terracotta accents.
- Large readable text for kitchen use (greasy fingers, distance reading).
- Halal badge should be present but quiet — users trust it, they don't need to read it.
- Recipe cards should be consistent across all screens (Home, Search, Favorites).
- Ingredient result cards are different — they include match % and missing count.
- The "Nima pishirsam?" tab should stand out visually in the bottom nav.
- Keep spacing generous. This app is used while cooking, not while sitting at a desk.
