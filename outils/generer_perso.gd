extends SceneTree
## OUTIL (pas utilisé pendant le jeu) : fabrique scenes/perso_insecte.tscn,
## c'est-à-dire le squelette de la créature, à partir du dessin PNG.
##
## Pour le relancer (si le dessin change), dans un terminal :
##   Godot_console.exe --headless --path <dossier du projet> --script res://outils/generer_perso.gd
##
## Principe : chaque morceau du corps est un Polygon2D qui "découpe" une zone
## du dessin (comme des ciseaux), accroché à un os (Bone2D).
## Toutes les coordonnées sont en pixels de l'image d'origine (2480 x 3508).

const IMAGE := "res://assets/images/personnage/perso_tpose_transparent.png"
const ORIGINE := Vector2(1200, 3290)  # entre les deux pieds = le point posé au sol
const ECHELLE := 0.14                  # taille du dessin dans le jeu

var texture: Texture2D
var racine: Node2D
var globaux := {}  # pour chaque os : sa position/rotation dans l'espace du dessin


func _init() -> void:
	texture = load(IMAGE)
	racine = Node2D.new()
	racine.name = "PersoInsecte"
	racine.set_script(load("res://scripts/perso_insecte.gd"))

	var rig := Node2D.new()
	rig.name = "Rig"
	rig.scale = Vector2(ECHELLE, ECHELLE)
	rig.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_ajouter(racine, rig)
	var squelette := Skeleton2D.new()
	squelette.name = "Skeleton2D"
	_ajouter(rig, squelette)
	globaux[squelette] = Transform2D.IDENTITY

	# --- Les os : (parent, nom, début de l'os, fin de l'os) ---
	var hanches := _os(squelette, "Hanches", Vector2(1200, 1600), Vector2(1200, 1450))
	var torse := _os(hanches, "Torse", Vector2(1200, 1600), Vector2(1197, 560))
	var tete := _os(torse, "Tete", Vector2(1195, 560), Vector2(1195, 60))
	var bras_g := _os(torse, "BrasG", Vector2(1085, 612), Vector2(640, 605))
	var avant_g := _os(bras_g, "AvantBrasG", Vector2(640, 605), Vector2(0, 651))
	var bras_d := _os(torse, "BrasD", Vector2(1420, 628), Vector2(1840, 620))
	var avant_d := _os(bras_d, "AvantBrasD", Vector2(1840, 620), Vector2(2434, 662))
	var cuisse_g := _os(hanches, "CuisseG", Vector2(1050, 1610), Vector2(1010, 2420))
	var tibia_g := _os(cuisse_g, "TibiaG", Vector2(1010, 2420), Vector2(980, 3200))
	var cuisse_d := _os(hanches, "CuisseD", Vector2(1345, 1610), Vector2(1345, 2420))
	var tibia_d := _os(cuisse_d, "TibiaD", Vector2(1345, 2420), Vector2(1355, 3200))

	# --- Les morceaux du dessin : (os, nom, contour dans l'image, ordre d'affichage) ---
	_morceau(cuisse_g, "DessinCuisseG", [Vector2(915, 1555), Vector2(1180, 1555), Vector2(1135, 2475), Vector2(925, 2475)], 0)
	_morceau(tibia_g, "DessinTibiaG", [Vector2(925, 2415), Vector2(1105, 2415), Vector2(1030, 3320), Vector2(845, 3320)], 0)
	_morceau(cuisse_d, "DessinCuisseD", [Vector2(1220, 1555), Vector2(1470, 1555), Vector2(1440, 2475), Vector2(1260, 2475)], 0)
	_morceau(tibia_d, "DessinTibiaD", [Vector2(1262, 2415), Vector2(1430, 2415), Vector2(1450, 3320), Vector2(1275, 3320)], 0)
	_morceau(torse, "DessinTorse", [
		Vector2(1000, 495), Vector2(1450, 495), Vector2(1455, 560), Vector2(1462, 720),
		Vector2(1470, 1300), Vector2(1462, 1560), Vector2(1250, 1650), Vector2(1200, 1615),
		Vector2(1150, 1650), Vector2(925, 1600), Vector2(950, 1300), Vector2(1012, 720), Vector2(1000, 560)], 1)
	_morceau(tete, "DessinTete", [Vector2(975, 40), Vector2(1465, 40), Vector2(1465, 548), Vector2(1000, 548)], 2)
	_morceau(bras_g, "DessinBrasG", [Vector2(1115, 522), Vector2(1000, 532), Vector2(630, 538), Vector2(630, 672), Vector2(1005, 702), Vector2(1095, 705)], 3)
	_morceau(avant_g, "DessinAvantBrasG", [Vector2(690, 540), Vector2(300, 560), Vector2(0, 620), Vector2(0, 705), Vector2(300, 668), Vector2(690, 672)], 3)
	_morceau(bras_d, "DessinBrasD", [Vector2(1385, 515), Vector2(1870, 540), Vector2(1870, 705), Vector2(1470, 750), Vector2(1390, 735)], 3)
	_morceau(avant_d, "DessinAvantBrasD", [Vector2(1800, 545), Vector2(2200, 590), Vector2(2480, 640), Vector2(2480, 690), Vector2(2200, 690), Vector2(1800, 705)], 3)

	# --- Des repères invisibles (Marker2D) ---
	_repere(avant_g, "Main", Vector2(15, 650))
	_repere(avant_d, "Main", Vector2(2420, 662))
	_repere(tete, "Bouche", Vector2(1198, 470))

	# --- Le calque qui dessine la transformation du visage ---
	var visage := Node2D.new()
	visage.name = "VisageMutant"
	visage.set_script(load("res://scripts/visage_mutant.gd"))
	visage.z_index = 5
	_attacher_dans_l_espace_image(tete, visage)

	var scene := PackedScene.new()
	scene.pack(racine)
	var erreur := ResourceSaver.save(scene, "res://scenes/perso_insecte.tscn")
	print("perso_insecte.tscn enregistré, code : ", erreur)
	quit()


func _ajouter(parent: Node, enfant: Node) -> void:
	parent.add_child(enfant)
	enfant.owner = racine


func _os(parent: Node, nom: String, debut: Vector2, fin: Vector2) -> Bone2D:
	var os := Bone2D.new()
	os.name = nom
	var global := Transform2D((fin - debut).angle(), debut - ORIGINE)
	globaux[os] = global
	os.transform = (globaux[parent] as Transform2D).affine_inverse() * global
	os.rest = os.transform
	os.set_autocalculate_length_and_angle(false)
	os.set_length(debut.distance_to(fin))
	os.set_bone_angle(0.0)
	_ajouter(parent, os)
	return os


## Place un nœud pour que ses coordonnées locales soient celles de l'image.
func _attacher_dans_l_espace_image(os: Node, noeud: Node2D) -> void:
	noeud.transform = (globaux[os] as Transform2D).affine_inverse() * Transform2D(0.0, -ORIGINE)
	_ajouter(os, noeud)


func _morceau(os: Node, nom: String, contour: Array, ordre: int) -> void:
	var forme := Polygon2D.new()
	forme.name = nom
	var points := PackedVector2Array(contour)
	forme.polygon = points
	forme.uv = points  # même contour dans l'image = on affiche exactement ce morceau
	forme.texture = texture
	forme.z_index = ordre
	_attacher_dans_l_espace_image(os, forme)


func _repere(os: Node, nom: String, position_image: Vector2) -> void:
	var repere := Marker2D.new()
	repere.name = nom
	repere.position = (globaux[os] as Transform2D).affine_inverse() * (position_image - ORIGINE)
	_ajouter(os, repere)
