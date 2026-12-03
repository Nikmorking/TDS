extends Control

@export var need = 4

var schot = 0
 


func add():
	schot +=1
	print(schot)
	if schot == need:
		Global.esc()
		hide()
		Global.win_minigame.emit("schitok")
		Global.light_off()
		Global.mini_game = false


func start():
	show()
	Global.stop()
	Global.mini_game = true
