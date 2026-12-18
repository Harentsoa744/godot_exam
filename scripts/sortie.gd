class_name Sortie
extends Area2D
## Passage vers une autre scène. Se déclenche quand le joueur entre dans la zone.
##
## destination      : scène à rejoindre (fichier .tscn)
## point_arrivee    : nom du Marker2D où apparaît le joueur dans cette scène
## drapeau_requis   : drapeau à posséder pour passer (vide = toujours ouvert)
## message_bloque   : réplique affichée quand le passage est fermé

@export_file("*.tscn") var destination := ""
@export var point_arrivee := "Depart"
@export var libelle := "Sortie"
@export var drapeau_requis := ""
@export var message_bloque := "Ce passage est fermé pour le moment."
@export var taille := Vector2(160, 160)


func _ready() -> void:
	var forme: CollisionShape2D = $Forme
	var rectangle := RectangleShape2D.new()
	rectangle.size = taille
	forme.shape = rectangle
	body_entered.connect(_on_body_entered)
	queue_redraw()


func _on_body_entered(corps: Node2D) -> void:
	if not corps.is_in_group("joueur"):
		return
	if drapeau_requis != "" and not GameState.a_drapeau(drapeau_requis):
		Dialogue.dire("", message_bloque)
		return
	if destination == "":
		Dialogue.dire("", "Ce lieu reste à construire.")
		return
	GameState.point_arrivee = point_arrivee
	Transition.aller_vers(destination)


# Pictogrammes dessinés sur une grille de pixels, centrés sur le passage.
const MOTIFS = {
	"Marché": ["..RRWWRRWWRR..",".RRRWWRRWWRRR.","RRRRWWRRWWRRRR",".B..........B.",".B..G..Y....B.",".B.GGGYYY...B.",".BBBBBBBBBBBB.",".B..........B."],
	"Rivière": ["....CCCC......",".....CCCCC....","......CCCC....","BBBBBBBBBBBBBB","BWWWWWWWWWWWWB","BBBBBBBBBBBBBB",".....CCCC.....","...CCCCC......","..CCCC........"],
	"Colline": ["........W.....",".......WWW....","......WGGGW...","...G.GGGGGGG..","..GGGGGGGGGGG.",".GGGGGGGGGGGGG","GGGGGGGGGGGGGG"],
	"Retour à la carte": ["....WW..WW....","WWWWWWWWWWWWWW","WGGGWWGGWWWGGW","WGGWWWWGGWGGGW","WWWWWBBWWWWWWW","WWWBBBBBBWWWWW","WWWWWBBWWBWWWW","WWWWWWWWWBWWWW","WWWWWWBBBBWWWW","WW..WWWWWW..WW"],
	"Refuge": ["......BB......",".....BBBB.....","....BBBBBB....","...BBBBBBBB...","..BBBBBBBBBB..","...WGGWWGGW...","...WGGWWGGW...","...WWWBBWWW...","...WWWBBWWW..."]
}
const COULEURS = {"B":"795032","W":"ffedc2","R":"d74d34","G":"568644","Y":"f3b83a","C":"3489bf"}
func _draw() -> void:
	var motif: Array = MOTIFS.get(libelle,MOTIFS["Retour à la carte"])
	var origine := Vector2(-28, -motif.size()*2)
	for ligne in motif.size():
		for colonne in motif[ligne].length():
			var couleur: String = motif[ligne][colonne]
			if couleur != ".":
				var pixel := Rect2(origine + Vector2(colonne,ligne)*4,Vector2(4,4))
				draw_rect(pixel.grow(2),Color("423426"))
	for ligne in motif.size():
		for colonne in motif[ligne].length():
			var couleur: String = motif[ligne][colonne]
			if couleur != ".":
				draw_rect(Rect2(origine + Vector2(colonne,ligne)*4,Vector2(4,4)),Color(COULEURS[couleur]))
