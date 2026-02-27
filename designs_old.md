# MBP Mobile App UI/UX Patterns, Motion, and Visual System Research Report

## Executive summary

MBP’s planning document describes a **mobile-first Uzbek recipe app** whose primary differentiator is “cook from what you have” (ingredient-based discovery), delivered through a bottom navigation with a visually emphasized “Nima pishirsam?” tab; the MVP explicitly excludes accounts, cloud sync, social features, AI recommendations, and advanced filters. fileciteturn0file0

The best-fitting UX strategy for these constraints is a **card-and-list driven information architecture** with: (a) consistent recipe cards across Home/Search/Favorites; (b) a highly streamlined ingredient-selection flow optimized for fast entry (typeahead + input chips); and (c) a **kitchen-friendly Recipe Detail** screen with large, readable typography and minimal friction. This aligns with established platform guidance that tab bars / navigation bars should support clear top-level navigation and hierarchical drill-down, not novelty for its own sake. citeturn0search0turn0search1turn12search15

For motion, MBP benefits most from **purposeful, low-amplitude microinteractions** (pressed states, chip add/remove, list updates) and **clear spatial transitions** (card → detail via container transform) while respecting “reduce motion” settings and avoiding motion for frequent interactions—a key accessibility and comfort principle across platforms and motion systems. citeturn3search0turn3search21turn0search6turn12search5

## MBP scope extracted from the planning document

The provided MVP plan specifies:  
- **Six screens**: Home, Search (by name), Ingredient Selection (“Nima pishirsam?”), Ingredient Results, Recipe Detail, Favorites. fileciteturn0file0  
- **Bottom navigation with four tabs** (Home, Search, Ingredient Selection, Favorites), with “Nima pishirsam?” called out as the core feature and explicitly intended to be visually emphasized in navigation. fileciteturn0file0  
- **Recipe Detail is a pushed screen** (not a tab), with “back returns to where you came from.” fileciteturn0file0  
- **Content rules & MVP boundaries**: Uzbek Latin UI text only; local search; no accounts/login; no cloud sync; no meal planner/shopping list; no AI; halal filtering. fileciteturn0file0  
- **Design tone**: warm, clean, modern, culturally Uzbek; “kitchen-friendly”; generous spacing and large readable text. fileciteturn0file0  

These constraints strongly favor: (1) **fast local interactions** (no network dependency in primary flows), (2) **high readability** and large touch targets (cooking context), and (3) **clear state design** (empty database, no results, empty favorites). Guidance on empty states emphasizes they should communicate status, teach, and provide a next action rather than leaving blank containers. citeturn2search2turn2search14

```mermaid
flowchart TD
  Home["Home (Browse categories)"] -->|Tap recipe card| Detail["Recipe Detail (push)"]
  Search["Search (By name)"] -->|Tap result| Detail
  IngSel["Ingredient Selection (Nima pishirsam?)"] -->|Tap Topish| IngRes["Ingredient Results (ranked)"]
  IngRes -->|Tap recipe| Detail
  Fav["Favorites"] -->|Tap recipe| Detail
```
fileciteturn0file0

## Visual system and component architecture for MBP

### Visual identity and token strategy

Brand colors and fonts are **not fixed as exact values** in the doc, but the plan explicitly requests **warm Uzbek-leaning earth tones** (warm yellows, soft greens, terracotta accents) and generous spacing for kitchen use. fileciteturn0file0  
A scalable approach is to define a small set of **design tokens** (works for both iOS and Android implementations):

- **Color roles** (semantic, not hard-coded): `background`, `surface`, `surfaceVariant`, `primary` (terracotta/honey accent), `secondary` (soft green), `onSurface`, `outline`, `success` (ingredient match highlight), `error`, `warning`.  
- **Elevation/surfaces**: Prefer **filled or lightly elevated cards** for recipe tiles; Material guidance frames cards as scan-friendly containers for a single subject and actions. citeturn12search12turn12search9turn2search26  
- **Contrast requirements**: Ensure text contrast is at least **4.5:1 for normal text** (WCAG “Contrast (Minimum)”), and don’t rely on color alone to convey match states. citeturn0search11turn0search3turn0search9  

### Typography and readability

