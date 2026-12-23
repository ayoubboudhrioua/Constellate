# Constellate — design brief (UI/UX)

Source of truth: the « Objectif 4 · Design et navigation » deck (not kept in the repo), direction
**« A + C · retenue »** (slide 4). This brief replaces the first « cyanotype + clay » brief (2 Dec 2026).

## The idea in one line

**Your courses become a sky.** A course is a sun (star), a concept is a glossy little planet turning around it,
a relation is a dashed line between planets. The planet's *finish* tells its state: shiny when stable, cracked when
fragile, dry and faded when it is due. Everything is calm, round and friendly; the yellow « Soleil » button is
always the one thing to press next.

The visuals serve learning: the Galaxie must make "what should I review?" more obvious, never harder.
Every map has an equivalent list (Liste, Cours, Bibliothèque).

## Design tokens (`lib/core/theme/tokens.dart` + `palette.dart`; never hardcode hex in widgets)

### Brand (slide 5)

| token | hex | use |
|---|---|---|
| bleuNuit | #0B3E8E | Plan background (middle of the gradient) |
| soleil | #FFD46B | primary buttons, the sun, the next-review line |
| ciel | #73B8EE | links, accents |
| roseOubli | #F7B6D2 | « À revoir » / « Oublié » pills |
| glace | #9CE0FF | « Stable » / « Facile » pills |
| galaxie | #05060F | Galaxie background (bottom) |
| navy | #0A2A63 | text on light pills, cards and buttons |

Planet bodies: 6 pastel colors (lavender, rose, mint, sky, butter, peach), picked from the concept's SHA-256 seed.

### Two themes (`ConstellatePalette`, a ThemeExtension; Réglages → Apparence)

- **Plan** (default): blue gradient #124AA0 → bleuNuit → #09357C, faint white grid (28 dp cells).
- **Galaxie**: violet-black gradient #1E1848 → #0D0F2B → galaxie, small stars.
Cards are white at 9–14 % with a hairline white border. Text is white; muted text is white at 88 % (Plan) /
68 % (Galaxie) so it passes WCAG AA on every background and card (`test/core/theme/contrast_test.dart`).

### Status (always icon + French label, never color alone)

| state | rule | planet finish | pill |
|---|---|---|---|
| Nouveau | never reviewed | small sparkle | #CDE6FB |
| Fragile | ≥ 2 again/hard in the last 5 | fine cracks | #FFE3A0 |
| À revoir | due now | dry, desaturated | roseOubli |
| Stable | box ≥ 4 | thin white outline, shine | glace |
| À jour | none of the above | plain | #E6EEF9 |

### Type (google_fonts, bundled in `assets/fonts/`, no runtime fetching)

- Titles, concept names, italic accents: **Instrument Serif** (regular + italic). Accent pattern:
  « Retour en *orbite* », « Tes cours deviennent *un ciel* ».
- Text, buttons, labels: **Nunito** 400 / 600 / 700 / 800.

### Shape, depth, spacing

- Spacing 4 / 8 / 12 / 16 / 24 / 32, screen padding 20. Radius: cards 22, buttons 18, pills 999, tab bar 26.
- Buttons are 52 dp tall with a 4 dp darker lip and a drop shadow; pressing moves them down 3 dp.
- Tap targets ≥ 48 dp everywhere (planets included: the drawn planet may be smaller, its target is not).

## Shared UI kit (`lib/core/ui/`)

`AppBackground` (gradient + grid or stars) · `AppScaffold` (caption + serif title + round header buttons) ·
`ClayButton` (primary Soleil / light white / secondary outline / ghost; `ClayButton.circle`) · `SurfaceCard` ·
`StatusChip` · `ClayPlanet` (painter) · `CourseStar` (the sun) · `GradeStyle` · pickers and dialogs.

## Navigation (go_router, StatefulShellRoute)

Floating rounded tab bar: **Galaxie · Liste · [ + ] · Bibliothèque · Réglages**. The centre **+** (Soleil circle)
opens « Nouvelle *planète* »: Photographier / Importer / Écrire. Sheets open above the tab bar (root navigator).

Routes: `/onboarding`, `/galaxie`, `/liste`, `/library`, `/settings` (tabs) · `/course/:id`, `/concept/:id`,
`/review[?conceptId=|courseId=[&exam=1]]`, `/capture/ocr`, `/capture/batch`, `/capture/gallery` (« Photos de cours automatiques »), `/capture/shared` (files shared from another app), `/capture/recovered` (a camera photo Android lost while the app was stopped), `/mode-ciel` (full screen, no tab bar).

