# DAD-NNN-Alyssia

**Alyssia Makhloufi** · Nouvelles Narrations Numériques 2026-2027

**➜ [Ma fiche pédagogique et mon journal de bord](Fiche%20de%20cours%20-%20Alyssia.md)**

---

## Projet : Myiase

![Écran titre de Myiase](docs/journal/captures/ecran_titre.jpg)

**Myiase** est un jeu d'horreur en 2D. On attrape des mouches, on les avale, et à chaque salle le corps se transforme un peu plus en insecte.

> Une myiase est une infestation causée par des larves de mouches qui se développent dans les tissus d'un organisme vivant.

*Avertissement : horreur corporelle, nudité dessinée, insectes, cris très forts et screamer.*

### Images du jeu

| | |
|---|---|
| ![Salle 1, début de la transformation](docs/journal/captures/jeu_salle_1.jpg) | ![Salle 3, transformation avancée](docs/journal/captures/jeu_salle_3.jpg) |
| ![Salle 5, la mouche](docs/journal/captures/jeu_salle_5.jpg) | ![Menu pause avec les larves](docs/journal/captures/menu_pause.jpg) |
| ![Vidéo de fin](docs/journal/captures/video_fin.jpg) | ![Screamer de fin](docs/journal/captures/screamer.jpg) |

- **Vidéo du jeu :** *lien à venir*
- **Page itch.io :** *lien à venir*

### Installation

![Myiase installé : un écran, une table basse avec la manette et des mouches, un canapé](docs/journal/installation/accrochage_vue_ensemble.jpg)

### Déroulement

1. Dans chaque salle, il faut attraper et avaler 3 mouches.
2. Une courte vidéo montre la transformation, puis on passe à la salle suivante avec un nouveau corps.
3. Après la 5ᵉ salle viennent la vidéo de fin, puis un visage qui fixe la personne devant l'écran.

### Commandes

| Action | Clavier et souris | Manette |
|---|---|---|
| Marcher | Q / D ou flèches | Stick gauche ou croix |
| Bouger la main | Souris | Stick droit |
| Détendre le bras | Clic gauche | A, RB ou RT |
| Pause | Échap | Start |

### Lancer le jeu

1. Installer [Godot 4.7](https://godotengine.org/download).
2. Télécharger ce repo (bouton **Code**, puis **Download ZIP**) et le décompresser.
3. Dans Godot, importer le fichier `project.godot`, puis appuyer sur **F5**.

À la fin du jeu, les yeux du visage suivent la personne grâce à la webcam, si [ffmpeg](https://ffmpeg.org) est installé sur l'ordinateur. Sinon, ils suivent la souris. Aucune image de la webcam n'est enregistrée.

---

## Contenu du repo

| Dossier ou fichier | Contenu |
|---|---|
| [Fiche de cours - Alyssia.md](Fiche%20de%20cours%20-%20Alyssia.md) | Fiche pédagogique, références et journal de bord |
| [docs/carnet_de_design.md](docs/carnet_de_design.md) | Décisions prises pendant la création du jeu |
| [docs/ressources.md](docs/ressources.md) | Liste des images, sons et vidéos du jeu |
| [docs/journal/](docs/journal) | Croquis, recherches, captures et photos |
| [assets/](assets) | Images, sons, vidéos et police du jeu |
| [scenes/](scenes) et [scripts/](scripts) | Scènes et code du jeu (Godot, GDScript) |
| [outils/](outils) | Script qui découpe les dessins en pantins articulés |

## Crédits

Création et direction artistique : Alyssia Makhloufi

Logiciels et ressources : Procreate, Procreate Dreams, Reaper, Godot 4.7, Claude, Pixabay (sons), police Space Mono (licence OFL). Photos de modèles utilisées pour les recherches : Pinterest.
