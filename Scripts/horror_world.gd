extends Node3D

# Tracks the player's score

var score = 0
var scare1_triggered= false
var scare2_triggered= false
var scare3_triggered= false
var scare4_triggered= false
var scare5_triggered= false
var scare6_triggered= false
var scare7_triggered= false
var scare8_triggered= false

# Path to the label node in the UI
@export var textlabel: NodePath
@onready var text_label: RichTextLabel = get_node(textlabel)  # Ensure this points to a Label

func _ready():
	# Initial setup for debugging
	print("Score: ", score)
	update_score_ui()

func _on_orb_collected() -> void:
	# Increment the score when an orb is collected
	score += 1
	update_score_ui()
	print("Score: ", score)
	if score == 8:
		
		get_tree().change_scene_to_file("res://Scenes/win.tscn")

func update_score_ui() -> void:
	# Updates the text of the label to show the score
	text_label.text = "Orbs: " + str(score) + " /8"


func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == get_node("Player") and not scare1_triggered:
		$TicTac.play()
		scare1_triggered = true
		get_tree().create_timer(0.4)
		$Scare1/AnimationPlayer.play("scare1")
		
		get_tree().create_timer(0.5).timeout.connect(func():
			$Scare1/MeshInstance3D.visible = false
		)


func _on_area_3d_2_body_entered(body: Node3D) -> void:
	if body == get_node("Player") and not scare2_triggered:
		scare2_triggered = true
		$Wind.play()
		$Map/NavigationRegion3D/torch_mounted_gltf19.visible=false
		$Map/NavigationRegion3D/torch_mounted_gltf17.visible=false
		$Map/NavigationRegion3D/torch_mounted_gltf16.visible=false
		$Map/NavigationRegion3D/torch_mounted_gltf18.visible=false


func _on_scare_3_body_entered(body: Node3D) -> void:
	
	if body == get_node("Player") and not scare3_triggered:
		scare3_triggered = true
		$War.play()
		$Map/NavigationRegion3D/torch_mounted_gltf2.visible = true


func _on_scare_4_body_entered(body: Node3D) -> void:
	if body == get_node("Player") and not scare4_triggered:
		scare4_triggered = true
		$Monster1.play()
		


func _on_scare_5_body_entered(body: Node3D) -> void:
	if body == get_node("Player") and not scare5_triggered:
		scare5_triggered = true
		$Stairs1.play()


func _on_scare_6_body_entered(body: Node3D) -> void:
	if body == get_node("Player") and not scare6_triggered:
		scare6_triggered = true
		$Stairs2.play()


func _on_scare_7_body_entered(body: Node3D) -> void:
	if body == get_node("Player") and not scare7_triggered:
		scare7_triggered = true
		$Monster2.play()


func _on_scare_8_body_entered(body: Node3D) -> void:
	if body == get_node("Player") and not scare8_triggered:
		scare8_triggered = true
		$Map/NavigationRegion3D/torch_mounted_gltf27.visible = false
