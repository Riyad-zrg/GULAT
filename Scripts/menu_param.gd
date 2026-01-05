extends Node2D

var panel_general: Panel
var panel_commandes: Panel

var bouton_retour_general: Button
var bouton_audio: Button
var bouton_commandes: Button

var bouton_retour_commandes: Button

# Musique
var music: AudioStreamPlayer2D

func _ready():
	panel_general = get_node("CanvasLayer/Panel")
	panel_commandes = get_node("CanvasLayer/PanelCommandes")
	panel_commandes.visible = false

	bouton_retour_general = get_node("CanvasLayer/Panel/ButtonRetour")
	bouton_audio = get_node("CanvasLayer/Panel/ButtonAudio")
	bouton_commandes = get_node("CanvasLayer/Panel/ButtonCommandes")
	bouton_retour_commandes = get_node("CanvasLayer/PanelCommandes/ButtonRetour")

	music = get_tree().get_root().get_node("MenuAccueil/AudioStreamPlayer2D")

	bouton_retour_general.pressed.connect(_on_retour_general_pressed)
	bouton_audio.pressed.connect(_on_audio_pressed)
	bouton_commandes.pressed.connect(_on_bouton_commandes_pressed)
	bouton_retour_commandes.pressed.connect(_on_retour_commandes_pressed)

func _on_retour_general_pressed():
	panel_general.visible = true
	panel_commandes.visible = false

func _on_audio_pressed():
	if music.playing:
		music.stop()
	else:
		music.play()

func _on_bouton_commandes_pressed():
	panel_general.visible = false
	panel_commandes.visible = true

func _on_retour_commandes_pressed():
	panel_commandes.visible = false
	panel_general.visible = true