## Screens

1. **Onboarding** — 3 slides with « Passer »: « Tes cours deviennent *un ciel* », « Capture *sans taper* »,
   « Deux minutes, *au bon moment* »; then « Ton premier *cours* » (name field, suggestion chips,
   « Allumer l'étoile », « Explorer un cours démo »). No account.
2. **Galaxie** (home) — every course is a sun with its planets on one pannable map; one spotlight label per system;
   search pill; « À revoir en priorité · N » and « Aujourd'hui » chips; compass → Mode Ciel. Tap a planet → its page;
   long press → quick review; tap a sun → its course.
3. **Liste · Aujourd'hui** — capitalized date, hero card « N planètes à revoir · Environ X min · la plus prioritaire :
   *Nom* » + « Commencer · X min »; filter chips (Toutes / À revoir / Fragiles / Nouveaux / Stables / À jour); rows
   with planet, course, the honest reason and a status pill. Above the hero, one chip per exam in the next 14 days
   (« Examen Réseaux IP · J-5 », icon + text) that starts its « Révision d'examen ».
4. **Cours · étoile** — small solar system, « N planètes · M à revoir », planet rows, « Réviser *cours* · X min » + « + ».
   « Préparer un examen » (date picker); with an exam ahead, a card « Examen le lundi 14 décembre · J-5 » with
   « Révision d'examen · N cartes » (all the course's planets, at most 20), « Changer la date », « Retirer l'examen ».
5. **Planète** (concept) — big planet, last seen, status; « Historique » (a fact timeline J−14 → J+7: each answer as a
   lettered dot O/H/B/F, the next review in dashed yellow — it replaces the mockup's forgetting curve, which we do not
   claim to measure); « Liée à » chips; Définition; « D'où vient ce concept ? »; « Autour des étoiles »;
   « Revoir en priorité » switch; « Réviser · 2 min ».
6. **Révision** — progress segments, 2:00 timer (display only), « {cours} · carte i sur n »; white card « Que sais-tu
   de *X* ? » (or, by rotation, « Texte à trous », « Comparaison », « Relation », with a small format pill) → flip (cross-fade with reduced motion) → answer; « Tu t'en souvenais ? » with 4 pills
   **Oublié · Hésitant · Bien · Facile**, each saying when it comes back (« Aujourd'hui », « Demain », « Dans 3 j »).
   After each card: « Retour en *orbite* » with Boîte a → b and « Prochaine visite », then « Suivante : … ».
7. **Capture** — « Lecture en cours… » (3 steps, on the phone, nothing sent) → « Vérifie avant de *modeler* » (course
   chips, spotted concepts kept by default, tap to correct, × to set aside) → « Une planète *de plus* ».
8. **Bibliothèque** — search, Cours / Concepts segments, merge and delete.
9. **Réglages** — Apparence (Plan / Galaxie), Confort (réduire les animations), « Rappel quotidien »,
   « Photos de cours automatiques » (off by default), Données (hors ligne d'abord, export
   JSON, CSV ou Markdown, tout supprimer, démo), À propos.

## Motion

150–300 ms, `Curves.easeOutCubic`. Planets drift ≤ 2 dp on a 6 s loop on the Galaxie only; everything stops with
`MediaQuery.disableAnimations` or the « Réduire les animations » setting. Button press 90 ms.

## Copy tone (French, tutoiement)

Warm, short, honest: « À revoir en priorité », « priorité estimée », « D'où vient ce concept ? ».
No memory percentages, no « tu as oublié », never claim to measure memory.

## Demo seed data (« Explorer un cours démo »)

Course « Réseaux IP »: Routage, Table de routage, Métrique, OSPF, Distance administrative, RIP, Passerelle par défaut,
Masque de sous-réseau. Edges: Table de routage *prerequisiteOf* OSPF; Métrique *partOf* OSPF; RIP *contrastsWith* OSPF;
Masque de sous-réseau *prerequisiteOf* Routage. Course « Réseaux cellulaires »: Handover, Cellule, Station de base,
Réutilisation des fréquences, with 1–2 edges. Past review events give a mix of due / fragile / stable.
