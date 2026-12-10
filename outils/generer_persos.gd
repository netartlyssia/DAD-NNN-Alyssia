extends SceneTree
## OUTIL (pas utilisé pendant le jeu) : fabrique les 5 pantins
## scenes/persos/perso_1.tscn … perso_5.tscn à partir des dessins assets/images/persos/.
##
## Pour le relancer (si un dessin change), dans un terminal :
##   Godot_console.exe --headless --path <dossier du projet> --script res://outils/generer_persos.gd
##
## PRINCIPE
##   Chaque morceau du corps (tête, torse, bras, avant-bras, cuisses, tibias, ailes)
##   est un Polygon2D qui "découpe" une zone du dessin, accroché à un os (Bone2D).
##   Toutes les coordonnées ci-dessous sont en pixels du dessin (2480 x 3508).
##
##   Les découpes entre un bras et le torse, ou entre deux jambes, passent
##   AUTOMATIQUEMENT dans le vide (la transparence) qui les sépare : on donne
##   juste un "guide" approximatif, et l'outil cherche le trou le plus proche
##   ligne par ligne. Là où le bras touche le corps (l'épaule), on coupe en ligne droite.

const ORIGINE := Vector2(1200, 3290)  # entre les pieds = le point posé au sol
const ECHELLE := 0.21                  # taille du dessin dans le jeu
const LARGEUR := 2480.0
const HAUTEUR := 3508.0
const LOIN := 20000.0

# ------------------------------------------------------------------ les 5 persos

const TETE := {"cou": Vector2(1200, 560), "sommet": Vector2(1200, 80), "bouche": Vector2(1198, 465)}

## Jambes du perso 1 (2 jambes).
const JAMBES_2 := [
	{"nom": "G", "hanche": Vector2(1055, 1610), "genou": Vector2(1015, 2380), "cheville": Vector2(985, 3050)},
	{"nom": "D", "hanche": Vector2(1340, 1610), "genou": Vector2(1335, 2380), "cheville": Vector2(1355, 3050)},
]
const COUPE_ENTRE_JAMBES := [Vector2(1197, 1500), Vector2(1197, 1588), Vector2(1190, 1800), Vector2(1183, 2000),
	Vector2(1173, 2400), Vector2(1175, 2800), Vector2(1155, 3250), Vector2(1155, 3510)]

## Jambes des persos 2 à 4 (4 jambes : une paire "arrière" de chaque côté).
const JAMBES_4 := [
	{"nom": "ArrG", "hanche": Vector2(855, 1620), "genou": Vector2(695, 2360), "cheville": Vector2(700, 3020)},
	{"nom": "G", "hanche": Vector2(1055, 1610), "genou": Vector2(1015, 2380), "cheville": Vector2(985, 3050)},
	{"nom": "D", "hanche": Vector2(1340, 1610), "genou": Vector2(1335, 2380), "cheville": Vector2(1355, 3050)},
	{"nom": "ArrD", "hanche": Vector2(1527, 1620), "genou": Vector2(1612, 2360), "cheville": Vector2(1600, 3020)},
]
const COUPES_4 := [
	[Vector2(935, 1450), Vector2(932, 1600), Vector2(925, 1750), Vector2(921, 1800), Vector2(896, 2000),
		Vector2(855, 2400), Vector2(841, 2800), Vector2(801, 3250), Vector2(801, 3510)],
	COUPE_ENTRE_JAMBES,
	[Vector2(1452, 1450), Vector2(1452, 1600), Vector2(1453, 1750), Vector2(1449, 1850), Vector2(1454, 2000),
		Vector2(1479, 2400), Vector2(1490, 2800), Vector2(1480, 3250), Vector2(1480, 3510)],
]

