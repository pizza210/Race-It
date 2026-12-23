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
# grip: how quickly sideways sliding stops
@export var grip := 8.0
@export var drift_grip := 1.2
@export var handbrake_drag := 8.0
# hitting a barrier slows you down
@export var wall_drag := 45.0
@export var body_color := Color(0.85, 0.15, 0.1)
# a barrier never slows you below this,
# so you can always drive or reverse away
const WALL_MIN_SPEED := 15.0
# below this speed, "break" means reverse
const STOP_SPEED := 10.5
# pressd against a wall, the car can still turn as if moving at this speed
const WALL_TURN_SPEED := 4.0
# how fast the nose turns to glide along a wall
const WALL_ALIGN := 4.0
# below this speed the car turns less
const FULL_TURN_SPEED := 10.0
# At top speed the car turns 55% less
const HIGH_SPEED_TURN := 0.55
const WHEEL_TURN := 0.5
const WHEEL_RADIUS := 0.44
const TILT_SMOOTH := 8.0
# how fast the steering moves from center to full lock
const STEER_SPEED := 5.0
const WHEEL := "Model/Sports/Sports wheel "

var speed := 0.0
var steer := 0.0
var can_drive := false

@onready var model = $Model
@onready var body = $Model/Sports/Sports
@onready var wheel_fl = get_node(WHEEL + "front left")
@onready var wheel_fr = get_node(WHEEL + "front right")
@onready var wheel_rl = get_node(WHEEL + "rear left")
@onready var wheel_rr = get_node(WHEEL + "rear right")


func _ready():
	paint(body_color)
	


func _physics_process(delta):
	var throttle := 0.0
	var wanted_steer := 0.0
	if can_drive:
		throttle = Input.get_axis("brake", "accelerate")
		wanted_steer = Input.get_axis("streer_right","streer_left")
		# turn the steering smoothly, not in one jump
		var step = STEER_SPEED * delta
		steer = move_toward(steer, wanted_steer, step)
		turn(throttle, delta)
	drive(throttle, delta)
	move_and_slide()
	if is_on_wall() and abs(speed) > STOP_SPEED:
		glide_along_wall(delta)
	tilt_to_ground(delta)
	spin_wheels(delta)
	
	
func turn(throttle, delta):
	# a car cannot turn while it is standing still
	var move = speed
	# but stuck on a wall, the wheels still push
	if is_on_floor() and abs(speed) < WALL_TURN_SPEED:
		move = WALL_TURN_SPEED * sign(throttle)
	var amount = clamp(move / FULL_TURN_SPEED, -1.0, 1.0)
	# and at high speed  it turns less
	amount *= 1.0 - HIGH_SPEED_TURN * speed_ratio()
	rotate_y(steer * turn_speed * amount * delta)
	
	
func drive(throttle, delta):
	var forward = -global_basis.z
	var side = global_basis.x
	# split velocity into forward and sideways parts
	speed = velocity.dot(forward)
	var slide = velocity.dot(side)
	
	var change = acceleration * delta
	if throttle > 0:
		speed = move_toward(speed, max_speed, change)
	elif throttle < 0 and speed > STOP_SPEED:
		speed = move_toward(speed, 0, brake_force * delta)
	elif throttle < 0:
		speed = move_toward(speed, -reverse_speed, change)
	else:
		speed = move_toward(speed, 0, coast_drag* delta)
		
	if is_on_floor() and abs(speed) > WALL_MIN_SPEED:
		# head-on hit slows a lot, a scrape only a bit
		var normal = get_wall_normal()
		var hit = abs(forward.dot(normal))
		var limit = WALL_MIN_SPEED * sign(speed)
		var slow = wall_drag * hit * delta
		speed = move_toward(speed, limit, slow)
		
	# gripremoves the slide, the handbrake keep it
	var tyre_grip = grip
	if Input.is_action_pressed("handbrake") and can_drive:
		tyre_grip = drift_grip
		var drag = handbrake_drag * delta
		speed = move_toward(speed, 0, drag)
	slide = lerp(slide, 0.0, tyre_grip * delta)
		
		
	var fall = velocity.y
	if not is_on_floor():
		fall -= gravity * delta
	velocity = forward * speed + side * slide
	velocity.y = fall
	
	
func glide_along_wall(delta):
	#turn the nose so the car slides along the barrier instead of sticking to it
	var normal = get_wall_normal()
	var forward = -global_basis.z
	var along = forward - normal * forward.dot(normal)
	along.y = 0
	if along.length() < 0.1:
		return
		var angle = forward.signed_angle_to(along, Vector3.UP)
		rotate_y(angle * WALL_ALIGN * delta)
		

func tilt_to_ground(delta):
	#lean the car model so it sits flat on hills
	var up = Vector3.UP
	if is_on_floor():
		up = global_basis.inverse() * get_floor_normal()
	var target = Basis(Quaternion(Vector3.UP, up))
	var weight = TILT_SMOOTH * delta
	model.basis = model.basis.slerp(target, weight)

func spin_wheels(delta):
	var spin = speed / WHEEL_RADIUS * delta
	for wheel in [wheel_fl, wheel_fr, wheel_rl, wheel_rr]:
		wheel.rotation.x += spin
	wheel_fl.rotation.y = steer * WHEEL_TURN
	wheel_fr.rotation.y = steer * WHEEL_TURN


func paint(color):
	# the body color is its own material: copy it,
	# change the color, and put the copy on the car
	var mat = body.mesh.surface_get_material(0)
	mat = mat.duplicate()
	mat.albedo_color = color
	body.set_surface_override_material(0, mat)
	

func reset_to(spot):
	global_transform = spot
	velocity = Vector3.ZERO
	speed = 0.0
	reset_physics_interpolation()


func speed_ratio():
	return abs(speed) / max_speed


func speed_kmh():
	return abs(speed) * 3.6
