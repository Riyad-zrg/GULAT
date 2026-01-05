extends Node2D

@onready var bouton_rejouer: Button = $CanvasLayer/Panel/ButtonRejouer
@onready var bouton_menu: Button = $CanvasLayer/Panel/ButtonMenu

func _ready() -> void:
	if bouton_rejouer:
		bouton_rejouer.pressed.connect(_on_bouton_rejouer_pressed)
	
	if bouton_menu:
		bouton_menu.pressed.connect(_on_bouton_menu_pressed)

func _on_bouton_rejouer_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/World.tscn")

func _on_bouton_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/MenuAccueil.tscn")