Because MBP is used while cooking, typography should prioritize **legibility at distance** and resilience to larger accessibility text sizes (Dynamic Type on iOS). Apple explicitly calls out designing with Dynamic Type in mind for legibility and accessibility. citeturn3search2turn3search26  
Material typography guidance similarly emphasizes hierarchy through a type scale (headline/title/body/label) that can adapt across screen sizes. citeturn11search3turn11search17  

Recommended practical baseline (token-style, adaptable):  
- **Page title**: 24–28sp/pt, semibold  
- **Section header**: 18–20, semibold  
- **Body**: 16–18, regular (steps + ingredients benefit from 18 on “kitchen mode” layouts)  
- **Labels/badges**: 12–14, medium, high contrast  

### Navigation model and “core feature emphasis”

Both major platform systems support bottom navigation for top-level destinations: Apple tab bars and Material navigation bars are designed to switch between peer sections. citeturn0search0turn0search1turn0search5  
MBP has four top-level destinations (within the recommended 3–5 for bottom navigation). citeturn0search5turn0search1  

To honor the doc’s requirement that “Nima pishirsam?” is visually important, **emphasis should be perceptual, not disruptive**:
- Use a **slightly stronger accent color**, a subtle “halo”/pill background, or a center-positioned prominence that still reads as a navigation destination (avoid making it feel like an unrelated action button if it is a destination). This follows Apple’s framing of tab bars as navigation, not actions. citeturn0search0  
- Support reachability by keeping high-frequency actions near the thumb zone; Material layout guidance also highlights placing navigation near edges for easier reach. citeturn0search17  

### Core reusable components

A minimal component set that maximizes consistency across the six screens:

- **Recipe Card (standard)**: image (or placeholder), title, cook time, difficulty badge. (Used on Home/Search/Favorites.) fileciteturn0file0  
- **Recipe Card (ingredient result variant)**: title + match percentage + missing count (distinct visual hierarchy). fileciteturn0file0  
- **Search field**: includes search icon, placeholder, clear affordance; aligns with Apple’s description of standard search fields. citeturn1search0  
- **Input chips** for selected ingredients + **suggestion dropdown** (typeahead). Chips are a standard pattern for entering and representing multiple selected items; Material describes chip sets and accessibility expectations. citeturn1search6turn1search2turn1search33  
- **Snackbar/toast equivalent** for lightweight confirmation (e.g., “Saved to favorites”) with accessibility behavior (announce but don’t steal focus). citeturn10search0turn10search4  
- **Progress indicators / skeleton states** for initial loading or large local dataset parsing; Apple recommends showing progress so the app doesn’t appear frozen. citeturn2search3turn2search6  

## Motion, microinteractions, and animation system

### Principles and constraints

1) **Purpose over decoration**: Apple’s motion guidance warns against adding motion to frequently occurring interactions; the system already provides subtle animations for standard components. citeturn3search0  
2) **Scale duration by distance and prominence**: Material motion guidance emphasizes varying duration based on travel distance and change magnitude, and shorter exits when less attention is needed. citeturn0search6turn0search21  
3) **Respect reduced-motion preferences**: Material transitions explicitly call out following reduced animation settings; Apple similarly expects reduced-motion accommodation in accessibility contexts. citeturn3search21turn3search4  

### Recommended timing scale for MBP

Use a small timing scale to keep motion consistent across screens:

```mermaid
timeline
  title Recommended animation duration scale for MBP
  80-120ms : Pressed state feedback (touch down → visible response)
  150-200ms : Chip add/remove, icon state toggle (heart)
  180-240ms : Snackbars in/out (enter/exit)
  220-320ms : Section expand/collapse, inline list filtering updates
  280-420ms : Screen transitions (push/pop), card → detail container transform
  400-700ms : Ambient, non-blocking emphasis (only when not user-triggered)
```
citeturn0search6turn3search0turn3search21turn12search5

### Easing guidance (practical, cross-platform)

- **Enter transitions**: “ease out” / decelerate (fast start, slow end) to feel responsive.  
- **Exit transitions**: slightly faster, “ease in” / accelerate to reduce perceived latency.  
- **Emphasized motion** (rare): reserve for one signature moment—the “card → recipe detail” transform—because it clarifies screen relationships and feels premium without becoming noisy. Material motion patterns describe container transform as establishing a clear relationship between a card and the opened surface. citeturn12search8turn12search5turn12search16  

### Microinteraction toolkit for MBP

