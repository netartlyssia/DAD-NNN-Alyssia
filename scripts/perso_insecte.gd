extends Node2D
## La créature : un pantin articulé fait à partir du dessin
## (assets/images/personnage/perso_tpose_transparent.png).
##
## Le squelette (Skeleton2D + os Bone2D) est rangé dans scenes/perso_insecte.tscn.
## Ce script fait bouger les os, un peu comme des fils de marionnette :
##   - la marche (Q / D), avec le corps qui se penche et rebondit,
##   - la tête qui ballotte et qui a des tics,
##   - le bras qui suit la souris (calcul "IK", voir plus bas),
##   - l'autre bras qui pend mollement, comme un pantin.

## Émis quand la main arrive à la bouche : l'insecte est avalé.
signal bouchee

@export var vitesse: float = 170.0
@export var limite_gauche: float = 100.0
@export var limite_droite: float = 1050.0

@export_group("Bras")
## Plus c'est grand, plus la main suit vite la souris.
@export var raideur_bras: float = 70.0
## Plus c'est petit, plus la main "rebondit" autour de la souris (effet élastique).
@export var amorti_bras: float = 7.0
## Le bras peut s'étirer un peu au-delà de sa taille normale...
@export var etirement_normal: float = 1.3
## ...et beaucoup quand on clique (la "détente").
@export var etirement_detente: float = 2.6

@export_group("Bizarrerie")
## Force des secousses de tête.
@export var force_tics: float = 5.0

## 0 = humaine, 1 = complètement insecte. Le jeu l'augmente à chaque mouche avalée.
var mutation: float = 0.0:
	set(valeur):
		mutation = clampf(valeur, 0.0, 1.0)
		if is_node_ready():
			_appliquer_mutation()

var actif := true

@onready var rig: Node2D = $Rig
@onready var hanches: Bone2D = $Rig/Skeleton2D/Hanches
@onready var torse: Bone2D = $Rig/Skeleton2D/Hanches/Torse
@onready var tete: Bone2D = $Rig/Skeleton2D/Hanches/Torse/Tete
@onready var bouche: Marker2D = $Rig/Skeleton2D/Hanches/Torse/Tete/Bouche
@onready var visage: Node2D = $Rig/Skeleton2D/Hanches/Torse/Tete/VisageMutant
@onready var cuisse_g: Bone2D = $Rig/Skeleton2D/Hanches/CuisseG
@onready var tibia_g: Bone2D = $Rig/Skeleton2D/Hanches/CuisseG/TibiaG
@onready var cuisse_d: Bone2D = $Rig/Skeleton2D/Hanches/CuisseD
@onready var tibia_d: Bone2D = $Rig/Skeleton2D/Hanches/CuisseD/TibiaD

var _bras := {}            # infos sur chaque bras ("G" = gauche, "D" = droite)
var _cote_actif := "D"     # le bras qui suit la souris
var _repos := {}           # rotations "au repos" de chaque os (la pose de départ)

var _vx := 0.0             # vitesse horizontale actuelle
var _accel := 0.0          # accélération (sert à faire ballotter les bras)
var _phase := 0.0          # avance du cycle de marche
var _penche := 0.0         # inclinaison du torse...
var _penche_v := 0.0       # ...et sa vitesse (c'est un "ressort")
var _tete := 0.0
var _tete_v := 0.0
var _tic := 1.0            # temps avant le prochain tic de tête
var _cible := Vector2.ZERO # point que la main essaie d'atteindre (en retard sur la souris)
var _cible_v := Vector2.ZERO
var _detente := 0.0        # temps restant de la détente (clic)
var _vers_bouche := false  # la main ramène un insecte vers la bouche
var _temps_bouche := 0.0
var _ouverture_bouche := 0.0


func _ready() -> void:
	for cote in ["G", "D"]:
		var os_bras: Bone2D = torse.get_node("Bras" + cote)
		var os_avant: Bone2D = os_bras.get_node("AvantBras" + cote)
		var main: Marker2D = os_avant.get_node("Main")
		_bras[cote] = {
			"bras": os_bras, "avant": os_avant, "main": main,
			"l1": os_avant.position.length(),  # longueur du haut du bras (pixels de l'image)
			"l2": main.position.length(),      # longueur avant-bras + main
			"a1": os_bras.global_rotation, "v1": 0.0,
			"a2": os_avant.global_rotation, "v2": 0.0,
		}
	for os in [torse, tete, cuisse_g, tibia_g, cuisse_d, tibia_d]:
		_repos[os] = os.rotation
	_repos[hanches] = hanches.position
	_cible = main_active().global_position
	_appliquer_mutation()


