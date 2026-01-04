extends CharacterBody2D

const SPEED := 250.0
const GRAVITY := 600.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var col_stand: CollisionShape2D = $CollisionStand
@onready var col_crouch: CollisionShape2D = $CollisionCrouch

signal stamina_changed(stamina)


# --- Endurance ---
var stamina: float = 100.0
const STAMINA_MAX := 100.0
const STAMINA_PUSH_COST := 25.0
const STAMINA_CROUCH_DRAIN := 20.0
const STAMINA_REGEN := 15.0

# --- États ---
var is_crouching := false
var is_pushing := false
var is_standing_up := false
var crouch_transition_done := false  # transition debout -> accroupi terminée

func _ready() -> void:
	# États initiaux
	is_crouching = false
	is_standing_up = false
	crouch_transition_done = false

	col_stand.disabled = false
	col_crouch.disabled = true

	sprite.play("idle")

	# Assurer que certaines animations ne bouclent pas
	sprite.sprite_frames.set_animation_loop("push", false)
	sprite.sprite_frames.set_animation_loop("crouch_to_standing", false)
	sprite.sprite_frames.set_animation_loop("standing_to_crouch", false)

func _physics_process(delta: float) -> void:
	_handle_stamina(delta)
	_handle_gravity(delta)
	_handle_input()
	move_and_slide()
	_update_animation()

# --------------------
# INPUT
# --------------------
func _handle_input() -> void:
	# --- CROUCH ---
	if Input.is_action_just_pressed("p1_down") and not is_crouching:
		_start_crouch()
	elif Input.is_action_just_released("p1_down") and is_crouching:
		_stop_crouch()


	# --- PUSH ---
	if Input.is_action_just_pressed("p1_up") and not is_crouching and not is_pushing:
		_start_push()
		return

	# --- DEPLACEMENT HORIZONTAL ---
	if is_crouching or is_pushing or is_standing_up:
		velocity.x = 0
		return

	var dir := Input.get_axis("p1_left", "p1_right")
	velocity.x = dir * SPEED

# --------------------
# GRAVITÉ
# --------------------
func _handle_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0

# --------------------
# ANIMATIONS
# --------------------
func _update_animation() -> void:
	# --- PUSH ---
	if is_pushing:
		if _is_last_frame("push"):
			is_pushing = false
			sprite.play("idle")
		return

	# --- STAND UP ---
	if is_standing_up:
		if _is_last_frame("crouch_to_standing"):
			is_standing_up = false
			sprite.play("idle")
		return

	# --- CROUCH ---
	if is_crouching:
		if not crouch_transition_done:
			# Jouer standing_to_crouch si pas encore joué
			if sprite.animation != "standing_to_crouch":
				sprite.play("standing_to_crouch")
			if _is_last_frame("standing_to_crouch"):
				crouch_transition_done = true
				sprite.play("crouch")  # boucle maintenant
		return

	# --- WALK / IDLE ---
	if abs(velocity.x) > 1:
		if sprite.animation != "walk":
			sprite.play("walk")
	else:
		if sprite.animation != "idle":
			sprite.play("idle")

# --------------------
# ACTIONS
# --------------------
func _start_push() -> void:
	if stamina < STAMINA_PUSH_COST:
		return
	stamina -= STAMINA_PUSH_COST
	is_pushing = true
	velocity.x = 0
	sprite.play("push")


func _start_crouch() -> void:
	if stamina <= 0:
		return
	is_crouching = true
	crouch_transition_done = false
	velocity.x = 0
	col_stand.disabled = true
	col_crouch.disabled = false
	# animation de transition jouée dans _update_animation()

func _stop_crouch() -> void:
	is_crouching = false
	is_standing_up = true
	crouch_transition_done = false
	sprite.play("crouch_to_standing")
	col_stand.disabled = false
	col_crouch.disabled = true

# --------------------
# UTILITAIRES
# --------------------
func _is_last_frame(anim_name: String) -> bool:
	var last_frame = sprite.sprite_frames.get_frame_count(anim_name) - 1
	return sprite.frame == last_frame

# --------------------
# ENDURANCE
# --------------------
func _handle_stamina(delta: float) -> void:
	if is_crouching:
		stamina -= STAMINA_CROUCH_DRAIN * delta
		emit_signal("stamina_changed",stamina)
		if stamina <= 0:
			stamina = 0
			_stop_crouch()
	elif abs(velocity.x) > 1 or velocity == Vector2.ZERO:
		stamina += STAMINA_REGEN * delta
		emit_signal("stamina_changed",stamina)
	stamina = clamp(stamina, 0.0, STAMINA_MAX)
