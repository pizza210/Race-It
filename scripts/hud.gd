extends CanvasLayer
# speed, lap, timers, countdown and the finish screen.

@onready var race = $"../RaceManager"


func show_message(text):
	%Message.text = text



func show_finish(total, best):
	var text = "Total %s\nBest lap %s"
	var a = race.format_time(total)
	var b = race.format_time(best)
	%ResultLabel.text = text % [a, b]
	%FinishPanel.show()
	%RestartButton.grab_focus()
