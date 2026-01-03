extends Node2D

@onready var bouton_retour = $CanvasLayer/Panel/ButtonRetour
@onready var bouton_audio = $CanvasLayer/Panel/ButtonAudio

@onready var music = get_tree().get_root().get_node("MenuAccueil/AudioStreamPlayer2D")

func _ready():
	bouton_retour.pressed.connect(_on_retour_pressed)
	bouton_audio.pressed.connect(_on_audio_pressed)

func _on_retour_pressed():
	$CanvasLayer.visible = false

func _on_audio_pressed():
	if music.playing:
		music.stop()
	else:
		music.play()