- **Pressed and disabled states**: Minor visual changes help communicate state; button state differentiation is a proven usability requirement. citeturn2search27turn12search3  
- **Haptics** (optional): Use haptics as reinforcement, not decoration; follow OS/user settings. Apple describes haptics as additional feedback where appropriate; Material’s Android haptics guidance warns to only perform haptics when enabled and not overuse strong effects. citeturn10search1turn10search2turn10search15  
- **Snackbars for confirmations**: Place at bottom, avoid blocking main navigation, and announce without moving focus. citeturn10search0turn10search4turn10search8  

## Screen-by-screen playbook with patterns, motion specs, accessibility, and prompts

image_group{"layout":"carousel","aspect_ratio":"16:9","query":["Kitchen Stories app recipe detail screen screenshot","Cookpad app home categories screenshot","SuperCook ingredient selection chips screenshot","SideChef guided cooking step-by-step screenshot"],"num_per_query":1}

### Home screen (category sections + horizontal carousels)

**Best-practice UI patterns and layout variants**  
The MBP doc specifies a vertical scroll of categories, each with a horizontal row of recipe cards (a “sectioned feed”). fileciteturn0file0  
Recommended variants that remain within MVP scope:
- **Variant A (default)**: Sticky top app bar + vertically stacked category sections; each section uses a horizontal carousel of consistent recipe cards (predictable scanning). Lists and cards should be easy to scan with consistent alignment. citeturn12search2turn12search12  
- **Variant B**: “Featured” hero card at top (single recipe suggestion), then standard category sections (keeps warm editorial tone without adding new features).  
- **Variant C (small screens)**: Reduce each card to image + 1 line title + compact meta row; keep carousel height constant to prevent jumpy scrolling.

**Recommended microinteractions and animations (triggers, timing, easing, purpose)**  
- **Section entrance (initial load)**: fade in + 8–12px translate up, stagger 40–60ms per section; duration 220–320ms; easing ease-out. Purpose: perceived performance and hierarchy without distracting. citeturn0search6turn2search3  
- **Card press**: immediate pressed state (80–120ms to visible feedback), ripple (Android) or opacity/scale microchange (iOS). Purpose: confirm touch registration. citeturn2search27turn12search3  
- **Card → Recipe Detail**: container transform (280–420ms, ease-out). Purpose: make the relationship between list card and detail screen obvious. citeturn12search5turn12search8turn12search16  

**Accessibility considerations**  
- Ensure tappable cards meet minimum touch target sizes (iOS guidance commonly uses at least 44×44 points; Android recommends 48×48dp). citeturn1search11turn3search3turn3search9  
- Avoid relying on color alone for difficulty badges (include text label: Oson / O‘rta / Qiyin). citeturn0search11  
- Support large text sizes; ensure titles don’t truncate to unreadable fragments (prefer 2-line titles with controlled line-height). citeturn3search2turn3search26  

**Visual hierarchy, color, typography**  
- Use **section headers** as the primary “anchors” (18–20 semibold), cards as secondary. Lists guidance stresses alignment consistency for scannability. citeturn12search2turn2search1  
- Use warm surfaces; keep the ingredient tab accent color more saturated than category headers to reinforce the core feature. fileciteturn0file0  

**Responsive/adaptive notes**  
- On wider phones, slightly increase card width (fewer cards visible) to improve readability rather than cramming more content. Apple layout guidance emphasizes adapting layouts across contexts. citeturn12search7turn3search18  
- Ensure bottom navigation and safe areas never overlap carousels. citeturn0search1turn0search0  

**Exemplary apps to study (Home / discovery patterns)**

| App | Why it’s relevant to the Home pattern | Primary source |
|---|---|---|
| entity["company","Kitchen Stories","recipe app brand"] | Editorial discovery + strong “cook step by step” framing that influences how cards lead into detail | citeturn5search1turn5search9 |
| entity["company","Cookpad","recipe app platform"] | Strong card/list browsing + “save favorites” mechanics that map well to MBP Favorites | citeturn5search0turn5search4 |
| entity["organization","NYT Cooking","recipe app by the new york times"] | Collection-based browsing + high-quality photography and scanning in recipe libraries | citeturn6search2turn6search10 |

