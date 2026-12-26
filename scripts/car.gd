extends CharacterBody3D
class_name ReTwiztCar

@export var is_player := false
@export var max_speed := 27.0
@export var acceleration := 22.0
@export var turn_speed := 2.0
@export var max_health := 100.0

var health := 100.0
var throttle := 0.0
var steering := 0.0
var boost := false
var fire_cooldown := 0.0
var target: Node3D
var body_mesh: MeshInstance3D
var health_label: Label

func _ready() -> void:
    health = max_health
    _build_car()

func _physics_process(delta: float) -> void:
    fire_cooldown = maxf(0.0, fire_cooldown - delta)
    if is_player:
        throttle = Input.get_action_strength("accelerate") - Input.get_action_strength("reverse")
        steering = Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
        boost = Input.is_action_pressed("boost")
        if Input.is_action_just_pressed("fire"):
            fire_energy_bolt()
    else:
        _update_ai(delta)

    var speed_limit := max_speed * (1.35 if boost else 1.0)
    var forward := -global_transform.basis.z
    var forward_speed := velocity.dot(forward)
    var desired := throttle * speed_limit
    var handbraking := is_player and Input.is_action_pressed("handbrake")
    var change := acceleration * (1.65 if absf(desired) > absf(forward_speed) else 1.2) * delta
    var new_speed := move_toward(forward_speed, desired, change)
    var lateral := velocity - forward * forward_speed
    var grip := 1.0 if handbraking else 4.0
    velocity = forward * new_speed + lateral * maxf(0.0, 1.0 - delta * grip)
    if handbraking:
        velocity *= maxf(0.0, 1.0 - delta * 0.7)
    var steer_factor := clampf(absf(forward_speed) / 5.0, 0.18, 1.0)
    rotate_y(-steering * turn_speed * steer_factor * delta * signf(forward_speed if absf(forward_speed) > 0.1 else 1.0))
    if not is_player and target and global_position.distance_to(target.global_position) < 34.0:
        if fire_cooldown <= 0.0:
            fire_energy_bolt()
    move_and_slide()
    global_position.y = 0.8
    if health <= 0.0:
        queue_free()

func _update_ai(delta: float) -> void:
    if not is_instance_valid(target):
        throttle = 0.0
        steering = 0.0
        return
    var local_target := global_transform.affine_inverse() * target.global_position
    steering = clampf(local_target.x / 10.0, -1.0, 1.0)
    throttle = 0.78 if absf(local_target.z) > 5.0 else -0.25
    boost = false

func _build_car() -> void:
    var collider := CollisionShape3D.new()
    var box := BoxShape3D.new()
    box.size = Vector3(2.0, 1.15, 4.0)
    collider.shape = box
    collider.position.y = 0.65
    add_child(collider)

    body_mesh = MeshInstance3D.new()
    var body := BoxMesh.new()
    body.size = Vector3(2.0, 0.85, 4.0)
    body_mesh.mesh = body
    body_mesh.position.y = 0.65
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.62, 0.12, 0.08) if is_player else Color(0.66, 0.43, 0.10)
    mat.metallic = 0.48
    mat.roughness = 0.55
    body_mesh.material_override = mat
    add_child(body_mesh)

    var cabin := MeshInstance3D.new()
    var cabin_mesh := BoxMesh.new()
    cabin_mesh.size = Vector3(1.45, 0.62, 1.7)
    cabin.mesh = cabin_mesh
    cabin.position = Vector3(0, 1.28, -0.25)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.055, 0.09, 0.12)
    glass.metallic = 0.7
    cabin.material_override = glass
    add_child(cabin)

    for side in [-1.0, 1.0]:
        for z in [-1.35, 1.35]:
            var wheel := MeshInstance3D.new()
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.42
            cylinder.bottom_radius = 0.42
            cylinder.height = 0.28
            wheel.mesh = cylinder
            wheel.position = Vector3(side * 1.03, 0.42, z)
            wheel.rotation.z = PI / 2.0
            var rubber := StandardMaterial3D.new()
            rubber.albedo_color = Color(0.025, 0.027, 0.03)
            wheel.material_override = rubber
            add_child(wheel)

func fire_energy_bolt() -> void:
    if fire_cooldown > 0.0:
        return
    fire_cooldown = 0.62 if is_player else 1.55
    var bolt := Area3D.new()
    bolt.name = "EnergyBolt"
    var mesh := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 0.28
    sphere.height = 0.56
    mesh.mesh = sphere
    var glow := StandardMaterial3D.new()
    glow.albedo_color = Color(0.15, 0.85, 1.0) if is_player else Color(1.0, 0.45, 0.12)
    glow.emission_enabled = true
    glow.emission = glow.albedo_color
    mesh.material_override = glow
    bolt.add_child(mesh)
    var shape_node := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 0.42
    shape_node.shape = shape
    bolt.add_child(shape_node)
    bolt.global_position = global_position + Vector3.UP * 1.0 + (-global_transform.basis.z * 2.6)
    bolt.set_meta("owner", self)
    bolt.set_meta("direction", -global_transform.basis.z)
    bolt.set_meta("life", 2.2)
    bolt.set_script(load("res://scripts/projectile.gd"))
    get_tree().current_scene.add_child(bolt)

func take_damage(amount: float) -> void:
    health = maxf(0.0, health - amount)