const PERSOS := {
	1: {
		"tete": TETE,
		"bras_g": {"epaule": Vector2(982, 690), "coude": Vector2(910, 1110), "main": Vector2(832, 1790),
			"haut": Vector2(945, 560), "aisselle": Vector2(1018, 780),
			"guide": [Vector2(1018, 800), Vector2(1000, 1000), Vector2(950, 1300), Vector2(910, 1500), Vector2(905, 1800), Vector2(905, 1880)]},
		"bras_d": {"epaule": Vector2(1488, 690), "coude": Vector2(1525, 1110), "main": Vector2(1550, 1840),
			"haut": Vector2(1505, 560), "aisselle": Vector2(1452, 880),
			"guide": [Vector2(1451, 900), Vector2(1456, 1000), Vector2(1476, 1300), Vector2(1486, 1500), Vector2(1475, 1700), Vector2(1466, 1880)]},
		"bassin": [Vector2(930, 1570), Vector2(1100, 1615), Vector2(1197, 1588), Vector2(1300, 1615), Vector2(1470, 1570)],
		"centre_hanches": Vector2(1200, 1600),
		"jambes": JAMBES_2, "coupes": [COUPE_ENTRE_JAMBES],
	},
	2: {
		"tete": TETE,
		"bras_g": {"epaule": Vector2(962, 690), "coude": Vector2(757, 1090), "main": Vector2(520, 1700),
			"haut": Vector2(935, 560), "aisselle": Vector2(1008, 735),
			"guide": [Vector2(1004, 750), Vector2(962, 900), Vector2(909, 1100), Vector2(869, 1200), Vector2(777, 1300),
				Vector2(705, 1500), Vector2(650, 1700), Vector2(640, 1880)]},
		"bras_d": {"epaule": Vector2(1490, 690), "coude": Vector2(1615, 1090), "main": Vector2(1748, 1780),
			"haut": Vector2(1530, 560), "aisselle": Vector2(1450, 735),
			"guide": [Vector2(1448, 750), Vector2(1456, 800), Vector2(1474, 900), Vector2(1488, 1000), Vector2(1502, 1100),
				Vector2(1524, 1200), Vector2(1585, 1300), Vector2(1623, 1400), Vector2(1644, 1500), Vector2(1654, 1600),
				Vector2(1663, 1700), Vector2(1669, 1880)]},
		"bassin": [Vector2(930, 1580), Vector2(1100, 1615), Vector2(1197, 1588), Vector2(1300, 1615), Vector2(1470, 1580)],
		"centre_hanches": Vector2(1200, 1600),
		"jambes": JAMBES_4, "coupes": COUPES_4,
	},
	3: {
		"tete": TETE,
		"bras_g": {"epaule": Vector2(962, 690), "coude": Vector2(757, 1090), "main": Vector2(520, 1700),
			"haut": Vector2(935, 560), "aisselle": Vector2(995, 735),
			"guide": [Vector2(992, 750), Vector2(972, 800), Vector2(930, 900), Vector2(905, 1000), Vector2(882, 1100),
				Vector2(860, 1200), Vector2(800, 1250), Vector2(777, 1300), Vector2(724, 1400), Vector2(705, 1500),
				Vector2(665, 1600), Vector2(643, 1700), Vector2(640, 1880)]},
		"bras_d": {"epaule": Vector2(1490, 690), "coude": Vector2(1615, 1090), "main": Vector2(1748, 1780),
			"haut": Vector2(1535, 560), "aisselle": Vector2(1488, 780),
			"guide": [Vector2(1492, 800), Vector2(1523, 900), Vector2(1535, 1000), Vector2(1540, 1100), Vector2(1530, 1200),
				Vector2(1585, 1300), Vector2(1623, 1400), Vector2(1644, 1500), Vector2(1654, 1600), Vector2(1663, 1700),
				Vector2(1669, 1880)]},
		"bassin": [Vector2(930, 1580), Vector2(1100, 1615), Vector2(1197, 1588), Vector2(1300, 1615), Vector2(1470, 1580)],
		"centre_hanches": Vector2(1200, 1600),
		"jambes": JAMBES_4, "coupes": COUPES_4,
	},
	4: {
		"tete": TETE,
		"bras_g": {"epaule": Vector2(962, 690), "coude": Vector2(757, 1090), "main": Vector2(520, 1700),
			"haut": Vector2(930, 560), "aisselle": Vector2(958, 770),
			"guide": [Vector2(955, 800), Vector2(921, 900), Vector2(902, 1000), Vector2(880, 1100), Vector2(860, 1200),
				Vector2(764, 1300), Vector2(718, 1400), Vector2(703, 1500), Vector2(662, 1600), Vector2(640, 1700),
				Vector2(640, 1880)]},
		"bras_d": {"epaule": Vector2(1490, 690), "coude": Vector2(1615, 1090), "main": Vector2(1748, 1780),
			"haut": Vector2(1535, 560), "aisselle": Vector2(1498, 785),
			"guide": [Vector2(1502, 800), Vector2(1537, 900), Vector2(1544, 1000), Vector2(1541, 1100), Vector2(1530, 1200),
				Vector2(1598, 1300), Vector2(1635, 1400), Vector2(1661, 1500), Vector2(1660, 1600), Vector2(1665, 1700),
				Vector2(1670, 1880)]},
		"bassin": [Vector2(930, 1580), Vector2(1100, 1615), Vector2(1197, 1588), Vector2(1300, 1615), Vector2(1470, 1580)],
		"centre_hanches": Vector2(1200, 1600),
		"jambes": JAMBES_4, "coupes": COUPES_4,
	},
	5: {
		# La tête descend devant la poitrine (la trompe) : contour fait à la main.
		"tete": {"cou": Vector2(1220, 600), "sommet": Vector2(1220, 150), "bouche": Vector2(1227, 785),
			"contour": [Vector2(790, -10), Vector2(1480, -10), Vector2(1480, 470), Vector2(1430, 560), Vector2(1385, 680),
				Vector2(1295, 815), Vector2(1165, 815), Vector2(1075, 680), Vector2(1030, 560), Vector2(960, 480),
				Vector2(955, 440), Vector2(790, 405)]},
		"ailes": {
			"G": {"pivot": Vector2(985, 560), "bout": Vector2(250, 220),
				"contour": [Vector2(-10, -10), Vector2(985, -10), Vector2(985, 560), Vector2(895, 700), Vector2(840, 800),
					Vector2(785, 900), Vector2(-10, 900)]},
			"D": {"pivot": Vector2(1495, 560), "bout": Vector2(2250, 180),
				"contour": [Vector2(1495, -10), Vector2(2490, -10), Vector2(2490, 900), Vector2(1778, 900), Vector2(1710, 800),
					Vector2(1640, 700), Vector2(1495, 560)]},
		},
		"bras_g": {"epaule": Vector2(975, 650), "coude": Vector2(775, 1040), "main": Vector2(515, 1700),
			"haut": Vector2(1015, 560), "aisselle": Vector2(942, 790),
			"guide": [Vector2(937, 800), Vector2(894, 900), Vector2(878, 1000), Vector2(866, 1100), Vector2(800, 1200),
				Vector2(747, 1300), Vector2(696, 1400), Vector2(674, 1500), Vector2(648, 1600), Vector2(629, 1700),
				Vector2(630, 1880)]},
		"bras_d": {"epaule": Vector2(1525, 650), "coude": Vector2(1800, 1000), "main": Vector2(2165, 1630),
			"haut": Vector2(1475, 560), "aisselle": Vector2(1565, 770),
			"guide": [Vector2(1582, 800), Vector2(1640, 900), Vector2(1660, 1000), Vector2(1685, 1100), Vector2(1750, 1200),
				Vector2(1850, 1300), Vector2(1880, 1400), Vector2(1900, 1500), Vector2(1950, 1600), Vector2(1900, 1700),
				Vector2(1900, 1880)]},
		"bassin": [Vector2(800, 1700), Vector2(1100, 1770), Vector2(1195, 1755), Vector2(1300, 1770), Vector2(1600, 1700)],
		"centre_hanches": Vector2(1200, 1760),
		"jambes": [
			{"nom": "ArrG", "hanche": Vector2(800, 1790), "genou": Vector2(695, 2360), "cheville": Vector2(700, 3020)},
			{"nom": "G", "hanche": Vector2(1035, 1780), "genou": Vector2(1015, 2380), "cheville": Vector2(985, 3050)},
			{"nom": "D", "hanche": Vector2(1345, 1780), "genou": Vector2(1335, 2380), "cheville": Vector2(1355, 3050)},
			{"nom": "ArrD", "hanche": Vector2(1555, 1790), "genou": Vector2(1612, 2360), "cheville": Vector2(1600, 3020)},
		],
		"coupes": [
			[Vector2(915, 1640), Vector2(915, 1800), Vector2(906, 1900), Vector2(896, 2000), Vector2(855, 2400),
				Vector2(841, 2800), Vector2(801, 3250), Vector2(801, 3510)],
			[Vector2(1195, 1650), Vector2(1195, 1760), Vector2(1190, 1800), Vector2(1183, 2000), Vector2(1173, 2400),
				Vector2(1175, 2800), Vector2(1155, 3250), Vector2(1155, 3510)],
			[Vector2(1450, 1640), Vector2(1452, 1800), Vector2(1458, 1900), Vector2(1454, 2000), Vector2(1479, 2400),
				Vector2(1490, 2800), Vector2(1480, 3250), Vector2(1480, 3510)],
		],
	},
}

