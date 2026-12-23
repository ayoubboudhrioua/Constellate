# Manual test checklist — real Android phone

What the automated tests cannot prove: the real camera, ML Kit on a real photo, airplane mode, TalkBack,
the phone's own font size and animation settings, smoothness on real hardware, the compass, real
notifications, the home-screen widget and real PDFs.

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
| A2 | Open Constellate | Slide 1 of 3: a planet slowly orbiting a star, « Tes cours deviennent *un ciel* », a « Passer » button at the top |
| A3 | Look at the text | Titles in a serif font with an italic end (Instrument Serif), body text in a round sans-serif (Nunito): fonts work without internet |
| A4 | « Suivant » twice | Slide 2 « Capture *sans taper* » (handwritten note card), slide 3 « Deux minutes, *au bon moment* » (mini review card); the dots show the page |
| A5 | « Suivant » once more | « Ton premier cours »: a « Nom du cours » field, suggestion chips (Réseaux, Mathématiques…), « Allumer l'étoile », « Explorer un cours démo » |

## B. The whole learning loop (airplane mode still on)

| Id | Step | Expected |
| --- | --- | --- |
| B1 | Type « Réseaux IP », « Allumer l'étoile » | The Galaxie tab opens with one star « Réseaux IP » and no planet yet. Bottom bar: Galaxie · Liste · « + » · Bibliothèque · Réglages |
| B2 | Tap the round « + » in the middle of the bar | Sheet « Nouvelle planète »: « Photographier », « Importer », « Écrire », and « Lecture 100 % hors ligne, sur ton téléphone » |
| B3 | « Écrire » → Nom « OSPF », a definition, course « Réseaux IP », « Enregistrer » | The sheet closes (the bottom bar never covers « Enregistrer »); a clay planet appears around the star with a « Nouveau » sparkle |
| B4 | Tap the star | Course page « Étoile · cours », « Réseaux IP », 1 planète, a button « Réviser Réseaux IP · 1 min » |
| B5 | Back, then tap the planet | Planète page: big planet, « OSPF », « Jamais révisé », the definition, the course, a « Revoir en priorité » switch, « Réviser · 2 min » at the bottom |
| B6 | Back, long-press the planet | The review of OSPF starts directly (then close it with the ×) |
| B7 | Liste tab | Today's date, « 1 planète à revoir », reason « À revoir aujourd'hui : nouveau concept, première révision », filter chips, « Commencer · 1 min » |
| B8 | « Commencer · 1 min » | Full screen (no bottom bar): « OSPF · carte 1 sur 1 », « Que sais-tu de OSPF ? », a timer |
| B9 | « Voir la réponse » | The card turns to the definition; 4 buttons « Oublié / Hésitant / Bien / Facile », each with when it comes back |
| B10 | « Bien » | « Session terminée · 1 concept révisé », Boîte 1 → 2, « Prochaine visite », « Retour à la galaxie » |
| B11 | « Retour à la galaxie », then Liste | « Rien à revoir », « Prochaine révision : <tomorrow> » |
| B12 | Swipe the app away (close it), reopen | Everything is still there (course, concept, review), and no onboarding |

## C. Demo data and the rest of the app

| Id | Step | Expected |
| --- | --- | --- |
| C1 | Réglages → « Réinitialiser les données de démo » → « Réinitialiser » | « Données de démo rechargées. » |
| C2 | Liste | « 7 planètes à revoir », « Table de routage » first; each line has a reason and a status written in words (icon + « À revoir », « Fragile »…) |
| C3 | Liste filter chips | Each chip shows its count; « Aucune planète dans ce filtre. » when one is empty |
| C4 | Galaxie | Two stars (Réseaux IP, Réseaux cellulaires) with their planets; dry, faded planets for fragile ones; a chip « À revoir en priorité · 7 » that opens the review |
| C5 | Pinch, pan, then « Recentrer » (bottom right) | Smooth; recentring brings every star back on screen |
| C6 | Search pill « Rechercher un concept… » → « OSPF » | Opens OSPF's Planète page |
| C7 | Réglages → Apparence → « Plan » | Light theme everywhere; « Galaxie » brings the night sky back; the choice survives a restart |
| C8 | Bibliothèque → « Concepts » → « Métrique » menu → « Fusionner dans… » → OSPF → confirm | « « Métrique » fusionné dans « OSPF » »; OSPF's Planète page now shows Métrique's source |
| C9 | Planète page of RIP → « Liée à » → « Relier » → « Ressemble à… » → a concept | A new chip « ressemble à … » under « Liée à » |
| C10 | Bibliothèque → « Nouveau concept » → name « ospf » | « Ce concept existe déjà » with « Ouvrir « OSPF » » (no duplicate) |
| C11 | Bibliothèque → « Cours » → a course menu → « Archiver » | The course leaves the Galaxie; « Désarchiver » brings it back |

