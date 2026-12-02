# Manual test checklist — real Android phone

What the automated tests cannot prove: the real camera, ML Kit on a real photo, airplane mode, TalkBack,
the phone's own font size and animation settings, and smoothness on real hardware.

Report each failing step as: **step id → what you did → what happened → screenshot** (or "OK").

## 0. Install

1. Phone: *Settings → About phone →* tap *Build number* 7 times; then *Developer options → USB debugging* on.
2. Plug the phone in, accept the "Allow USB debugging" prompt, then in the project folder:
   ```powershell
   flutter devices                      # your phone must be listed
   flutter run --profile -d <phone-id>  # profile = real speed, for steps B–G
   ```
   (`flutter install -d <phone-id>` also works, with the debug APK.)
3. If an older Constellate is installed, uninstall it first (long-press the icon → Uninstall).

## A. First launch, fully offline

| Id | Step | Expected |
| --- | --- | --- |
| A1 | Turn **airplane mode on** (Wi-Fi and mobile data off) **before** the first launch | — |
| A2 | Open Constellate | Onboarding page 1: planet slowly orbiting a star, « Tes cours deviennent un ciel. » |
| A3 | Look at the text | Titles in a soft serif (Fraunces), small labels in a monospace font: fonts work without internet |
| A4 | « Suivant » | Page 2: « Crée ton premier cours », text field, two clay buttons |

## B. The whole learning loop (airplane mode still on)

| Id | Step | Expected |
| --- | --- | --- |
| B1 | Type « Réseaux IP », « Créer mon cours » | The Ciel tab opens on that course: « Ce cours n'a pas encore de concept… » |
| B2 | Tap the round « + » → « Écrire un concept » | Bottom sheet « Nouveau concept » |
| B3 | Name « OSPF », a definition, Cours « Réseaux IP », « Enregistrer » | A clay planet appears on the sky, with a sparkle (« Nouveau ») |
| B4 | Tap the planet | It lifts; sheet with « OSPF », « Nouveau », « Ouvrir » / « Réviser maintenant » |
| B5 | « Ouvrir » | Fiche concept: big planet, definition, course chip, « Jamais révisé. », « À revoir maintenant » |
| B6 | Back, then the Aujourd'hui tab | « 1 concept à revoir », reason « À revoir aujourd'hui : nouveau concept, première révision » |
| B7 | « Commencer la révision (≈ 2 min) » | Full screen (no bottom bar), « OSPF » on a light clay card |
| B8 | « Afficher la réponse » | The card flips to the definition; 4 grade buttons with `<1 J / 1 J / 1 J / 3 J` |
| B9 | « Bien » | « Session terminée », « BOX 1 → 2 » |
| B10 | « Retour à Aujourd'hui » | « Rien à revoir… », « Prochaine révision : <tomorrow> », « RÉVISÉS 7J · 1 » |
| B11 | Swipe the app away (close it), reopen | Everything is still there (course, concept, review) |

## C. Demo data and the rest of the app

| Id | Step | Expected |
| --- | --- | --- |
| C1 | Réglages → « Réinitialiser les données de démo » → confirm | « Données de démo rechargées. » |
| C2 | Aujourd'hui | « 7 concepts à revoir », Table de routage first, then Handover; each line has a reason |
| C3 | Ciel | Course chips; « PL. 01 — RÉSEAUX IP · 8 CONCEPTS »; halos, dashed rings, rings, sparkles; relation lines with labels and arrows |
| C4 | Pinch, pan, « Recentrer » | Smooth; recentring brings the whole constellation back |
| C5 | Toggle « Vue liste » | Same concepts as a list with status chips |
| C6 | Bibliothèque → Concepts → « Métrique » menu → « Fusionner dans… » → OSPF → « Fusionner » | « « Métrique » fusionné dans « OSPF » »; OSPF's Fiche now shows Métrique's source |
| C7 | Fiche of RIP → « Ajouter une relation » → « Ressemble à… » → a concept | New group « RESSEMBLANCES » |
| C8 | Bibliothèque → Concepts → « Nouveau concept » → name « ospf » | « Ce concept existe déjà » with « Ouvrir « OSPF » » |

## D. Camera and gallery (ML Kit works offline: airplane mode can stay on)

Write a few course words on paper or a board (e.g. « Routage », « Table de routage », « Passerelle »).

| Id | Step | Expected |
| --- | --- | --- |
| D1 | « + » → « Photo du tableau » | The phone's camera app opens. **Constellate itself asks for no permission** |
| D2 | Take the photo, confirm | « Photo du tableau » screen: the photo, « Lecture du texte… », then the lines as chips |
| D3 | Tap 2 lines; correct one with the pencil; choose a course; « Créer 2 concepts » | Snackbar « 2 concepts créés »; the course's sky shows 2 new planets |
| D4 | Open one of them | « D'où vient ce concept ? » shows the photo thumbnail and the line |
| D5 | Photograph a blank wall | « Aucun texte reconnu. Essaie avec plus de lumière… » + « Reprendre une photo » |
| D6 | « + » → « Photo du tableau », then cancel in the camera | Back to the app, no error |
| D7 | « + » → « Depuis la galerie », pick a photo with text | Same flow as D2–D3 |
| D8 | A line that is already a concept (e.g. « OSPF ») | « 1 déjà présent, ajouté au cours », no duplicate in the Bibliothèque |

## E. A big course (smoothness)

