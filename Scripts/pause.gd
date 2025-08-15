extends ColorRect

@onready var animation_player = $AnimationPlayer
@onready var resume = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Resume
@onready var quit = $CenterContainer/PanelContainer/MarginContainer/VBoxContainer/Quit


func unpause():
	animation_player.play("Unpause")
	get_tree().paused = false
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func pause():
	animation_player.play("Pause")
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _on_resume_pressed():
	unpause()

func _on_quit_pressed():
	get_tree().quit()