## Les persos dont la bouche s'ouvre en avalant (scripts/bouche.gd), et où sont leurs lèvres.
## (Pas les persos 4 et 5 : leur visage est trop transformé.)
const BOUCHES_QUI_S_OUVRENT := {1: Vector2(1200, 465), 2: Vector2(1200, 465), 3: Vector2(1200, 465)}

## Ordre d'affichage : plus le nombre est grand, plus le morceau passe devant.
## (Toujours positif ou nul : un nombre négatif ferait passer le morceau derrière le décor.)
const Z_AILES := 0
const Z_JAMBES_ARRIERE := 1
const Z_JAMBES := 2
const Z_TORSE := 3
const Z_TETE := 5
const Z_BRAS := 6

var image: Image
var texture: Texture2D
var racine: Node2D
var globaux := {}  # pour chaque os : sa position/rotation dans l'espace du dessin


func _init() -> void:
	# Sécurité : si le script du personnage ne se charge pas, on ne fabrique rien
	# (sinon les pantins seraient enregistrés sans leur script, et le jeu serait cassé).
	var script_perso: GDScript = load("res://scripts/perso.gd")
	if script_perso == null or not script_perso.can_instantiate():
		push_error("scripts/perso.gd ne se charge pas : corrige-le avant de relancer cet outil.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://scenes/persos"))
	for numero in PERSOS:
		_fabriquer(numero, PERSOS[numero])
	quit()


