# Fiche Pédagogique

## Informations étudiant·e

- **Nom :** Makhloufi
- **Prénom :** Alyssia

## Profil et connaissances

### Présentation personnelle

*À compléter*

### Compétences

**CODE CRÉATIF**

Le jeu est codé en GDScript, dans Godot. Voici où trouver chaque notion du cours :

| Notion | Exemple dans le projet |
|---|---|
| Variables | `mangees` compte les mouches avalées, `_vers_bouche` est un booléen ([jeu.gd](scripts/jeu.gd), [perso.gd](scripts/perso.gd)) |
| Conditions | `if mangees >= mouches_par_salle` : la salle est terminée ([jeu.gd](scripts/jeu.gd)) |
| Boucles | `for` pour créer les 3 mouches ([jeu.gd](scripts/jeu.gd)), `while` et `break` pour lire la webcam ([suivi_camera.gd](scripts/suivi_camera.gd)) |
| Listes | `SALLES` et `TRANSITIONS` décrivent les salles dans l'ordre ([jeu.gd](scripts/jeu.gd)) |
| Fonctions | `_reglage()` reçoit un son et renvoie ses réglages ([jeu.gd](scripts/jeu.gd)) |
| Callbacks | le signal `bouchee` appelle `_quand_bouchee()` ([jeu.gd](scripts/jeu.gd)) |
| Objets | chaque mouche est un objet créé avec `Mouche.new()` ([mouche.gd](scripts/mouche.gd)) |

Claude, une intelligence artificielle, fait partie des outils utilisés. Son rôle dans le code : *à compléter*

**GIT ET VERSIONING**

Le repo contient le jeu, les recherches et le journal de bord. Les fichiers sont rangés par type, et [docs/ressources.md](docs/ressources.md) explique le rangement.

**INTERACTIVITÉ ET RENDU TEMPS RÉEL**

Myiase fonctionne en temps réel, au clavier et à la souris ou à la manette. Les décors, les personnages, la mouche et les larves du menu sont dessinés pour le jeu. À la fin, la webcam permet au visage de suivre du regard la personne devant l'écran.

**INSTALLATION ET MISE EN ESPACE**

