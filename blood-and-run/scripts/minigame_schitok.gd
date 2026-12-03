extends Control

@export var need = 4

var schot = 0
 


func add():
	schot +=1
	print(schot)
	if schot == need:
		Global.esc()
		Global.win_minigame.emit("schitok")


func start():
	show()
	Global.stop()
