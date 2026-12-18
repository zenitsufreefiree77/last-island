extends StaticBody3D

var is_open := false
var busy := false

func interact():
    if busy:
        return

    busy = true
    is_open = not is_open

    var target_angle = deg_to_rad(90.0 if is_open else 0.0)
    var tween = create_tween()
    tween.tween_property(self, "rotation:y", target_angle, 0.35)
    tween.finished.connect(func(): busy = false)

func open():
    if not is_open:
        interact()

func close():
    if is_open:
        interact()