**Three copy-paste AI design-generation prompts (English)**  
1) **Figma UI generator prompt**:  
“Design a mobile Home screen for MBP (Uzbek recipe app for Uzbekistan). Use Uzbek Latin UI copy only. Layout: top app bar with app name/logo left + search icon right; vertical scroll with 6–7 category sections; each category has a title row and a horizontal carousel of recipe cards. Recipe card: 1:1 image placeholder, recipe name (2 lines), cook time, difficulty pill (Oson/O‘rta/Qiyin). Style: warm, modern, kitchen-friendly; generous spacing; earth-tone palette with terracotta accent. Include states: Loaded, Empty database (friendly illustration + CTA to Search or Ingredient tab). Add motion spec notes: section stagger fade+up 260ms, card press 100ms, card→detail container transform 360ms.”

2) **Stable Diffusion / image prompt (UI mock)**:  
“Mobile app UI mockup, Home screen of Uzbek recipe app, warm minimal modern design, earth-tone background, terracotta accent, soft green highlights, vertical sections with horizontal card carousels, recipe cards with photo placeholders, Uzbek Latin labels, clean typography, high readability, bottom navigation with 4 tabs, ingredient tab emphasized. No English text. High fidelity, product design, soft shadows, realistic UI screenshot.”

3) **Multi-state prompt (auto-layout + components)**:  
“Create a component-based Home screen in Figma with auto-layout: AppBar, CategorySection, RecipeCard. Provide variants: RecipeCard (image / no image placeholder), CategorySection (with/without ‘See all’). Provide interaction notes: pressed states, skeleton loading shimmer for 1.2s max, and empty-state component. Deliver spacing tokens (8pt grid) and typography tokens (Title/Section/Body/Label).”

---

### Search screen (local, instant results)

**Best-practice UI patterns and layout variants**  
The doc specifies a search input at top and results below, updating instantly as the user types. fileciteturn0file0  
Best-practice patterns:
- Use a standard search field with a clear (“x”) affordance and descriptive placeholder—Apple describes these built-in affordances for search fields. citeturn1search0turn1search4  
- Consider **query suggestions** (from local dataset) only if it can be done without introducing “filters” (which the MVP forbids). Material’s search guidance supports suggested keywords/phrases as the user types. citeturn1search5turn1search1  

**Microinteractions and animations**  
- **Focus/activate search**: expand search field emphasis (subtle surface highlight) 180–240ms, ease-out. Purpose: clarity of mode change. citeturn1search1  
- **Live results update**: crossfade list changes 180–240ms; avoid heavy motion on every keystroke. Purpose: reduce jitter, keep sense of stability. Apple cautions against motion for frequent interactions. citeturn3search0  
- **No results**: show friendly empty state with guidance (“Try another spelling”), consistent with empty state best practices (status + next step). citeturn2search2  

**Accessibility**  
- Support large fonts without hiding the clear button; ensure the search field and results remain usable with larger text sizes. citeturn3search2turn3search26  
- Ensure results are reachable as a list of tappable rows with sufficient target size. citeturn3search3turn1search11  

**Visual hierarchy & typography**  
- Search field is primary; results list should keep a consistent thumbnail/title/meta alignment for scannability. citeturn12search2turn2search1  

**Responsive/adaptive**  
- On small devices, avoid adding extra controls above the keyboard; keep the search field pinned at top so results remain visible. citeturn12search10  

**Exemplary apps to study (Search patterns)**

| App | Why it’s relevant to the Search pattern | Primary source |
|---|---|---|
| Cookpad | Search + saved recipes expectations for home cooks | citeturn5search0 |
| NYT Cooking | Large recipe corpus search + “save and search” workflows | citeturn6search2turn6search10 |
| entity["company","Samsung Food","recipe and meal planning app"] | Search and organization of large recipe libraries (even if MBP excludes planning, the findability patterns are relevant) | citeturn7search2turn7search14 |

**Three AI prompts**  
1) “Design MBP Search screen (Uzbek Latin only). Top: search field with search icon + placeholder ‘Retsept nomini yozing...’, clear button; below: vertical list of recipe cards (same as Home). Include states: Empty input (illustration + tip), Typing (live results), Results found, No results (‘Hech narsa topilmadi’ + suggestion). Motion: focus highlight 200ms; results crossfade 220ms; empty-state fade-in 240ms. Accessibility: 44pt/48dp touch targets, 4.5:1 text contrast.”

