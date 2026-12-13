extends RigidBody3D
@onready var sail_b: MeshInstance3D = $"ship-medium/sail-b"
@onready var sail_a: MeshInstance3D = $"ship-medium/sail-a"
@onready var ship = $"ship-medium"
const NOISE_TEXTURE_X: NoiseTexture2D = preload("uid://crx17noiyu2f7")
const NOISE_TEXTURE_Y: NoiseTexture2D = preload("uid://0m7mukm1t7pt")


var tween: Tween 
var windDirection = deg_to_rad(60)
var speed: Array = [0, 5, 7.5]
var rotationSpeed: float = deg_to_rad(60)
var maxRotationSail: float = deg_to_rad(30)
var minRotationSail: float = deg_to_rad(-30)
var sailStatus: int = 0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sail_a.show()
	sail_b.show()
	sail_a.scale = Vector3.ZERO
	sail_b.scale = Vector3.ZERO
	

	windDirection = deg_to_rad(randi_range(0, 360))
	pass # Replace with function body.

#Сделать чтобы флаги смотрели всегда в одну сторону (global rotation)
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	
	if Input.is_action_just_pressed("Up"):
		_setSailStatus(sailStatus + 1)
	#	position.z += 1 * delta
	#	position += basis.z * delta * speed
	#	rotation.y += sail_a.rotation.y * delta * 1.3
	
	if Input.is_action_just_pressed("Down"):
		_setSailStatus(sailStatus - 1)
		
	#if sailStatus > 0:
		#position += basis.z * delta * speed[sailStatus]
		#rotation.y += sail_a.rotation.y * delta * 1.3
		
	if Input.is_action_pressed("Right"):
		#rotation.y -= rotationSpeed * delta
		sail_a.rotation.y -= rotationSpeed * delta
		sail_b.rotation.y -= rotationSpeed * delta
	
		
	if Input.is_action_pressed("Left"):
	#	rotation.y += rotationSpeed * delta
		sail_a.rotation.y += rotationSpeed * delta
		sail_b.rotation.y += rotationSpeed * delta
	sail_a.rotation.y = clamp(sail_a.rotation.y, minRotationSail, maxRotationSail)
	sail_b.rotation.y = clamp(sail_b.rotation.y, minRotationSail, maxRotationSail)
	
	
	$"ship-medium/flag-c".global_rotation.y = windDirection
	pass

func _setSailStatus(status: int):
	status = clamp(status, 0, 2)
	tween = get_tree().create_tween().set_trans(Tween.TRANS_ELASTIC)
	tween.set_parallel()
	if status == 0:
		tween.tween_property(sail_a, "scale", Vector3.ZERO, 0.8)
		tween.tween_property(sail_b, "scale", Vector3.ZERO, 0.8)
		pass
	
	if status == 1:
		tween.tween_property(sail_a, "scale", Vector3.ONE, 0.8)
		tween.tween_property(sail_b, "scale", Vector3.ZERO, 0.8)
		pass
		
	if status == 2:
		tween.tween_property(sail_a, "scale", Vector3.ONE, 0.8)
		tween.tween_property(sail_b, "scale", Vector3.ONE, 0.8)
		pass
	
	sailStatus = status

func _physics_process(delta: float) -> void:
	if sailStatus > 0:
		#position += basis.z * delta * speed[sailStatus]
		apply_central_force(basis.z * speed[sailStatus])
		#rotation.y += sail_a.rotation.y * delta * 1.3
		apply_torque(Vector3(0,sail_a.rotation.y * 2.3 ,0)) 
		
	pass
