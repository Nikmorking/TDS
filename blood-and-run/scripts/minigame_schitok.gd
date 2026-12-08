extends Control

@export var need = 4

var schot = 0
 
var pos_x = []

func _ready() -> void:
	for i in $Node.get_children():
		pos_x.append(i.get_node("Button1").global_position.x)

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
	for i in $Node.get_children():
		pos_x.shuffle()
		i.global_position.x = pos_x[0]
		i.get_node("Button1").global_position.x = pos_x[0]
		pos_x.remove_at(0)
	show()
	Global.stop()
	Global.mini_game = true