## D. Camera and gallery (ML Kit works offline: airplane mode can stay on)

Write a few course words on paper or a board (e.g. « Routage », « Table de routage », « Passerelle »).

| Id | Step | Expected |
| --- | --- | --- |
| D1 | « + » → « Photographier » | The phone's camera app opens. **Constellate itself asks for no permission** |
| D2 | Take the photo, confirm | The reading screen: the photo, a progress (« Garder l'image sur le téléphone », « Lire l'écriture », « Repérer les concepts »), then « Concepts repérés · N » as chips: only the notions, no title, date or teacher name |
| D3 | Tap × on a wrong line, tap a line to correct it, choose a course, « Modeler 2 planètes » | A short ending (« Voir dans la galaxie », « Capturer une autre note »); the course's star has 2 new planets |
| D4 | Open one of them | Its Planète page shows the photo as its source, with the line it came from |
| D5 | Photograph a blank wall | « Aucun texte reconnu. Essaie avec plus de lumière, ou cadre le tableau de plus près. » + « Reprendre une photo » |
| D6 | « + » → « Photographier », then cancel in the camera | Back to the app, no error |
| D7 | « + » → « Importer », pick a photo with text | Same flow as D2–D3 |
| D8 | A line that is already a concept (e.g. « OSPF ») | « 1 déjà présent… »: it is added to the course, no duplicate in the Bibliothèque |

## E. A big course (smoothness)

1. Show this list on another screen (or print it) and photograph it with « Photographier » into a new
   course « Grand cours »; keep every line (repeat with a second photo if needed to reach about 40):
   *Adresse IP, Masque, Sous-réseau, Passerelle, Routeur, Commutateur, Concentrateur, Trame, Paquet, Segment,
   Port, Socket, TCP, UDP, IP, ICMP, ARP, DHCP, DNS, NAT, VLAN, Spanning Tree, OSPF, RIP, BGP, EIGRP, Métrique,
   Saut, TTL, MTU, Fragmentation, Checksum, Fenêtre, Handshake, Congestion, QoS, Latence, Gigue, Débit, Bande passante*
2. With `flutter run --profile`: on the Galaxie, pinch, pan, zoom in and out for 20 seconds.

| Id | Expected |
| --- | --- |
| E1 | No planets overlap; the extra ones sit on outer orbits; « Recentrer » shows everything |
| E2 | Panning and zooming feel smooth (no visible stutter). Optional: in the terminal press `P` to show the performance overlay; the bars should stay mostly green |

## F. Accessibility

| Id | Step | Expected |
| --- | --- | --- |
| F1 | TalkBack on (*Settings → Accessibility → TalkBack*); explore Liste | Every item is read; statuses are read as words (« Fragile », « À revoir ») |
| F2 | Galaxie with TalkBack: swipe through the stars and planets, double-tap one | Stars read as « Cours Réseaux IP, N planètes » (N = its number of concepts), planets as « OSPF, Nouveau »; double-tap opens the page |
| F3 | Révision with TalkBack | « Voir la réponse », then the grade buttons read with their names (« Bien »…); the end reads « 1 vers 2 » for the box |
| F4 | Bottom bar with TalkBack | « Galaxie », « Liste », « Capturer un concept », « Bibliothèque », « Réglages » |
| F5 | Phone font size at maximum (*Settings → Display → Font size*) | Screens still usable, nothing cut off in a way that hides meaning |
| F6 | *Developer options → Remove animations* on (or Réglages → « Réduire les animations ») | Planets don't drift, the onboarding planet is still, the review card fades instead of turning |

## G. Your data

| Id | Step | Expected |
| --- | --- | --- |
| G1 | Réglages → Données → « Exporter mes données (JSON) » | Android share sheet with `constellate-export-<date>.json`; save it to Files and open it: readable JSON |
| G2 | Réglages → « Supprimer toutes mes données » → « Tout supprimer » | Back to the onboarding; after « Explorer un cours démo » only the demo is there (your photos are gone too) |
| G3 | Turn airplane mode off again | Nothing changes: only the Wikipédia search needs the network (section M) |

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

