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

## Idées pour la suite (à discuter)
- Découper le perso en vrais calques séparés (bras, jambes, tête) dans le logiciel de dessin, pour des articulations plus propres.
- Remplacer les mouches dessinées en code par des mouches dessinées à la main (d'après le croquis).
- Des sons : bourdonnement, déglutition, respiration de la salle.
- Des étapes de transformation dessinées à la main (visage insecte du croquis).
