extends Node2D
## Le personnage : un pantin articulé découpé dans le dessin (assets/images/persos/perso_X.png).
##
## Les 5 pantins (scenes/persos/perso_1.tscn … perso_5.tscn) sont fabriqués par
## outils/generer_persos.gd. Ce script fait bouger leurs os, comme des fils de marionnette :
##   - la marche (Q / D ou flèches), avec le corps qui se penche et rebondit,
##     sur 2 jambes… ou 4 (les jambes "arrière" bougent en décalé, comme un insecte),
##   - la tête qui ballotte et qui a des tics,
##   - le bras qui suit la souris (calcul "IK", voir plus bas),
##   - l'autre bras qui pend mollement, comme un pantin,
##   - les ailes qui frémissent (perso 5),
##   - la bouche qui s'ouvre en avalant (persos 1, 2 et 3).

## Émis quand la main arrive à la bouche : la mouche est avalée.
signal bouchee

@export var vitesse: float = 280.0
@export var limite_gauche: float = 160.0
@export var limite_droite: float = 1760.0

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
@export var force_tics: float = 3.0

var actif := true

@onready var rig: Node2D = $Rig
@onready var hanches: Bone2D = $Rig/Skeleton2D/Hanches
@onready var torse: Bone2D = $Rig/Skeleton2D/Hanches/Torse
@onready var tete: Bone2D = $Rig/Skeleton2D/Hanches/Torse/Tete
@onready var bouche: Marker2D = $Rig/Skeleton2D/Hanches/Torse/Tete/Bouche
## La bouche qui s'ouvre en avalant (seulement les persos 1, 2 et 3 : sinon, rien).
@onready var bouche_ouverte: Node2D = get_node_or_null("Rig/Skeleton2D/Hanches/Torse/Tete/BoucheOuverte")

var _bras := {}            # infos sur chaque bras ("G" = gauche, "D" = droite)
var _jambes := []          # chaque jambe : cuisse, tibia, décalage du pas
var _ailes := []           # os des ailes (perso 5)
var _cote_actif := "D"     # le bras qui suit la souris
var _repos := {}           # rotations "au repos" de chaque os (la pose du dessin)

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
var _vers_bouche := false  # la main ramène une mouche vers la bouche
var _temps_bouche := 0.0


func _ready() -> void:
	for cote in ["G", "D"]:
		var os_bras: Bone2D = torse.get_node("Bras" + cote)
		var os_avant: Bone2D = os_bras.get_node("AvantBras" + cote)
		var main: Marker2D = os_avant.get_node("Main")
		_bras[cote] = {
			"bras": os_bras, "avant": os_avant, "main": main,
			"l1": os_avant.position.length(),  # longueur du haut du bras (pixels du dessin)
			"l2": main.position.length(),      # longueur avant-bras + main
			"a1": os_bras.global_rotation, "v1": 0.0,
			"a2": os_avant.global_rotation, "v2": 0.0,
			# La pose du dessin : le bras qui pend revient vers elle.
			"repos1": os_bras.global_rotation, "repos2": os_avant.global_rotation,
		}
	# Les jambes : celles de devant marchent en alternance (G / D) ;
	# celles de derrière sont en décalé, comme les pattes d'un insecte.
	var decalages := {"G": 0.0, "D": PI, "ArrG": PI, "ArrD": 0.0}
	for enfant in hanches.get_children():
		if enfant is Bone2D and enfant.name.begins_with("Cuisse"):
			var nom := String(enfant.name).trim_prefix("Cuisse")
			var tibia: Bone2D = enfant.get_node("Tibia" + nom)
			_jambes.append({"cuisse": enfant, "tibia": tibia, "decalage": decalages.get(nom, 0.0)})
			_repos[enfant] = enfant.rotation
			_repos[tibia] = tibia.rotation
	for cote in ["G", "D"]:
		var aile := torse.get_node_or_null("Aile" + cote)
		if aile:
			_ailes.append(aile)
			_repos[aile] = aile.rotation
	for os in [torse, tete]:
		_repos[os] = os.rotation
	_repos[hanches] = hanches.position
	_cible = main_active().global_position


func _unhandled_input(event: InputEvent) -> void:
	# "Détente" (clic gauche, ou A / RB / RT à la manette) : le bras se jette vers le pointeur en s'étirant.
	if actif and event.is_action_pressed("detente"):
		_detente = 0.4


