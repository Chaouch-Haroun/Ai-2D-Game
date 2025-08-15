extends CharacterBody3D


@export var player_path : NodePath 
@onready var player = get_node(player_path)
@onready var nav_agent = $NavigationAgent3D
@onready var isSearching : bool
@onready var isChasing : bool


@onready var radar: int = 0
@onready var nav = $NavigationAgent3D
@onready var randomPos = Vector3(randf_range(-75,50), position.y, randf_range(-85,20))

@onready var bigger_detector = $BiggerDetector
@onready var anim = $AnimationPlayer
var lastPos
var hasSeen : bool
var isInBiggerDetector : bool = false

@onready var walkingSpeed = 4
@onready var chasingSpeed = 6
@onready var threat := false
var speed = chasingSpeed
@onready var wanderTimer = 60.0
var current_animation = ""
@export var isJumpscare : bool
@onready var walking_sound = $"Monster Walk"

func _ready():
	if not isJumpscare:
		wandering(0)
	#print("Ready: Monster has spawned.") 
func _process(delta):
	if not isJumpscare:
		
		$AnimationTree.set("parameters/Run/TimeScale/scale", 0.25)
		if player.isRunning:
			threat = true
			#print("Player is running: Threat detected!") 
		if isInBiggerDetector and threat:
			isChasing = true
			threat = false
			#print("Monster is now chasing the player!")  
			
		if isChasing:
			speed = chasingSpeed
			chase()
			
			#print("Monster is chasing the player at speed: ", chasingSpeed)  
		else:
			speed = walkingSpeed
			wandering(delta)
			
			#print("Monster is wandering at speed: ", walkingSpeed) 
			
		var direction = nav.get_next_path_position() - global_position
		direction = direction.normalized()
		velocity = velocity.lerp(direction * speed, delta * 10)
		
		if velocity.length_squared() > 0.01:  # Moving
			if not walking_sound.playing:
				walking_sound.play()
				var pitch_scale = lerp(1.0, 1.5, (speed - walkingSpeed) / (chasingSpeed - walkingSpeed))  # Interpolate pitch between 1.0 (walking) and 1.5 (running)
				walking_sound.pitch_scale = pitch_scale
		else:  # Not moving
			if walking_sound.playing:
				walking_sound.stop()
		
		move_and_slide()
				
func chase():
	if not global_position.is_equal_approx(player.global_position):  
		look_at(player.global_position)
	nav.target_position = player.global_position
	if not $Music.playing:
		$Music.play()
	 
	wanderTimer = 0
	#print("Chasing the player to position: ", player.global_position)  
	
func wandering(delta):
	if velocity.length_squared() > 0.01:  
		look_at(global_transform.origin + velocity)
	hasSeen = false
	nav.target_position = randomPos
	
	# Check if the random position has been reached or time is up
	if (abs(randomPos.x - global_position.x) <= 5 and abs(randomPos.z - global_position.z) <= 5) or wanderTimer <= 0:
		randomPos = Vector3(
			randf_range(player.global_position.x - 40, player.global_position.x + 40),
			position.y,
			randf_range(player.global_position.z - 40, player.global_position.z + 40)
		)
		randomPos.x = clamp(randomPos.x, -75, 50)
		randomPos.z = clamp(randomPos.z, -85, 20)
		wanderTimer = 60.0

	wanderTimer -= delta  
	#print("Wandering to random position: ", randomPos) 



func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		isChasing = true
		#print("Player entered the detection zone. Monster starts chasing.")  



func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group("Player"):
		lastPos = body.global_position
		randomPos = lastPos
		isChasing = false
		#print("Player exited the detection zone. Monster stops chasing.")  


# Print when something enters the "BiggerDetector"
func _on_area_3d_2_body_entered(body: Node3D) -> void:
	isInBiggerDetector = true
	#print("Body entered the BiggerDetector area.") 



func _on_area_3d_2_body_exited(body: Node3D) -> void:
	isInBiggerDetector = false
	#print("Body exited the BiggerDetector area.")  
	isChasing = false  


func _on_end_body_entered(body: Node3D) -> void:
	if body.is_in_group("Player"):
		$Node3D/Camera3D.current = true
		$Node3D/js.play("js")
		var timer = Timer.new()
		add_child(timer)  # Add the timer to the scene
		
		# Set the timer to 3 seconds
		timer.wait_time = 3
		timer.one_shot = true  # Make it trigger only once
		
		# Connect the timer’s timeout signal to a function
		timer.connect("timeout", Callable(self, "load_gameover_scene"))
		
		# Start the timer
		timer.start()
		

func load_gameover_scene():
	get_tree().change_scene_to_file("res://Scenes/gameover.tscn")
