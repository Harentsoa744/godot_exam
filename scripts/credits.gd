extends Node2D

const TEXTE := """PETIT EXPLORATEUR DE MADAGASCAR

ÉQUIPE

ANDRIAMAMY Harinala · 4263
Creative Director & Programmer

RASAMOELINARISON Harentsoa · 4390
Game Designer & Co-Programmer

RABEZAKAINA Harentsoa · 4021
Art Director & UI/UX Designer


DESSINS ET INTERFACE

Décors du camp, marché, rivière et refuge
Personnages, portraits, objets et illustrations des défis
Ressources du projet et illustration d’accueil fournies par l’équipe
Illustrations assistées par ChatGPT et adaptées pour Godot

Lumière de la réserve, jauge de bruit, étincelles et médailles
Effets dessinés et animés dans Godot


MUSIQUES ET SONS

Source sonore indiquée par l’équipe · OpenGameArt.org
Pistes du projet · intro, marche, planches, rivière
Effets du projet · bonus, obstacle, échec, victoire, victoire du marché
Crissement des cailloux · synthèse originale pour le jeu


MOTEUR ET COURS

Godot Engine · Police par défaut du moteur
Cours « Design et programmation »
Projet de départ et modèles pédagogiques du cours


Misaotra ! Merci d’avoir retrouvé le lémurien."""
var texte := Label.new()

func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("192e2c"))
	texte.text = TEXTE
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.add_theme_font_size_override("font_size",25)
	texte.add_theme_color_override("font_color",Color("ffebc4"))
	texte.size.x = 1280
	texte.position.y = 620
	add_child(texte)
	var retour := Button.new()
	retour.text = "Retour au menu"
	retour.position = Vector2(1030,30)
	retour.custom_minimum_size = Vector2(210,50)
	add_child(retour)
	retour.grab_focus()
	retour.pressed.connect(Transition.aller_vers.bind("res://scenes/accueil.tscn"))

func _process(delta: float) -> void:
	texte.position.y = maxf(360 - texte.size.y, texte.position.y - 62 * delta)
