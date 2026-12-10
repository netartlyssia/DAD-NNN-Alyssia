extends Node2D
## Une mouche (dessin assets/images/mouche/ : ailes levées / ailes baissées).
## Elle vole au hasard dans sa zone, bourdonne, et FUIT quand la main approche.

enum Etat { VOLE, TENUE }

const IMAGES := [
	preload("res://assets/images/mouche/mouche_1.png"),
	preload("res://assets/images/mouche/mouche_2.png"),
]

## Taille du dessin dans le jeu.
@export var taille: float = 0.055
@export var vitesse: float = 200.0
## Distance à laquelle la mouche sent la main et s'enfuit.
@export var distance_fuite: float = 180.0

var etat := Etat.VOLE
var zone := Rect2(220, 160, 1480, 560)  # où elle a le droit de voler
var menace := Vector2(-9999, -9999)     # position de la main (le jeu la met à jour)
var main_suivie: Node2D = null          # la main qui la tient
var bourdonnement: AudioStream = null   # le son de cette mouche (donné par le jeu)

var _sprite: Sprite2D
var _son: AudioStreamPlayer2D
var _cible := Vector2.ZERO
var _vitesse_actuelle := Vector2.ZERO
var _t := 0.0


func _ready() -> void:
	z_index = 10  # devant le personnage
	_sprite = Sprite2D.new()
	_sprite.texture = IMAGES[0]
	_sprite.scale = Vector2.ONE * taille
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_sprite)
	if bourdonnement:
		_son = AudioStreamPlayer2D.new()
		_son.stream = bourdonnement
		_son.volume_db = -8.0
		_son.max_distance = 2600.0
		add_child(_son)
		_son.play(randf() * 1.5)
	_t = randf() * 10.0
	_nouvelle_cible()


func est_libre() -> bool:
	return etat == Etat.VOLE


func attraper(main: Node2D) -> void:
	etat = Etat.TENUE
	main_suivie = main
	if _son:
		_son.pitch_scale = 1.4  # elle se débat : le bourdonnement s'affole


func _nouvelle_cible() -> void:
	_cible = Vector2(randf_range(zone.position.x, zone.end.x), randf_range(zone.position.y, zone.end.y))


func _process(delta: float) -> void:
	_t += delta
	# Battement d'ailes : on alterne les deux dessins (plus vite quand elle est tenue).
	var cadence := 26.0 if etat == Etat.VOLE else 40.0
	_sprite.texture = IMAGES[int(_t * cadence) % 2]

	if etat == Etat.TENUE:
		# Elle se débat dans la main.
		if is_instance_valid(main_suivie):
			global_position = main_suivie.global_position + Vector2(sin(_t * 41.0), cos(_t * 37.0)) * 4.0
		return

	var vers_cible := _cible - position
	if vers_cible.length() < 40.0 or randf() < delta * 0.3:
		_nouvelle_cible()
	var voulue := vers_cible.normalized() * vitesse
	voulue += Vector2(sin(_t * 6.3), cos(_t * 8.1)) * 130.0  # zigzag
	# Fuite : plus la main est proche, plus elle s'éloigne vite.
	var fuite := position - menace
	if fuite.length() < distance_fuite:
		voulue += fuite.normalized() * 300.0 * (1.0 - fuite.length() / distance_fuite)
	_vitesse_actuelle = _vitesse_actuelle.lerp(voulue, 3.0 * delta)
	position = (position + _vitesse_actuelle * delta).clamp(zone.position, zone.end)
	# Le dessin regarde vers la gauche : on le retourne quand elle va à droite.
	if absf(_vitesse_actuelle.x) > 20.0:
		_sprite.flip_h = _vitesse_actuelle.x > 0.0
