extends AudioStreamPlayer
# Engine hum: the faster the car, the higher it sounds.

const LOW_PITCH := 0.6
const HIGH_PITCH := 1.9

@onready var car = get_parent()


func _ready():
	stream.loop = true
	play()
	
	
func _process(_delta):
	var ratio = car.speed_ratio()
	pitch_scale = lerp(LOW_PITCH, HIGH_PITCH, ratio)
