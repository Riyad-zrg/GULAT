extends CharacterBody2D

const SPEED := 200.0
const CROUCH_SPEED := 90.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var col_stand: CollisionShape2D = $CollisionStand
@onready var col_crouch: CollisionShape2D = $CollisionCrouch

var is_crouching := false

func _ready() -> void:
	_apply_crouch(false)

func _physics_process(delta: float) -> void:
	var dir := Input.get_axis("move_left", "move_right")
	var want_crouch := Input.is_action_pressed("crouch")

	if want_crouch != is_crouching:
		_apply_crouch(want_crouch)

	var current_speed := CROUCH_SPEED if is_crouching else SPEED
	velocity.x = dir * current_speed
	move_and_slide()

	if absf(dir) > 0.01:
		sprite.flip_h = dir < 0.0

	if is_crouching:
		if sprite.animation != "crouch":
			sprite.play("crouch")

func _apply_crouch(value: bool) -> void:
	is_crouching = value
	col_stand.disabled = value
	col_crouch.disabled = !value
