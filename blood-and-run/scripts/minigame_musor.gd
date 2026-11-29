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
		item.position = _spawn_position(index)
		add_child(item)
		items.append(item)
	_update_counter()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	Global.isOnMenu = true

func _spawn_position(i: int) -> Vector2:
	var column := i % 3
	var row := i / 3
	return Vector2(
		110 + column * 180 + randi_range(-25, 25),
		170 + row * 180 + randi_range(-25, 25)
	)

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
		var local := to_local(event.position)
		if event.pressed:
			# Берём самый верхний предмет под курсором
			for i in range(items.size() - 1, -1, -1):
				var item: Control = items[i]
				if is_instance_valid(item) and item.get_rect().has_point(local - item.position):
					dragging = item
					drag_offset = local - item.position
					item.z_index = 5
					set_input_as_handled()
					break
		elif dragging:
			if _inside_bag(dragging):
				_collect(dragging)
			else:
				dragging.z_index = 2
			dragging = null
			set_input_as_handled()

	elif event is InputEventMouseMotion and dragging:
		dragging.position = to_local(event.position) - drag_offset
		set_input_as_handled()

	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_cancel()
		set_input_as_handled()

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
	Global.isOnMenu = false

func _cancel() -> void:
	running = false
	_reset()
	hide()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	Global.isOnMenu = false
