extends Node2D

@onready var personnage: CharacterBody2D = $Personnage
@onready var player2: CharacterBody2D = $personnage2

const FALL_LIMIT: float = 1000.0

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	if personnage and personnage.global_position.y > FALL_LIMIT:
		_game_over()
	
	if player2 and player2.global_position.y > FALL_LIMIT:
		_game_over()

func _game_over() -> void:
	get_tree().change_scene_to_file("res://Scenes/MenuEnd.tscn")
