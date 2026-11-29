extends Area3D

var kol_musor = 0
var mus = load("res://Расходники/rigid_body_3d.tscn")
@export var maxim = 7
var cleaned = false  # после уборки бак больше не заполняется

func _ready():
	bros_musor()

func bros_musor():
	if cleaned:
		return
	if kol_musor >= maxim:
		$Timer.stop()
		return
	kol_musor += 1
	var musor = mus.instantiate()
	$musor.add_child(musor)
	for i in kol_musor:
		if $musor.get_child_count() != 1:
			$musor.get_children()[i].show()
	pass


func _on_body_entered(body: Node3D):
	if cleaned:
		return
	if !body.freeze:
		if body.named == "paket":
			return
		print("Буква: E")
		bros_musor()
	pass # Replace with function body.

func pochin():
	cleaned = true
	for i in $musor.get_children():
		i.queue_free()
	kol_musor = 0
	$Timer.stop()

func _on_timer_timeout():
	bros_musor()
	pass # Replace with function body.
