extends CharacterBody3D

@export var jump_velocity : float = 120.0
@export var jump_gravity : float = 5.0
@export var fall_gravity : float = 5.0

@export_subgroup("Friction Properties")
@export var ground_friction : float = 5
@export var air_friction : float = 4
@export var stop_friction : float = 12

var coyote : float = 0.0
var started : bool = false

# for how fast we ease into running.
var scoob : float = 0.0
var scoob_mul : float = 1.0

@export var score_label: Label

@onready var kill_area: Area3D = $KillArea
@onready var shadow: Node3D = $RayCast3D/Shadow
@onready var hand_l: MeshInstance3D = $HandLV/HandL
@onready var hand_r: MeshInstance3D = $HandRV/HandR

var _t : float = 0.0
var _time_score : float = 0.0

var score : int = 0

func _physics_process(delta: float) -> void:
	
	
	# make it I can slam down as the pawn when I'm moving down.
	
	if Input.is_action_pressed("jump"):
		started = true
		
		if kill_area.has_overlapping_bodies() and not kill_area.get_overlapping_bodies().is_empty():
			print(kill_area.has_overlapping_bodies(), " ",kill_area.get_overlapping_bodies())
			var thing : = kill_area.get_overlapping_bodies()[0]
			thing.die()
			
			
			global_position = thing.global_position
	
	if started:
		scoob = clampf(scoob + delta*scoob_mul, 0, 1.0)
		velocity.z -= 40.0 * scoob * delta
	
	if is_on_floor():
		coyote = 0.5
	else:
		coyote = maxf(coyote - delta, 0.0)
	
	if Input.is_action_just_pressed("jump"):
		if is_on_floor() or coyote > 0.0:
			coyote = 0.0
			velocity.y += jump_gravity
	
	#if not is_on_floor():
	velocity.y -= get_the_gravity() * delta
	velocity.z = velocity.z * 0.97
	
	if is_on_wall():
		# we gotta die.
		# parent is the level.
		get_parent().restart()
		restart()
	
	move_and_slide()
	

func _process(delta: float) -> void:
	
	_t = wrapf(_t + delta * 20 * velocity.z, 0.0, 360.0)
	
	if started:
		_time_score = _time_score + delta * 10.0
		if _time_score > 1.0:
			score += 1
			_time_score = 0.0
	
	score_label.text = "Score : " + "%0*d" % [5, score]
	
	shadow.global_position = $RayCast3D.get_collision_point() + Vector3(0,0.01,0)
	hand_l.position.y = sin(deg_to_rad(_t)) * 0.2
	hand_r.position.y = sin(-deg_to_rad(_t)) * 0.2


##  I WANT TO ADD IN BEING ABLE TO SMACH INTO THE FLOOR
## WITH FORCE AND SHIZ
# when you press the jump button again after having jumped


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_released("jump"):
		if not going_down():
			velocity.y *= 0.25

func restart () -> void:
	scoob = false
	started = false
	scoob_mul = 2.0
	
	_time_score = 0.0
	score = 0

func give_score (give : int) -> void:
	score += give

func going_down () -> bool:
	if ( (up_direction*velocity).normalized() == up_direction ):
		return false
	else:
		return true

# Attain which gravity
func get_the_gravity() -> float:
	
	return (fall_gravity if going_down() else jump_gravity)
#

func apply_friction (force : Vector3, friction_value : float, delta : float) -> Vector3:
	var friction := 1 / (1 + (delta * friction_value))
	
	force.x *= friction
	force.z *= friction
	
	return force
