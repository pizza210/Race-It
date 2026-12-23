extends CanvasLayer
# speed, lap, timers, countdown and the finish screen.

const MENU_SCENE := "res://scenes/main_menu.tscn"

@onready var race = $"../RaceManager"
@onready var car = $"../Car"


func _ready():
	%RestartButton.pressed.connect(restart)
	%MenuButton.pressed.connect(go_to_menu)
	
	
func _process(_delta):
	%SpeedLabel.text = str(int(car.speed_kmh()))
	%SpeedBar.value = car.speed_ratio()
	%LapLabel.text = "%d/%d" % [race.lap, race.LAPS]
	%TimeLabel.text = race.format_time(race.lap_time)
	if race.best_lap > 0:
		%BestLabel.text = race.format_time(race.best_lap)

func show_message(text):
	%Message.text = text


func show_finish(total, best):
	var text = "Total %s\nBest lap %s"
	var a = race.format_time(total)
	var b = race.format_time(best)
	%ResultLabel.text = text % [a, b]
	%FinishPanel.show()
	%RestartButton.grab_focus()


func restart():
	get_tree().reload_current_scene()
	
	
func go_to_menu():
	get_tree().change_scene_to_file(MENU_SCENE)