2) “High fidelity mobile UI screenshot of a recipe search screen, warm modern Uzbek aesthetic, earth-tone palette, Uzbek Latin text, search bar at top, list of recipe results with thumbnails, clean spacing, bottom nav. Include empty state version in the composition.”

3) “Generate Figma components: SearchField (default/focused/with text), ResultRow (image/title/time/difficulty), EmptyState (no input / no results). Document interactions: debounce 150ms before filtering, announce ‘No results’ message, and show clear button only when text exists.”

---

### Ingredient Selection screen (“Nima pishirsam?”) (core tab)

**Best-practice UI patterns and layout variants**  
The doc specifies: input field with autocomplete, selected ingredients as removable chips, and a “Topish” button disabled until at least one ingredient is selected. fileciteturn0file0  
A robust pattern set:
- **Typeahead + suggestion list** under the input (fast and familiar). Material search supports suggestions as users type. citeturn1search5turn1search1  
- **Input chips** for selected ingredients (tap to remove). Material defines chips for entering information and describes chip-set use. citeturn1search6turn1search2  
- If a max selection cap exists (the doc mentions it as optional), show a non-blocking message (snackbar) rather than a disruptive alert. citeturn10search0turn10search8  

**Microinteractions and animations (very specific)**  
- **Add ingredient (select suggestion)**  
  - Trigger: tap suggestion row or press enter when exact match highlighted  
  - Animation: chip “pops” in (scale 0.92→1.0 + fade)  
  - Duration: 150–200ms; easing: ease-out  
  - Purpose: confirm selection without stealing attention citeturn0search6turn1search2  
- **Remove ingredient (tap chip ‘x’)**  
  - Animation: chip fades + compresses horizontally  
  - Duration: 150–200ms; easing: ease-in  
  - Purpose: clarity that the ingredient is removed  
- **Enable “Topish”**  
  - Trigger: first ingredient added  
  - Animation: button transitions from disabled→enabled with color/opacity + subtle elevation change  
  - Duration: 180–240ms  
  - Purpose: teach causality (selection unlocks action) citeturn2search27turn12search3  
- **Haptics (optional)**  
  - Light haptic on add/remove; only if system haptics enabled; do not add haptics to frequent scroll. citeturn10search2turn10search1turn10search15  

**Accessibility**  
- Chips must have sufficient label contrast; Material chip accessibility guidance calls out label contrast expectations and button-like semantics for action chips. citeturn1search33turn1search6  
- Suggestion list rows must be large enough to tap; follow 44pt/48dp target guidance. citeturn1search11turn3search3  
- Don’t encode “matched ingredient” only by green later; always include textual confirmation in Results. citeturn0search11  

**Visual hierarchy & color**  
- This is the “hero” tab: use the strongest accent here (primary terracotta + secondary green), but keep backgrounds calm. fileciteturn0file0  
- Present selected chips in a wrap layout with clear removal affordances; keep the “Topish” button pinned (safe area aware).

**Responsive/adaptive**  
- When the keyboard is open, keep chips visible above, and **ensure the pinned button never sits behind the keyboard** (use inset behavior). Apple layout guidance emphasizes adaptation across contexts. citeturn12search7turn12search10  

**Exemplary apps to study (ingredient-based discovery)**

| App | Why it’s relevant to ingredient selection | Primary source |
|---|---|---|
| entity["company","SuperCook","ingredient-based recipe app"] | Core promise: show recipes based on ingredients you already have—closest analogue to MBP’s differentiator | citeturn9search0turn9search1turn9search2 |
| SideChef | Ingredient-based search and guided cooking mechanics (even if MBP excludes planners, input UX is relevant) | citeturn5search2turn5search14 |
| Paprika | Pantry/ingredient organization patterns that inform chip sets + ingredient entry UX | citeturn7search0turn7search8 |

**Three AI prompts**  
1) “Design MBP ‘Nima pishirsam?’ screen (Uzbek Latin). Layout: title row ‘Nima pishirsam?’; ingredient input field with autocomplete dropdown (5–7 suggestions, matched substring highlighted); selected ingredients displayed as input chips with remove icon; bottom pinned primary button ‘Topish’ disabled until ≥1 chip. Include states: Empty (disabled button), Typing (dropdown open), Selected (chips wrap), Max reached (show snackbar ‘Maksimal masalliqlar soni’). Motion: dropdown fade+slide 200ms, chip add/remove 180ms, button enable 220ms. Accessibility: chip label contrast ≥3:1 on chip background, targets 48dp, reduced-motion alternative = fades only.”