func _fabriquer(numero: int, c: Dictionary) -> void:
	var chemin_image := "res://assets/images/persos/perso_%d.png" % numero
	texture = load(chemin_image)
	image = Image.load_from_file(ProjectSettings.globalize_path(chemin_image))
	globaux.clear()

	racine = Node2D.new()
	racine.name = "Perso%d" % numero
	racine.set_script(load("res://scripts/perso.gd"))
	var rig := Node2D.new()
	rig.name = "Rig"
	rig.scale = Vector2(ECHELLE, ECHELLE)
	rig.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_ajouter(racine, rig)
	var squelette := Skeleton2D.new()
	squelette.name = "Skeleton2D"
	_ajouter(rig, squelette)
	globaux[squelette] = Transform2D.IDENTITY

	# ---------------------------------------------------------------- les zones
	var t: Dictionary = c["tete"]
	var cou: Vector2 = t["cou"]
	var bg: Dictionary = c["bras_g"]
	var bd: Dictionary = c["bras_d"]

	var zone_tete: PackedVector2Array
	if t.has("contour"):
		zone_tete = PackedVector2Array(t["contour"])
	else:
		zone_tete = _rect(-10, -10, LARGEUR + 10, cou.y)

	var zones_ailes := {}
	if c.has("ailes"):
		for cote in c["ailes"]:
			zones_ailes[cote] = _moins(PackedVector2Array(c["ailes"][cote]["contour"]), zone_tete)

	# Bras gauche : tout ce qui est à gauche de la ligne de découpe.
	var ligne_g := _ligne_bras(bg, true)
	var zone_bras_g := ligne_g.duplicate()
	zone_bras_g.insert(0, Vector2(-10, (bg["haut"] as Vector2).y))
	var ligne_d := _ligne_bras(bd, false)
	var zone_bras_d := ligne_d.duplicate()
	zone_bras_d.insert(0, Vector2(LARGEUR + 10, (bd["haut"] as Vector2).y))
	for cote in zones_ailes:
		zone_bras_g = _moins(zone_bras_g, zones_ailes[cote])
		zone_bras_d = _moins(zone_bras_d, zones_ailes[cote])
	if t.has("contour"):
		zone_bras_g = _moins(zone_bras_g, zone_tete)
		zone_bras_d = _moins(zone_bras_d, zone_tete)

	# Le "milieu" = tout ce qui n'est ni tête, ni bras, ni ailes (le torse + les jambes).
	# (Quand la tête a un contour fait main, le milieu part du haut de l'image :
	#  les épaules du perso 5 sont plus hautes que son cou.)
	var haut_milieu := -10.0 if t.has("contour") else cou.y
	var milieu := _rect(-10, haut_milieu, LARGEUR + 10, HAUTEUR + 10)
	if t.has("contour"):
		milieu = _moins(milieu, zone_tete)
	milieu = _moins(milieu, zone_bras_g)
	milieu = _moins(milieu, zone_bras_d)
	for cote in zones_ailes:
		milieu = _moins(milieu, zones_ailes[cote])

	# Le bassin sépare le torse (au-dessus) des jambes (en dessous).
	var bassin: Array = c["bassin"]
	var dessus_bassin := PackedVector2Array([Vector2(-10, -10), Vector2(LARGEUR + 10, -10), Vector2(LARGEUR + 10, (bassin[-1] as Vector2).y)])
	for i in range(bassin.size() - 1, -1, -1):
		dessus_bassin.append(bassin[i])
	dessus_bassin.append(Vector2(-10, (bassin[0] as Vector2).y))
	var zone_torse := _inter(milieu, dessus_bassin)
	# Les jambes commencent 50 pixels plus haut, cachées sous le torse : pas de trou quand elles bougent.
	var dessous_bassin := PackedVector2Array([Vector2(-10, (bassin[0] as Vector2).y - 50)])
	for p in bassin:
		dessous_bassin.append((p as Vector2) + Vector2(0, -50))
	dessous_bassin.append(Vector2(LARGEUR + 10, (bassin[-1] as Vector2).y - 50))
	dessous_bassin.append(Vector2(LARGEUR + 10, HAUTEUR + 10))
	dessous_bassin.append(Vector2(-10, HAUTEUR + 10))
	var zone_jambes := _inter(milieu, dessous_bassin)

	# ---------------------------------------------------------------- les os
	var centre: Vector2 = c["centre_hanches"]
	var hanches := _os(squelette, "Hanches", centre, centre + Vector2(0, -150))
	var torse := _os(hanches, "Torse", centre, cou)
	var tete := _os(torse, "Tete", cou, t["sommet"])
	var bras_g := _os(torse, "BrasG", bg["epaule"], bg["coude"])
	var avant_g := _os(bras_g, "AvantBrasG", bg["coude"], bg["main"])
	var bras_d := _os(torse, "BrasD", bd["epaule"], bd["coude"])
	var avant_d := _os(bras_d, "AvantBrasD", bd["coude"], bd["main"])

	# ---------------------------------------------------------------- les morceaux
	_morceau(torse, "DessinTorse", zone_torse, Z_TORSE)
	_morceau(tete, "DessinTete", zone_tete, Z_TETE)
	_bras(bras_g, avant_g, "G", zone_bras_g, bg)
	_bras(bras_d, avant_d, "D", zone_bras_d, bd)

	var jambes: Array = c["jambes"]
	var coupes: Array = c["coupes"]
	for i in jambes.size():
		var j: Dictionary = jambes[i]
		var zone := zone_jambes
		if i > 0:
			zone = _moins(zone, _a_gauche_de(_ligne_auto(coupes[i - 1], 10)))
		if i < jambes.size() - 1:
			zone = _inter(zone, _a_gauche_de(_ligne_auto(coupes[i], 10)))
		var nom: String = j["nom"]
		var cuisse := _os(hanches, "Cuisse" + nom, j["hanche"], j["genou"])
		var tibia := _os(cuisse, "Tibia" + nom, j["genou"], j["cheville"])
		var z := Z_JAMBES_ARRIERE if nom.begins_with("Arr") else Z_JAMBES
		var demi := _demi_plan(j["genou"], (j["cheville"] as Vector2) - (j["hanche"] as Vector2))
		_morceau(cuisse, "DessinCuisse" + nom, _moins(zone, demi), z)
		_morceau(tibia, "DessinTibia" + nom, _inter(zone, demi), z)

	if c.has("ailes"):
		for cote in c["ailes"]:
			var a: Dictionary = c["ailes"][cote]
			var aile := _os(torse, "Aile" + cote, a["pivot"], a["bout"])
			_morceau(aile, "DessinAile" + cote, zones_ailes[cote], Z_AILES)

	_repere(avant_g, "Main", bg["main"])
	_repere(avant_d, "Main", bd["main"])
	_repere(tete, "Bouche", t["bouche"])

	if BOUCHES_QUI_S_OUVRENT.has(numero):
		var bouche := Node2D.new()
		bouche.name = "BoucheOuverte"
		bouche.set_script(load("res://scripts/bouche.gd"))
		bouche.set("centre", BOUCHES_QUI_S_OUVRENT[numero])
		bouche.z_index = Z_TETE  # même niveau que la tête, mais dessinée après : par-dessus
		bouche.transform = (globaux[tete] as Transform2D).affine_inverse() * Transform2D(0.0, -ORIGINE)
		_ajouter(tete, bouche)

	var scene := PackedScene.new()
	scene.pack(racine)
	var chemin := "res://scenes/persos/perso_%d.tscn" % numero
	var erreur := ResourceSaver.save(scene, chemin)
	print(chemin, " enregistré, code : ", erreur)
	racine.free()


