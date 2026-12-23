extends CanvasLayer
# Esc pauses the game.

func _ready():
	%ResumeButton.pressed.connect(toggle_pause)
	%RestartButton.pressed.connect(restart)

	
	
func _unhandled_input(event):
	if event.is_action_pressed("pause"):
		toggle_pause()
		
		
func toggle_pause():
	get_tree().paused = not get_tree().paused
	visible = get_tree().paused
	if visible:
		%RestartButton.grab_focus()
		

func restart():
	get_tree().paused = false
	get_tree().reload_current_scene()
	
