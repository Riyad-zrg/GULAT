extends Node2D

@onready var music = $AudioStreamPlayer2D

@onready var menu_param = $CanvasLayer/MenuParam
@onready var canvas_menu_param = menu_param.get_node("CanvasLayer")

@onready var button_param = $CanvasLayer/Panel/ButtonParam
@onready var button_quit = $CanvasLayer/Panel/ButtonQuit
@onready var button_jouer = $CanvasLayer/Panel/ButtonJouer
@onready var button_retour = menu_param.get_node("CanvasLayer/Panel/ButtonRetour")

func _ready():
	canvas_menu_param.visible = false

	music.stream = load("res://Assets/audio/acceuil.mp3")
	music.play()

	button_param.pressed.connect(_on_param_pressed)
	button_quit.pressed.connect(_on_quit_pressed)
	button_jouer.pressed.connect(_on_jouer_pressed)
	button_retour.pressed.connect(_on_retour_pressed)

func _on_param_pressed():
	canvas_menu_param.visible = true

func _on_retour_pressed():
	canvas_menu_param.visible = false

func _on_quit_pressed():
	get_tree().quit()

func _on_jouer_pressed():
	music.stop()
	get_tree().change_scene_to_file("res://Scenes/world.tscn")
