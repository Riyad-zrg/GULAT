extends Node2D

@onready var bouton_rejouer: Button = $CanvasLayer/Panel/ButtonRejouer
@onready var bouton_menu: Button = $CanvasLayer/Panel/ButtonMenu
@onready var canvas_layer: CanvasLayer = $CanvasLayer 

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	if canvas_layer:
		canvas_layer.process_mode = Node.PROCESS_MODE_ALWAYS
		canvas_layer.layer = 200
	
	if bouton_rejouer:
		bouton_rejouer.process_mode = Node.PROCESS_MODE_ALWAYS
		bouton_rejouer.pressed.connect(_on_bouton_rejouer_pressed)
	
	if bouton_menu:
		bouton_menu.process_mode = Node.PROCESS_MODE_ALWAYS
		bouton_menu.pressed.connect(_on_bouton_menu_pressed)

func set_winner(winner_name: String) -> void:
	var label_gagnant: Label = get_node_or_null("CanvasLayer/Panel/Label/Label")
	if label_gagnant:
		label_gagnant.text = winner_name + " gagne !"
		print("Gagnant: " + winner_name)
	else:
		push_warning("Label gagnant non trouvé !")


func _on_bouton_rejouer_pressed() -> void:
	get_tree().paused = false
	queue_free()
	get_tree().reload_current_scene()

func _on_bouton_menu_pressed() -> void:
	get_tree().paused = false
	queue_free()
	get_tree().change_scene_to_file("res://Scenes/MenuAccueil.tscn")