## L. Smarter reading and « Import intelligent »

Prepare: a real course handout (photo or PDF) with a title, a date, the teacher's name and page numbers;
2 personal photos (a selfie, a chat screenshot).

| Id | Step | Expected |
| --- | --- | --- |
| L1 | Demo loaded; « + » → « Photographier » the handout | Title, date, school, teacher, page numbers and questions are **not** proposed; chapter titles wait under « Peut-être aussi » (not selected) |
| L2 | Same screen, a line « Terme : définition » on the handout | Its chip has a small note icon; after « Modeler », the planet's page shows that definition |
| L3 | The handout is about a demo course (e.g. OSPF, Table de routage) | That course is already selected, with « N notions de « Réseaux IP » reconnues dans ce document » |
| L4 | « + » → « Importer » → pick the handout **and** the 2 personal photos | « Trie tes documents »: the handout is « Document de cours » with its course, the 2 others « Photo personnelle », switched off |
| L5 | « Modeler N planètes » | « N planètes de plus »; « 2 mis de côté, rien n'en a été gardé » |
| L6 | Switch a personal photo on by hand before modelling | It is imported too (its course can be chosen) |

## M. Wikipédia (needs the internet: airplane mode **off**)

| Id | Step | Expected |
| --- | --- | --- |
| M1 | Planète page of OSPF → card « Wikipédia » | « Le nom du concept et celui de son cours sont envoyés à Wikipédia ; rien d'autre. » and « Chercher sur Wikipédia »; nothing is loaded before the tap |
| M2 | « Chercher sur Wikipédia » | « Open Shortest Path First », a short summary, « Source : Wikipédia, CC BY-SA » |
| M3 | « Remplacer ma définition » → « Remplacer » | The Définition card shows the summary; the card says « C'est ta définition. » |
| M4 | « Notions voisines » → + on one | « « … » ajouté à « Réseaux IP ». »; a new planet in that course, with its summary as definition |
| M5 | × on another neighbour | It disappears |
| M6 | Airplane mode **on**, then « Chercher sur Wikipédia » on another concept | « Wikipédia n'est pas joignable : vérifie ta connexion… » and « Réessayer »; the rest of the app still works |

## N. Phones with the 3-button navigation bar (◁ ○ □)

| Id | Step | Expected |
| --- | --- | --- |
| N1 | *Settings → Display → Navigation bar → Buttons* | — |
| N2 | Bibliothèque | « Nouveau cours » / « Nouveau concept » sits fully above the tab bar |
| N3 | Révision: « Voir la réponse », then the 4 grades | All above the ◁ ○ □ bar, fully tappable |
| N4 | Liste, Réglages: scroll to the bottom | The last item is fully visible above the tab bar |

## O. Release APK (signed with our own key)

Needs the keystore and `android/key.properties` (see `docs/security.md` §2), then on the computer:
`flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols`.

| Id | Step | Expected |
| --- | --- | --- |
| O1 | In the old (debug) app: Réglages → Données → « Exporter mes données (JSON) » → save the file (Drive, Files…) | The JSON file is saved outside the app |
| O2 | `apksigner verify --print-certs build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` | The certificate is ours, **not** `CN=Android Debug` |
| O3 | Uninstall the old Constellate (long-press the icon → Uninstall), then `adb install build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` | Installs; the app starts on the onboarding (the old data is gone: that is why O1 comes first) |
| O4 | « Explorer un cours démo » → Liste → « Commencer » → answer one card | The review works; the Liste updates |
| O5 | Long-press the home screen → Widgets → Constellate → « À revoir en priorité » | The widget is in the list and shows the most urgent concept |
| O6 | Tap the widget, app closed, then again with the app in the background, then once more after `adb shell am kill tn.supcom.constellate` (app in the background) | Every time the app opens on the review (never « Page Not Found », never the Galaxie) |
| O7 | Réglages → « Rappel quotidien » on, at the next possible time; restart the phone | The reminder still arrives after the reboot |
| O8 | Airplane mode off; Planète page of OSPF → « Chercher sur Wikipédia » | The summary and « Source : Wikipédia, CC BY-SA » appear |
| O9 | Install the next release APK over this one (same key) | It updates in place: the data is still there |
| O10 | On the **release** APK: + → Photographier → a printed page | « Vérifie avant de modeler » with the concepts (it failed on every image before 17 Dec: see U1) |

## P. Photos de cours automatiques (gallery watch)

