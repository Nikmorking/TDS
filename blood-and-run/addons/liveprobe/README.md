# LiveProbe

Файловый мост к запущенной игре для автоматизированных проверок.
Подключён как autoload `LiveProbe` в `project.godot` (плагин в редакторе нужен только для регистрации).

## Как пользоваться

Путь к файлам — `user://` проекта (например,
`~/.local/share/godot/app_userdata/Blood and run/`).

1. Записать команду в `liveprobe_cmd.json`, например:
   ```json
   {"cmd":"state"}
   ```
2. Прочитать ответ из `liveprobe_out.json`.

Autoload опрашивает файл каждый кадр; чтобы отправить следующую команду,
измените содержимое файла (при повторе того же текста ответ не обновляется).

## Команды

- `{"cmd":"state"}` — позиция, поворот, скорость игрока и список реальных
  контактов `move_and_slide` (узел, нормаль, точка).
- `{"cmd":"colliders","origin":[x,y,z],"radius":4}` — список коллайдеров рядом
  с точкой: путь, расстояние, слой/маска, тип и размер формы, соседние визуальные
  узлы. Если `origin` не задан — используется позиция игрока.
- `{"cmd":"teleport","position":[x,y,z],"yaw":180}` — переместить игрока.
- `{"cmd":"find","name":"CollisionShape3D9"}` — поиск узлов по подстроке имени.
- `{"cmd":"call","path":"/root/Node3D/cont_players/Player/Camera3D/minigame_musor","method":"start"}` — вызвать метод узла (например, открыть мини-игру без прохождения триггера).

## Пример (shell)

```sh
U="$HOME/.local/share/godot/app_userdata/Blood and run"
echo '{"cmd":"colliders","origin":[-18.9,1.8,2.7],"radius":4}' > "$U/liveprobe_cmd.json"
sleep 1 && cat "$U/liveprobe_out.json"
```