## Coupe un bras en deux au coude : le haut du bras, puis l'avant-bras avec la main.
func _bras(os_bras: Bone2D, os_avant: Bone2D, cote: String, zone: PackedVector2Array, b: Dictionary) -> void:
	var demi := _demi_plan(b["coude"], (b["main"] as Vector2) - (b["epaule"] as Vector2))
	_morceau(os_bras, "DessinBras" + cote, _moins(zone, demi), Z_BRAS)
	_morceau(os_avant, "DessinAvantBras" + cote, _inter(zone, demi), Z_BRAS)


## La ligne de découpe d'un bras : en haut de l'épaule, droit jusqu'à l'aisselle,
## puis dans le vide entre le bras et le corps, puis vers le bord de l'image.
func _ligne_bras(b: Dictionary, gauche: bool) -> PackedVector2Array:
	var ligne := PackedVector2Array([b["haut"], b["aisselle"]])
	ligne.append_array(_ligne_auto(b["guide"], 10))
	var fin: Vector2 = ligne[ligne.size() - 1]
	ligne.append(Vector2(-10.0 if gauche else LARGEUR + 10.0, fin.y + 20.0))
	return ligne


## Suit un guide (de haut en bas) et, à chaque ligne de pixels, cale la découpe
## au milieu du vide (transparence) le plus proche.
func _ligne_auto(guide: Array, pas: int) -> PackedVector2Array:
	var y0 := int((guide[0] as Vector2).y)
	var y1 := int((guide[-1] as Vector2).y)
	var xs: Array[float] = []
	var ys: Array[float] = []
	for y in range(y0, y1 + 1, pas):
		var g := _x_du_guide(guide, y)
		xs.append(_milieu_du_vide(g, y))
		ys.append(y)
	# Lissage (médiane de 5) pour éviter les zigzags dus aux poils.
	var ligne := PackedVector2Array()
	for i in xs.size():
		var voisins: Array[float] = []
		for k in range(maxi(0, i - 2), mini(xs.size(), i + 3)):
			voisins.append(xs[k])
		voisins.sort()
		ligne.append(Vector2(voisins[voisins.size() / 2], ys[i]))
	return ligne


