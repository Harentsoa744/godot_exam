extends Control

@onready var bouton_normale: Button = $Panneau/VBoxContainer/LigneBoutons/BoutonNormale
@onready var bouton_difficile: Button = $Panneau/VBoxContainer/LigneBoutons/BoutonDifficile

func _ready() -> void:
	bouton_normale.pressed.connect(commencer.bind(false))
	bouton_difficile.pressed.connect(commencer.bind(true))

	bouton_normale.grab_focus()


func commencer(difficile: bool) -> void:
	if Transition.occupe:
		return

	GameState.reinitialiser()
	GameState.difficile = difficile

	Transition.aller_vers("res://scenes/carte.tscn")
