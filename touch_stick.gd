extends Control
class_name TouchStick

signal changed(value: Vector2)
var knob := Vector2.ZERO
var active_touch := -1
var radius := 72.0

func _ready() -> void:
    custom_minimum_size = Vector2(190, 190)
    queue_redraw()

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and active_touch == -1:
            active_touch = event.index
            _update_stick(event.position)
        elif not event.pressed and event.index == active_touch:
            active_touch = -1
            knob = Vector2.ZERO
            changed.emit(Vector2.ZERO)
            queue_redraw()
    elif event is InputEventScreenDrag and event.index == active_touch:
        _update_stick(event.position)

func _update_stick(pos: Vector2) -> void:
    var center := size * 0.5
    knob = (pos - center).limit_length(radius) / radius
    changed.emit(knob)
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, radius + 13.0, Color(0.04, 0.06, 0.08, 0.58))
    draw_arc(center, radius, 0, TAU, 64, Color(0.65, 0.72, 0.78, 0.5), 3.0)
    draw_circle(center + knob * radius, 35.0, Color(0.78, 0.84, 0.88, 0.78))
