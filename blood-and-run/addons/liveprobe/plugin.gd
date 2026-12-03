@tool
extends EditorPlugin

# Плагин сам не запускает сервер: рантайм-часть подключена как autoload
# LiveProbe в project.godot. Здесь он только регистрируется в редакторе.
func _enter_tree() -> void:
	print("[LiveProbe] editor plugin loaded; runtime autoload: LiveProbe")

func _exit_tree() -> void:
	print("[LiveProbe] editor plugin unloaded")
