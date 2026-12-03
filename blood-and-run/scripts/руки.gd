extends Node3D

@onready var hand_marker = $SpringArm3D/Hand

@export var rashodniki: Array = [[], []]
var zp = false
var zp_in = false
var points: Array 
var col_rashod = 15
var posled_naklon
var papa: Node3D

#var obj: RigidBody3D
var obj: Node3D
var kol = 0

# Called when the node enters the scene tree for the first time.
func _ready():
	papa = get_parent()
	posled_naklon = papa.rotation_degrees.x
	spawner_hand.spawn_function = _in_hand
	spawner_ras.spawn_function = _stavit
	pass # Replace with function body.

var chin = 0
var aim = false
var pr = false

func _on_timer_3_timeout() -> void:
		#$"../game_ui".remont()
		var target = get_tree().root.get_node_or_null(Global.target) if Global.target else null
		if !target: return
		print(target.get_class())
		if target.mini_type == "Musorka":
			var bin = target
			if bin and bin.has_method("pochin"):
				# Сколько кусков мусора в баке — столько и в мини-игре
				$"../minigame_musor".need_colstvo = max(1, int(bin.get("kol_musor")))	
			$"../minigame_musor".start()
		elif target.mini_type == "Schitok" and !Global.light_work:
			$"../minigame_schitok".start()
		pass # Replace with function body.

func stav_to()->Node:
				var stav = [obj.named, obj.global_position]
				obj.queue_free()
				await get_tree().create_timer(0.0_7).timeout
				var node = _stavit(stav)
				Global.papa.get_node("Расходники").add_child(node)
				node.look_at(Global.get_papa(2, self).global_position)
				node.rotation.x = 0
				node.rotation.z = 0
				return node



func _input(event):
	if Global.mp_mode != "offline" and multiplayer.multiplayer_peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
			if not is_multiplayer_authority():
				return # Если это сетевой клон чужого игрока, полностью игнорируем нажатие
	elif Input.is_action_just_released("ui_open"):
		pr = false
	elif Input.is_action_just_pressed("pkm") and !Global.isOnMenu:
		$Timer2.start()
	elif Input.is_action_just_released("pkm") and !Global.isOnMenu:
		if $SpringArm3D/Hand.get_child_count() >0: obj = $SpringArm3D/Hand.get_child(0)
		if obj:
			var node = await stav_to()
			print((1+sin(get_parent().rotation.x))/2, " ", (1+cos(get_parent().rotation.x))/2)
			node.linear_velocity = (global_position - Global.player.global_position)*$Timer2.time_left*0.03
	elif Input.is_action_just_pressed("ui_open") and !Global.isOnMenu:
		print("click")
		pr = true
		if $SpringArm3D/Hand.get_child_count() >0: obj = $SpringArm3D/Hand.get_child(0)
		if Global.mp_mode == "offline":
			printt(obj)
			if obj: var node = await stav_to()
				#node.linear_velocity.z = -10 * cos(get_parent().rotation.z)
			else:
				if $RayCast3D.is_colliding(): _colling()
		else: if Global.lobby_ready:
			if obj:
				await get_tree().create_timer(0.05).timeout
				request_spawn_ras_on_server.rpc_id(1, [obj.named, obj.global_position])
				#$Timer.start()
			else: 
				if $RayCast3D.is_colliding():
					_colling()
	elif Input.is_action_just_pressed("+"):
		if $SpringArm3D.spring_length < 2.5:
			$SpringArm3D.spring_length += 0.1
	elif Input.is_action_just_pressed("-"):
		if $SpringArm3D.spring_length > 1:
			$SpringArm3D.spring_length -= 0.1
	elif Input.is_action_just_pressed("eat"):
		eat()

var tea = 0
func eat():
		var chi = get_node("SpringArm3D/Hand").get_child(0)
		print(chi)
		if !aim and chi != null:
			print(chi.named)
			if chi.named == "Stakan_cofe" or chi.named == "snack":
				aim = true
				$SpringArm3D/AnimationPlayer.play("В ротик")
				if chi.named == "Stakan_cofe":
					tea += 1
					if tea == 5:
						Global.achivka("Достижение:\nКофеман\nВыпить 15 чашек кофе")

func instance_na(name: String) -> Object:
	var ret_obj
	for i in rashodniki:
		if i[0].find(name) != -1:
			ret_obj = i[1].instantiate()
	if name == "Krest":
		ret_obj.get_node("Area3D/Coll").disabled = false
		Global.krest = true
	return ret_obj


func _physics_process(delta):
	if zp:
		points.set(1, $"шланг/Цилиндр_001".global_position)

