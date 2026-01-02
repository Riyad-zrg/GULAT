extends CharacterBody2D

const SPEED := 250.0
const CROUCH_SPEED := 80.0
const GRAVITY := 600.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var col_stand: CollisionShape2D = $CollisionStand
@onready var col_crouch: CollisionShape2D = $CollisionCrouch

var is_crouching := false

func _ready() -> void:
	_apply_crouch(false)

func _physics_process(delta: float) -> void:
	# Mouvement horizontal
	var dir := Input.get_axis("ui_left", "ui_right")
	var is_moving: bool = abs(dir) > 0.2

	# Crouch uniquement si flèche bas est maintenue
	var want_crouch: bool = Input.is_action_pressed("ui_down")
	if want_crouch != is_crouching:
		_apply_crouch(want_crouch)

	velocity.x = dir * (CROUCH_SPEED if is_crouching else SPEED)
	
	# Gravité
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	move_and_slide()

	# Orientation
	if is_moving:
		sprite.flip_h = dir < 0.0

	# Animation
	if is_crouching:
		if sprite.animation != "crouch":
			sprite.play("crouch")
	elif is_moving:
		if sprite.animation != "walk":
			sprite.play("walk")
	else:
		if sprite.animation != "idle":
			sprite.play("idle")


func _apply_crouch(value: bool) -> void:
	is_crouching = value
	col_stand.disabled = value
	col_crouch.disabled = not value
