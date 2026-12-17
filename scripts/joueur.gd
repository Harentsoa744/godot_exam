class_name Joueur
extends CharacterBody2D
## Personnage contrôlé par le joueur (vue de dessus).
## Déplacement : flèches ou ZQSD. Interaction : E, Espace ou Entrée.
## Remplacez le dessin (_draw) par un AnimatedSprite2D pour habiller le personnage.

@export var vitesse := 240.0
@export var couleur := Color("76B729")


func _ready() -> void:
	add_to_group("joueur")
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var zone: Area2D = $ZoneInteraction
	zone.area_entered.connect(_on_zone_area_entered)
	zone.area_exited.connect(_on_zone_area_exited)


func _physics_process(_delta: float) -> void:
	if Dialogue.actif or Transition.occupe:
		velocity = Vector2.ZERO
	else:
		velocity = Input.get_vector("gauche", "droite", "haut", "bas") * vitesse
	move_and_slide()
	if velocity != Vector2.ZERO:
		if abs(velocity.x) > abs(velocity.y):
			direction = 1 if velocity.x < 0 else 2
		else:
			direction = 3 if velocity.y < 0 else 0
	var pose := 0 if velocity == Vector2.ZERO else int(Time.get_ticks_msec()/140.0) % 4
	$Sprite.position.y = -18 + (round(sin(Time.get_ticks_msec()*0.003)*2) if velocity == Vector2.ZERO else 0)
	$Sprite.frame = direction * 5 + pose


func _unhandled_input(event: InputEvent) -> void:
	if Dialogue.actif or Transition.occupe:
		return
	if event.is_action_pressed("interagir"):
		var zone: Area2D = $ZoneInteraction
		for cible in zone.get_overlapping_areas():
			if cible.has_method("interagir"):
				get_viewport().set_input_as_handled()
				cible.interagir()
				return


func _on_zone_area_entered(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(true)


func _on_zone_area_exited(cible: Area2D) -> void:
	if cible.has_method("set_proche"):
		cible.set_proche(false)


var direction := 0
