extends Control

@export var need = 4

var schot = 0
 
var pos_x = []

func _ready() -> void:
	for i in get_children():
		pos_x.append(i.get_node("down1").global_position.x)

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
	pos_x.shuffle()
	print(pos_x)
	for i in get_children().size():
		get_child(i).get_node("down1").global_position.x = pos_x[i]
	show()
	Global.stop()
	Global.mini_game = true
