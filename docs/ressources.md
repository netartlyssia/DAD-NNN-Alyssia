# Où sont rangés les fichiers du jeu

Tous les fichiers ont été renommés en minuscules, sans accents ni espaces
(Godot et GitHub préfèrent). Le tableau dit quel ancien nom correspond à quoi.

## Images — `assets/images/`

| Dossier | Fichiers | Ancien nom |
|---|---|---|
| `decors/` | `salle_1.jpg` … `salle_5.jpg` | `Salle1.jpg` … `Salle5.jpg` |
| `persos/` | `perso_1.png` … `perso_5.png` | `1.png` … `5.png` |
| `mouche/` | `mouche_1.png` (ailes levées), `mouche_2.png` (ailes baissées) — recadrées sur le dessin | `Mouche1.png`, `Mouche2.png` |
| `menu_pause/` | `fond_pause.jpg` | `Pause.jpg` |
| | `larve_1_recommencer.png` | `Larve1.png` |
| | `larve_2_continuer.png` (*) | `Larve2.png` |
| | `larve_3_en_savoir_plus.png` | `Larve3.png` |
| | `larve_4_credits.png` | `Larve4.png` |
| | `larve_5_bruits.png` | `Larve5.png` |
| `screamer/` | `visage.png`, `blanc.png`, `pupille.png` | `Visage.png`, `Blanc.png`, `Pupille.png` (même taille, ils se superposent) |

(*) Les larves ont été recadrées sur leur dessin ; leur place dans les trous du ventre
est notée dans `scripts/menu_pause.gd`. La larve 2 était dessinée au même endroit
que la larve 1 : dans le jeu, elle est placée dans le trou du centre.

## Vidéos — `assets/videos/`

Godot ne lit pas les .mp4 : le jeu utilise des copies au format **.ogv** (1280 x 720).
Les .mp4 d'origine sont gardés dans `assets/videos/sources/`.

| Fichier | Ancien nom |
|---|---|
| `transition_1.ogv` … `transition_4.ogv` | `_ 1.mp4` … `_ 4.mp4` |
| `fin.ogv` (avec son) | `Fin.mp4` |
| `titre.ogv` (menu animé, 60 s en boucle, sans son) | `Titre.mp4` |

## Sons — `assets/sons/`

| Dossier | Fichier | Ancien nom |
|---|---|---|
| `mouches/` | `mouche_1.mp3`, `mouche_2.mp3`, `mouche_3.mp3`, `mouche_4.mp3` | `Mouche-1`, `Mouche2`, `Mouche3`, `Mouche4` |
| | `mouche_fond.mp3` | `Mouche-fond` |
| | `mouche_fort.mp3` | `Mouche-fort` |
| | `mouche_animation_fond.mp3` | `Mouche-animation-fond` |
| | `mouche_nuee_1.mp3`, `mouche_nuee_2.mp3` | `Mouche-nuée`, `Mouche-nuée2` |
| | `mouche_ecraser.mp3` | `Mouche-écraser ` |
| `ambiances/` | `bruit_angoissant_fond.mp3` | `Bruit-angoissant-fond` |
| | `bruit_blanc_1.mp3` (7 s), `bruit_blanc_2.mp3` (5 min) | `Bruit-blanc`, `Bruit-blanc3` |
| | `bruit_blanc_croissant.mp3` | `Bruit-blanc-croissant` |
| | `bruit_demoniaque.mp3` | `Bruit-démoniaque` |
| | `bruit_fort.mp3` | `Bruit-fort` |
| | `respiration.mp3` | `Respiration` |
| | `respiration_screamer.mp3` | `Respiration.screamer` |
| | `son_angoissant.mp3` | `Song-angoissant2` |
| | `son_expiration.mp3` | `Song-expiration` |
| `corps/` | `bruit_bouche_1.mp3`, `_2`, `_3` | `Bruit-bouche`, `Bruit-bouche2`, `Bruit-bouche3` |
| | `ecraser.mp3` | `Écraser ` |
| | `os_1.mp3` (9 s), `os_2.mp3` (2,5 s) | `Os`, `Os-1` |
| | `craquement.mp3` | `Bruit-craquèlement` |
| | `bruit_peau.mp3` | `Bruit-peau` |
| | `douleur_bizarre.mp3` | `Douleur-bizzare` |
| `cris/` | `cri_1.mp3` | `Cri-1` |
| | `cri_femme.mp3` | `Cri-femme` |
| | `cri_homme_1.mp3`, `cri_homme_2.mp3` | `Cri-homme`, `Cri-homme2` |
| | `cri_homme_puissant.mp3` | `Cri-homme-puissant` |
| | `cri_horrifie.mp3` | `Cri-horrifié` |
| | `gemissement_femme.mp3` | `Gémissement-femme` |

## Où sont utilisés les sons
- **Mouches** : `mouche_1`, `mouche_2`, `mouche_3` (un bourdonnement par mouche) ; `mouche_ecraser` (la main attrape une mouche).
- **Avaler** : `ecraser`, `bruit_bouche_2`, `bruit_bouche_3` (au hasard, seulement le début).
- **Ambiances** : salle 1 `respiration` + `mouche_fond` · salle 2 `bruit_angoissant_fond` · salle 3 `mouche_nuee_1` · salle 4 `bruit_blanc_croissant` + `bruit_bouche_1` · salle 5 `mouche_nuee_2` + `gemissement_femme` (très bas).
- **Transformations** : 1 `craquement` + `cri_1` (plus bas et plus grave) · 2 `os_1` + `cri_femme` (plus bas et plus grave) · 3 `bruit_peau` + `douleur_bizarre` · 4 `os_2` + `cri_horrifie`.
- **Écran titre** : `mouche_animation_fond`.
- **Screamer (fin)** : `cri_homme_puissant` + `cri_horrifie` + `cri_1` (très forts, saturés, plus graves) puis `respiration_screamer` en boucle.
- **Menu pause** : `ecraser` (clic sur une larve) ; larve 5 : `bruit_demoniaque`, `bruit_fort`, `son_expiration`, `son_angoissant`, `cri_homme_1`, `cri_homme_2`, `cri_homme_puissant` (au hasard).
- **Pas encore utilisés** : `bruit_blanc_1`, `bruit_blanc_2`, `mouche_fort`, `mouche_4`.

Pour changer un son : `scripts/jeu.gd` (salles, transitions, mouches), `scripts/titre.gd`, `scripts/menu_pause.gd`, `scripts/screamer.gd`.

## Police — `assets/polices/space_mono/`
Space Mono (Regular, Bold, Italic, Bold Italic), de Google Fonts, pour tous les textes du jeu.
Licence libre OFL : `licence_OFL.txt` doit rester à côté.

## Le journal de bord — `docs/journal/`
Les anciens dessins, croquis, références et la vidéo `preview_v0.1.mp4`.
Ils ne servent plus au jeu, mais la fiche pédagogique (journal de bord) les affiche.
Les étapes du personnage sont dans `transformation/`, les essais du titre dans `titre/`, les captures du jeu dans `captures/`, le plan et les photos de l'accrochage dans `installation/`.
Godot les ignore (fichier `.gdignore`).
