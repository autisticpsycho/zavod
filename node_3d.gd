# GridPlacer.gd
@tool
extends Node3D

# Параметры сетки
@export var cell_size: Vector3 = Vector3(2, 2, 2)
@export var grid_size: Vector3 = Vector3(10, 0, 10) # x, y, z
@export var prefab: PackedScene

# Визуализация сетки
var grid_mesh_instance: MeshInstance3D

func _ready():
	if Engine.is_editor_hint():
		_create_grid_mesh()

func _create_grid_mesh():
	if grid_mesh_instance:
		grid_mesh_instance.queue_free()

	var mesh = ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	mesh.set_color(Color(0.6, 0.6, 0.6))

	# Горизонтальные линии
	for x in range(grid_size.x + 1):
		for z in range(grid_size.z + 1):
			mesh.add_vertex(Vector3(x * cell_size.x, 0, 0))
			mesh.add_vertex(Vector3(x * cell_size.x, 0, grid_size.z * cell_size.z))
			mesh.add_vertex(Vector3(0, 0, z * cell_size.z))
			mesh.add_vertex(Vector3(grid_size.x * cell_size.x, 0, z * cell_size.z))

	mesh.surface_end()

	grid_mesh_instance = MeshInstance3D.new()
	grid_mesh_instance.mesh = mesh
	grid_mesh_instance.name = "EditorGrid"
	add_child(grid_mesh_instance)

# Функция для привязки позиции к сетке
func snap_to_grid(pos: Vector3) -> Vector3:
	return Vector3(
		round(pos.x / cell_size.x) * cell_size.x,
		round(pos.y / cell_size.y) * cell_size.y,
		round(pos.z / cell_size.z) * cell_size.z
	)

# Ставим prefab на сетку
func place_prefab_at(pos: Vector3):
	if not prefab:
		return
	var instance = prefab.instantiate()
	instance.position = snap_to_grid(pos)
	add_child(instance)

# В редакторе можно вручную вызвать эту функцию через кнопки или горячие клавиши
