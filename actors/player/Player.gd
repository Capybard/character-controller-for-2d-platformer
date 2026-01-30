extends CharacterBody2D

@export var max_speed := 100.0
@export var acceleration := 2000.0
@export var friction := 2000.0

@export var jump_velocity := 180.0
@export var min_jump_velocity := 50.0
@export var gravity := 600.0
@export var fall_gravity_multiplier := 1.0
@export var coyote_time := 0.1
@export var jump_buffer_time := 0.1

var is_jumping := false
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var has_double_jump := false
var used_double_jump := false

func _physics_process(delta: float) -> void:
	var input := Input.get_axis("move_left", "move_right")
	apply_gravity(delta)
	handle_coyote_time(delta)
	handle_jump_buffer(delta)
	handle_jump()
	handle_horizontal_movement(input, delta)
	move_and_slide()

func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		var gravity_multiplier = fall_gravity_multiplier if velocity.y > 0 else 1.0
		velocity.y += gravity * gravity_multiplier * delta

func handle_coyote_time(delta: float) -> void:
	if is_on_floor():
		coyote_timer = coyote_time
		used_double_jump = false
	elif coyote_timer > 0:
		coyote_timer -= delta

func handle_jump_buffer(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = jump_buffer_time
	elif jump_buffer_timer > 0:
		jump_buffer_timer -= delta

func handle_jump() -> void:
	if jump_buffer_timer > 0 and (is_on_floor() or coyote_timer > 0 or (has_double_jump and not used_double_jump)):
		if not is_on_floor() and coyote_timer <= 0:
			used_double_jump = true
		
		velocity.y = -jump_velocity
		is_jumping = true
		jump_buffer_timer = 0
		coyote_timer = 0
	
	if is_jumping and Input.is_action_just_released("jump") and velocity.y < -min_jump_velocity:
		velocity.y = -min_jump_velocity
	
	if is_on_floor():
		is_jumping = false

func handle_horizontal_movement(input: float, delta: float) -> void:
	if input != 0:
		velocity.x = move_toward(velocity.x, input * max_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, friction * delta)