func _unhandled_input(event: InputEvent) -> void:
	# Clic gauche = "détente" : le bras se jette vers la souris en s'étirant.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_detente = 0.4


func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	_marcher(delta)
	_animer_corps(delta, t)
	_animer_bras(delta)
	_ouverture_bouche = move_toward(_ouverture_bouche, 0.0, delta * 1.5)
	visage.ouverture = _ouverture_bouche


# ---------------------------------------------------------------- utilisé par le jeu

## Le point (Marker2D) au bout de la main qui suit la souris.
func main_active() -> Marker2D:
	return _bras[_cote_actif]["main"]


func position_bouche() -> Vector2:
	return bouche.global_position


## Demande à la main de ramener ce qu'elle tient jusqu'à la bouche.
func porter_a_la_bouche() -> void:
	_vers_bouche = true
	_temps_bouche = 0.0


func occupe() -> bool:
	return _vers_bouche


# ---------------------------------------------------------------- la marche

func _marcher(delta: float) -> void:
	var direction: float = Input.get_axis("gauche", "droite") if actif else 0.0
	var ancienne := _vx
	_vx = move_toward(_vx, direction * vitesse, 700.0 * delta)
	_accel = (_vx - ancienne) / maxf(delta, 0.0001)
	position.x += _vx * delta
	if position.x < limite_gauche or position.x > limite_droite:
		position.x = clampf(position.x, limite_gauche, limite_droite)
		_penche_v -= _vx / vitesse * 4.0  # on se cogne au mur : le corps part en arrière
		_vx = 0.0
	_phase += delta * absf(_vx) / vitesse * 8.0


# ---------------------------------------------------------------- le corps

func _animer_corps(delta: float, t: float) -> void:
	var w := absf(_vx) / vitesse  # 0 = immobile, 1 = marche à fond

	# Les hanches rebondissent à chaque pas.
	hanches.position = _repos[hanches] + Vector2(0, -absf(sin(_phase)) * 60.0 * w)

	# Le torse se penche dans le sens de la marche. C'est un RESSORT :
	# il dépasse sa position puis revient, ce qui donne l'effet "pantin mou".
	var cible_penche := _vx / vitesse * 0.22
	_penche_v += ((cible_penche - _penche) * 90.0 - _penche_v * 6.0) * delta
	_penche += _penche_v * delta
	torse.rotation = _repos[torse] + _penche + sin(t * 1.7) * 0.015  # + une légère respiration

	# La tête suit le torse avec du retard, et a des tics (de plus en plus avec la mutation).
	_tic -= delta
	if _tic <= 0.0:
		_tic = randf_range(0.6, 3.0) * (1.0 - mutation * 0.7)
		_tete_v += randf_range(-1.0, 1.0) * force_tics * (0.4 + mutation)
	_tete_v += ((-_penche * 0.9 - _tete) * 60.0 - _tete_v * 5.0) * delta
	_tete = clampf(_tete + _tete_v * delta, -1.2, 1.2)
	tete.rotation = _repos[tete] + _tete

	# Les jambes se balancent comme des ciseaux ; le genou plie vers l'arrière.
	var balance := sin(_phase) * 0.38 * w
	var sens := signf(_vx)
	cuisse_g.rotation = _repos[cuisse_g] + balance
	cuisse_d.rotation = _repos[cuisse_d] - balance
	tibia_g.rotation = _repos[tibia_g] + maxf(0.0, sin(_phase + 1.3)) * 0.45 * w * sens
	tibia_d.rotation = _repos[tibia_d] + maxf(0.0, -sin(_phase + 1.3)) * 0.45 * w * sens


# ---------------------------------------------------------------- les bras