func _x_du_guide(guide: Array, y: float) -> float:
	for i in guide.size() - 1:
		var a: Vector2 = guide[i]
		var b: Vector2 = guide[i + 1]
		if y <= b.y:
			if is_equal_approx(a.y, b.y):
				return a.x
			return lerpf(a.x, b.x, clampf((y - a.y) / (b.y - a.y), 0.0, 1.0))
	return (guide[-1] as Vector2).x


func _transparent(x: int, y: int) -> bool:
	if x < 0 or y < 0 or x >= image.get_width() or y >= image.get_height():
		return true
	return image.get_pixel(x, y).a < 0.1


func _milieu_du_vide(g: float, y: int) -> float:
	var yi := clampi(y, 0, image.get_height() - 1)
	var depart := -1
	for d in 61:
		if _transparent(int(g) + d, yi):
			depart = int(g) + d
			break
		if _transparent(int(g) - d, yi):
			depart = int(g) - d
			break
	if depart < 0:
		return g  # pas de vide (les poils touchent le corps) : on coupe sur le guide
	var a := depart
	while a > depart - 300 and _transparent(a - 1, yi):
		a -= 1
	var b := depart
	while b < depart + 300 and _transparent(b + 1, yi):
		b += 1
	if b - a <= 120:
		return (a + b) / 2.0
	return clampf(g, a + 30.0, b - 30.0)


