extends Node
# countdown, laps, timers, best lap and the finish.

const LAPS := 3
const STEP_TIME := 1.0

var lap := 1
var lap_time := 0.0
var total_time := 0.0
# 0 means "no best lap yet"
var best_lap := 0.0
var racing := false

@onready var car = $"../Car"
@onready var checkpoints = $"../Checkpoints"
@onready var hud = $"../HUD"
@onready var beep = $Beep
@onready var chime = $Chime

func _ready():
	checkpoints.lap_finished.connect(_on_lap_finished)
	countdown()


func countdown():
	for number in [3, 2, 1]:
		hud.show_message(str(number))
		beep.play()
		await wait(STEP_TIME)
	hud.show_message("GO!")
	beep.pitch_scale = 2.0
	beep.play()
	car.can_drive = true
	racing = true
	await wait(STEP_TIME)
	hud.show_message("")
	
	
func wait(seconds):
	# false = this timer stops while the game is paused
	var timer = get_tree().create_timer(seconds, false)
	await timer.timeout
	
	
func _process(delta):
	if racing:
		lap_time += delta
		total_time += delta
		
		
func _on_lap_finished():
	chime.play()
	if best_lap == 0 or lap_time < best_lap:
		best_lap = lap_time
	if lap == LAPS:
		finish()
	else:
		lap += 1
		lap_time = 0.0
		
		
func finish():
	racing = false
	car.can_drive = false
	hud.show_finish(total_time, best_lap)
	
	
func format_time(seconds):
	var minutes = int(seconds / 60)
	var rest = seconds - minutes * 60
	return "%d:%05.2f" % [minutes, rest]
