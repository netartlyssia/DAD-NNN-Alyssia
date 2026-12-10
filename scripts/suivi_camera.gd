extends Node
## Suivi de la personne devant l'écran avec la webcam (pour les yeux du screamer).
##
## Godot ne sait pas lire une webcam sous Windows : on lance donc ffmpeg (le même outil
## que pour convertir les vidéos), qui envoie au jeu de toutes petites images en noir et
## blanc (80 x 60). On regarde ce qui bouge d'une image à l'autre et on en déduit où se
## trouve la personne. Rien n'est enregistré, les images sont oubliées aussitôt.
##
## ffmpeg doit être installé sur l'ordinateur (ou ffmpeg.exe posé à côté du jeu).
## Sans ffmpeg ou sans webcam, `actif` reste faux et les yeux suivent la souris à la place.

## Nom exact de la webcam à utiliser ("" = choisie toute seule, une webcam USB de préférence).
const NOM_CAMERA := ""
## Mettre à false si les yeux regardent du mauvais côté.
const MIROIR := true

const L := 80
const H := 60
const SEUIL := 22        # différence de gris à partir de laquelle un pixel "bouge"
const PIXELS_MIN := 12   # nombre de pixels qui bougent pour qu'on croie à un mouvement

## Position de la personne : (0, 0) en haut à gauche de l'écran, (1, 1) en bas à droite.
var cible := Vector2(0.5, 0.45)
## Vrai quand la webcam envoie bien des images.
var actif := false

var _pid := -1
var _fil: Thread
var _arret := false
var _verrou := Mutex.new()
var _cible_fil := Vector2(0.5, 0.45)
var _images := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fil = Thread.new()
	_fil.start(_boucle)


func _process(delta: float) -> void:
	_verrou.lock()
	var c := _cible_fil
	actif = _images > 0
	_verrou.unlock()
	cible = cible.lerp(c, 1.0 - exp(-6.0 * delta))


func _exit_tree() -> void:
	arreter()


## Éteint la webcam (appelé tout seul quand le noeud disparaît).
func arreter() -> void:
	_arret = true
	if _pid > 0:
		OS.kill(_pid)
		_pid = -1
	if _fil and _fil.is_started():
		_fil.wait_to_finish()


# ------------------------------------------------------------ dans un fil à part

func _boucle() -> void:
	var ffmpeg := _trouver_ffmpeg()
	var camera := NOM_CAMERA if NOM_CAMERA != "" else _choisir_camera(ffmpeg)
	if camera == "" or _arret:
		print("Suivi caméra : pas de webcam trouvée (ou ffmpeg absent).")
		return
	var args := ["-hide_banner", "-loglevel", "error", "-fflags", "nobuffer",
		"-f", "dshow", "-i", "video=" + camera,
		"-vf", "fps=20,scale=%d:%d,format=gray" % [L, H], "-f", "rawvideo", "-"]
	var p := OS.execute_with_pipe(ffmpeg, args)
	if p.is_empty():
		print("Suivi caméra : impossible de lancer ffmpeg.")
		return
	_pid = p["pid"]
	var tuyau: FileAccess = p["stdio"]
	var avant := PackedByteArray()
	var morceau := PackedByteArray()
	while not _arret:
		var image := PackedByteArray()
		while image.size() < L * H and not _arret:
			morceau = tuyau.get_buffer(L * H - image.size())
			if morceau.is_empty():
				_arret = true  # ffmpeg s'est arrêté
				break
			image.append_array(morceau)
		if image.size() < L * H:
			break
		if avant.size() == L * H:
			_analyser(avant, image)
		avant = image
		_verrou.lock()
		_images += 1
		_verrou.unlock()


## Compare deux images : le centre de ce qui a bougé donne la position de la personne.
## Si rien ne bouge, on garde la dernière position (la personne n'a pas bougé).
func _analyser(avant: PackedByteArray, image: PackedByteArray) -> void:
	var somme := Vector2.ZERO
	var poids := 0.0
	var n := 0
	for y in H:
		for x in L:
			var i := y * L + x
			var d := absi(image[i] - avant[i])
			if d > SEUIL:
				somme += Vector2(x, y) * d
				poids += d
				n += 1
	if n < PIXELS_MIN:
		return
	var c := somme / poids / Vector2(L - 1, H - 1)
	if MIROIR:
		c.x = 1.0 - c.x
	_verrou.lock()
	_cible_fil = _cible_fil.lerp(c, 0.5)
	_verrou.unlock()


func _trouver_ffmpeg() -> String:
	var a_cote := OS.get_executable_path().get_base_dir().path_join("ffmpeg.exe")
	if FileAccess.file_exists(a_cote):
		return a_cote
	var projet := ProjectSettings.globalize_path("res://ffmpeg.exe")
	if FileAccess.file_exists(projet):
		return projet
	return "ffmpeg"  # celui installé sur l'ordinateur


## Demande à ffmpeg la liste des webcams et en choisit une (une webcam USB plutôt que
## celle intégrée à l'ordinateur portable, si les deux sont branchées).
func _choisir_camera(ffmpeg: String) -> String:
	var sortie := []
	OS.execute(ffmpeg, ["-hide_banner", "-list_devices", "true", "-f", "dshow", "-i", "dummy"], sortie, true)
	var noms: Array[String] = []
	var re := RegEx.create_from_string("\"([^\"]+)\" \\(video\\)")
	for bloc in sortie:
		for m in re.search_all(str(bloc)):
			noms.append(m.get_string(1))
	if noms.is_empty():
		return ""
	for nom in noms:
		var n := nom.to_lower()
		if not ("integrated" in n or "truevision" in n or "intégrée" in n or "built-in" in n or "facetime" in n):
			return nom
	return noms[0]
