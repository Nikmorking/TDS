extends Area3D

var mini_type = "Musorka"
var kol_musor = 0
var mus = load("res://Расходники/rigid_body_3d.tscn")
@export var maxim = 7
var cleaned = false  # после уборки бак больше не заполняется
var spawned: Array = []  # все созданные куски, в том числе унесённые из бака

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
	spawned.append(musor)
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
	$Timer.stop()
	$Timer.autostart = false
	# Удаляем ВСЕ куски этого бака, включая те, что игрок унёс из $musor
	for item in spawned:
		if is_instance_valid(item):
			var parent = item.get_parent()
			if parent:
				parent.remove_child(item)
			item.free()
	spawned.clear()
	for i in $musor.get_children():
		i.queue_free()
	kol_musor = 0

func _on_timer_timeout():
	bros_musor()
	pass # Replace with function body.