Voir la partie [Accrochage de rendu](#accrochage-de-rendu).

**PRÉSENTATION ET ARGUMENTATION**

Voir l'argumentaire dans la partie [Références artistiques](#références-artistiques).

## Projets

### Projet 1

![Écran titre de Myiase](docs/journal/captures/ecran_titre.jpg)

#### Sujet du projet

- **Titre du projet :** Myiase
- **Description du projet (environ 150 mots) :**

Myiase est un jeu d'horreur en 2D dans lequel on mange des insectes. Plus on en mange, plus on se transforme soi-même en insecte. Mais pour avancer, on est obligé d'en manger.

Le personnage est une jeune femme, animée comme un pantin désarticulé. Sa main suit la souris ou le stick de la manette, et son bras s'étire pour attraper les mouches. Il faut en avaler trois par salle. Une courte vidéo montre alors la transformation, puis le jeu reprend dans une nouvelle salle, avec un nouveau corps.

Les cinq salles sont des tunnels qui ressemblent à l'intérieur d'un corps. Les cinq personnages vont de la jeune femme à la mouche : des jambes en plus, puis des ailes. Le son devient de plus en plus oppressant et rien ne s'affiche à l'écran, pour ne pas casser l'immersion.

Après la dernière salle, un visage surgit et fixe la personne qui joue.

#### Création des images

**Le personnage.** Il se transforme en cinq étapes. J'ai d'abord noté ce qui change à chaque fois : les jambes et les yeux, puis le torse et les poils, puis la trompe, et enfin les ailes.

![Croquis des étapes de la transformation](docs/journal/transformation/croquis_etapes_transformation.jpg)

![Le personnage vu sous quatre angles](docs/journal/transformation/personnage_4_angles.jpg)

![Les cinq personnages du jeu, dans l'ordre](docs/journal/transformation/les_5_personnages.jpg)

**Les salles.** Voici les cinq décors du jeu, dans l'ordre.

![Les cinq salles du jeu](docs/journal/decors/les_5_salles.jpg)

La dernière salle est l'intérieur d'une bouche. Elle a changé plusieurs fois avant la version du jeu, en bas à droite.

![Les versions successives de la salle 5](docs/journal/decors/salle_5_evolution_bouche.jpg)

**Le titre et l'écran titre.** J'ai comparé plusieurs typographies, puis testé des lettres abîmées et tachées, avec des mouches.

![Essais de typographies pour le titre](docs/journal/titre/essais_typographies.jpg)

![Essai du titre avec des mouches](docs/journal/titre/essai_titre_mouches.jpg)

J'ai essayé plusieurs ambiances pour l'écran titre. Dans le jeu, j'ai gardé le ciel gris-vert et la mouche posée dans l'herbe, avec un seul bouton : « Jouer ».

![Essais pour l'écran titre](docs/journal/titre/essais_ecran_titre.jpg)

**Les autres éléments.** La mouche, des mains, le meuble du prototype et l'image de la vidéo de fin.

| | |
|---|---|
| ![La mouche, avec plusieurs positions d'ailes](docs/journal/recherches/mouche_ailes.jpg) | ![Des mains](docs/journal/recherches/mains.jpg) |
| ![Un motif de mouches répétées](docs/journal/recherches/motif_mouches.jpg) | ![Deux mains ouvertes](docs/journal/recherches/mains_ouvertes.jpg) |
| ![Le meuble de la première salle du prototype](docs/journal/decors/meuble.jpg) | ![L'image de la vidéo de fin](docs/journal/recherches/image_video_fin.jpg) |

#### Thématiques de recherche

- **Thématiques que vous souhaitez explorer :** la transformation du corps, le dérangeant, la mouche et ses larves (le parasite, la décomposition, le cycle de la vie).
- **Pourquoi cette thématique vous intéresse-t-elle ? (environ 100 mots) :** *à compléter*

#### Outils et techniques

- **Outils que vous comptez utiliser (logiciels, langages de programmation, etc.) :** Procreate (dessins), Procreate Dreams (animations), Reaper (son), Godot 4.7 et GDScript (jeu), Claude, Pixabay (banque de sons), Git et GitHub.
- **Techniques spécifiques que vous souhaitez maîtriser ou expérimenter :** animer un dessin comme un pantin articulé, faire suivre la main du joueur par un bras élastique, créer une ambiance par le son, utiliser une webcam dans un jeu.

#### Références artistiques

- **Argumentaire expliquant la pertinence de votre projet (environ 150 mots) :**

Mon objectif est de jouer sur le dérangeant et sur le corps qui change. Dans Myiase, la personne qui joue n'est pas seulement témoin de la transformation : c'est elle qui la provoque, en avalant les mouches. Elle n'a pas d'autre choix pour avancer.

La mouche est associée à la mort, à la maladie et à la corruption. Pourtant, elle participe à la décomposition et au recyclage de la matière organique : elle se nourrit de ce qui meurt et contribue à nourrir ce qui vivra. Le jeu garde cette ambiguïté entre le dégoût et le respect.

Je m'appuie sur des artistes qui inventent des évolutions du vivant, comme C. M. Kosemen, Wayne Barlowe et Dougal Dixon, et sur le jeu Inside, dont l'ambiance passe par le silence et les bruitages plutôt que par des dialogues. Dans Myiase aussi, c'est le son et l'image qui racontent.

- **Références artistiques qui inspirent votre travail (livres, artistes, œuvres, etc.) :**

| Référence | Présentation |
|---|---|
| **C. M. Kosemen** | Chercheur, auteur, artiste et photographe. Il travaille sur les insectes et les animaux, l'évolution spéculative, la peinture surréaliste et le paléo-art. |
| **Inside** (Playdead) | Jeu d'aventure, de plateforme et de réflexion. Son esthétique est minimaliste et lugubre, et son ambiance repose sur les bruitages et le silence. |
| **Alex Ries** | Concepteur artistique de Subnautica. Il a un style de science-fiction, autour de l'évolution d'êtres vivants. |
| **Wayne Barlowe** | Auteur, peintre et concepteur artistique américain de science-fiction et de fantastique. Il crée des paysages et des créatures ésotériques. |
| **Dougal Dixon** | Géologue, paléontologue et auteur écossais. Ses livres imaginent des animaux du futur pour expliquer l'évolution et la sélection naturelle. |
| **Junji Ito** | *À compléter* |
| **Disnovation** | Article à lire. *Titre et lien à compléter* |

## Actions

### Présentation orale d'un sujet artistique ou design (documentation de recherche)

Je n'ai pas fait de présentation orale. Le jeu a été présenté pendant l'accrochage : les personnes sont venues y jouer directement.

### Accrochage de rendu

- **Ce que je présente :** le jeu Myiase, jouable à la manette.
- **Mise en espace (écran, son, place du public) :** la personne qui joue est assise dans un canapé, face à un grand écran. La manette est posée devant elle, sur une table basse. L'écran est placé derrière un support recouvert d'un tissu noir, avec une enceinte de chaque côté. Des mouches et des petits débris sont éparpillés sur la table, sur la manette et jusque sur l'écran : l'univers du jeu déborde dans la pièce.
- **Matériel :** un ordinateur avec ffmpeg installé, un écran, une manette, une webcam et du son.

**Plan de l'installation**

Deux croquis de l'installation : l'écran posé sur un meuble, ou sur un pied.

![Plan de l'installation, deux croquis](docs/journal/installation/plan_installation.jpg)

**Photos de l'accrochage**

![Accrochage, vue d'ensemble](docs/journal/installation/accrochage_vue_ensemble.jpg)

| | |
|---|---|
| ![L'installation vue depuis le canapé](docs/journal/installation/accrochage_depuis_le_canape.jpg) | ![La manette en main, devant l'écran titre](docs/journal/installation/accrochage_public.jpg) |
| ![Le menu pause, manette en main](docs/journal/installation/accrochage_menu_pause.jpg) | ![Une mouche posée dans le coin de l'écran](docs/journal/installation/accrochage_mouche_ecran.jpg) |
| ![Des mouches et des débris autour de la manette](docs/journal/installation/accrochage_manette_mouches.jpg) | ![Le canapé et la table, vus de derrière l'écran](docs/journal/installation/accrochage_derriere_l_ecran.jpg) |

## Planification

### Planning de travail

- **Étape 1 :** du 23 au 24 novembre, recherche d'idées, choix du projet et des références
- **Étape 2 :** 30 novembre, recherche d'un style graphique et débuts sur Godot
- **Étape 3 :** 2 décembre, premier prototype jouable avec 4 salles
- **Étape 4 :** 10 décembre, version complète avec 5 salles, 5 personnages, les vidéos, les sons et les menus
- **Étape 5 :** 11 décembre, screamer de fin et accrochage

## Commentaires et questions

*À compléter*

## Journal de bord

### 11/12/2026

- **Ce que j'ai fait :** le screamer de fin. Un visage surgit avec un cri, puis il respire en fixant la personne qui joue, et ses pupilles la suivent grâce à la webcam. J'ai aussi écrit les textes « Myiase » et « Crédits » du menu pause, et ajouté les commandes à la manette.
- **Problèmes rencontrés :** Godot ne lit pas les webcams sous Windows. Le jeu passe donc par ffmpeg, qui doit être installé sur l'ordinateur.
- **Prochaine étape :** placer les sons qui ne sont pas encore utilisés.
- **Captures / liens :**

![Vidéo de fin](docs/journal/captures/video_fin.jpg)

![Screamer de fin](docs/journal/captures/screamer.jpg)

### 10/12/2026

- **Ce que j'ai fait :** le jeu s'appelle maintenant Myiase. J'ai mis en place les 5 salles, les 5 personnages, les vidéos de transition, l'écran titre, le menu pause et les sons. J'ai retiré les clés et les portes du prototype : c'est plus simple et plus cinématographique. J'ai aussi enlevé tous les textes à l'écran pendant le jeu.
- **Problèmes rencontrés :** Godot ne lit pas les vidéos en .mp4, il a fallu les convertir en .ogv.
- **Prochaine étape :** la fin du jeu.
- **Captures / liens :**

![Salle 1](docs/journal/captures/jeu_salle_1.jpg)

![Salle 3](docs/journal/captures/jeu_salle_3.jpg)

![Salle 5](docs/journal/captures/jeu_salle_5.jpg)

![Menu pause](docs/journal/captures/menu_pause.jpg)

### 08/12/2026

*À compléter*

### 07/12/2026

*À compléter*

### 04/12/2026

*À compléter*

### 03/12/2026

*À compléter*

### 02/12/2026

- **Ce que j'ai fait :** le premier prototype du jeu des insectes, avec mes dessins. Il y a 4 salles et 3 mouches par salle. La dernière mouche donne une clé qui ouvre la suite. Le personnage est mon dessin découpé en pantin, et il change à chaque salle.
- **Problèmes rencontrés :** *à compléter*
- **Prochaine étape :** *à compléter*
- **Captures / liens :** [vidéo du prototype](docs/journal/preview_v0.1.mp4)

![Prototype v0.1](docs/journal/captures/prototype_v0.1.jpg)

### 01/12/2026

*À compléter*

### 30/11/2026

- **Ce que j'ai fait :** j'ai cherché un style en faisant des tests, et j'en ai trouvé un intéressant à exploiter pour le jeu. J'ai commencé Godot. J'essaye de faire un fond pour les pièces. J'avais commencé mes recherches sur la mouche bleue, à voir si je continue ou non.
- **Problèmes rencontrés :** je ne sais pas encore quel type de transformation je souhaite : en insecte, ou juste une transformation un peu dérangeante ?
- **Prochaine étape :** mettre un test en place dans Godot. Il me faut encore le personnage complet, les 4 pièces et le fond de musique.
- **Captures / liens :**

**Croquis et recherches**

![Storyboard du concept](docs/journal/recherches/storyboard_concept.jpg)

![Croquis de la chambre](docs/journal/recherches/croquis_chambre.jpg)

![Croquis de la mouche](docs/journal/recherches/croquis_mouche.jpg)

![Croquis du corps](docs/journal/recherches/croquis_corps.jpg)

![Croquis du personnage et de visages d'insecte](docs/journal/recherches/croquis_perso_et_visages_insecte.jpg)

![Croquis de visages](docs/journal/recherches/croquis_visages.jpg)

![Planche de références de visages](docs/journal/references/planche_references_visages.jpg)

**Photos de modèles, trouvées sur Pinterest**

![Modèle, visage étiré par une main](docs/journal/references/modele_visage.jpg)

![Modèle, main posée sur le torse](docs/journal/references/modele_main_torse.jpg)

**Personnage**

![Étapes du portrait](docs/journal/personnage/portrait_etapes.jpg)

![Portrait peint](docs/journal/personnage/portrait_peint.jpg)

![Portrait sombre](docs/journal/personnage/portrait_sombre.jpg)

![Portrait noir aux lèvres irisées](docs/journal/personnage/portrait_noir_levres_irisees.jpg)

![Personnage bras écartés](docs/journal/personnage/perso_tpose_fond_blanc.jpg)

![Personnage dans la salle](docs/journal/personnage/perso_dans_la_salle.jpg)

**Décors**

![Salle 1 avec le meuble](docs/journal/decors/salle_1_meuble.png)

![Salle 2, tunnel sombre](docs/journal/decors/salle_2_tunnel_sombre.jpg)

![Salle 3, tunnel rouge](docs/journal/decors/salle_3_tunnel_rouge.jpg)

![Salle 4, tunnel pâle](docs/journal/decors/salle_4_tunnel_pale.jpg)

### 27/11/2026

*À compléter*

### 26/11/2026

*À compléter*

### 24/11/2026

- **Ce que j'ai fait :** j'ai choisi, parmi toutes mes idées, celle qui m'inspirait et me plaisait le plus : le jeu des insectes. J'ai commencé à chercher des références artistiques qui pourraient m'aider dans mon travail (voir [Références artistiques](#références-artistiques)).
- **Problèmes rencontrés :** il faut que je trouve un nom.
- **Prochaine étape :** continuer les références, puis chercher un style.

### 23/11/2026

- **Ce que j'ai fait :** après avoir écouté l'énoncé du cours, j'ai commencé à chercher des idées. Plusieurs ébauches en sont sorties, avec une préférence pour la première. Ensuite, Robin nous a appris à utiliser GitHub, MarkText et le terminal, et à faire un repository.
- **Prochaine étape :** choisir une idée.
- **Références données en cours :** Games Without Players, Étienne Mineur, Eniarof, Système K, Royal de Luxe, The Pixel Hunt (Enterre-moi, mon amour).

**Mes idées de départ**

1. **Le partage.** Et si on pouvait scanner un objet, le matérialiser en 3D dans un logiciel et l'ajouter à une bibliothèque, avec la date et une phrase : quel est cet objet, pourquoi l'avoir scanné, comment est-il arrivé dans votre vie ? Cette bibliothèque serait personnelle, mais on pourrait aussi la partager avec le monde et voir l'importance que les gens donnent à certains objets. Est-ce la valeur de l'objet en lui-même ? Le côté nostalgique ou affectif ? Y a-t-il des différences d'une région ou d'un pays à l'autre ? Les objets s'usent, se perdent et s'oublient. Mon but serait d'en avoir une sauvegarde, pour toujours pouvoir les retrouver, et peut-être les imprimer.

2. **La condition des femmes il y a 70 ans.** Avancer sur mon projet personnel, un jeu vidéo de type walking simulator à choix multiples. On incarne une jeune fille de 13 ans. Comment faire les choix que l'on ferait aujourd'hui, et comment auraient-ils été perçus à son époque, avec quelles conséquences ? Le jeu parle de l'importance de la société et de l'État sur la morale, les mœurs, la mentalité et la façon de se comporter.

3. **Les rêves des patients.** Se balader dans un espace de réalité virtuelle en modélisant des rêves. Vous êtes thérapeute, vous écoutez vos patients et vous dessinez, de façon claire ou abstraite, votre interprétation de ce qu'ils disent. L'objectif est de créer une nouvelle œuvre et d'avoir une collection de patients.

4. **Créer son chemin.** Avancer dans un univers (VR ou pas) seulement en créant le chemin. On est dans un vide, avec quelques objets qui flottent autour de nous ou que l'on a déjà sur nous, et on construit un chemin en espérant trouver quelque chose : une planète, ou une porte vers un autre univers. Il faudrait prendre certaines choses ou certains endroits en photo, sous peine de rester bloqué dans une histoire.

5. **Cadavre exquis.** Partager un travail qui passe constamment de main en main, un seul projet en constante évolution, au point où le dessin de départ disparaît. C'est le bateau de Thésée : à partir de combien de planches le bateau d'origine ne l'est-il plus ? Des captures d'écran à intervalle régulier créeraient à la fin une collection.

6. **Le jeu des insectes (idée choisie).** Faire un jeu où l'on mange des insectes, et plus on en mange, plus on se transforme en insecte. Mais pour avancer, on est obligé d'en manger, car chaque insecte donne une clé qui ouvre la prochaine porte. On serait dans un corps d'insecte, sans le savoir. On passe par différentes pièces, mi-appartement mi-organe, de plus en plus petites, jusqu'à sortir de la bouche de l'insecte en étant devenu soi-même un petit insecte. L'objectif est de jouer sur du dérangeant, sur le corps qui change, et de trouver comment jouer un peu comme dans un Cube Escape.

7. **La musique des images.** Créer un logiciel qui fabrique une musique à partir d'une photo, d'une vidéo ou d'un dessin, grâce au contraste de l'image et à une superposition d'instruments. Ou alors un jeu où l'on est une étoile filante : il faut éviter certains objets qui arrêteraient notre course, et foncer dans certaines étoiles ou trous noirs pour ajouter un nouveau son. Plus on continue, plus on va vite et plus le son est fort. Chaque partie serait aléatoire, donc chaque expérience sonore serait nouvelle.
