extends CanvasLayer

@onready var personnage: CharacterBody2D = get_node("/root/World/Personnage")
@onready var player2: CharacterBody2D = get_node("/root/World/personnage2")
@onready var countdown_label: Label = $CountdownLabel
@onready var timer: Timer = get_node("/root/World/Timer")

@onready var music: AudioStreamPlayer2D = get_node("/root/World/AudioStreamPlayer2D")
@onready var audio_countdown: AudioStreamPlayer2D = get_node("/root/World/AudioStreamPlayer2D_Countdown")
@onready var audio_fight: AudioStreamPlayer2D = get_node("/root/World/AudioStreamPlayer2D_Fight")

var countdown := ["3", "2", "1", "FIGHT!"]
var index := 0

signal fightStart()

func _ready() -> void:
	_block_fighters_sure()
	
	countdown_label.text = countdown[index]
	countdown_label.visible = true
	
	audio_countdown.stop()
	audio_fight.stop()
	music.stop()
	
	audio_countdown.stream = load("res://Assets/audio/countdown.mp3")
	audio_countdown.play()
	
	timer.timeout.connect(_on_timer_timeout)
	timer.start()

func _on_timer_timeout() -> void:
	index += 1
	
	if index < countdown.size():
		countdown_label.text = countdown[index]
		
		if countdown[index] == "FIGHT!":
			audio_countdown.stop()
			
			audio_fight.stream = load("res://Assets/audio/fight.mp3")
			audio_fight.play()
			music.stream = load("res://Assets/audio/ingame.mp3")
			music.play()
		
		timer.start()
	else:
		countdown_label.visible = false
		_unblock_fighters_sure()
		emit_signal("fightStart")

func _block_fighters_sure():
	if personnage:
		personnage.set_physics_process(false)
		personnage.set_process(false)
	if player2:
		player2.set_physics_process(false)
		player2.set_process(false)

func _unblock_fighters_sure():
	if personnage:
		personnage.set_physics_process(true)
		personnage.set_process(true)
	if player2:
		player2.set_physics_process(true)
		player2.set_process(true)
