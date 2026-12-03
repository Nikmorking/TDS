extends Control
## Мини-игра: перетащить весь мусор в пакет.
## Сигнал win подключён в player.tscn к руки._on_minigame_musor_win().

signal win

@export var need_colstvo: int = 3

const TRASH_TEXTURES: Array[Texture2D] = [
	preload("res://Texture/Trash_01.jpg"),
	preload("res://Texture/Trash_02.jpg"),
	preload("res://Texture/Trash_03.jpg"),
	preload("res://Texture/Trash_04.jpg"),
	preload("res://Texture/Trash_05.jpg"),
]

@onready var bag: Control = $Bag
@onready var counter: Label = $Header/Counter

var items: Array[Control] = []
var dragging: Control = null
var drag_offset: Vector2 = Vector2.ZERO
var collected: int = 0
var running: bool = false

func _ready() -> void:
	hide()
	mouse_filter = Control.MOUSE_FILTER_STOP

func start() -> void:
	randomize()  # без этого randi_range каждый запуск выдаёт одинаковые позиции
	_reset()
	running = true
	show()
	var total: int = max(1, need_colstvo)
	for i in total:
		var index: int = i
		var item := TextureRect.new()
		item.texture = TRASH_TEXTURES[index % TRASH_TEXTURES.size()]
		item.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		item.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		item.custom_minimum_size = Vector2(110, 110)
		item.size = Vector2(110, 110)
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.z_index = 2
		add_child(item)
		item.position = _spawn_position(index)
		item.size = Vector2(110, 110)
		items.append(item)
	_update_counter()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var global_node := get_node_or_null("/root/Global")
	if global_node: global_node.isOnMenu = true

func _spawn_position(_i: int) -> Vector2:
	# Пробуем развести куски мусора по игровому полю, а не в одну точку
	for _attempt in 12:
		var point := Vector2(randi_range(70, 610), randi_range(180, 520))
		var free_place := true
		for other in items:
			if is_instance_valid(other) and other.position.distance_to(point) < 130:
				free_place = false
				break
		if free_place:
			return point
	return Vector2(randi_range(70, 610), randi_range(180, 520))

func _reset() -> void:
	for item in items:
		if is_instance_valid(item):
			item.queue_free()
	items.clear()
	dragging = null
	collected = 0
	_update_counter()

func _update_counter() -> void:
	if counter:
		counter.text = "%d / %d" % [collected, max(1, need_colstvo)]

func _inside_bag(item: Control) -> bool:
	if not bag:
		return false
	return bag.get_rect().has_point(item.position + item.size * 0.5)

func _input(event: InputEvent) -> void:
	if not running or not visible:
		return

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		var local: Vector2 = make_canvas_position_local(event.position)
		if event.pressed:
			# Берём самый верхний предмет под курсором
			for i in range(items.size() - 1, -1, -1):
				var item: Control = items[i]
				if is_instance_valid(item) and Rect2(item.position, Vector2(110, 110)).has_point(local):
					dragging = item
					drag_offset = local - item.position
					item.z_index = 5
					get_viewport().set_input_as_handled()
					break
		elif dragging:
			if _inside_bag(dragging):
				_collect(dragging)
			else:
				dragging.z_index = 2
			dragging = null
			get_viewport().set_input_as_handled()

	elif event is InputEventMouseMotion and dragging:
		dragging.position = make_canvas_position_local(event.position) - drag_offset
		get_viewport().set_input_as_handled()

	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_cancel()
		get_viewport().set_input_as_handled()

func _collect(item: Control) -> void:
	items.erase(item)
	collected += 1
	_update_counter()
	var tween := create_tween()
	tween.tween_property(item, "scale", Vector2(0.15, 0.15), 0.15)
	tween.tween_callback(item.queue_free)
	if collected >= max(1, need_colstvo):
		_finish()

func _finish() -> void:
	running = false
	win.emit()
	hide()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	var global_node := get_node_or_null("/root/Global")
	if global_node: global_node.isOnMenu = false

func _cancel() -> void:
	running = false
	_reset()
	hide()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	var global_node := get_node_or_null("/root/Global")
	if global_node: global_node.isOnMenu = false