2) “Mobile UI mockup, ingredient selection screen with autocomplete, chip tags, warm Uzbek kitchen aesthetic, clean modern minimal design, terracotta primary button, soft green chip accents, Uzbek Latin text only, bottom navigation with center-right tab emphasized. High fidelity product UI.”

3) “Generate Figma component kit: IngredientInput (default/focused/error), SuggestionRow (normal/highlighted), InputChip (default/pressed/removing), PrimaryButton (disabled/enabled/loading). Provide interaction notes and animation durations, plus empty and max-selection messaging.”

---

### Ingredient Results screen (ranked by match percentage)

**Best-practice UI patterns and layout variants**  
The doc requires: recipes sorted by match percentage, each card shows match % and missing ingredient count, with a “no results” state. fileciteturn0file0  
Recommended variants without breaking MVP:
- **Variant A (default)**: One vertical list, sorted descending, with a compact match badge and a “missing count” line; keep cards consistent to scan. Material lists guidance emphasizes scan-friendly structure. citeturn12search2turn2search1  
- **Variant B**: Group into 2 sections: “Best matches” (≥80%) and “Possible with purchases” (<80%), still the same list component. Purpose: decision support without adding filters.  
- **Variant C**: Add a small “selected ingredients summary” row at the top (chips, read-only) with an “Edit” CTA that returns to selection (no new screen).

**Microinteractions and animations**  
- **Results appear** (after tapping Topish):  
  - Transition: shared-axis or fade-through style, 280–420ms, ease-out  
  - Purpose: reinforce spatial relationship between selection and results while staying subtle. Material motion packages transitions into patterns like shared axis or fade-through for coherent navigation. citeturn12search16turn12search1turn12search19  
- **Match badge**: avoid animated counters (too busy); instead animate badge fade-in 180–240ms.  
- **Tap result → detail**: use the same container transform as other card-to-detail transitions for consistency. citeturn12search5turn12search8  

**Accessibility**  
- Do not encode match as color only. Present “85% mos keladi” as text (the doc already suggests this pattern). fileciteturn0file0  
- Ensure missing-ingredient info remains readable with large text and doesn’t wrap into illegible multi-line blocks (prefer concise phrasing). citeturn3search2turn3search26  

**Visual hierarchy & color**  
- Make recipe title primary; match % secondary but salient (use size/weight and a badge).  
- For matched-ingredient highlight later, favor **soft green** as “success” but verify contrast. citeturn0search11turn0search9  

**Responsive/adaptive**  
- On small devices, keep match and missing count in a compact, 2-line meta block.  
- On large devices, widen cards but keep one column to preserve thumb-friendly tap targets.

**Exemplary apps to study (ingredient-to-results pattern)**

| App | Why it’s relevant to ingredient results ranking | Primary source |
|---|---|---|
| SuperCook | “Recipes you can make right now” framing; ingredient-to-results is its core model | citeturn9search0turn9search2 |
| SideChef | Ingredient search → structured results and guided cooking pathways | citeturn5search14turn5search2 |
| Samsung Food | Large library organization and result presentation patterns | citeturn7search2turn7search14 |

**Three AI prompts**  
1) “Design MBP Ingredient Results screen. Layout: top app bar with back + title; optional chip summary row (selected ingredients, read-only) + ‘Edit’ text button. Main content: ranked list of result cards. Card: recipe title, match percentage badge (‘85% mos keladi’), missing ingredient count (‘2 ta yetishmaydi’). States: Results found, No results (friendly message + CTA ‘Boshqa masalliqlar qo‘shib ko‘ring’). Motion: selection→results shared-axis 360ms; list fade-in 240ms; card→detail container transform 380ms. Accessibility: do not rely on color only; announce snackbar messages; respect reduced motion.”

2) “High fidelity mobile UI screenshot, ingredient-based recipe results list, warm minimal Uzbek styling, match percentage badges, missing ingredients counts, clean typography, bottom nav. Uzbek Latin text only.”

3) “Create Figma auto-layout components: MatchBadge (0–100%), ResultCard, SelectedIngredientsSummary. Provide interaction states: pressed, loading (skeleton), empty. Include animation notes and easing.”

---

