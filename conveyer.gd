extends Node3D
class_name Conveyor

@export_category("Nodes")
@export var spawn_point: Node3D
@export var end_point: Node3D
@export var end_raycast: RayCast3D

@export_category("Movement")
var _speed: float = 2.0
@export var speed: float = 2.0: # little trick to change speed and that will ALWAYS change value in shaders.
	set(value):
		_speed = value
		_update_shader_speed()
	get:
		return _speed
		
@export var rotation_lerp_speed: float = 5.0        # dont work i dont know why
@export var handoff_time: float = 0.3               #commit later

@export_category("Objects")
@export var object_scene: PackedScene
@export var drop_if_no_conveyor: bool = true

# ARRAY
var objects_on_conveyor: Array[Node3D] = []

func _ready() -> void:
	_update_shader_speed()

func _process(delta: float) -> void:
	for obj in objects_on_conveyor.duplicate():
		if obj.get_meta("handoff", false):
			continue
		_move_object_along(obj, delta)

func _update_shader_speed() -> void:
	if $lenta and $lenta.get_surface_override_material(0):
		var shader_material = $lenta.get_surface_override_material(0)
		shader_material.set_shader_parameter("speed", _speed)

func spawn_object() -> void:
	if object_scene == null:
		return

	var obj: Node3D = object_scene.instantiate()
	add_child(obj)

	obj.global_position = spawn_point.global_position
	obj.global_transform.basis = _target_basis_for(self)

	obj.set_meta("t", 0.0)
	objects_on_conveyor.append(obj)

func _move_object_along(obj: Node3D, delta: float) -> void:
	var length := spawn_point.global_position.distance_to(end_point.global_position)
	if length <= 0.0001:
		return

	var t: float = obj.get_meta("t", 0.0)
	t += (delta * _speed) / length

	if t >= 1.0:
		_on_reach_end(obj)
		return

	obj.global_position = spawn_point.global_position.lerp(end_point.global_position, t)
	obj.set_meta("t", t)

	var target_basis := _target_basis_for(self)
	obj.global_transform.basis = obj.global_transform.basis.slerp(target_basis, delta * rotation_lerp_speed)

func _on_reach_end(obj: Node3D) -> void:
	if end_raycast.is_colliding():
		var next := _conveyor_from(end_raycast.get_collider())
		if next != null and next != self:
			_start_handoff(obj, next)
			return

	objects_on_conveyor.erase(obj)
	if drop_if_no_conveyor:
		obj.queue_free()

func _start_handoff(obj: Node3D, new_conveyor: Conveyor) -> void:
	if obj.get_meta("handoff", false):
		return
	obj.set_meta("handoff", true)
	objects_on_conveyor.erase(obj)

	var target_pos := new_conveyor.spawn_point.global_position
	var target_basis := _target_basis_for(new_conveyor)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(obj, "global_position", target_pos, handoff_time)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(obj, "global_transform:basis", target_basis, handoff_time)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

	tw.finished.connect(func ():
		var saved_tf := obj.global_transform
		var old_parent := obj.get_parent()
		if old_parent != null and old_parent != new_conveyor:
			old_parent.remove_child(obj)
		if obj.get_parent() != new_conveyor:
			new_conveyor.add_child(obj)

		obj.global_transform = saved_tf
		obj.set_meta("t", 0.0)
		obj.set_meta("handoff", false)

		if not new_conveyor.objects_on_conveyor.has(obj):
			new_conveyor.objects_on_conveyor.append(obj)
	)

func _target_basis_for(conv: Conveyor) -> Basis:
	var fwd_vec := conv.end_point.global_position - conv.spawn_point.global_position
	if fwd_vec.length() < 0.0001:
		fwd_vec = conv.global_transform.basis.z
	else:
		fwd_vec = fwd_vec.normalized()

	var up := conv.global_transform.basis.y.normalized()

	if abs(fwd_vec.dot(up)) > 0.999:
		if abs(fwd_vec.dot(Vector3.UP)) < 0.999:
			up = Vector3.UP
		else:
			up = Vector3.RIGHT

	return Basis.looking_at(fwd_vec, up).orthonormalized()

func _conveyor_from(collider: Object) -> Conveyor:
	var node := collider as Node
	while node:
		if node is Conveyor:
			return node as Conveyor
		node = node.get_parent()
	return null

#ALL buttons and signals i have here, down of file. Its helps me always find they fast.

func _on_button_pressed() -> void:
	spawn_object()


func _on_h_slider_drag_ended(value_changed: bool) -> void:
	speed = $"../HSlider".value
