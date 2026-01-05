extends Node2D

@onready var personnage: CharacterBody2D = get_node("/root/World/Personnage")
@onready var player2: CharacterBody2D = get_node("/root/World/personnage2")
@onready var gui: Node = get_node("/root/World/GUI")

const FALL_LIMIT: float = 1000.0
const MENU_END_SCENE = preload("res://Scenes/MenuEnd.tscn")

var game_over_triggered: bool = false

func _ready() -> void:
	pass

func _process(_delta: float) -> void:
	if game_over_triggered:
		return
	
	if personnage and personnage.global_position.y > FALL_LIMIT:
		_game_over("Joueur 2")
		return
	
	if player2 and player2.global_position.y > FALL_LIMIT:
		_game_over("Joueur 1")
		return

func _game_over(winner_name: String) -> void:
	if game_over_triggered:
		return
	game_over_triggered = true
	
	get_tree().paused = true
	
	var menu_end = MENU_END_SCENE.instantiate()
	
	menu_end.set_winner(winner_name)
	
	add_child(menu_end)
