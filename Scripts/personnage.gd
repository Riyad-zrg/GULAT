extends CharacterBody2D

const SPEED := 250.0
const GRAVITY := 600.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var col_stand: CollisionShape2D = $CollisionStand
@onready var col_crouch: CollisionShape2D = $CollisionCrouch

var is_crouching := false
var is_pushing := false
var is_standing_up := false

func _ready() -> void:
	# Au démarrage, le personnage est debout → pas de relevé
	is_crouching = false
	is_standing_up = false
	col_stand.disabled = false
	col_crouch.disabled = true

	sprite.play("idle")
	sprite.sprite_frames.set_animation_loop("push", false)
	sprite.sprite_frames.set_animation_loop("crouch_to_standing", false)

func _physics_process(delta: float) -> void:
	_handle_gravity(delta)
	_handle_input()
	move_and_slide()
	_update_animation()

func _handle_input() -> void:
	# --- Crouch ---
	if Input.is_action_just_pressed("ui_down") and not is_crouching:
		_set_crouch(true, true)
	elif Input.is_action_just_released("ui_down") and is_crouching:
		_set_crouch(false, true)

	# --- Push (uniquement debout) ---
	if Input.is_action_just_pressed("ui_up") and not is_crouching and not is_pushing:
		is_pushing = true
		sprite.play("push")
		return

	# --- Déplacement horizontal ---
	if is_crouching or is_pushing or is_standing_up:
		velocity.x = 0
		return

	var dir := Input.get_axis("ui_left", "ui_right")
	velocity.x = dir * SPEED

	if abs(dir) > 0.1:
		sprite.flip_h = dir < 0.0

func _handle_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0

func _update_animation() -> void:
	# --- Push ---
	if is_pushing:
		if not sprite.is_playing():
			is_pushing = false
			sprite.play("idle")
		return

	# --- Stand up from crouch ---
	if is_standing_up:
		if not sprite.is_playing():
			is_standing_up = false
			sprite.play("idle")
		return

	# --- Crouch ---
	if is_crouching:
		if sprite.animation != "standing_to_crouch" and sprite.animation != "crouch":
			sprite.play("standing_to_crouch")
		return

	# --- Walk / Idle ---
	if abs(velocity.x) > 1:
		if sprite.animation != "walk":
			sprite.play("walk")
	else:
		if sprite.animation != "idle":
			sprite.play("idle")

# On ajoute un paramètre pour savoir si le changement vient de l'input joueur
func _set_crouch(value: bool, _from_input: bool = false) -> void:
	if value:
		is_crouching = true
		col_stand.disabled = true
		col_crouch.disabled = false
		sprite.play("standing_to_crouch")
	else:
		# On ne déclenche "standing up" que si c'est le joueur qui se relève
		if _from_input:
			is_standing_up = true
			sprite.play("crouch_to_standing")
		is_crouching = false
		col_stand.disabled = false
		col_crouch.disabled = true
