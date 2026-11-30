# Constellate — design brief (UI/UX)

## The idea in one line
**A cyanotype star chart with clay planets on it.** The *world* is a blueprint plate: deep Prussian-blue paper,
fine white grid, hand-drafted annotation lines and monospace labels, like an astronomer's cyanotype print.
The *things you touch* are tactile clay: soft, rounded, matte planets that look sculpted (felt-diorama feel),
and chunky buttons that physically press down. Cool flat drawing for structure, warm 3D clay for interaction.

Rule of thumb: **if it's information, draw it in blueprint line. If it's tappable, make it clay.**

The visuals serve learning: the Sky must make "what should I review?" more obvious, never harder.
Every Sky view has an equivalent list in Library.

## Design tokens (put these in `lib/shared/theme/tokens.dart`, never hardcode hex in widgets)

### Blueprint (structure)
| token | hex | use |
|---|---|---|
| plateDeep | #0B2340 | app background |
| plate | #12355E | cards, sheets, nav bar |
| plateRaised | #1A4677 | hover/selected surfaces |
| ink | #EAF2F8 | primary text, line art |
| inkMuted | #EAF2F8 @ 65% | secondary text |
| gridLine | #EAF2F8 @ 7% | background grid (24 dp cells, every 4th line @ 12%) |
| cyan | #6FD3F0 | links, focus rings, active nav, orbit/edge lines |

### Clay (interaction + planets)
| token | hex | token | hex |
|---|---|---|---|
| terracotta | #E07A5F | sage | #8FBF9F |
| ochre | #F2C57C | rose | #E9A1A7 |
| lavender | #B9A7E0 | butter | #F4E3A1 |
| clayShadow | #061626 @ 45% | clayHighlight | #FFFFFF @ 35% |

Status (always paired with an icon + label, never color alone):
- **À revoir** (due): amber halo #FFB547 + `schedule` icon
- **Fragile** (≥2 again/hard in last 5): dashed coral ring #FF8A7A + `warning_amber` icon
- **Stable** (box ≥ 4): thin cyan orbit ring + `check_circle` icon
- **Nouveau** (never reviewed): small ochre sparkle badge + `auto_awesome` icon

### Type (google_fonts)
- Display / titles: **Fraunces** (soft serif, matches the clay), weight 600, sizes 32 / 24 / 20
- Body: **Atkinson Hyperlegible**, 16 body, 14 secondary — chosen for readability
- Annotations, labels, numbers on the chart: **IBM Plex Mono**, 11–12, letter-spacing +0.6, UPPERCASE for plate labels
  (e.g. `PL. 03 — RÉSEAUX IP`, `BOX 2 · DUE J+1`)

### Shape, depth, spacing
- Spacing scale 4 / 8 / 12 / 16 / 24 / 32. Screen padding 20.
- Radius: cards 20, clay buttons 18, chips 999 (pill).
- Blueprint surfaces are **flat**: 1 dp `ink @ 18%` hairline border, no shadow.
- Clay surfaces have **depth**: soft outer shadow (clayShadow, blur 14, y 6) + inner top highlight
  (clayHighlight gradient) + 4 dp darker "lip" at the bottom.

## Signature components (built in `lib/snippets/design_kit/` this week; ClayPlanet lives in `lib/snippets/clay_planet/`)
1. **BlueprintBackground** — plateDeep fill + grid painter + very faint paper-grain noise. Used behind every screen.
2. **ClayButton** — chunky, filled with a clay color, 56 dp tall, bottom lip. On press: translate down 3 dp and
   shrink the lip (feels like pressing clay). Haptic `lightImpact`. Variants: primary (terracotta), secondary (plate + ink border), ghost.
3. **ClayPlanet** (`CustomPainter`) — given a `PlanetParams` (derived from SHA-256 of concept id):
   base clay color from the 6-color palette, radius, 0–3 "thumbprint" dimples, optional ring (tilted ellipse),
   subtle speckle. Lighting is fixed top-left: radial gradient highlight + crescent shadow bottom-right.
   Status layers (halo/ring/badge) are drawn *on top* and never change the planet's identity.
4. **PlateCard** — flat blueprint card with a mono caption in the top-left corner (`FIG. 2`, `COURS`), hairline border,
   and small corner registration marks (tiny L-shaped ticks).
5. **AnnotationLine** — thin cyan line with a dot end and a mono label, used to point at things (onboarding, empty states).
6. **StatusChip** — pill with icon + French label for the 4 statuses above.

