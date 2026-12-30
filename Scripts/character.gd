extends CharacterBody3D

@onready var _player_pcam: PhantomCamera3D
@export var mouse_sensitivity: float = 0.05
@onready var marker: Marker3D = $"../PlayerPhantomCamera3D2/Node3D"

@export var min_pitch: float = -80
@export var max_pitch: float = 50

@export var min_yaw: float = 0
@export var max_yaw: float = 360

const SPEED = 5.0
const JUMP_VELOCITY = 4.5

func _ready() -> void:
	_player_pcam = owner.get_node("%PlayerPhantomCamera3D2")
	_player_pcam.follow_target = $"character-k/root/torso/head"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process(delta: float) -> void:
	var input_dir := Input.get_vector("Right", "Left", "Up", "Down")
	if not is_zero_approx(input_dir.length()):
		var target = _player_pcam.rotation.y + deg_to_rad(180)
		var shift = input_dir.angle()+deg_to_rad(90)
		rotation.y = lerp_angle(rotation.y, target+shift, 0.5)
		
	if Input.is_action_pressed("Up") or Input.is_action_pressed("Down") or Input.is_action_pressed("Right") or Input.is_action_pressed("Left"):
		$AnimationPlayer.play("swimming")
		pass
		
func _physics_process(delta: float) -> void:

	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		$AnimationPlayer.play("jump")

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("Left", "Right", "Up", "Down")
	
	#var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	
	var direction := (_player_pcam.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	direction.y = 0
	direction = direction.normalized()
	
	

	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()


func _unhandled_input(event: InputEvent) -> void:
	_set_pcam_rotation(_player_pcam, event)



func _set_pcam_rotation(pcam: PhantomCamera3D, event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		var pcam_rotation_degrees: Vector3

		# Assigns the current 3D rotation of the SpringArm3D node - so it starts off where it is in the editor
		pcam_rotation_degrees = pcam.get_third_person_rotation_degrees()

		# Change the X rotation
		pcam_rotation_degrees.x -= event.relative.y * mouse_sensitivity

		# Clamp the rotation in the X axis so it go over or under the target
		pcam_rotation_degrees.x = clampf(pcam_rotation_degrees.x, min_pitch, max_pitch)

		# Change the Y rotation value
		pcam_rotation_degrees.y -= event.relative.x * mouse_sensitivity

		# Sets the rotation to fully loop around its target, but witout going below or exceeding 0 and 360 degrees respectively
		pcam_rotation_degrees.y = wrapf(pcam_rotation_degrees.y, min_yaw, max_yaw)

		# Change the SpringArm3D node's rotation and rotate around its target
		pcam.set_third_person_rotation_degrees(pcam_rotation_degrees)
