# Carnet de design

Ici on note nos idées, nos décisions et pourquoi on les a prises.
Pas besoin que ce soit propre : c'est un carnet, pas un rapport.

## L'intention (en une phrase)
> Qu'est-ce que la personne qui joue doit RESSENTIR ?
- ...

## Ce qui rend le jeu "expérimental"
- ...

## Le verbe principal
> L'action que le joueur fait le plus souvent (marcher, sauter, parler, peindre, écouter...)
- ...

## Ambiance (couleurs, sons, références qui nous inspirent)
- ...

## Idées en vrac
- ...

## Décisions prises
| Date | Décision | Pourquoi |
|------|----------|----------|
| 30/11/2026 | Prototype de base en 2D vue de dessus | Le plus simple pour commencer ; on pourra changer |
| 30/11/2026 | Jeu test "Attrape-mouches" (2D de côté, 10 mouches pour gagner) | Voir ce qu'on peut faire, apprendre les bases |
| 02/12/2026 | Premier prototype du vrai concept : `scenes/jeu_insecte.tscn` | Tester le verbe principal "manger des insectes" avec les vrais dessins |
| 02/12/2026 | Le perso est un pantin découpé (Skeleton2D) fait depuis le PNG en T-pose | Pas besoin de redessiner : on découpe le dessin en morceaux accrochés à des os |
| 02/12/2026 | La main suit la souris, avec un ressort (elle dépasse et rebondit) + le bras s'étire | Effet "pantin mou" bizarre, façon jeux à physique ragdoll |
| 02/12/2026 | 3 mouches par salle → la dernière donne une clé → la clé ouvre le trou | Reprend l'idée du journal de bord : "quand on mange un insecte, on trouve une clé" |
| 02/12/2026 | 4 salles : chambre → tunnel sombre → tunnel rouge → tunnel pâle, de plus en plus étroites | Du mi-appartement au mi-organe, comme dans le storyboard |
| 02/12/2026 | Mutation progressive : peau verdâtre, yeux noirs, antennes, bras plus longs, perso plus petit | Le corps qui change, sans prévenir |
| 02/12/2026 | Une photo à chaque passage de porte, album à la fin | "Les photos" du storyboard : garder une trace de la transformation |

| 10/12/2026 | **Phase 2** : le jeu s'appelle **Myiase** | Une myiase = des larves de mouches dans un corps vivant |
| 10/12/2026 | 5 salles (tunnels) et 5 persos dessinés, du perso 1 (la fille) au perso 5 (la mouche) | La transformation est dessinée à la main ; le perso change entre les salles |
| 10/12/2026 | Chaque perso est découpé automatiquement en pantin par `outils/generer_persos.gd` | Les épaules arrondies permettent une découpe propre ; les persos 2 à 5 ont 4 jambes |
| 10/12/2026 | Plus de clé ni de porte : 3 mouches avalées → fondu au noir → vidéo de transition (3 s) → fondu au noir → salle suivante | Plus simple et plus cinématographique |
| 10/12/2026 | Écran titre animé (bouton Jouer), vidéo de fin puis retour au titre | Une boucle complète, comme un vrai jeu |
| 10/12/2026 | Menu pause (Échap) : 5 larves dans les trous du ventre (recommencer, continuer, en savoir plus, crédits, bruits) | Le menu fait partie de l'univers dégoûtant du jeu |
| 10/12/2026 | Sons : bourdonnement par mouche, ambiances de plus en plus oppressantes, os et cris pendant les transformations | L'ambiance repose sur le son |
| 10/12/2026 | Police **Space Mono** sur tout le jeu, aucun HUD (ni compteur, ni aide à l'écran) | Rien ne doit casser l'immersion ; les commandes sont dans le menu pause |
| 10/12/2026 | Les persos 1, 2 et 3 ouvrent grand la bouche en avalant (pas les 4 et 5) | Comme dans le premier prototype ; ensuite le visage est trop transformé |
| 10/12/2026 | Bouton « Jouer » en noir, Space Mono fine (Regular) | Plus discret, se fond dans l'image du titre |
| 10/12/2026 | Jouable à la manette : stick gauche / croix = marcher, stick droit = la main (petit point visible), A / RB / RT = détente, Start = pause, B = reprendre, croix + A dans le menu pause | Pouvoir présenter le jeu à l'examen avec une manette |
| 11/12/2026 | Menu pause : la larve 3 s'appelle « Myiase » ; une fois cliquée, son nom s'efface et seul le texte reste (pareil pour Crédits) | Le texte prend toute la place |
| 11/12/2026 | **Screamer de fin** : après la vidéo fin (l'œil suit la mouche), noir, puis le visage surgit avec un cri assourdissant ; il fixe ensuite le joueur 12 s en respirant lourdement, puis retour au titre | Finir sur une vraie peur, qui sort de l'écran |
| 11/12/2026 | Les pupilles du screamer suivent la personne devant l'écran grâce à la webcam (allumée pendant la vidéo fin) ; sans webcam, elles suivent la souris | Le personnage regarde vraiment le joueur. Godot ne lit pas les webcams sous Windows : on passe par ffmpeg, qui doit être installé sur l'ordi de présentation |

## Idées pour la suite (à discuter)
- Placer les sons pas encore utilisés (voir `docs/ressources.md`).
