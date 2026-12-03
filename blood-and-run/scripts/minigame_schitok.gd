extends Control

@export var need = 4

var schot = 0
 

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.

func add():
	schot +=1
	print(schot)
	if schot == need:
		Global.esc()
		Global.win_minigame.emit("schitok")
		queue_free()


func start():
	show()
	Global.stop()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass
