extends Node

@onready var timer1 = $FightTimer1
@onready var timer2 = $FightTimer2
@onready var timer3 = $FightTimer3

signal timer1start()
signal timer2start()
signal timer3start()

func _on_canvas_layer_fight_start() -> void:
	timer1.start()
	emit_signal("timer1start")

func _on_fight_timer_1_timeout() -> void:
	timer2.start()
	emit_signal("timer2start")

func _on_fight_timer_2_timeout() -> void:
	timer3.start()
	emit_signal("timer3start")