1. Show this list on another screen (or print it) and photograph it with « Photo du tableau » into a new
   course « Grand cours »; select every line (repeat with a second photo if needed to reach about 40):
   *Adresse IP, Masque, Sous-réseau, Passerelle, Routeur, Commutateur, Concentrateur, Trame, Paquet, Segment,
   Port, Socket, TCP, UDP, IP, ICMP, ARP, DHCP, DNS, NAT, VLAN, Spanning Tree, OSPF, RIP, BGP, EIGRP, Métrique,
   Saut, TTL, MTU, Fragmentation, Checksum, Fenêtre, Handshake, Congestion, QoS, Latence, Gigue, Débit, Bande passante*
2. With `flutter run --profile`: open the course's sky, pinch, pan, zoom in and out for 20 seconds.

| Id | Expected |
| --- | --- |
| E1 | No planets overlap; the extra ones sit on outer rings; the view starts zoomed out to show everything |
| E2 | Panning and zooming feel smooth (no visible stutter). Optional: in the terminal press `P` to show the performance overlay; the bars should stay mostly green |

## F. Accessibility

| Id | Step | Expected |
| --- | --- | --- |
| F1 | TalkBack on (*Settings → Accessibility → TalkBack*); explore Aujourd'hui | Every item is read; statuses are read as words (« Statut : Fragile ») |
| F2 | Ciel with TalkBack: swipe through the planets, double-tap one | Each planet read as « OSPF, Nouveau »; double-tap opens its sheet |
| F3 | Révision with TalkBack | Grade buttons read « Bien », and « Prochaine révision dans 1 jours » |
| F4 | Phone font size at maximum (*Settings → Display → Font size*) | Screens still usable, nothing cut off in a way that hides meaning |
| F5 | *Developer options → Remove animations* on (or Réglages → « Réduire les animations ») | Planets don't drift, onboarding planet still, review card cross-fades instead of flipping |

## G. Your data

| Id | Step | Expected |
| --- | --- | --- |
| G1 | Réglages → « Exporter mes données (JSON) » | Android share sheet with `constellate-export-<date>.json`; save it to Files and open it: readable JSON |
| G2 | Réglages → « Supprimer toutes mes données » → « Tout supprimer » | Back to the onboarding; after « Explorer un cours démo » only the demo is there (your photos are gone too) |
| G3 | Turn airplane mode off again | Nothing changes: the app never needed the network |

## H. Mode Ciel (compass)

| Id | Step | Expected |
| --- | --- | --- |
| H1 | Demo loaded; Galaxie → compass button (top right) | Dark sky, pill « Nord-Est · 30° »-style heading, « Lève le téléphone : tes cours sont des constellations. » |
| H2 | Hold the phone upright and turn slowly on yourself | The heading follows you smoothly; each course's constellation passes by, always at the same place |
| H3 | Face away from « Réseaux IP » | A yellow arrow « Table de routage par ici » on the side to turn to |
| H4 | Turn until the arrow disappears | A yellow ring around Réseaux IP, « Table de routage est là », button « Réviser Table de routage » opens its review |
| H5 | Tap « Viser le plus prioritaire » while facing away | The sky turns to Réseaux IP at once |
| H6 | Drag the sky left / right with a finger | The view turns; on a phone without compass, the message says so and the finger is the only way |
| H7 | Compare with a compass app (or the sun) | North in Mode Ciel is roughly real north (±15°; metal and cases disturb phone compasses) |

## I. Rappels (notifications)

| Id | Step | Expected |
| --- | --- | --- |
| I1 | Demo loaded; Réglages → « Rappel quotidien » on | Android asks for notifications (Android 13+); after « Autoriser » the line under the switch says what the reminder will say, e.g. « Table de routage : 2 min ? » |
| I2 | Refuse the permission instead | The switch stays off; a message says how to allow it in the phone's settings |
| I3 | Choose the time a few minutes from now (only 07:30 / 12:30 / 18:00 / 21:00 exist: change the phone's clock if needed) and today's day; close the app | The notification arrives (Android may delay it by a few minutes to save battery) |
| I4 | Tap the notification | Constellate opens on the review session |
| I5 | Review everything due, then look at Réglages | The line under the switch changes (next due concept, or « Rien à revoir sur les prochains jours ») |
| I6 | Restart the phone | Reminders still arrive (they are planned again after a reboot) |
| I7 | Switch the reminder off | No more notifications |

## J. Home-screen widget

| Id | Step | Expected |
| --- | --- | --- |
| J1 | Demo loaded; long-press the home screen → Widgets → Constellate → « À revoir en priorité » | A night-blue card with a sun: « À revoir en priorité », the most urgent concept in italic serif, its course, « N planètes à revoir · environ X min », a yellow « Réviser · X min » button |
| J2 | Tap the widget (or its button), app closed | Constellate opens on the review session |
| J3 | Tap it again with the app open in the background | The app comes to front and opens the review |
| J4 | Review everything due, go back to the home screen | The widget says « Rien à revoir · Ton ciel est à jour. » and « Ouvrir » |
| J5 | Resize the widget smaller / larger | Texts stay readable (long names end with « … ») |

## K. Importer un PDF

| Id | Step | Expected |
| --- | --- | --- |
| K1 | Put a course PDF on the phone (Downloads). « + » → « Importer » → pick it | « Lecture en cours… » shows the first page; then « Vérifie avant de modeler » with the concepts of the first pages |
| K2 | A PDF longer than 5 pages | Under the concepts: « Seules les 5 premières pages sur N ont été lues. » |
| K3 | « Modeler N planètes », then open one of them | « D'où vient ce concept ? » shows a PDF icon and « PDF » |
| K4 | Import a password-protected PDF | A clear message: « Impossible d'ouvrir ce fichier (PDF protégé ou abîmé ?). » |
| K5 | « Importer » → pick a photo instead | Same flow as « Photographier » |
