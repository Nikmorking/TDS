extends Line2D

var dragging = 0
var need = 0
var tek = -1
var dragenable = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$down1/Button1.button_down.connect(press.bind("down1"))
	$up2/Button2.button_down.connect(press.bind("up2"))
	$up2/Button2.mouse_entered.connect(get_.bind(2))
	$down1/Button1.mouse_entered.connect(get_.bind(1))
	pass # Replace with function body.

func _process(delta: float) -> void:
	if dragging: 
		points[1] = get_global_mouse_position() - global_position

func get_(num:int):
	tek = num

func press(string:String):
	if !dragenable: return
	dragging = true
	points[0] = get_node(string).position + Vector2(20, 20)
	need = abs(int(string[-1]) -3)
	print(need)
	

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and not event.is_pressed():
			if tek == need and dragenable:
				dragenable = false
				get_parent().add()
			elif dragging:
				points[1] = points[0]
			dragging = false
	#if event is InputEventMouseMotion:
	if event is InputEventMouseMotion and dragging:
			var input: InputEventMouseMotion = event
			points.set(0, input.position)
