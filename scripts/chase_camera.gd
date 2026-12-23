extends Camera3D
# A smooth camera that follows behind the cae.

@export var distance := 7.5
@export var heights := 3.0
@export var look_height := 1.2
@export var follow_speed := 12.0
@export var normal_fov := 70.0
@export var fast_fov := 85.0

const FOV_SMOOTH := 3.0
# after a reset, jump straight to the car
const SNAP_DISTANCE := 40.0

@onready var car = $"../Car"


func _ready():
	global_position = target_position()
	
	
func _physics_process(delta):
	var target = target_position()
	var gap = global_position.distance_squared_to(target)
	if gap > SNAP_DISTANCE:
		global_position = target
	var weight = follow_speed * delta
	global_position = global_position.lerp(target, weight)
	var lift = Vector3.UP * look_height
	look_at(car.global_position + lift)
	# a wider view at high speed feels faster
	var ratio = car.speed_ratio()
	var target_fov = lerp(normal_fov, fast_fov, ratio)
	fov = lerp(fov, target_fov, FOV_SMOOTH * delta)
	
	
func target_position():
	var behind = car.global_basis.z * distance
	var up = Vector3.UP * heights
	return car.global_position + behind + up