### Recipe Detail screen (kitchen-friendly cooking view)

**Best-practice UI patterns and layout variants**  
The doc defines: image, title, subtle halal badge, info row (times/difficulty/servings), ingredients list, numbered step-by-step instructions, and a heart favorite action; plus a special state when opened from Ingredient Results (matched ingredients highlighted). fileciteturn0file0  
Recommended variants:
- **Variant A (default scroll)**: One scroll view with clearly separated blocks; Apple’s scroll-view guidance frames scrolling as the natural way to view content larger than screen bounds. citeturn12search10  
- **Variant B (sticky action)**: Floating heart button (FAB-like) or top-right icon; maintain 44pt/48dp hit area. citeturn1search11turn3search3  
- **Variant C (kitchen emphasis without new features)**: In Steps, allow each step to expand/collapse (accordion) for easier reading, using gentle motion (220–320ms). Keep it optional to avoid complexity.

**Microinteractions and section/page animations**  
- **Card → detail transition**: container transform 280–420ms; purpose: continuity and “I opened *this* recipe.” citeturn12search5turn12search16  
- **Favorite heart toggle**:  
  - Trigger: tap heart  
  - Duration: 150–200ms (scale + fill swap), ease-out  
  - Purpose: confirmation and delight without distraction  
  - Follow with snackbar “Saved” + optional Undo (3–5s). Snackbars are intended for short process updates at the bottom. citeturn10search17turn10search0turn10search4  
- **Matched ingredient highlight** (when arriving from Ingredient Results):  
  - Trigger: screen appears  
  - Animation: matched ingredient rows fade to success-tinted background 180–240ms  
  - Purpose: instant comprehension of “what I already have,” but ensure contrast and keep text fully readable. citeturn0search11turn0search9  

**Accessibility**  
- The cooking context benefits from: bigger text, high contrast, and large tap targets; follow 44pt/48dp guidance. citeturn1search11turn3search3turn0search11  
- Avoid motion overload; honor reduced motion by swapping transforms for fades. Material transitions call out following reduced-animation settings. citeturn3search21turn3search4  
- Ensure “Halal” badge remains readable but visually quiet; do not use color alone to signal halal. citeturn0search11  

**Visual hierarchy & typography**  
- Use strong typographic hierarchy: title as anchor; then info row; then ingredients and steps. Material typography guidance emphasizes hierarchy via type scale roles. citeturn11search3turn11search17  
- Steps: use comfortable line height and spacing, because users will glance repeatedly while cooking. fileciteturn0file0  

**Responsive/adaptive**  
- On large phones, increase whitespace and keep line length controlled (avoid very long step lines).  
- Support dynamic text sizes; ensure favorite control doesn’t overlap the title at large sizes. citeturn3search2turn3search26  

**Exemplary apps to study (recipe detail / guided cooking)**

| App | Why it’s relevant to detail / cooking mode patterns | Primary source |
|---|---|---|
| Kitchen Stories | Explicit “cook step by step” positioning; strong instructional layout | citeturn5search1turn5search9 |
| SideChef | Step-by-step cooking plus supportive guidance (timers etc; MBP can selectively borrow layout clarity) | citeturn5search2turn5search14 |
| entity["company","Tasty","recipe and cooking video brand"] | “Step-by-step cooking mode” framing and strong media hierarchy | citeturn5search3turn5search15 |

**Three AI prompts**  
1) “Design MBP Recipe Detail screen (Uzbek Latin). Structure: hero image (16:9), title (2 lines), small halal badge, info row (prep time, cook time, difficulty, servings), Ingredients list with amounts, numbered Steps list. Add floating heart button (save/remove) with pressed + toggled states. Include two variants: Normal, Opened from Ingredient Results (matched ingredients highlighted with soft green background + icon). Motion: entry container transform 400ms; favorite toggle 180ms with light haptic; snackbar confirmation 220ms in/out. Accessibility: contrast ≥4.5:1 for text, large touch targets, reduced-motion fallback = fade-only.”

2) “High fidelity mobile UI screenshot, recipe detail page, warm Uzbek kitchen design, large readable typography, step-by-step instructions, ingredient list, subtle halal badge, floating heart button, Uzbek Latin text only, modern minimal aesthetic.”

