extends Area3D


# Signal to notify when the orb is collected
signal collected

func _ready():
	# Connect the "body_entered" signal to detect when the player touches the orb
	pass

func _on_body_entered(body):
	# Check if the body is the player
	if body.name == "Player":  
		# Emit signal to notify collection
		emit_signal("collected")
		# Hide or queue the orb for removal
		queue_free()
