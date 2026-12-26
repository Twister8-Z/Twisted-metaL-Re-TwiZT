extends Area3D

var direction := Vector3.FORWARD
var speed := 34.0
var life := 2.2
var source: Node

func _ready() -> void:
    direction = get_meta("direction", Vector3.FORWARD)
    source = get_meta("owner", null)
    body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
    global_position += direction * speed * delta
    life -= delta
    if life <= 0.0:
        queue_free()

func _on_body_entered(body: Node3D) -> void:
    if body is ReTwiztCar and body != source:
        body.take_damage(24.0)
        queue_free()
