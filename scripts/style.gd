class_name Style
extends RefCounted
## Style commun du jeu : couleurs et police des titres.
## Les couleurs reprennent le titre de l'accueil (jaune et orange).

const JAUNE := Color("fdd042")
const ORANGE := Color("f7922d")
const BLEU := Color("222E76")
const CHEMINS_POLICE := ["res://fonts/Pixel_Game.otf", "res://fonts/Pixel Game.otf"]

static var _police: Font


## Police pixel du jeu (police par défaut de Godot si le fichier est introuvable).
static func police() -> Font:
	if _police == null:
		for chemin in CHEMINS_POLICE:
			if ResourceLoader.exists(chemin):
				_police = load(chemin)
				break
	if _police == null:
		return ThemeDB.fallback_font
	return _police


## Applique la police pixel à tous les Label et Button du jeu.
static func installer(arbre: SceneTree) -> void:
	var theme := Theme.new()
	theme.default_font = police()
	arbre.root.theme = theme


## Met un Label en « titre » : grosse taille, couleur vive, contour bleu foncé.
static func appliquer_titre(label: Label, couleur: Color, taille: int = 34) -> void:
	label.add_theme_font_size_override("font_size", taille)
	label.add_theme_color_override("font_color", couleur)
	label.add_theme_color_override("font_outline_color", BLEU)
	label.add_theme_constant_override("outline_size", 8)


## Crée un titre coloré au-dessus du Label « info » d'un panneau de minijeu.
static func ajouter_titre(info: Label, texte: String, couleur: Color) -> Label:
	var titre := Label.new()
	titre.text = texte
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.position = Vector2(info.offset_left, 14)
	titre.size = Vector2(info.offset_right - info.offset_left, 50)
	appliquer_titre(titre, couleur, 34)
	info.get_parent().add_child(titre)
	info.offset_top = 70
	info.add_theme_font_size_override("font_size", 22)
	return titre