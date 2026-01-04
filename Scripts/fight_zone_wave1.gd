extends StaticBody2D

@onready var sprite = $TestTile
@onready var hitbox = $CollisionShape2D
@onready var break_effect = $GPUParticles2D


func _on_fight_zone_timer_1_start() -> void:
	sprite.play("break1")

func _on_fight_timer_1_timeout() -> void:
	sprite.visible = false
	hitbox.disabled = true
	break_effect.emitting = true