On a phone with a camera, the demo loaded (« Réseaux IP »). For P4 – P8 the mode is « Automatique ».
Write on a sheet or a board, in big letters, for example: « Table de routage : liste des routes connues »,
« OSPF : protocole à état de liens », « BGP : protocole entre systèmes autonomes ».

| Id | Step | Expected |
| --- | --- | --- |
| P1 | Fresh install, open the app, look around | No photo permission is asked; Réglages → « Photos de cours automatiques » is **off** |
| P2 | Turn it on → Android's dialog → « Ne pas autoriser » | The switch stays off; a message says to allow it in the phone's settings, with « Réglages » |
| P3 | Turn it on again → Android 14+: « Sélectionner des photos » → pick one photo | The card says « Seulement les photos que tu as choisies. » and offers « Choisir d'autres photos » |
| P4 | Android settings → Constellate → Photos → « Toujours tout autoriser »; back in the app | The card says « Accès aux photos autorisé. » |
| P5 | Leave the app, photograph the sheet with the phone's camera, come back to Constellate (Galaxie or Liste) | Within a few seconds: « 1 photo de cours ajoutée »; BGP is a new planet of « Réseaux IP » |
| P6 | Take a selfie and a photo of a landscape, come back | No banner; « Voir les photos repérées » lists them under « N photos ignorées » only |
| P7 | Screenshot a chat conversation (WhatsApp, Messenger…), come back | No banner; it is under « N photos ignorées » (e.g. « Capture d'une conversation. ») |
| P8 | Banner → « Retirer » on the sheet's photo → confirm | BGP disappears; « Table de routage » and OSPF stay (they were there before); the photo is still in the gallery |
| P9 | Mode « Me demander à chaque fois », photograph the sheet again, come back | « 1 photo à vérifier »; in the inbox, pick « Réseaux IP », « Modeler N planètes » → the planets appear |
| P10 | With the app open on Liste, take a photo of the sheet (multitasking / split screen) | About 2 s after the photo, the banner appears without leaving the app |
| P11 | Take 20 photos of the sheet, open the app | 15 are read; Réglages says « D'autres photos attendent » and « Analyser maintenant » reads the rest |
| P12 | Ignored photo → « Voir quand même » → « Lire quand même » | It moves to « À vérifier » with what was found (or « Aucune notion trouvée ») |
| P13 | Réglages → « Oublier les photos ignorées » | « N photos oubliées. »; they are not read again |
| P14 | Android 10 phone only: after a scan, `adb shell run-as tn.supcom.constellate ls cache` (debug build) | No `pm_…` copies left |
| P15 | Réglages → « Supprimer toutes mes données » | Back to the onboarding; « Photos de cours automatiques » is off again |

## Q. Card formats (« Texte à trous », « Comparaison », « Relation »)

Demo loaded (« Explorer un cours démo »). OSPF is new: it has never been answered.

| Id | Step | Expected |
| --- | --- | --- |
| Q1 | Planète OSPF → « Réviser · 2 min » | Pill « Définition »; « Que sais-tu de *OSPF* ? » as before |
| Q2 | Answer « Bien », then open OSPF's review again | Pill « Texte à trous »; « Complète la définition d'OSPF : » with two holes « ______ » |
| Q3 | « Voir la réponse » | The full definition; the hidden words in bold and underlined |
| Q4 | Answer, review OSPF again | Pill « Comparaison »; « Qu'est-ce qui distingue OSPF de RIP ? »; on the back « Contraste avec » and RIP's definition |
| Q5 | Answer, review OSPF again | Pill « Relation »; « De quoi OSPF a-t-il besoin ? »; on the back « Il faut d'abord connaître : » Table de routage |
| Q6 | Answer, review OSPF again | Back to « Définition » |
| Q7 | Planète Station de base → Réviser (no relation needing it first, nothing to compare) | Only « Définition » or « Texte à trous », never « Comparaison » / « Relation » |
| Q8 | TalkBack on, on a « Texte à trous » card | It reads « Format : Texte à trous » and « blanc » for each hole |
| Q9 | After any format, Planète → « Historique » | One more dot per answer; the box moves as for any card |

## R. Export CSV and Markdown

Demo loaded. A computer with Excel or LibreOffice (in French) and any Markdown viewer helps.

| Id | Step | Expected |
| --- | --- | --- |
| R1 | Réglages → Données → « Exporter mes concepts (CSV) » | Share sheet with `constellate-concepts-<date>.csv` |
| R2 | Save it (Drive / Files), open it in French Excel or LibreOffice | One column per field, one row per concept (12 + header); accents right (« Métrique », « Réseaux ») |
| R3 | Look at Métrique's definition (it holds « ; ») and Handover's row | Each stays in its own cell; nothing shifted |
| R4 | Change a concept's definition to `=1+1`, export again, open | The cell shows `'=1+1` as text, not `2` |
| R5 | « Exporter en fiches (Markdown) » → open `constellate-<date>.md` | `## Réseaux IP`, `## Réseaux cellulaires`, each concept with its definition, « Relations : … », « Sources : … » |
| R6 | Create an empty course, export Markdown again | Its section says « Aucun concept dans ce cours pour l'instant. » |
| R7 | « Exporter mes données (JSON) » | Unchanged: the full backup |

## S. « Partager vers Constellate »

On the phone, with a few course photos, a course PDF, a selfie, a video longer than 50 MB and a folder of 25 photos.

| Id | Step | Expected |
| --- | --- | --- |
| S1 | Files → one course PDF → Partager | « Constellate » is in the share sheet; it opens « Lecture en cours… » then « Vérifie avant de *modeler* » |
| S2 | Galerie → one photo of the board → Partager → Constellate | Same as « + » → « Importer »: the OCR screen with the spotted concepts |
| S3 | Galerie → 3 photos (2 of the board, 1 selfie) → Partager | « Import intelligent »: the board photos in their course, the selfie « Photo personnelle » |
| S4 | WhatsApp → a received photo of notes → Partager → Constellate | The OCR screen (WhatsApp gives a `content://` link) |
| S5 | WhatsApp → a received PDF → Partager → Constellate | The PDF's pages are read |
| S6 | Galerie → the long video → Partager | Constellate is **not** in the share sheet (videos are not offered) |
| S7 | Files → a `.txt` or `.docx` → Partager | Constellate is not offered |
| S8 | Files → 25 photos → Partager → Constellate | Import intelligent with 20; « 5 fichiers ignorés : 20 fichiers au plus à la fois. » |
| S9 | Files → a photo + a PDF over 50 MB → Partager | The photo is imported; « 1 fichier ignoré : plus de 50 Mo. » |
| S10 | Rename a text file to `notes.jpg`, share it from Files | « 1 fichier ignoré : seuls les images et les PDF peuvent être importés. » |
| S11 | App closed (swiped away) → share a photo | The app starts and opens the OCR screen directly |
| S12 | App open on the Liste → share from another app | The import opens above; back → the Liste |
| S13 | Réglages → « Tout supprimer » (onboarding again), then share a photo | The onboarding first; after « Explorer un cours démo » the OCR screen opens |
| S14 | After S2, open the app again from the recent apps | No second import |

## T. Mode examen

Demo loaded (or the student's own courses). The phone's date is « today ».

| Id | Step | Expected |
| --- | --- | --- |
| T1 | Update the app over the previous version (`adb install -r` or the new APK) | Every course, planet and answer is still there; no course has an exam |
| T2 | Cours Réseaux IP → « Préparer un examen » | Android's date picker in French; days before today greyed out |
| T3 | Pick a day 5 days ahead → « Enregistrer » | Card « Examen le <jour> · J-5 », « Révision d'examen · 8 cartes » |
| T4 | Liste | Chip « Examen Réseaux IP · J-5 » above the hero card |
| T5 | Tap the chip | « Révision d'examen · Réseaux IP · J-5 », the note « Tes réponses comptent comme d'habitude », « carte 1 sur 8 »; new planets first |
| T6 | Answer one card « Bien », close, open its Planète | One more dot in « Historique », the box moved as usual |
| T7 | « Changer la date » → 20 days ahead | The card says J-20; the Liste chip is gone (more than 14 days) |
| T8 | « Retirer l'examen » | « Préparer un examen » again; no chip |
| T9 | Set an exam for tomorrow, then set the phone's date 2 days later | No chip, « Préparer un examen » again (the past date is ignored) |
| T10 | TalkBack on the chip | « Examen Réseaux IP dans 5 jours. Lancer la révision d'examen » |
| T11 | Réglages → « Exporter mes données (JSON) » | The course has `"examDate"` |

## U. OCR reliability (17 Dec 2026)

On the **release** APK. To read the OCR log: `adb logcat | grep "OCR "` (no text, no path in it).

| Id | Step | Expected |
| --- | --- | --- |
| U1 | + → Photographier → a printed course page | Concepts found; logcat `OCR read: ok · …×… · N lines read` and no `NoSuchMethodException` |
| U2 | Photograph a page of plain prose (a textbook paragraph) | Not « Aucun texte reconnu »: « Texte lu, mais aucun concept repéré », « Suggestions » (sigles, your concepts), « Texte lu »; nothing pre-selected |
| U3 | In U2, tap a line of « Texte lu », shorten it, « Valider » → « Modeler 1 planète » | The planet exists; its « D'où vient ce concept ? » shows the photo |
| U4 | Photograph a blank wall | « Aucun texte reconnu », « Code : OCR-VIDE », « Reprendre une photo », « Écrire les concepts » |
| U5 | U4 → « Écrire les concepts » → + Ajouter « EIGRP » → Modeler | The planet keeps the photo as its source |
| U6 | Developer options → « Ne pas conserver les activités » on; + → Photographier → take the photo → OK | Constellate restarts and opens the OCR screen on that photo (not the Galaxie with the photo gone). Switch the option off after |
| U7 | Same as U6 but right after a fresh install, before the onboarding | The onboarding first; after « Explorer un cours démo » the OCR screen opens on the photo |
| U8 | Photograph a page turned sideways (phone in landscape, sheet flat on the table) | The lines are read, in order (a « Terme : définition » that goes on 2 lines stays one concept) |
| U9 | Photograph your own handwriting | Read, or « Lecture peu sûre (écriture à la main ?) … Vérifie chaque ligne. »; never hidden |
| U10 | Camera settings → save as HEIC (« Photos à haute efficacité »); take a photo; + → Importer → that photo | The HEIC file can be picked (not greyed out), is shown and read |
| U11 | + → Importer → a 50 MP photo (Camera → 50 MP mode) | Read in a few seconds; no crash; logcat `OCR decode: ok · 2400×1800` |
| U12 | Réglages → Photos de cours automatiques on; take a photo with the camera from Constellate | Both readings finish (yours first); no endless « Lecture en cours… » |
| U13 | + → Importer → several files including a page of prose | « Photo personnelle », « Texte lu, aucun concept repéré. », « Ouvrir dans la lecture » opens it in the OCR screen |

## V. Wikipédia relevance (17 Dec 2026; airplane mode **off**)

On the demo courses. « Sure » = the article is shown at once; « asks » = « Lequel correspond ? ».

| Id | Step | Expected |
| --- | --- | --- |
| V1 | Planète « Métrique » → « Chercher sur Wikipédia » | « Métrique (routage) » at once (not the mathematical one) |
| V2 | Planète « RIP » → « Chercher sur Wikipédia » | « Routing Information Protocol », in French (never « Rest in peace ») |
| V3 | Planète « Cellule » → « Chercher sur Wikipédia » | « Lequel correspond ? » with « Réseau de téléphonie mobile »; no commune, no biology; « Aucun » |
| V4 | V3 → tap « Réseau de téléphonie mobile » | Its summary; « Ce n'est pas le bon article ? » brings the choices back |
| V5 | V3 → « Aucun » | « Aucun article retenu pour « Cellule ». » and « Revoir les choix » |
| V6 | Planète « Passerelle par défaut » | asks; « Passerelle (informatique) » first |
| V7 | Planète « Distance administrative » | asks; « Table de routage » among the choices; English ones marked « en anglais » |
| V8 | Planète « Réutilisation des fréquences » | asks; « Réseau de téléphonie mobile » |
| V9 | Routage, Table de routage, OSPF, Masque de sous-réseau (→ « Sous-réseau »), Handover, Station de base | Each one at once, as before |
| V10 | On a found article, « Notions voisines » → + on one | Added with a summary (fetched by its exact title) |
| V11 | A concept in your own course with an ordinary word as name (e.g. « Noyau » in a system course) | Its course's meaning comes first, or the app asks; never another meaning shown at once |

## W. App icon (17 Dec 2026)

| Id | Step | Expected |
| --- | --- | --- |
| W1 | Home screen and app drawer | The « Orbit C » icon (blue, white C, yellow sun, pink planet), label « Constellate »; nothing cut by the One UI shape |
| W2 | Réglages → Rappel quotidien on, at the next preset time; wait for it | A white C with its sun and planet in the status bar (not a white square); the card shows the logo |
| W3 | Long press the icon → widget picker, and the recent-apps screen | The new icon everywhere |