3) “Generate Figma components: InfoRowItem, IngredientRow (default/matched), StepRow (collapsed/expanded), FavoriteFAB (default/active/pressed), Snackbar (saved/removed). Include auto-layout specs, spacing tokens, and animation duration tokens.”

---

### Favorites screen (saved recipes list)

**Best-practice UI patterns and layout variants**  
The doc specifies a simple list of saved recipe cards, with an empty state (“Hali sevimlilar yo‘q”) and local-only storage. fileciteturn0file0  
Recommended variants:
- **Variant A (default)**: vertical list of the same recipe cards used elsewhere (consistency reduces cognitive load).  
- **Variant B**: add lightweight grouping (e.g., “Most recent”) only if it can be derived locally without new data entry.

**Microinteractions and animations**  
- **Remove from favorites**:  
  - Trigger: tap heart on card or in detail screen  
  - Animation: card collapses 180–240ms + fade, ease-in  
  - Follow: snackbar “Removed” with Undo  
  - Purpose: prevent accidental loss and keep flow smooth. Snackbars are designed for brief updates and can allow actions. citeturn10search17turn10search0turn10search4  
- **Empty state transition**: when last item removed, crossfade list → empty state 220–320ms. Purpose: clarity of system state. citeturn2search2  

**Accessibility**  
- A saved list is often revisited; ensure the empty state communicates status and provides a pathway (e.g., CTA to Home or Ingredient tab), consistent with empty-state guidance. citeturn2search2turn2search14  
- Maintain 44pt/48dp hit targets for hearts and cards. citeturn1search11turn3search3  

**Visual hierarchy & color**  
- Visually distinguish saved state (filled heart icon + subtle accent) but keep it accessible (contrast). citeturn0search11turn0search9  

**Responsive/adaptive**  
- Keep card density moderate; cooking context favors readability over maximum density. fileciteturn0file0  

**Exemplary apps to study (saved content patterns)**

| App | Why it’s relevant to Favorites patterns | Primary source |
|---|---|---|
| Cookpad | Saving favorites / personal recipe organization expectations | citeturn5search0 |
| entity["company","Paprika Recipe Manager","recipe organizer app"] | Strong saved-collection mental model (organize, revisit), useful for list clarity | citeturn7search0turn7search8 |
| NYT Cooking | “Recipe box” style saved workflows (save/search/return) | citeturn6search2turn6search10 |

**Three AI prompts**  
1) “Design MBP Favorites screen (Uzbek Latin). Layout: top title ‘Sevimlilar’; list of recipe cards (same component as Home/Search). Provide states: Has favorites, Empty favorites (friendly illustration + CTA to ‘Nima pishirsam?’ tab). Interactions: tap card → detail; tap heart → remove with snackbar Undo. Motion: card removal collapse 220ms; empty-state crossfade 260ms; snackbar 200ms. Accessibility: large targets, clear focus order, text contrast 4.5:1.”

2) “Mobile UI mockup, favorites list of recipes, warm minimal Uzbek style, terracotta accent hearts, clean list layout, Uzbek Latin text only, bottom nav visible.”

3) “Generate Figma library: FavoritesList (with empty state), FavoriteCard (default/pressed), EmptyState (illustration/text/button), Snackbar (undo). Add animation tokens and state specs.”

---

## Cross-cutting screens and states MBP must not under-design

Even though MBP has only six screens, it still needs strong **state design** because MVP boundaries remove many “escape hatches” (accounts, cloud, social). The most important universal states:

- **Empty database (Home)**: Friendly explanation + clear next action (e.g., go to Ingredient tab). Empty state guidance highlights using these moments to communicate status and guide users. citeturn2search2turn2search14  
- **No results (Search / Ingredient Results)**: Suggest alternate input, show examples (Uzbek Latin spelling), and keep tone supportive. fileciteturn0file0  
- **Loading / parsing local dataset**: Show progress indicators so the UI doesn’t look frozen. citeturn2search3turn2search6  
- **Reduced motion**: Provide fade-only alternatives; Material transitions explicitly reference honoring reduced animation settings. citeturn3search21turn3search4  
- **Touch targets & readability**: Target sizes (44pt/48dp) and contrast (4.5:1) are the core, non-negotiable baseline. citeturn1search11turn3search3turn0search11  

Finally, MBP’s UI copy language policy (Uzbek Latin only) should be enforced through design QA (no lorem ipsum, no English labels in the final UI). fileciteturn0file0