var stavit
@onready var spawner_ras: MultiplayerSpawner = Global.papa.get_node("Расходник-инатор")
@onready var spawner_hand: MultiplayerSpawner = get_node("Расходник-инатор")
var rashodnik: Node3D


var mesh: MeshInstance3D
@rpc("any_peer", "call_local")
func fnc_zp():
	if zp_in:
		var col = $RayCast3D.get_collider()
		if col.name == "ZP3":
			points = Global.papa.get_node("LineRenderer3D3").points
			col.get_parent().get_node("mesh/1").hide()
			$"шланг".show()
			mesh = col.get_parent().get_node("mesh/Cylinder_007")
			var shad: ShaderMaterial = mesh.get_surface_override_material(0)
			if shad:
				shad.set_shader_parameter("cutoff_y", -0.124)
				mesh.set_surface_override_material(0, shad)
			col.get_parent().get_node("AudioStreamPlayer3D").play()
		if !zp:
			zp = true
		else:
			$"шланг".hide()
			points.set(1, points.get(0))
			if col.get_parent().name == "CSGBox3D27":
				col.get_parent().get_node("mesh/1").show()
				var mesh: MeshInstance3D = col.get_parent().get_node("mesh/Cylinder_007")
				var shad: ShaderMaterial = mesh.get_surface_override_material(0)
				shad.set_shader_parameter("cutoff_y", -0.4)
				mesh.set_surface_override_material(0, shad)
			zp = false
	pass


func _on_area_3d_area_entered(area: Area3D) -> void:
	print("dadf")
	zp_in = true
	pass # Replace with function body.


func _on_area_3d_area_exited(area: Area3D) -> void:
	points.set(1, points.get(0))
	$"шланг".hide()
	Global.papa.get_node("Zp/CSGBox3D27/mesh/1").show()
	if mesh: 
		var shad: ShaderMaterial = mesh.get_surface_override_material(0)
		shad.set_shader_parameter("cutoff_y", -0.4)
		mesh.set_surface_override_material(0, shad)
	zp = false
	zp_in = false
	pass # Replace with function body.

var kalendar = 0
var is_rem = false
func _colling():
	is_rem = false
	var col: Node3D = $RayCast3D.get_collider()
	print("coll", col.name)
	if col.name == "big musorka":
		Global.start_dialog.emit("zurk")
	if col.is_class("Area3D"):
		if col.name == "No_human" and Global.papa.y_kassu:
			col.get_parent().look_to(Global.get_papa(2, self))
			Global.start_dialog.emit("start")
		var kasa = col.get_parent()
		if col.name == "Stakan":
			if kasa.kol_stakan > 0:
				add_in_hand.rpc("Stakan")
				kasa.vzat_stakan.rpc()
				pass
		elif col.name == "Календарь":
			kalendar += 1
			if kalendar == 6:
				if Global.fara_days == 3:
					Global.achivka("Достижение: \n С 3 сентября!")
					printerr("Буква: U")
					col.get_node("Aud").play()
					kalendar = 0
					pass
		elif col.name == "Бак" and zp:
			col.get_node("Au").play()
			Global.papa.zaprav.rpc()
			print(Global.get_papa(3, self), "zzz")
		elif col.name == "Cofe_machine":
			if kasa.cofe <= 0:
				kasa.sel("Нет кофе")
			elif not kasa.stakan:
				kasa.sel("нет стакана")
			elif not Global.light_work:
				kasa.sel("нет света")
			else:
				kasa.sel("Варка")
				kasa.get_node("Cofe_machine/AudioStreamPlayer3D").play()
			if kasa.cofe_gotova:
				kasa.cofe_gotova = false
				if Global.mp_mode == "offline":
					add_in_hand("Stakan_cofe")
				else:
					request_spawn_hand_on_server.rpc_id(1, "Stakan_cofe")
				kasa.sel(str(kasa.cofe)+"/10")
				kasa.get_node("Cofe_machine/Stakan_s_cofe").hide()
			pass
		elif col.name == "Снеки":
			if kasa.snacks > 0:
				if Global.mp_mode == "offline":
					add_in_hand("snack")
					kasa.vzat_snack()
				else:
					add_in_hand.rpc( "snack")
					kasa.vzat_snack.rpc()
			pass
		elif col.name == "musorka3":
			get_node("Timer3").start()
			Global.target = col.get_parent().get_path()
		elif col.name == "schitok":
			get_node("Timer3").start()
			Global.target = col.get_path()
		
	elif col.is_class("RigidBody3D"):
		if !col.freeze:
			await get_tree().create_timer(0.05).timeout
			if Global.mp_mode == "offline": add_in_hand(col.named)
			else: add_in_hand.rpc(col.named)
			if col.get_parent().name == "Расходники":
				Global.papa.destroy_col.rpc(col.name)
	elif Global.papa.get_node("Расходники").get_children().size() < col_rashod:
		if Global.mp_mode == "offline": add_in_hand(col.name)
		else: add_in_hand.rpc(col.name)
		print(col.get_parent())
		if Global.get_papa(2, col).name == "Ящики":
			col.get_parent().get_node("AudioStreamPlayer3D").play()
	else:
		$"../.."._print_in_ui("               O \n \n ты утилизируй шнягу")
		print("Продай что нибудь ненужное! Но чтобы продать что то ненужное,сначало нужно купить что-то ненужное, а у нас денег нет.")
	fnc_zp.rpc()



