extends CanvasLayer
# On-screen buttons for phones and tablets.
# Each Touch screen button presses an input map action,
# so the car code works without any change.


func _ready():
	var touch = DisplayServer.is_touchscreen_available()
	visible = touch or OS.has_feature("mobile")
