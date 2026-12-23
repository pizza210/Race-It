extends Node3D
# puts checkpoints along the track and checks
#that that car passes them in tthe right order.

signal lap_finished

# checkpoint 0 is the start / finish line
const COUNT := 8
const GATE_SIZE := Vector3(16, 8, 3)
const RESET_HEIGHT = 1

# where each checkpoints is
var spots = []
# the checkpoint the car must reach next
var next := 1
# the last checkpoint the car passed
var last := 0

@onready var path = $"../Track/TrackPath"
@onready var beacon = $Beacon

func _ready():
	var length = path.curve.get_baked_length()
	for i in COUNT:
		var offset = length * i / COUNT
		var spot = path.curve.sample_baked_with_rotation(offset)
		spot = path.global_transform *  spot
		spots.append(spot)
		add_gate(spot, i)
	beacon.global_transform = spots[next]
	
	
func add_gate(spot, index):
	var gate = Area3D.new()
	var shape = CollisionShape3D.new()
	shape.shape = BoxShape3D.new()
	shape.shape.size = GATE_SIZE
	gate.add_child(shape)
	add_child(gate)
	gate.global_transform = spot
	gate.body_entered.connect(_on_gate.bind(index))
	
	
func _on_gate(body, index):
	if not body is CharacterBody3D or index != next:
		return
	last = index
	if index == 0:
		lap_finished.emit()
	next = (next + 1) % COUNT
	beacon.global_transform = spots[next]
	
	
func last_spot():
	var lift = Vector3.UP * RESET_HEIGHT
	return spots[last].translated(lift)