func _on_tik_timeout():
	var tek_nakl = papa.rotation_degrees.x
	if obj:
		if obj.named == "Cofe":
			print(absf(tek_nakl - posled_naklon))
			if absf(papa.rotation_degrees.x - posled_naklon) > 16:
				obj.get_node("Hik").play()
			elif absf(tek_nakl - posled_naklon) < 7:
				obj.get_node("Hik").stop()
	posled_naklon = tek_nakl
	pass # Replace with function body.


func _on_animation_player_animation_finished(anim_name):
	aim = false
	pass # Replace with function body.


func _stavit(stav):
	var node: Node3D = instance_na(stav.get(0))
	node.global_position = stav.get(1)
	if aim:
		$SpringArm3D/AnimationPlayer.play("RESET")
	Global.krest = false
	node.freeze = false
	node.gravity_scale = 1.4
	for i in hand_marker.get_children():
		if i.is_class("RigidBody3D"):
			i.queue_free()
	var coll: CollisionShape3D = node.get_node("Coll")
	coll.disabled = false
	node.rotation = get_parent().rotation
	if node.named == "Krest":
				node.get_node("Time").start()
	if stav.get(0) == "snack": node.rotate_y(1.57)
	return node

@rpc("any_peer", "call_local")
func add_in_hand(data):
	await get_tree().create_timer(0.05).timeout
	var item_name = str(data)
	var node = instance_na(item_name)
	print(data)
	if node:
		node.position = Vector3.ZERO
		node.name = node.name + str(kol)
		node.freeze = true
		node.get_node('Coll').disabled = true
		kol += 1
		print(node.get_class())
		hand_marker.add_child(node)
	

func _in_hand(data):
	await get_tree().create_timer(0.05).timeout
	var item_name = data
	var node = instance_na(item_name)
	print(data)
	if node:
		node.position = Vector3.ZERO
		node.name = node.name + str(kol)
		node.freeze = true
		kol += 1
		print(node.get_class())
		return node
	return node

@rpc("any_peer", "call_local")
func request_spawn_hand_on_server(stav):
	if multiplayer.is_server():
		spawner_hand.spawn(stav)

@rpc("any_peer", "call_local")
func request_spawn_ras_on_server(stav):
	if multiplayer.is_server():
		$SpringArm3D/Hand.get_child(0).queue_free()
		spawner_ras.spawn(stav)
		



func icons():
	var ui = get_parent().get_node("game_ui")
	if !ui:
		return
	$"../game_ui".back()
	if $SpringArm3D/Hand.get_child_count() == 0:
		var col = $RayCast3D.get_collider()
		if col:
			var col_name: String = col.name
			if col_name == "No_human" && Global.papa.y_kassu:
					$"../game_ui".change("Разговор")
			elif !col_name.find("Door"):
					$"../game_ui".change("2")
					Global.nav_door.emit(col, true)
			elif col_name == "big musorka":
					$"../game_ui".change("Лупа")
			elif col_name == "schitok": 
				if $SpringArm3D/Hand.get_child_count() == 0  and !Global.light_work:
					$"../game_ui".change("work")
			elif col_name == "musorka3": 
				#if $SpringArm3D/Hand.get_child_count() == 1:
				$"../game_ui".change("work")
			else:
				if col.is_class("RigidBody3D") or col.name == "Бак" or Global.get_papa(2, col).name == "Ящики":
					$"../game_ui".change("Sprite2D")
				elif col.name == "Stakan": 
					if col.get_parent().kol_stakan != 0: 
						$"../game_ui".change("Sprite2D")
	if !$RayCast3D.get_collider(): $"../game_ui".back()
	pass


func _on_minigame_musor_win():
	if Global.target == null:
		return
	var target = get_tree().root.get_node_or_null(Global.target)
	if not target:
		return
	var bin = target.get_parent()
	# Не даём пакет и не «очищаем» пустую мусорку повторно
	if not bin or not bin.has_method("pochin") or int(bin.get("kol_musor")) <= 0:
		return
	add_in_hand("paket")
	bin.pochin()
	Global.target = null
	pass # Replace with function body.
