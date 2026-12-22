extends CharacterBody3D
# CharacteraBody3d, not VehicleBody3D because with it we can decide 
# How the car moves, so it is easy to tune
# and it never flips like a real-physics car.

# speed are in metres per second (42 = 150km/h)
@export var max_speed := 42.0
@export var reverse_speed := 10.0
@export var acceleration := 15.0
@export var brake_force := 20.0
# slows the car down when no key is pressed
@export var coast_drag := 4.0
@export var gravity := 30.0
# turning, in radius per second
@export var turn_speed := 2.0

# below this speed, "break" means reverse
const STOP_SPEED := 0.5
# below this speed the car turns less
const FULL_TURN_SPEED := 10.0
# At top speed the car turns 55% less
const HIGH_SPEED_TURN := 0.55
# how fast the steering moves from center to full lock
const STEER_SPEED := 5.0

var speed := 0.0
var steer := 0.0
var can_drive := true



func _physics_process(delta):
	var throttle := 0.0
	var wanted_steer := 0.0
	if can_drive:
		throttle = Input.get_axis("brake", "accelerate")
		wanted_steer = Input.get_axis("streer_right","streer_left")
		# turn the steering smoothly, not in one jump
		var step = STEER_SPEED * delta
		steer = move_toward(steer, wanted_steer, step)
		turn(delta)
	drive(throttle, delta)
	move_and_slide()
	
	
func turn(delta):
	# a car cannot turn while it is standing still
	var move = speed
	var amount = clamp(move / FULL_TURN_SPEED, -1.0, 1.0)
	# and at high speed  it turns less
	amount *= 1.0 - HIGH_SPEED_TURN * speed_ratio()
	rotate_y(steer * turn_speed * amount * delta)
	
	
func drive(throttle, delta):
	var forward = -global_basis.z
	speed = velocity.dot(forward)
	
	var change = acceleration * delta
	if throttle > 0:
		speed = move_toward(speed, max_speed, change)
	elif throttle < 0 and speed > STOP_SPEED:
		speed = move_toward(speed, 0, brake_force * delta)
	elif throttle < 0:
		speed = move_toward(speed, -reverse_speed, change)
	else:
		speed = move_toward(speed, 0, coast_drag* delta)
		
	var fall = velocity.y
	if not is_on_floor():
		fall -= gravity * delta
	velocity = forward * speed 
	velocity.y = fall
	
	
func speed_ratio():
	return abs(speed) / max_speed