func _animer_bras(delta: float) -> void:
	var souris := get_global_mouse_position()
	# Le bras actif est celui du côté de la souris (pas pendant qu'on mange).
	if not _vers_bouche:
		if souris.x > tete.global_position.x + 25.0:
			_cote_actif = "D"
		elif souris.x < tete.global_position.x - 25.0:
			_cote_actif = "G"

	_detente = maxf(_detente - delta, 0.0)
	var cible := souris
	var raideur := raideur_bras
	var amorti := amorti_bras
	if _detente > 0.0:
		raideur *= 5.0
		amorti *= 2.2
	if _vers_bouche:
		cible = bouche.global_position
		raideur *= 3.0
		amorti *= 1.8
		_temps_bouche += delta

	# La main ne va pas directement à la souris : elle est tirée par un ressort.
	_cible_v += ((cible - _cible) * raideur - _cible_v * amorti) * delta
	_cible += _cible_v * delta

	var etirement_max := etirement_detente if _detente > 0.0 else etirement_normal + mutation * 0.6
	for cote in _bras:
		if cote == _cote_actif:
			_suivre_cible(_bras[cote], cote, etirement_max, delta)
		else:
			_pendre(_bras[cote], cote, delta)

	# La main est arrivée à la bouche (ou presque) : on avale !
	if _vers_bouche:
		var distance := main_active().global_position.distance_to(bouche.global_position)
		if distance < 40.0 * scale.x or _temps_bouche > 0.9:
			_vers_bouche = false
			_ouverture_bouche = 1.0
			_tete_v += randf_range(-4.0, 4.0) - 3.0  # la tête part en arrière
			bouchee.emit()


## IK = "cinématique inverse" : on connaît le point à atteindre (la cible)
## et on calcule les angles de l'épaule et du coude pour que la main y arrive.
## C'est le théorème d'Al-Kashi (loi des cosinus) sur le triangle épaule-coude-main.
func _suivre_cible(b: Dictionary, cote: String, etirement_max: float, delta: float) -> void:
	var echelle: float = rig.global_scale.x
	var l1: float = b["l1"] * echelle
	var l2: float = b["l2"] * echelle
	var os_bras: Bone2D = b["bras"]
	var os_avant: Bone2D = b["avant"]
	var epaule := os_bras.global_position
	var vers_cible := _cible - epaule
	var d := vers_cible.length()
	var angle_bras := vers_cible.angle()
	var etirement := 1.0
	if d >= l1 + l2:
		# Trop loin : le bras est tendu... et s'étire (c'est là que ça devient bizarre).
		etirement = clampf((d - l1) / l2, 1.0, etirement_max)
	else:
		d = maxf(d, absf(l1 - l2) + 0.01)
		var cos_epaule := clampf((l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d), -1.0, 1.0)
		var signe := 1.0 if cote == "D" else -1.0  # pour que le coude plie vers le bas
		angle_bras += acos(cos_epaule) * signe
	var coude := epaule + Vector2.from_angle(angle_bras) * l1
	var angle_avant := (_cible - coude).angle()
	os_bras.global_rotation = angle_bras
	os_avant.global_rotation = angle_avant
	os_avant.scale.x = lerpf(os_avant.scale.x, etirement, 1.0 - exp(-12.0 * delta))
	# On mémorise, pour que le bras parte de là quand il redeviendra mou.
	b["a1"] = angle_bras
	b["a2"] = angle_avant
	b["v1"] = 0.0
	b["v2"] = 0.0


## Le bras inactif pend comme celui d'un pantin : deux ressorts (épaule et coude)
## qui le ramènent vers le bas, secoués par les mouvements du corps.
func _pendre(b: Dictionary, cote: String, delta: float) -> void:
	var dehors := 0.22 if cote == "D" else -0.22
	var a1: float = b["a1"]
	var v1: float = b["v1"]
	var a2: float = b["a2"]
	var v2: float = b["v2"]
	v1 += (wrapf(PI / 2.0 - dehors - a1, -PI, PI) * 25.0 - v1 * 3.0 + _accel * 0.012) * delta
	a1 += v1 * delta
	v2 += (wrapf(a1 + dehors * 0.6 - a2, -PI, PI) * 30.0 - v2 * 3.5 + _accel * 0.015) * delta
	a2 += v2 * delta
	b["a1"] = a1
	b["v1"] = v1
	b["a2"] = a2
	b["v2"] = v2
	var os_avant: Bone2D = b["avant"]
	(b["bras"] as Bone2D).global_rotation = a1
	os_avant.global_rotation = a2
	os_avant.scale.x = lerpf(os_avant.scale.x, 1.0 + mutation * 0.3, 1.0 - exp(-4.0 * delta))


# ---------------------------------------------------------------- la mutation

func _appliquer_mutation() -> void:
	# La peau devient verdâtre, et le visage se transforme (voir visage_mutant.gd).
	rig.modulate = Color.WHITE.lerp(Color(0.62, 0.7, 0.5), mutation)
	visage.mutation = mutation
