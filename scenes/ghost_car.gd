extends Node3D
# Ghost car records the player's lap and replays the fastest one.

@export var car: Node3D

const SAVE_PATH := "user://ghost.save"

var current_lap : Array[Transform3D] = []
var best_lap: Array[Transform3D] = []
var frame := 0
var running := false


func _ready():
	visible = false
	if car == null:
		push_error("Set Car in the GhostCar Inspector")
		set_physics_process(false)
		return
	# make the ghost see-through
	for mesh in car.find_children("*", "MeshInstance3D", true, false):
		var copy := MeshInstance3D.new()
		copy.mesh = mesh.mesh
		copy.material_override = mesh.material_override
		for i in mesh.get_surface_override_material_count():
			copy.set_surface_override_material(i, mesh.get_surface_override_material(i))
		copy.transparency = 0.6
		copy.transform = car.global_transform.affine_inverse() * mesh.global_transform
		add_child(copy)
		
	load_ghost()
	
		
# call the race starts, and again right after each lap finishes.
func start_lap():
	print("start_lap, best frames: ", best_lap.size(), "meshes: ", find_children("*", "GeometryInstance3D", true, false).size())
	current_lap = []
	frame = 0
	running = true
	visible = not best_lap.is_empty()
	if visible:
		global_transform = best_lap[0]
	
	
# call only when a valid lap is completed.
func finish_lap():
	if not running or current_lap.is_empty():
		return
	running = false
	if best_lap.is_empty() or current_lap.size() < best_lap.size():
		best_lap = current_lap.duplicate()
		save_ghost()


func save_ghost():
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_var(best_lap)
		print("Ghost saved: ", best_lap.size(), " frames")
		
		
func load_ghost():
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		best_lap.assign(file.get_var())
		print("Ghost loaded: ", best_lap.size(), " frames")



func _physics_process(_delta):
	if not running:
		return
		
	current_lap.append(car.global_transform)
		
	if frame < best_lap.size():
		global_transform = best_lap[frame]
	else:
		visible = false 
		
	frame += 1
			
			
