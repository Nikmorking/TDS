extends Node2D

@onready var tile_map_layer = $TileMapLayer
@onready var min_x = 478.0
@onready var max_x = 720.0
@onready var min_y = 174.0
@onready var max_y = 496.0

const colos = preload("res://Сцены/Kolosi.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$ProgressBar.value = $ProgressBar.max_value
	var tile_set = tile_map_layer.tile_set
	var position = Vector2i(5, 3)
	var source_id = 0
	var atlas_coords = Vector2i(1, 0) # второй тайл в первой строке
	tile_map_layer.set_cell(position, source_id, atlas_coords)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func crate_rastenie(rastenie):
	var rastenie_inst = rastenie.instantiate()
	add_child(rastenie_inst)
	
	var random_x = randf_range(min_x, max_x)
	var random_y = randf_range(min_y, max_y)
	var random_position = Vector2(random_x, random_y)
	rastenie_inst.global_position = random_position

func _physics_process(delta: float) -> void:
	$Label.text = str(vse.pshenica)


func _on_timer_timeout() -> void:
	crate_rastenie(colos)
	pass # Replace with function body.


func _on_vremya_timeout() -> void:
	$ProgressBar.value -= 0.01
	$Label2.text = str($ProgressBar.value) + " S"
	if $ProgressBar.value == 0:
		print("Время вышло")
	pass # Replace with function body.
