extends CharacterBody2D

# --- Constantes ---
const SPEED := 250.0
const GRAVITY := 600.0
const FALL_THRESHOLD := 200.0
const HIT_FORCE := 1500.0

# --- Nodes ---
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var col_stand: CollisionShape2D = $CollisionStand
@onready var col_crouch: CollisionShape2D = $CollisionCrouch
@onready var attack_area: Area2D = $AttackArea

var audio_push: AudioStreamPlayer2D
var audio_crouch: AudioStreamPlayer2D
var audio_fall: AudioStreamPlayer2D

# --- Signal pour stamina ---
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
var crouch_transition_done := false
var push_sound_played := false
var is_falling := false
var fall_sound_played := false
var is_pushed := false

func _ready() -> void:
	sprite.sprite_frames.set_animation_loop("pushed", false)
	col_stand.disabled = false
	col_crouch.disabled = true
	sprite.play("idle")

	sprite.sprite_frames.set_animation_loop("push", false)
	sprite.sprite_frames.set_animation_loop("crouch_to_standing", false)
	sprite.sprite_frames.set_animation_loop("standing_to_crouch", false)

	audio_push = AudioStreamPlayer2D.new()
	audio_push.stream = load("res://Assets/audio/push.mp3")
	add_child(audio_push)

	audio_crouch = AudioStreamPlayer2D.new()
	audio_crouch.stream = load("res://Assets/audio/crouch.mp3")
	add_child(audio_crouch)

	audio_fall = AudioStreamPlayer2D.new()
	audio_fall.stream = load("res://Assets/audio/fall.mp3")
	add_child(audio_fall)

	if attack_area:
		attack_area.body_entered.connect(_on_attack_area_body_entered)
		attack_area.monitoring = false

func _physics_process(delta: float) -> void:
	_handle_stamina(delta)
	_handle_gravity(delta)
	_handle_fall_detection()
	_apply_push_recoil(delta)
	_handle_input()
	move_and_slide()
	_update_animation()

# --------------------
# INPUT (Joueur 1 - p1_*)
# --------------------
func _handle_input() -> void:
	if Input.is_action_just_pressed("p1_down") and not is_crouching and not is_pushed:
		_start_crouch()
	elif Input.is_action_just_released("p1_down") and is_crouching:
		_stop_crouch()

	if Input.is_action_just_pressed("p1_up") and not is_crouching and not is_pushing and not is_pushed:
		_start_push()
		return

	if (is_crouching or is_pushing or is_standing_up) and not is_pushed:
		velocity.x = 0
		return
	
	if is_pushed:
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
		is_falling = false
		fall_sound_played = false

# --------------------
# DETECTION DE CHUTE
# --------------------
func _handle_fall_detection() -> void:
	if not is_on_floor() and velocity.y > FALL_THRESHOLD:
		if not is_falling:
			is_falling = true
		if is_falling and not fall_sound_played:
			if audio_fall:
				audio_fall.play()
			fall_sound_played = true

# --------------------
# ANIMATIONS
# --------------------
func _update_animation() -> void:
	if is_pushed:
		# Quand le recul est fini, on repasse idle
		if velocity.x == 0:
			sprite.play("idle")
		return
	if is_pushing:
		var total_frames = sprite.sprite_frames.get_frame_count("push")
		var trigger_frame = int(total_frames * 0.6)
		if sprite.frame >= trigger_frame and not push_sound_played:
			if audio_push:
				audio_push.play()
			push_sound_played = true
		if _is_last_frame("push"):
			is_pushing = false
			push_sound_played = false
			sprite.play("idle")
		return

	if is_standing_up:
		if _is_last_frame("crouch_to_standing"):
			is_standing_up = false
			sprite.play("idle")
		return

	if is_crouching:
		if not crouch_transition_done:
			if sprite.animation != "standing_to_crouch":
				sprite.play("standing_to_crouch")
			if _is_last_frame("standing_to_crouch"):
				crouch_transition_done = true
				sprite.play("crouch")
		return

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
	emit_signal("stamina_changed", stamina)
	
	is_pushing = true
	push_sound_played = false
	velocity.x = 0
	sprite.play("push")
	
	if attack_area:
		attack_area.monitoring = true
	
	await get_tree().create_timer(0.3).timeout
	
	if attack_area:
		attack_area.monitoring = false

func _start_crouch() -> void:
	if stamina <= 0:
		return
	is_crouching = true
	crouch_transition_done = false
	velocity.x = 0
	col_stand.disabled = true
	col_crouch.disabled = false
	
	if audio_crouch:
		audio_crouch.play()

func _stop_crouch() -> void:
	is_crouching = false
	is_standing_up = true
	crouch_transition_done = false
	sprite.play("crouch_to_standing")
	col_stand.disabled = false
	col_crouch.disabled = true

# --------------------
# RECUL PUSH
# --------------------
func _apply_push_recoil(_delta: float) -> void:
	if is_pushed:
		velocity.x *= 0.85
		if abs(velocity.x) < 5:
			velocity.x = 0
			is_pushed = false

# --------------------
# COLLISION ATTACK
# --------------------
func _on_attack_area_body_entered(body: Node) -> void:
	if body == self:
		return
	
	if not (body is CharacterBody2D):
		return
	
	var target = body
	
	if "is_crouching" in target and target.is_crouching:
		return
	
	# Calculer la direction de l'adversaire par rapport à nous
	var target_direction: float = sign(target.global_position.x - global_position.x)
	
	var facing_right: bool = not sprite.flip_h
	var target_is_right: bool = target_direction > 0
	
	if facing_right != target_is_right:
		return
	
	var push_direction: float = target_direction
	if push_direction == 0:
		push_direction = 1 if not sprite.flip_h else -1
	
	if target.has_method("receive_push"):
		target.receive_push(push_direction)

func receive_push(dir: float) -> void:
	is_pushed = true
	velocity.x = dir * HIT_FORCE

	# Stopper toute autre action
	is_pushing = false
	is_crouching = false
	is_standing_up = false
	crouch_transition_done = false

	if attack_area:
		attack_area.monitoring = false

	sprite.play("pushed")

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
		emit_signal("stamina_changed", stamina)
		if stamina <= 0:
			stamina = 0
			_stop_crouch()
	elif abs(velocity.x) > 1 or velocity == Vector2.ZERO:
		stamina += STAMINA_REGEN * delta
		emit_signal("stamina_changed", stamina)
	
	stamina = clamp(stamina, 0.0, STAMINA_MAX)
