# 1️⃣ Global UI System

*   **Color Palette:** Warm earthy tones with cultural accents. For example, use a soft cream/off-white background (e.g. #FDF5E6), a terracotta/orange primary (e.g. #E07A5F) and a warm saffron yellow (e.g. #F2CC8F) as accent. Introduce a soft green/teal (#42A67F) or turquoise (#40E0D0) for highlights, reflecting Uzbek ikat fabrics[\[1\]](https://designdestinations.org/2024/06/color-and-patterns-and-design-in-uzbekistan/#:~:text=,bright%20colors%20and%20bold%20patterns). For text and icons, use high-contrast dark gray (#333333) and mid-gray (#666666). Ensure all color pairs meet WCAG AA contrast (≥4.5:1 for normal text, 3:1 for large text)[\[2\]](https://webaim.org/articles/contrast/#:~:text=,brand%20name%20has%20no%20contrast). Reserve bright red or orange (#E63946 / #FF9500) only for “Danger” or alerts, and green (#4CAF50) for success states (e.g. ingredient available). A small “Halal” badge should use a subtle accent (outline or soft green) so it’s present but not obtrusive.
*   **Typography:** Use a large, legible system font (SF Pro Text on iOS, Roboto on Android) with generous sizes for kitchen readability. For example: Body text 17 pt, secondary text 15 pt, captions 13 pt, in regular weight[\[3\]](https://www.learnui.design/blog/ios-font-size-guidelines.html#:~:text=Paragraph%20text%2C%20Links%2017pt%20Secondary,between%20secondary%20and%20tertiary%20text). Page titles/headings can be 24–34 pt (bold or medium weight). A sample scale: H1 ~34 pt, H2 ~24 pt, H3 ~20 pt, Body ~17 pt, Caption ~14 pt. Never go below ~12 pt for labels. Ensure line-height ~1.4–1.6× font size for readability. Hierarchy: use bolder weights or color accent on headings and primary actions.
*   **Spacing System:** Follow an 8‑point grid[\[4\]](https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c#:~:text=commonly%20used,different%20screen%20sizes%20and%20resolutions). Use multiples of 8 dp for margins/padding (e.g. 8, 16, 24). For instance, screen-edge padding should be 16 dp; small gaps 8 dp; section gaps 24 dp. This aligns elements cleanly on a baseline grid[\[4\]](https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c#:~:text=commonly%20used,different%20screen%20sizes%20and%20resolutions). For example, place 16 dp margin between list items and 8 dp inside cards/buttons[\[5\]](https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c#:~:text=,easily%20tappable%20on%20mobile%20devices). Use 16–24 dp between major sections (as in cards vs. headers)[\[6\]](https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c#:~:text=style%20and%20screen%20size.%20,a%20clean%20and%20uncluttered%20appearance). This generous whitespace yields a clean, uncluttered layout.
*   **Border Radius:** Use moderately rounded corners for a friendly feel. For example, 8 dp radius on cards and buttons. Cards or modal containers: 8–12 dp corners. Buttons/chips: 16 dp (pill shape) for primary, and 8 dp for smaller buttons. These are in line with Material Design’s corner scale (default 4 dp, but 8 dp gives a softer, warm look)[\[7\]](https://m1.material.io/components/bottom-navigation.html#:~:text=Style%20each%20action%20according%20to,the%20following%20conditions).
*   **Shadows/Elevation:** Apply subtle shadows to add depth. For instance, cards and floating elements use an elevation ~2–4 dp (very soft shadow), buttons and footers maybe 1–2 dp. Avoid heavy or fuzzy shadows; aim for clarity. (This mimics iOS light, crisp shadows.) Reserve slightly higher elevation (e.g. 8 dp) for floating buttons or modals if needed.
*   **Iconography:** Use simple, consistent glyphs (SF Symbols or Material Icons). Standard size ~24 dp for action icons[\[8\]](https://m1.material.io/components/bottom-navigation.html#:~:text=,Icon%3A%2024%20x%2024dp). Use line-weight strokes with single-color fills (filled style only when “active” or toggled). For example, tab icons 24×24 dp, heart icon 24×24 dp, with labels in 10–12 pt (Material’s guidance: when ≥4 tabs, only the active tab shows a label[\[7\]](https://m1.material.io/components/bottom-navigation.html#:~:text=Style%20each%20action%20according%20to,the%20following%20conditions)). Keep icon style uniform (all outline or all filled where appropriate).
*   **Card Style:** Recipe cards have a white/light background with 8 dp corner radius and subtle shadow. Inside each card: an image (aspect ~4:3) on top, and below it the recipe name (body 16–17 pt, weight semi-bold) plus meta info. Use a small badge or pill (8 pt radius) to show difficulty (“Oson/O’rta/Qiyin”) or cooking time, in a muted accent color (e.g. orange for “Qiyin”). Cards should have 8–12 dp padding inside text areas, and 8 dp margin between cards in a row. Tapping a card triggers a slight scale-down (≈0.96×) with fast ease-out (≈100 ms) as feedback[\[9\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=My%20practical%20decision%20is%20to,longer%20because%20an%20app%20or).
*   **Button Hierarchy:**
*   **Primary buttons:** Bold solid fill (terracotta/orange #E07A5F), with white text. E.g. “Topish” on ingredient screen. Minimum height ~48 dp, corner radius 24 dp (pill). Label ~17 pt medium. Pressing causes a brief scale or opacity change (≈100 ms ease-out) and light haptic for feedback.
*   **Secondary buttons/ghosts:** Outline style or light fill. For example, a clear “Cancel” or chip “x” uses a thin border (2 dp) in primary color, text in primary.
*   **Icon buttons:** Tappable icons (search, favorites). At least 44×44 dp hit area[\[10\]](https://www.nngroup.com/articles/touch-target-size/#:~:text=Summary%3A%C2%A0%20Interactive%20elements%20must%20be,finger%20errors). Use ripple or opacity tap feedback.
*   **Disabled state:** Gray backgrounds (e.g. #CCCCCC) with gray text for disabled buttons, to meet contrast guidelines.
*   **Bottom Navigation:** A fixed tab bar (height ~56 dp) with four tabs (Home, Search, Ingredient, Favorites). Follow Material conventions: use 24 dp icons with text labels. With 4 tabs, display only the active tab’s label (others show icon-only)[\[7\]](https://m1.material.io/components/bottom-navigation.html#:~:text=Style%20each%20action%20according%20to,the%20following%20conditions). Center the “Nima pishirsam?” tab and highlight it (e.g. larger icon or accent color) to emphasize it as the core feature. Use primary color tint on the active icon+label[\[7\]](https://m1.material.io/components/bottom-navigation.html#:~:text=Style%20each%20action%20according%20to,the%20following%20conditions). Maintain safe-area margin at bottom. Icons should have ample spacing (min 80–100 dp each) to allow easy thumb reach in the “green zone”[\[11\]](https://heyflow.com/blog/mastering-the-thumb-zone/#:~:text=1,the%20Bottom). Avoid scrollable tabs (per Material “Don’t” guidance)[\[12\]](https://m1.material.io/components/bottom-navigation.html#:~:text=Use%20up%20to%20five%20top,in%20a%20bottom%20navigation%20bar).
*   **Typography & Readability:** Use larger text for readability in the kitchen. Body paragraphs and steps should be at least 16–17 pt with line spacing 1.4x. Headings and buttons should use semi-bold weights for contrast. Always meet minimum text contrast (4.5:1 normal)[\[2\]](https://webaim.org/articles/contrast/#:~:text=,brand%20name%20has%20no%20contrast).
*   **Gestures:** Use standard platform gestures. Support iOS-style swipe-from-left-edge for “Back” on detail screens. Use pull-to-refresh pattern with a skeleton or spinner on the Home feed if data may update. All other navigation is via taps; avoid hidden gestures for core features.
*   **Accessibility:** Ensure all tap targets ≥44×44 pt[\[10\]](https://www.nngroup.com/articles/touch-target-size/#:~:text=Summary%3A%C2%A0%20Interactive%20elements%20must%20be,finger%20errors). Use descriptive labels for icons (e.g. VoiceOver reads “Qidirish” for the search icon). Provide alt text for images (recipe name or brief description). Follow WCAG contrast for text [\[2\]](https://webaim.org/articles/contrast/#:~:text=,brand%20name%20has%20no%20contrast). Support dynamic type scaling by using relative font units. Favor one-handed layouts: place primary actions in the bottom “green zone” (e.g. “Topish” button centered at bottom)[\[11\]](https://heyflow.com/blog/mastering-the-thumb-zone/#:~:text=1,the%20Bottom). Use spacing to prevent mis-taps[\[13\]](https://heyflow.com/blog/mastering-the-thumb-zone/#:~:text=2.%20Use%20Large%2C%20Tap,Options).

# 2️⃣ Splash Screen

*   **Layout:** Fullscreen solid background (cream or brand accent) with app logo centered. Optionally a tagline below. Keep it minimal – logo or simple illustration only.
*   **Branding Animation:** A subtle, fast animation (e.g. logo fade-in/out or scale from 0% to 100% within ~1.5s). For example, the logo could gently “pop” into place (scale from 0.8× to 1×) with an ease-out curve. Avoid complex motion – this is just a quick branded flourish.
*   **Timing:** Total duration ≈2–3 seconds[\[14\]](https://medium.com/design-bootcamp/ux-fundamentals-understanding-splash-screens-in-mobile-design-b34e46e7fe18#:~:text=The%203). Per UX best practice, make it quick (around 2s) to avoid frustration[\[14\]](https://medium.com/design-bootcamp/ux-fundamentals-understanding-splash-screens-in-mobile-design-b34e46e7fe18#:~:text=The%203). Do _not_ require user interaction.
*   **Transition:** After ~2s (or once loading is done), cross-dissolve or slide-up into the Home or Onboarding screen. A fast fade (≈200 ms) or an ease-out slide covers the handoff.
*   **Loading States:** If initial data must load, overlay a subtle progress indicator or looping shimmer under the logo (e.g. a pulsing dot) to show activity. Use a skeleton-like placeholder if showing complex content (see animations section). Keep any animation lively but not distracting.

# 3️⃣ Onboarding (Max 3 Screens)

*   **Structure:** A horizontal swipeable “card” deck of up to 3 pages. Each page covers one key idea: (1) Welcome/branding, (2) “Nima pishirsam?” core feature, (3) Save Favorites & cook easily.
*   **Design:** Use warm, clean illustrations (line-art or flat color) depicting Uzbek cooking/family. Each page has an image taking ~40–50% screen height, a short title (large text) and brief subtitle/text. Text in Uzbek Latin. Use a consistent illustration style.
*   **Navigation:** Include pagination dots or a progress bar at bottom. Allow swipe gestures. Provide a “Skip” text link (top-right) to exit onboarding any time.
*   **Animation:** Swipe transitions are horizontal slides (300ms ease-out) between cards. On page load, fade in the image/text (≈250ms).
*   **Interaction:** No interactive steps – keep it purely informational. Avoid requiring taps. If using buttons (Next/Done), make them large and bottom-centered for thumb reach[\[11\]](https://heyflow.com/blog/mastering-the-thumb-zone/#:~:text=1,the%20Bottom).
*   **Empty State:** Not applicable (onboarding should always show the 1st page on fresh install).
*   **Best Practices:** Per Nielsen, keep onboarding brief and optional[\[15\]](https://www.nngroup.com/articles/mobile-app-onboarding/#:~:text=Instructional%20onboarding%20comes%20in%20many,onboarding%20styles%20in%20mobile%20applications). Do _not_ overload with instructions – just highlight the app’s value. E.g. “Nima pishirsam? – Retseptni toping!” plus illustration of ingredients, etc. Offer user the option to skip the flow.

# 4️⃣ Home Screen (Categorized Feed)

*   **Layout:** Top app bar (56 dp) with app name/logo on left and a search icon (24 dp) on right, each padded 16 dp from edges. Below, a vertical scroll view of sections. Each section has a header (category title) and a horizontal carousel of recipe cards.
*   **Categories:** Use headings like “Asosiy taomlar”, “Sho’rvalar”, etc. Header text ~20 pt semibold, padded 16 dp from left/top.
*   **Recipe Cards:** Each card is ~160×200 dp (adjust to screen width), with an image (3:2 ratio). Below the image, show recipe name (16 pt), cooking time (icon + “30 min”), and a difficulty pill (“Oson/O’rta/Qiyin”) in a small badge (e.g. orange #E07470 text on pale bg).
*   **Spacing:** Left/right padding 16 dp. Between category sections ~24 dp vertical gap. Between card items ~8 dp horizontal. Cards have 8 dp corner radius and a light drop shadow.
*   **Scroll Behavior:** Vertical scroll carries through all categories. Within each category, horizontal swipe scrolls the cards. Use native scroll deceleration. No paginated snap – free scrolling is fine.
*   **Header Behavior:** The top app bar remains fixed (pinned). Optionally implement a “scroll collapse” where the logo/text shrinks slightly on downward scroll, but not necessary.
*   **Tap Feedback:** Tapping a card should scale down (≈0.96×) and brighten slightly for ~100 ms[\[9\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=My%20practical%20decision%20is%20to,longer%20because%20an%20app%20or). Then navigate to Recipe Detail. The search icon tap opens Search screen.
*   **Empty State:** If no recipes exist, show a friendly full-screen message (e.g. “Hali retseptlar mavjud emas” with a simple cooking icon). Encourage user action like “Masalliqlar qo‘shib ko‘ring”. The message text ~18 pt, centered, with generous margin.
*   **Animation:** Category title can fade in from left when entering viewport (150 ms). Cards can fade/slide in from right as user scrolls. Transitions all use ease-out, ~200 ms, to feel smooth.

# 5️⃣ Search Screen (By Name)

*   **Layout:** A pinned top search bar (full-width) 56 dp high, with a back arrow (if needed) or “X” clear icon on left and search icon on right. Center a text field (“Retsept nomini yozing…” placeholder in gray).
*   **Behavior:** On focus, open the keyboard. As user types, show a dropdown list of live-matched recipes. Immediately filter the local recipe list on each keystroke (instant results, per Mealime’s praised UX[\[16\]](https://medium.com/@rileydean13/wireframing-a-meal-planning-journey-2080910bb683#:~:text=following%20other%20specific%20diets,what%20to%20do%20with%20them)). No need for a submit button – searching is live.
*   **Recent/Suggestions:** When input is empty, optionally show “Recent searches” or “Famous recipes” as tappable chips or list items (e.g. “Palov”, “Moshxo‘rda”, etc.). These can speed access.
*   **Results List:** Use the same card style as Home (image + name/time/difficulty). Stack vertically. Each result card has 16 dp vertical padding. Tapping a result goes to Recipe Detail.
*   **Spacing:** Input field has 16 dp padding on left/right. Suggestion chips have 8–12 dp margin between. Results list items 16 dp apart.
*   **States:**
*   _Empty input:_ Show placeholder text. Possibly gray “no query”.
*   _Typing:_ Show filtered results live.
*   _No matches:_ Show “Hech narsa topilmadi” in 16–18 pt, centered, with an icon. Offer to clear or try different text.
*   **Interactions:** “X” icon clears text (fade out text 150 ms). Back button pops screen. Pressing a result card uses the same tap animation as Home.
*   **Keyboard:** Auto-show Latin Uzbek keyboard, with no auto-correct for Uzbek names. Ensure “Search” key is disabled/handled (since search is live).
*   **Voice/AI:** None (per spec).
*   **Animation:** The list can fade in new results (100–150 ms ease-out). No complex transitions.

# 6️⃣ Ingredient Selection (“Nima pishirsam?”)

*   **Layout:** Title text at top (“Nima pishirsam?” in large bold, ~24 pt), centered. Below, an input field (full width minus 32 dp padding) for typing ingredients. Under that, a wrap of selected ingredient “chips”. At bottom, a primary button labeled “Topish” (Find) centered or full-width with bottom margin.
*   **Input Field:** Rounded rectangle (height ~48 dp, radius 24 dp), light gray background. Inside, “+ Masalliq qo‘shish” placeholder. On typing, show autocomplete dropdown with matching ingredient suggestions (use a white 1px divider between suggestions).
*   **Chips:** Each selected ingredient appears as a chip (pill with 16 dp horizontal padding, 8 dp vertical, radius 16). Background in a gentle accent (e.g. #E7F4E4) with ingredient name text, plus an “x” icon on right to remove. Chips have 4 dp margin between each. Use Material Input chips style.
*   **Button:** “Topish” is disabled (gray) until ≥1 ingredient selected. Once enabled, color fills primary (terracotta) with white text 17 pt. Height ~48 dp.
*   **Spacing:** 16 dp margin around screen. 8 dp between chips, 16 dp between input and chips. 24 dp between chips area and “Topish” button.
*   **States:**
*   _Empty:_ No chips shown, “Topish” disabled.
*   _Typing:_ Dropdown with suggestions; each suggestion item ~40 dp high, text ~16 pt.
*   _Max:_ If limiting to e.g. 15 ingredients, show a subtle message if reached.
*   **Interactions:**
*   Typing yields suggestions instantly (autocomplete).
*   Selecting a suggestion adds a chip (chip can animate in with a quick fade and scale, ~100 ms).
*   Tapping the “x” on a chip removes it (chip shrinks away ~100 ms).
*   Tapping “Topish” (when enabled) presses with brief scale (ease-out 150 ms) and navigates to results, carrying the list of ingredients.
*   Tapping back returns to Home.
*   **Animation:** Chips and suggestions can fade/slide from top with ease. Button enabling/disabling animates (fade or color transition in ~150 ms). Use haptic feedback on “Topish” tap.

# 7️⃣ Ingredient Results

*   **Layout:** Title or back button at top. Below, a vertical list of result cards (no categories). Each card includes: recipe image, name, plus match info.
*   **Result Card:** Like Home’s cards but with extra info overlay or footer. Show “NN% mos keladi” (match %) in a highlighted text (e.g. green #4CAF50) next to recipe name. Also show “X ta yetishmaydi” (missing count) in smaller gray text. Optionally show a progress bar or badge for match %.
*   **Sorting:** Always sorted descending by match%. Highest match first (like SuperCook does)[\[17\]](https://www.recipeone.app/blog/best-cooking-apps-for-android#:~:text=SuperCook%20is%20an%20ingredient,you%20save%20your%20pantry%20for).
*   **Spacing:** Same card size as Home. 16 dp vertical space between cards. 16 dp padding in card.
*   **No Results State:** If no matches, display “Mos retsept topilmadi. Boshqa masalliqlar qo‘shib ko‘ring.” in a friendly tone, centered (~18 pt) with maybe a small illustration of an empty pantry. Include a “← Orqaga” back hint.
*   **Interactions:** Tapping a result card opens Recipe Detail. If coming from this screen, on the detail view highlight matching ingredients in green (for instance, tick marks or light green background on those ingredient lines) to indicate they are available.
*   **Animations:** As cards load, fade in sequentially (staggered 100 ms apart). The match % text could animate from 0 to value (count-up) if desired.
*   **Back Navigation:** Back returns to Ingredient Selection with chips preserved.

# 8️⃣ Recipe Detail

*   **Layout:** Scrollable vertical page. Top: Large hero image (full width, ~40% height of screen; aspect ~16:9). Below image, a white panel holds all content with slight overlap on image (a common “sticky” effect).
*   **Title row:** Recipe title (24 pt bold) on left; small halal badge (icon + “Halol”) top-right. Use subtle gray for “Halol” text.
*   **Info Row:** A horizontal row of metadata: prep time (clock icon + “15 min”), cook time (🔥 icon + “30 min”), difficulty (badge as before), servings (👪 icon + “4 porsiya”). Each item ~ 16 pt text with icon 16×16 dp. Spacing: 16 dp between items. Use divider dots “·” or light separators if needed.
*   **Ingredients Section:** Header “Masalliqlar” (~18 pt semibold). Then a vertical list of ingredients with quantities. Each line has a checkbox circle or bullet at left, ingredient name (17 pt), and amount (aligned right, 17 pt). Allow tapping the checkbox to mark it (turning the bullet into a check icon with green color). A tapped ingredient line can fade color slightly or animate a check mark (100 ms). Matched ingredients (if from filter) can start with a green background or check.
*   **Instructions Section:** Header “Tayyorlash bosqichlari” (~18 pt). Numbered steps below (1., 2., 3., …) with text ~16 pt. Each step has a circle bullet with number. Steps can be marked done: tapping a step could reveal a check icon or strikethrough text (e.g. text color fades to gray). For example, add a quick fade/strikethrough animation (150 ms) on completion.
*   **Favorite Button:** A prominent heart icon (56×56 dp) floats at bottom-right over the content, aligned with bottom safe area (16 dp from edges). Unfilled heart (outline) when not favorite; filled red (#E63946) when saved. Tapping it toggles state with a “pop” animation: scale up 1.2× then back (≈200 ms ease-out) plus light haptic.
*   **Scrolling Behavior:** The image scrolls up parallax-style as user scrolls content. The title/info panel stays in flow below. Optionally pin the recipe title bar to top after scrolling a bit. The heart button stays fixed over content (z-index).
*   **Back Navigation:** A back arrow at top-left (over the image, in white) returns to the previous screen.
*   **Micro-interactions:** Every action gives feedback. E.g., marking an ingredient shows an animated check (like Duolingo’s satisfying feedback[\[18\]](https://medium.com/@Bundu/little-touches-big-impact-the-micro-interactions-on-duolingo-d8377876f682#:~:text=Introduction)). Tapping a completed step highlights it briefly (100 ms). The favorite heart uses bounce & color change[\[19\]](https://medium.com/@Bundu/little-touches-big-impact-the-micro-interactions-on-duolingo-d8377876f682#:~:text=the%20confetti%20explosions%20are%20one,of%20them). Buttons/touches use 100–200 ms ease animations (consistent with Material motion timing[\[9\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=My%20practical%20decision%20is%20to,longer%20because%20an%20app%20or)).
*   **States:** All data should be present; no loading needed on detail (assume data passed). If needed (e.g. image loading), use a light gray placeholder block.
*   **Accessibility:** Text is large enough to read at a distance. Use adequate line spacing. Ensure the “favorite” button has a tappable area of at least 44×44 dp[\[10\]](https://www.nngroup.com/articles/touch-target-size/#:~:text=Summary%3A%C2%A0%20Interactive%20elements%20must%20be,finger%20errors).

# 9️⃣ Favorites Screen

*   **Layout:** Similar to Home but flat list (no categories). Top bar says “Sevimlilar” (20 pt bold) and a back arrow if needed. Below, a vertical scroll of saved recipe cards (same style as Home cards).
*   **Content:** If favorites exist, display them in a single-column list with 16 dp vertical spacing. Each card replicates Home’s card (image+title+info). The heart icon on each card (top-right overlay) lets users unsave.
*   **Empty State:** If none, show a cheerful illustration or icon and the message “Hali sevimlilar yo‘q” (18 pt). Below, a subtitle “Yuragingizni bosib retsept qo‘shing”. Center these. Provide a button “Bosh sahifaga o‘tish” to encourage browsing.
*   **Interactions:** Tapping a card opens Recipe Detail. Tapping the heart (either on card or in detail) removes it (animate card collapse or fade-out[\[18\]](https://medium.com/@Bundu/little-touches-big-impact-the-micro-interactions-on-duolingo-d8377876f682#:~:text=Introduction)).
*   **Sorting:** No manual sort needed. Show most recently added first. (Optionally allow long-press to reorder, but not required in MVP.)
*   **Accessibility:** Like Home, maintain spacing and large targets.

# 🔣 (Optional) Ingredient-based Filter Screen

_(Not in MVP – skip in v1. If later added:)_  
\- **Layout:** A modal or bottom sheet titled “Filtr” with a list of chip groups (e.g. dietary tags). Use multi-select chips (similar style to ingredient chips). Provide an “Apply” button at bottom (full-width).  
\- **Animation:** Slide-up sheet (250 ms) on open, down on close. Chips animate in (fade/scale 150 ms).  
\- **States:** Empty initially. Show hints like “Vegetarian, Spicy, etc.”.  
\- **Behavior:** Tapping chips toggles them (highlight in primary color). “Apply” applies filters (with 150 ms press effect[\[9\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=My%20practical%20decision%20is%20to,longer%20because%20an%20app%20or)).

# 🎬 Motion & Animation Principles

*   **Overall Feel:** Smooth, quick, and purposeful. Follow platform defaults when possible (e.g. iOS push/pop or Android slide transitions ~300 ms)[\[9\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=My%20practical%20decision%20is%20to,longer%20because%20an%20app%20or). Use easing curves (standard ease-out for intro, ease-in for exit[\[20\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=So%20don%E2%80%99t%20use%20linear%20interpolation,in%20is%20used%20for%20exit)).
*   **Card Press:** On any card, scale to ~0.95× and back over ~100–150 ms (ease-out)[\[9\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=My%20practical%20decision%20is%20to,longer%20because%20an%20app%20or).
*   **Button Press:** Use a subtle scale (0.96×) or ripple effect (~100 ms) and brief color change. For example, the “Topish” button darkens slightly on touch.
*   **Page Transitions:** Slide horizontally for navigations (Recipe Detail), vertical or fade for modals. Duration ~300 ms ease-out. For example, pushing Detail screen slides in from right (iOS default).
*   **Favorite (Heart) Animation:** Scale/bounce (~200 ms) on tap, and fill/unfill icon. Optionally play a tiny particle or ripple effect (like Duolingo’s confetti approach) for added delight[\[19\]](https://medium.com/@Bundu/little-touches-big-impact-the-micro-interactions-on-duolingo-d8377876f682#:~:text=the%20confetti%20explosions%20are%20one,of%20them). Provide haptic tap.
*   **Ingredient Check Animation:** When checking off an ingredient, animate the checkmark appearing (fade+scale 100–150 ms) and optionally fill its circle green. A small “tick” sound or haptic can reinforce it.
*   **Step Completion Animation:** Ticking a step could fade its text to gray or strike through it with a short (150 ms) animation. The number bullet can change color. Use ease-out for this toggle.
*   **Pull-to-Refresh:** If used (e.g. pull down on home), show a skeleton loader with a subtle shimmer (see below) rather than a spinner to indicate content reloading.
*   **Skeleton Loading:** For screens that load data (e.g. on cold start), use placeholder boxes and shimmering gradients[\[21\]](https://www.nngroup.com/articles/skeleton-screens/#:~:text=Note%20that%20animations%20of%20this,42%20for%20some%20users). The shimmer is a slow (800–1000 ms), left-to-right glow over gray rectangles, hinting at upcoming content (like LinkedIn or DoorDash does)[\[21\]](https://www.nngroup.com/articles/skeleton-screens/#:~:text=Note%20that%20animations%20of%20this,42%20for%20some%20users).
*   **Haptic Feedback:** Use light haptics for confirmations (favorite toggled, step complete). Follow Apple’s UIFeedbackGenerator guidelines.
*   **Transition Hierarchy:** Short feedback animations (≤150 ms) for micro-interactions; longer transitions (≈300 ms) for screen/navigation changes[\[9\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=My%20practical%20decision%20is%20to,longer%20because%20an%20app%20or). Exit transitions can be slightly faster than entry. Use standard material/ease curves to feel “physical”.

# 💎 Cultural & One-handed UX Notes

*   **Warm, Local Palette:** This design uses earthy reds, yellows and greens inspired by Uzbek textiles and architecture[\[1\]](https://designdestinations.org/2024/06/color-and-patterns-and-design-in-uzbekistan/#:~:text=,bright%20colors%20and%20bold%20patterns). Such colors evoke the Uzbek home-kitchen vibe while remaining soft and modern. For example, saffron yellow and terracotta tones reflect local ikat fabrics[\[1\]](https://designdestinations.org/2024/06/color-and-patterns-and-design-in-uzbekistan/#:~:text=,bright%20colors%20and%20bold%20patterns).
*   **Uzbek Latin Language:** All labels and text are in Uzbek (Latin script) for familiarity. Use friendly, informal Uzbek tone.
*   **Readability:** Larger type and clear contrast cater to users (housewives, students) reading at arm’s length or with moisture on their fingers. Generous spacing also prevents accidental taps.
*   **Thumb-Friendly Layout:** We place primary actions (e.g. “Topish” button, bottom nav center) within the natural thumb zone[\[11\]](https://heyflow.com/blog/mastering-the-thumb-zone/#:~:text=1,the%20Bottom). Secondary actions (like search or back) are near edges but still reachable. This accommodates one-handed cooking use.
*   **Cultural Trust:** The UI subtly reassures users (e.g. a “Halol” badge) but keeps it unobtrusive since trust is assumed. The overall style is minimal and functional — aligning with modern Uzbek preferences for clean design.

**Sources:** Design decisions reference Material Design and Apple HIG guidelines[\[22\]](https://m1.material.io/components/bottom-navigation.html#:~:text=Bottom%20navigation%20bars%20make%20it,views%20in%20a%20single%20tap)[\[3\]](https://www.learnui.design/blog/ios-font-size-guidelines.html#:~:text=Paragraph%20text%2C%20Links%2017pt%20Secondary,between%20secondary%20and%20tertiary%20text), UX best practices[\[4\]](https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c#:~:text=commonly%20used,different%20screen%20sizes%20and%20resolutions)[\[10\]](https://www.nngroup.com/articles/touch-target-size/#:~:text=Summary%3A%C2%A0%20Interactive%20elements%20must%20be,finger%20errors), recipe app analyses[\[23\]](https://medium.com/@sander.belaen/tasty-foodie-app-ui-ux-case-study-658e26cc4e25#:~:text=Discover)[\[16\]](https://medium.com/@rileydean13/wireframing-a-meal-planning-journey-2080910bb683#:~:text=following%20other%20specific%20diets,what%20to%20do%20with%20them)[\[17\]](https://www.recipeone.app/blog/best-cooking-apps-for-android#:~:text=SuperCook%20is%20an%20ingredient,you%20save%20your%20pantry%20for), and UX research on animations and mobile use[\[18\]](https://medium.com/@Bundu/little-touches-big-impact-the-micro-interactions-on-duolingo-d8377876f682#:~:text=Introduction)[\[9\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=My%20practical%20decision%20is%20to,longer%20because%20an%20app%20or)[\[21\]](https://www.nngroup.com/articles/skeleton-screens/#:~:text=Note%20that%20animations%20of%20this,42%20for%20some%20users). These ensure the app feels intuitive, responsive and culturally resonant.

[\[1\]](https://designdestinations.org/2024/06/color-and-patterns-and-design-in-uzbekistan/#:~:text=,bright%20colors%20and%20bold%20patterns) Color and Patterns and Design in Uzbekistan | DesignDestinations

[https://designdestinations.org/2024/06/color-and-patterns-and-design-in-uzbekistan/](https://designdestinations.org/2024/06/color-and-patterns-and-design-in-uzbekistan/)

[\[2\]](https://webaim.org/articles/contrast/#:~:text=,brand%20name%20has%20no%20contrast) WebAIM: Contrast and Color Accessibility - Understanding WCAG 2 Contrast and Color Requirements

[https://webaim.org/articles/contrast/](https://webaim.org/articles/contrast/)

[\[3\]](https://www.learnui.design/blog/ios-font-size-guidelines.html#:~:text=Paragraph%20text%2C%20Links%2017pt%20Secondary,between%20secondary%20and%20tertiary%20text) iPhone App Font Size & Typography Guidelines (iOS 17 update)

[https://www.learnui.design/blog/ios-font-size-guidelines.html](https://www.learnui.design/blog/ios-font-size-guidelines.html)

[\[4\]](https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c#:~:text=commonly%20used,different%20screen%20sizes%20and%20resolutions) [\[5\]](https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c#:~:text=,easily%20tappable%20on%20mobile%20devices) [\[6\]](https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c#:~:text=style%20and%20screen%20size.%20,a%20clean%20and%20uncluttered%20appearance) The Importance of Spacing in UX/UI Design for Websites and Mobile Apps | by Qamarjafari | Medium

[https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c](https://medium.com/@qamarjafari1717/the-importance-of-spacing-in-ux-ui-design-for-websites-and-mobile-apps-c0f2f3a9cc6c)

[\[7\]](https://m1.material.io/components/bottom-navigation.html#:~:text=Style%20each%20action%20according%20to,the%20following%20conditions) [\[8\]](https://m1.material.io/components/bottom-navigation.html#:~:text=,Icon%3A%2024%20x%2024dp) [\[12\]](https://m1.material.io/components/bottom-navigation.html#:~:text=Use%20up%20to%20five%20top,in%20a%20bottom%20navigation%20bar) [\[22\]](https://m1.material.io/components/bottom-navigation.html#:~:text=Bottom%20navigation%20bars%20make%20it,views%20in%20a%20single%20tap) Bottom navigation - Components - Material Design

[https://m1.material.io/components/bottom-navigation.html](https://m1.material.io/components/bottom-navigation.html)

[\[9\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=My%20practical%20decision%20is%20to,longer%20because%20an%20app%20or) [\[20\]](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9#:~:text=So%20don%E2%80%99t%20use%20linear%20interpolation,in%20is%20used%20for%20exit) UI animation rules. One of my friends told me that he… | by Alena Sarokina | Bootcamp | Medium

[https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9](https://medium.com/design-bootcamp/ui-animation-rules-b38b6102a4e9)

[\[10\]](https://www.nngroup.com/articles/touch-target-size/#:~:text=Summary%3A%C2%A0%20Interactive%20elements%20must%20be,finger%20errors) Touch Targets on Touchscreens - NN/G

[https://www.nngroup.com/articles/touch-target-size/](https://www.nngroup.com/articles/touch-target-size/)

[\[11\]](https://heyflow.com/blog/mastering-the-thumb-zone/#:~:text=1,the%20Bottom) [\[13\]](https://heyflow.com/blog/mastering-the-thumb-zone/#:~:text=2.%20Use%20Large%2C%20Tap,Options) Mastering the Thumb Zone: How Mobile-First Design Can Unlock More Conversions | Heyflow

[https://heyflow.com/blog/mastering-the-thumb-zone/](https://heyflow.com/blog/mastering-the-thumb-zone/)

[\[14\]](https://medium.com/design-bootcamp/ux-fundamentals-understanding-splash-screens-in-mobile-design-b34e46e7fe18#:~:text=The%203) UX Fundamentals: Understanding Splash Screens in Mobile design | by Vaibhav Agrawal | Bootcamp | Medium

[https://medium.com/design-bootcamp/ux-fundamentals-understanding-splash-screens-in-mobile-design-b34e46e7fe18](https://medium.com/design-bootcamp/ux-fundamentals-understanding-splash-screens-in-mobile-design-b34e46e7fe18)

[\[15\]](https://www.nngroup.com/articles/mobile-app-onboarding/#:~:text=Instructional%20onboarding%20comes%20in%20many,onboarding%20styles%20in%20mobile%20applications) Mobile-App Onboarding: An Analysis of Components and Techniques - NN/G

[https://www.nngroup.com/articles/mobile-app-onboarding/](https://www.nngroup.com/articles/mobile-app-onboarding/)

[\[16\]](https://medium.com/@rileydean13/wireframing-a-meal-planning-journey-2080910bb683#:~:text=following%20other%20specific%20diets,what%20to%20do%20with%20them) Wireframing a Meal Planning Journey | by Riley Dean | Medium

[https://medium.com/@rileydean13/wireframing-a-meal-planning-journey-2080910bb683](https://medium.com/@rileydean13/wireframing-a-meal-planning-journey-2080910bb683)

[\[17\]](https://www.recipeone.app/blog/best-cooking-apps-for-android#:~:text=SuperCook%20is%20an%20ingredient,you%20save%20your%20pantry%20for) Top 12 Best Cooking Apps for Android in 2026

[https://www.recipeone.app/blog/best-cooking-apps-for-android](https://www.recipeone.app/blog/best-cooking-apps-for-android)

[\[18\]](https://medium.com/@Bundu/little-touches-big-impact-the-micro-interactions-on-duolingo-d8377876f682#:~:text=Introduction) [\[19\]](https://medium.com/@Bundu/little-touches-big-impact-the-micro-interactions-on-duolingo-d8377876f682#:~:text=the%20confetti%20explosions%20are%20one,of%20them) UX Design UI Design Duolingo Micro-Interactions Figma | Medium

[https://medium.com/@Bundu/little-touches-big-impact-the-micro-interactions-on-duolingo-d8377876f682](https://medium.com/@Bundu/little-touches-big-impact-the-micro-interactions-on-duolingo-d8377876f682)

[\[21\]](https://www.nngroup.com/articles/skeleton-screens/#:~:text=Note%20that%20animations%20of%20this,42%20for%20some%20users) Skeleton Screens 101 - NN/G

[https://www.nngroup.com/articles/skeleton-screens/](https://www.nngroup.com/articles/skeleton-screens/)

[\[23\]](https://medium.com/@sander.belaen/tasty-foodie-app-ui-ux-case-study-658e26cc4e25#:~:text=Discover) Tasty — Foodie App — UI/UX Case Study | by Sander Belaen | Medium

[https://medium.com/@sander.belaen/tasty-foodie-app-ui-ux-case-study-658e26cc4e25](https://medium.com/@sander.belaen/tasty-foodie-app-ui-ux-case-study-658e26cc4e25)