## Navigation (MVP — go_router, StatefulShellRoute; not needed for the snippets)
Bottom bar on `plate`, cyan active indicator, mono labels:
**Aujourd'hui · Ciel · [ + ] · Bibliothèque · Réglages**
The center **+** is a raised ClayButton (terracotta circle, 64 dp) that opens Capture as a bottom sheet:
« Écrire un concept » / « Photo du tableau » / « Depuis la galerie ».

Routes: `/onboarding`, `/today`, `/sky`, `/sky/:courseId`, `/library`, `/concept/:id`, `/review` (full-screen,
no bottom bar), `/capture/ocr`, `/settings`.

## Screens (MVP reference — this week's snippets build pieces of these, see CLAUDE.md)
1. **Onboarding** — 2 pages. Page 1: an animated clay planet slowly orbiting a star on the grid, headline
   « Tes cours deviennent un ciel. », one line of subtext. Page 2: « Crée ton premier cours » (text field + ClayButton)
   and a secondary button « Explorer un cours démo ». No account.
2. **Aujourd'hui (Today)** — greeting + date in mono. Hero PlateCard: "N concepts à revoir" with a row of tiny
   planets, big ClayButton « Commencer la révision (≈ 2 min) ». Below: list of due concepts with StatusChip + the
   reason string. Small stats strip in mono: `RÉVISÉS 7J · 12`, `SÉRIE · 3 J`. Empty state: a calm planet + « Rien à
   revoir. Ajoute un concept ou explore ton ciel. »
3. **Ciel (Sky)** — course switcher chips at top. Canvas: the course is a glowing star at the center (cream/butter
   with soft rays); concepts sit on 1–3 concentric dashed orbits (cyan @ 40%), grouped by box (inner orbit = new/due,
   outer = stable — this is thematic placement, not "forgetting distance"). Relations are thin cyan lines with a
   mono type label at mid-point and an arrowhead for directional types. Pinch/pan via `InteractiveViewer`,
   « recentrer » button. Tap a planet: it lifts (scale 1.08 + shadow) and a bottom sheet peeks with name, status,
   « Ouvrir » / « Réviser maintenant ». Toggle icon top-right switches to the list view. Plate caption bottom-left:
   `PL. 01 — RÉSEAUX IP · 9 CONCEPTS`.
4. **Bibliothèque (Library)** — search field, segmented control Cours / Concepts. Course rows show a small star +
   count; concept rows show a mini planet + StatusChip + course names. Swipe or long-press for edit/delete.
5. **Fiche concept (Concept detail)** — big planet header on the grid with mono annotation lines pointing to
   « Définition », « Sources », « Relations ». Sections as PlateCards: definition (editable), source excerpts,
   relations (grouped by type, add relation via picker with the type explained in one sentence), review history as
   a row of small dots (colored + letter A/H/G/E), next due date and reason. CTA: « Réviser ce concept ».
6. **Révision (Review session)** — full-screen, minimal. Card = clay slab with the prompt (concept name or question).
   Tap « Afficher la réponse » → card flips (or cross-fades if animations disabled) to the definition + source excerpt.
   Four grade buttons as a row of ClayButtons: « À revoir » (Again) · « Difficile » · « Bien » · « Facile », each
   showing the next interval in mono under it (`<1 J`, `1 J`, `3 J`, `7 J`). Progress as small planets filling up at
   the top. End screen: « Session terminée » + what moved boxes + back to Today.
7. **Capture → OCR** — image preview, recognized text lines as selectable chips; user taps lines, edits, picks
   course, « Créer 2 concepts ». Clear message if recognition is empty or uncertain. Original image is kept.
8. **Réglages** — minimal: reduce motion toggle, "reset demo data", app version, about. (No accounts.)

## Motion
Short and meaningful, 150–300 ms, `Curves.easeOutCubic`. Planets idle with a very slow drift only on the Sky screen
(≤ 2 px, 6 s loop), paused when `disableAnimations` or the reduce-motion setting is on. Button press 90 ms.
No permanent looping animations elsewhere.

## Copy tone (French, tutoiement)
Warm, short, honest. « À revoir aujourd'hui », « Priorité estimée », « D'où vient ce concept ? ».
Never guilt (« Tu as tout oublié ») and never claim to measure memory.

## Demo seed data (for « Explorer un cours démo »)
Course « Réseaux IP »: Routage, Table de routage, Métrique, OSPF, Distance administrative, RIP, Passerelle par défaut,
Masque de sous-réseau. Edges: Table de routage *prerequisiteOf* OSPF; Métrique *partOf* OSPF; RIP *contrastsWith* OSPF;
Masque de sous-réseau *prerequisiteOf* Routage. Course « Réseaux cellulaires »: Handover, Cellule, Station de base,
Réutilisation des fréquences, with 1–2 edges. Seed a few past review_events so Today shows a mix of due / fragile / stable.
