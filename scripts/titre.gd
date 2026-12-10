extends Control
## L'écran titre : le menu animé (vidéo en boucle), sa musique, et le bouton "Jouer".

const VIDEO := "res://assets/videos/titre.ogv"
const MUSIQUE := "res://assets/sons/mouches/mouche_animation_fond.mp3"
const SCENE_JEU := "res://scenes/jeu.tscn"
const POLICE := preload("res://assets/polices/space_mono/SpaceMono-Regular.ttf")

var _video: VideoStreamPlayer
var _musique: AudioStreamPlayer
var _bouton: Button
var _noir: ColorRect


func _ready() -> void:
	get_tree().paused = false
	set_anchors_preset(Control.PRESET_FULL_RECT)

	_video = VideoStreamPlayer.new()
	_video.stream = load(VIDEO)
	_video.expand = true
	_video.set_anchors_preset(Control.PRESET_FULL_RECT)
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_video.set("loop", true)
	_video.finished.connect(_video.play)  # au cas où la boucle ne serait pas gérée
	add_child(_video)
	_video.play()

	_bouton = Button.new()
	_bouton.text = "Jouer"
	_bouton.flat = true
	_bouton.focus_mode = Control.FOCUS_NONE
	_bouton.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_bouton.add_theme_font_override("font", POLICE)
	_bouton.add_theme_font_size_override("font_size", 60)
	# Texte noir, sans contour ; il s'éclaircit un peu au survol.
	_bouton.add_theme_color_override("font_color", Color(0, 0, 0, 0.95))
	_bouton.add_theme_color_override("font_hover_color", Color(0.22, 0.24, 0.23))
	_bouton.add_theme_color_override("font_pressed_color", Color(0.35, 0.37, 0.36))
	_bouton.add_theme_color_override("font_disabled_color", Color(0, 0, 0, 0.95))
	_bouton.add_theme_constant_override("outline_size", 0)
	_bouton.size = Vector2(320, 110)
	_bouton.position = Vector2(960 - 160, 560)
	_bouton.pressed.connect(_jouer)
	add_child(_bouton)

	_musique = AudioStreamPlayer.new()
	var flux: AudioStream = load(MUSIQUE)
	if flux is AudioStreamMP3:
		flux.loop = true
	_musique.stream = flux
	_musique.volume_db = -80.0
	add_child(_musique)
	_musique.play()

	# Fondu depuis le noir.
	_noir = ColorRect.new()
	_noir.color = Color.BLACK
	_noir.set_anchors_preset(Control.PRESET_FULL_RECT)
	_noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_noir)
	var anim := create_tween().set_parallel()
	anim.tween_property(_noir, "modulate:a", 0.0, 1.2)
	anim.tween_property(_musique, "volume_db", -6.0, 1.5)


## À la manette (A ou Start) ou au clavier (Entrée) : comme un clic sur "Jouer".
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("valider") and not _bouton.disabled:
		_jouer()


func _jouer() -> void:
	if _bouton.disabled:
		return  # déjà lancé (double clic, ou A + Start)
	_bouton.disabled = true
	var anim := create_tween().set_parallel()
	anim.tween_property(_noir, "modulate:a", 1.0, 0.9)
	anim.tween_property(_musique, "volume_db", -60.0, 0.9)
	await anim.finished
	get_tree().change_scene_to_file(SCENE_JEU)