# ---------------------------------------------------------------- géométrie

func _rect(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])


## Tout ce qui est à gauche d'une ligne qui descend du haut en bas.
func _a_gauche_de(ligne: PackedVector2Array) -> PackedVector2Array:
	var zone := ligne.duplicate()
	zone.insert(0, Vector2(-10, ligne[0].y))
	zone.append(Vector2(-10, ligne[ligne.size() - 1].y))
	return zone


## Le demi-plan "au-delà" d'une ligne qui passe par p, perpendiculaire à la direction donnée.
func _demi_plan(p: Vector2, direction: Vector2) -> PackedVector2Array:
	var n := direction.normalized()
	var t := Vector2(-n.y, n.x)
	return PackedVector2Array([p + t * LOIN, p + t * LOIN + n * LOIN, p - t * LOIN + n * LOIN, p - t * LOIN])


func _aire(p: PackedVector2Array) -> float:
	var s := 0.0
	for i in p.size():
		var a := p[i]
		var b := p[(i + 1) % p.size()]
		s += a.x * b.y - b.x * a.y
	return absf(s) / 2.0


## Garde le plus grand morceau (les petits îlots, comme un poil isolé, sont ignorés).
func _plus_grand(polys: Array) -> PackedVector2Array:
	var meilleur := PackedVector2Array()
	for p in polys:
		var poly: PackedVector2Array = p
		if _aire(poly) > _aire(meilleur):
			meilleur = poly
	return meilleur


func _moins(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	var resultat := Geometry2D.clip_polygons(a, b)
	for p in resultat:
		if Geometry2D.is_polygon_clockwise(p) and resultat.size() > 1:
			push_error("Découpe avec un trou : une zone est entièrement à l'intérieur d'une autre.")
	return _plus_grand(resultat)


func _inter(a: PackedVector2Array, b: PackedVector2Array) -> PackedVector2Array:
	return _plus_grand(Geometry2D.intersect_polygons(a, b))


# ---------------------------------------------------------------- construction de la scène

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


func _morceau(os: Node, nom: String, contour: PackedVector2Array, ordre: int) -> void:
	if contour.size() < 3:
		push_error("Morceau vide : " + nom)
		return
	var forme := Polygon2D.new()
	forme.name = nom
	forme.polygon = contour
	forme.uv = contour  # même contour dans l'image = on affiche exactement ce morceau
	forme.texture = texture
	forme.z_index = ordre
	forme.transform = (globaux[os] as Transform2D).affine_inverse() * Transform2D(0.0, -ORIGINE)
	_ajouter(os, forme)


func _repere(os: Node, nom: String, position_image: Vector2) -> void:
	var repere := Marker2D.new()
	repere.name = nom
	repere.position = (globaux[os] as Transform2D).affine_inverse() * (position_image - ORIGINE)
	_ajouter(os, repere)
