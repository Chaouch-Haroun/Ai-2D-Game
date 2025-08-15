extends CharacterBody3D

var speed
const SPRINT_SPEED = 5.0
const SENSITIVITY = 0.005
const Walk_SPEED = 1.9
const JUMP_VELOCITY = 5.5
const HIT_STAGGER = 80.0
@onready var head: Node3D = $Head
@onready var camera_3d: Camera3D = $Head/Camera3D


const BOB_FREQ = 2.0
const BOB_AMP= 0.08
var t_bob = 0.0

const BASE_FOV = 75.0
const FOV_CHANGE = 1.5
var movable = false

signal player_hit

var isRunning: bool = false  # Default state
@onready var cutscene_anim = $"../Cutscene/Cutscenanim"
@onready var cutscene_cam = $"../Cutscene/cutsceneCam"
@onready var walking_sound = $"../Player Walk"
@onready var breathing_sound = $"../Player breath"

func _ready() -> void:
	$"../Start".play()
	visible=false
	cutscene_cam.current = true
	cutscene_anim.play("begin")  # Play cutscene animation
	print("Cutscene started")

	await cutscene_anim.animation_finished  # Wait for the animation to finish
	print("Cutscene ended")
	visible=true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	# After cutscene, enable player movement and switch cameras
	movable = true
	$Head/Camera3D.current = true  # Activate player's camera
	cutscene_cam.current = false   # Deactivate cutscene camera
	print("Player camera activated")
	

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		head.rotate_y(-event.relative.x * SENSITIVITY)
		camera_3d.rotate_x(-event.relative.y * SENSITIVITY)
		camera_3d.rotation.x = clamp(camera_3d.rotation.x, deg_to_rad(-40), deg_to_rad(60))
	
	if event.is_action_pressed("ui_cancel"):
		$Pause.pause()

func _physics_process(delta: float) -> void:
	# Add the gravity.
	
	if movable == true:
		if not is_on_floor():
			velocity += get_gravity() * delta * 1.5

		# Handle jump.
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = JUMP_VELOCITY

		# Handle sprint.
		if Input.is_action_pressed("sprint"):
			if get_tree().get_scene("horror_world").score <= 7 :
				get_tree().change_scene_to_file("res://Scenes/gameover.tscn")
			else:
				speed = SPRINT_SPEED
		else:
			speed = Walk_SPEED

		# Check if the player is running (moving and sprinting)
		var input_dir := Input.get_vector("left", "right", "up", "down")
		var direction := (head.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		isRunning = direction.length() > 0 and speed == SPRINT_SPEED  # Update the running state
		
		# Handle walking sound with pitch adjustment
		if direction.length() > 0 and is_on_floor():
			if not walking_sound.playing:
				walking_sound.play()

			# Adjust the pitch based on speed (walking vs running)
			if isRunning:
				walking_sound.pitch_scale = 1.5  # Higher pitch for running
			else:
				walking_sound.pitch_scale = 1.0  # Normal pitch for walking
		else:
			walking_sound.stop()
			
		if direction.length() > 0 and is_on_floor():
			if not breathing_sound.playing:
				breathing_sound.play()

			# Adjust the pitch and volume based on speed (normal vs running)
			if isRunning:
				breathing_sound.pitch_scale = 1.3  # Faster breathing for running
				breathing_sound.volume_db = -5.0  # Louder breathing
			else:
				breathing_sound.pitch_scale = 1.0  # Normal breathing
				breathing_sound.volume_db = -10.0  # Quieter breathing
		else:
			breathing_sound.stop()

		# Get the input direction and handle the movement/deceleration.
		if is_on_floor():
			if direction:
				velocity.x = direction.x * speed
				velocity.z = direction.z * speed
			else:
				velocity.x = 0.0
				velocity.z = 0.0
		else:
			velocity.x = lerp(velocity.x, direction.x * speed, delta * 3.0)
			velocity.z = lerp(velocity.z, direction.z * speed, delta * 3.0)

		t_bob += delta * velocity.length() * float(is_on_floor())
		camera_3d.transform.origin = _headbob(t_bob)

		var velocity_clamped = clamp(velocity.length(), 0.5, SPRINT_SPEED * 2)
		var target_fov = BASE_FOV + FOV_CHANGE * velocity_clamped
		camera_3d.fov = lerp(camera_3d.fov, target_fov, delta * 8.0)

		move_and_slide()
		

func _headbob(time) -> Vector3:
	var pos = Vector3.ZERO
	pos.y = sin(time * BOB_FREQ) * BOB_AMP
	pos.x = cos(time * BOB_FREQ / 2) * BOB_AMP
	return pos

func hit(dir):
	emit_signal("player_hit")
	velocity += dir * HIT_STAGGER