func _process(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	_marcher(delta)
	_animer_corps(delta, t)
	_animer_bras(delta)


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


## Le pointeur = la souris, ou le point déplacé au stick droit (voir scripts/pointeur.gd).
## (On passe par /root/Pointeur plutôt que par son nom : l'outil generer_persos.gd
##  relit ce script sans charger les autoloads.)
func _pointeur() -> Vector2:
	var p := get_node_or_null("/root/Pointeur")
	if p:
		return p.position_pointeur
	return get_global_mouse_position()


# ---------------------------------------------------------------- la marche

func _marcher(delta: float) -> void:
	var direction: float = Input.get_axis("gauche", "droite") if actif else 0.0
	var ancienne := _vx
	_vx = move_toward(_vx, direction * vitesse, 1150.0 * delta)
	_accel = (_vx - ancienne) / maxf(delta, 0.0001)
	position.x += _vx * delta
	if position.x < limite_gauche or position.x > limite_droite:
		position.x = clampf(position.x, limite_gauche, limite_droite)
		_penche_v -= _vx / vitesse * 4.0  # on se cogne au bord : le corps part en arrière
		_vx = 0.0
	_phase += delta * absf(_vx) / vitesse * 8.0


# ---------------------------------------------------------------- le corps

func _animer_corps(delta: float, t: float) -> void:
	var w := absf(_vx) / vitesse  # 0 = immobile, 1 = marche à fond

	# Les hanches rebondissent à chaque pas.
	hanches.position = _repos[hanches] + Vector2(0, -absf(sin(_phase)) * 60.0 * w)

	# Le torse se penche dans le sens de la marche. C'est un RESSORT :
	# il dépasse sa position puis revient, ce qui donne l'effet "pantin mou".
	var cible_penche := _vx / vitesse * 0.18
	_penche_v += ((cible_penche - _penche) * 90.0 - _penche_v * 6.0) * delta
	_penche += _penche_v * delta
	torse.rotation = _repos[torse] + _penche + sin(t * 1.7) * 0.015  # + une légère respiration

	# La tête suit le torse avec du retard, et a des tics.
	_tic -= delta
	if _tic <= 0.0:
		_tic = randf_range(0.6, 3.0)
		_tete_v += randf_range(-1.0, 1.0) * force_tics
	_tete_v += ((-_penche * 0.9 - _tete) * 60.0 - _tete_v * 5.0) * delta
	_tete = clampf(_tete + _tete_v * delta, -0.3, 0.3)
	tete.rotation = _repos[tete] + _tete

	# Les jambes se balancent comme des ciseaux ; le genou plie vers l'arrière.
	var sens := signf(_vx)
	for j in _jambes:
		var p: float = _phase + j["decalage"]
		var cuisse: Bone2D = j["cuisse"]
		var tibia: Bone2D = j["tibia"]
		cuisse.rotation = _repos[cuisse] + sin(p) * 0.3 * w
		tibia.rotation = _repos[tibia] + maxf(0.0, sin(p + 1.3)) * 0.4 * w * sens

	# Les ailes frémissent, et battent plus fort quand on marche.
	for i in _ailes.size():
		var aile: Bone2D = _ailes[i]
		var signe := -1.0 if i == 0 else 1.0
		aile.rotation = _repos[aile] + signe * (sin(t * 38.0) * (0.04 + 0.1 * w) + sin(t * 2.1) * 0.05)


# ---------------------------------------------------------------- les bras

func _animer_bras(delta: float) -> void:
	var souris := _pointeur()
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
	if not actif and not _vers_bouche:
		cible = main_active().global_position  # immobile : la main ne cherche plus la souris

	# La main ne va pas directement à la souris : elle est tirée par un ressort.
	_cible_v += ((cible - _cible) * raideur - _cible_v * amorti) * delta
	_cible += _cible_v * delta

	var etirement_max := etirement_detente if _detente > 0.0 else etirement_normal
	for cote in _bras:
		if cote == _cote_actif and (actif or _vers_bouche):
			_suivre_cible(_bras[cote], cote, etirement_max, delta)
		else:
			_pendre(_bras[cote], delta)

	# La main est arrivée à la bouche (ou presque) : on avale !
	if _vers_bouche:
		var distance := main_active().global_position.distance_to(bouche.global_position)
		if distance < 65.0 or _temps_bouche > 0.9:
			_vers_bouche = false
			if bouche_ouverte:
				bouche_ouverte.ouverture = 1.0  # la bouche s'ouvre en grand
			_tete_v += randf_range(-3.0, 3.0) - 2.0  # la tête part en arrière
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
## qui le ramènent vers sa pose du dessin, secoués par les mouvements du corps.
func _pendre(b: Dictionary, delta: float) -> void:
	var a1: float = b["a1"]
	var v1: float = b["v1"]
	var a2: float = b["a2"]
	var v2: float = b["v2"]
	var repos1: float = b["repos1"] + _penche
	var pli: float = b["repos2"] - b["repos1"]
	v1 += (wrapf(repos1 - a1, -PI, PI) * 25.0 - v1 * 3.0 + _accel * 0.008) * delta
	a1 += v1 * delta
	v2 += (wrapf(a1 + pli - a2, -PI, PI) * 30.0 - v2 * 3.5 + _accel * 0.01) * delta
	a2 += v2 * delta
	b["a1"] = a1
	b["v1"] = v1
	b["a2"] = a2
	b["v2"] = v2
	var os_avant: Bone2D = b["avant"]
	(b["bras"] as Bone2D).global_rotation = a1
	os_avant.global_rotation = a2
	os_avant.scale.x = lerpf(os_avant.scale.x, 1.0, 1.0 - exp(-4.0 * delta))
