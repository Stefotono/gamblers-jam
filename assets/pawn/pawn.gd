extends CharacterBody3D

enum STATES {RUN, JUMP, FASTFALL, SMASH, DIED, SLIME_JUMP}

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

@onready var target: Node3D = $Target
@onready var remote: RemoteTransform3D = $Target/Remote

@onready var reticle: Sprite3D = $Reticle

@onready var model: Model = $"dino-pawn"
@onready var animation_tree: AnimationTree = $AnimationTree
var state_machine : AnimationNodeStateMachinePlayback

@export var spring_arm_3d: Node3D
@export var music: AudioStreamPlayer
@export var death: AudioStreamPlayer
@export var mute_hint: Label
@onready var land: AudioStreamPlayer = $Land
@onready var smash: AudioStreamPlayer = $Smash

var _t : float = 0.0
var _time_score : float = 0.0

var score : int = 0

var _was_on_floor_last_frame : bool = false

var leaving_floor : bool = false

var smash_target : Node3D

# implement like you hit a wall and it makes you flash red before respawning
var dying : float = 0.0

var state : = STATES.RUN :
	set (new):
		print(new," is teh next state")
		state = new
		
		if state == STATES.RUN:
			land.play()
		
		

func _ready() -> void:
	if animation_tree.tree_root is AnimationNodeStateMachine:
		state_machine = animation_tree["parameters/playback"]
	
	play_animation("Idle")
	
	_was_on_floor_last_frame = true
	

func _physics_process(delta: float) -> void:
	
	
	# make it I can slam down as the pawn when I'm moving down.
	
	if state == STATES.SMASH:
		return
	
	if state == STATES.FASTFALL:
		smash_check()
		if state == STATES.SMASH:
			return
	
	if state == STATES.DIED:
		
		position = position + velocity * delta
		velocity = MathUtil.expDecayVec3(velocity, Vector3.ZERO, 1, delta)
		
		dying -= delta
		
		if dying <= 0:
			_fully_dead()
		
		return
	
	if state == STATES.SLIME_JUMP:
		
		velocity.y -= get_the_gravity() * delta
		
		velocity.z -= 40.0 * scoob * delta
		velocity.z = velocity.z * 0.97
		
		if is_on_wall():
			# we gotta die.
			died()
		
		if is_on_floor():
			if not leaving_floor:
				
				if not _was_on_floor_last_frame:
					
					state = STATES.RUN
					play_animation("Land")
				
				_was_on_floor_last_frame = true
				coyote = 0.5
		else:
			if leaving_floor:
				leaving_floor = false
			
			_was_on_floor_last_frame = false
			coyote = maxf(coyote - delta, 0.0)
		
		move_and_slide()
		
		return
	
	if started:
		
		scoob = clampf(scoob + delta*scoob_mul, 0, 1.0)
		velocity.z -= 40.0 * scoob * delta
		
		if is_on_floor():
			if not leaving_floor:
				
				if not _was_on_floor_last_frame:
					
					if state == STATES.FASTFALL:
						model.cancel_flash()
					
					state = STATES.RUN
					
					if get_animation() in ["Jump","FastFall"]:
						play_animation("Land")
				
				_was_on_floor_last_frame = true
				coyote = 0.5
		else:
			if leaving_floor:
				leaving_floor = false
			
			_was_on_floor_last_frame = false
			coyote = maxf(coyote - delta, 0.0)
	
	
	
	#if not is_on_floor():
	velocity.y -= get_the_gravity() * delta
	
	if state == STATES.FASTFALL:
		velocity.y -= get_the_gravity() * delta * 15
	
	velocity.z = velocity.z * 0.97
	
	if is_on_wall():
		# we gotta die.
		died()
	
	move_and_slide()
	

func _process(delta: float) -> void:
	
	# update the camera
	remote.global_position = MathUtil.expDecayVec3(
		remote.global_position, target.global_position, 10, delta
	)
	
	# hanld ethe _T for visual effects, I rmeoved those
	_t = wrapf(_t + delta * 20 * velocity.z, 0.0, 360.0)
	
	# Handle the score going up as time goes on
	if started:
		_time_score = _time_score + delta * 10.0
		if _time_score > 1.0:
			score += 1
			_time_score = 0.0
	
	# update the score label
	score_label.text = "%0*d" % [5, score]
	# update the shadow
	shadow.global_position = $RayCast3D.get_collision_point() + Vector3(0,0.01,0)
	
	# reticle
	if kill_area.has_overlapping_bodies():
		var bodies : = kill_area.get_overlapping_bodies()
		if bodies.is_empty(): return
		
		reticle.show()
		reticle.global_position = bodies[0].global_position
	else:
		reticle.hide()
	
	var target_x : float
	var target_pos_x : float = -1.2
	
	if state == STATES.RUN: target_x = -12.0
	elif state in [STATES.FASTFALL, STATES.JUMP, STATES.SMASH]:
		target_pos_x = 1.5
		target_x = -45.0
	elif state == STATES.SLIME_JUMP:
		target_pos_x = 1.5
		target_x = -45.0
	
	target.position.x = MathUtil.expDecay(
		target.position.x, target_pos_x, 15, delta)
	spring_arm_3d.rotation.x = MathUtil.expDecay(
		spring_arm_3d.rotation.x, deg_to_rad(target_x), 5, delta)


##  I WANT TO ADD IN BEING ABLE TO SMACH INTO THE FLOOR
## WITH FORCE AND SHIZ
# when you press the jump button again after having jumped


func _unhandled_input(event: InputEvent) -> void:
	
	if state == STATES.DIED: return
	
	# Jump !
	if event.is_action_pressed("jump"):
		
		if not started:
			
			mute_hint.hide()
			if is_instance_valid(music_tween) and music_tween.is_running():
				music_tween.kill()
			
			music_tween = music.create_tween()
			music_tween.tween_property(music, "pitch_scale", 1.0, 0.1)
			
			music.play()
		started = true
		
		
		
		if not (state == STATES.JUMP):
			if (is_on_floor() or coyote > 0.0):
				coyote = 0.0
				velocity.y = jump_gravity
				
				play_animation("Jump")
				
				leaving_floor = true
				
				state = STATES.JUMP
		
		elif not state == STATES.FASTFALL:
			state = STATES.FASTFALL
			play_animation("FastFall")
			
			model.flash(Color(0.406, 0.255, 0.5, 0.576), -1)
		
		if state == STATES.SLIME_JUMP:
			state = STATES.FASTFALL
			play_animation("FastFall")
			
			model.flash(Color(0.406, 0.255, 0.5, 0.576), -1)
	
	if event.is_action_released("jump"):
		if state == STATES.JUMP:
			if not going_down():
				velocity.y *= 0.0
	
	
	if event.is_action_pressed("restart"):
		died()
	
	if event.is_action_pressed("mute_music"):
		if music.volume_db == 0:
			mute_hint.text = "Muted Music !"
			music.volume_db = -80
		else:
			mute_hint.text = "Music Not Muted !"
			music.volume_db = 0
		death.volume_db = music.volume_db
		land.volume_db = music.volume_db
		smash.volume_db = music.volume_db
		

var music_tween : Tween

func die () -> void:
	if state == STATES.SMASH: return
	
	# called by enemies
	died()

func died () -> void:
	if state == STATES.DIED: return
	
	death.play()
	dying = 0.25
	
	state = STATES.DIED
	model.flash(Color(1.0, 0.0, 0.0, 1.0), -1)
	
	velocity = Vector3(0,10,10)
	
	play_animation("Die")
	
	music.stop()
	
	#_fully_dead()

func _fully_dead () -> void:
	# parent is the level.
	get_parent().restart()
	restart()

func restart () -> void:
	play_animation("Idle")
	
	scoob = false
	started = false
	scoob_mul = 2.0
	
	coyote = 0.0
	
	_time_score = 0.0
	score = 0
	
	velocity = Vector3.ZERO
	
	model.cancel_flash()
	
	mute_hint.show()
	
	remote.global_position = target.global_position
	state = STATES.RUN

func smash_check () -> void:
	if kill_area.has_overlapping_bodies() and not kill_area.get_overlapping_bodies().is_empty():
		var thing : = kill_area.get_overlapping_bodies()[0]
		print(thing.name," ",kill_area.has_overlapping_bodies(), " ",kill_area.get_overlapping_bodies())
		
		state = STATES.SMASH
		play_animation("Crush")
		smash.play()
		
		var tween : = create_tween()
		tween.tween_property(self, "global_position", thing.global_position+Vector3(0,0.1,0), 0.05)
		
		tween.tween_callback(thing.die)
		await tween.finished
		
		#scoob_mul = 0.5
		model.flash(Color(0.488, 0.147, 0.7, 0.576))
		
		give_score(thing.get_meta("score", 100))
		
		coyote = 0.0
		
		if thing.is_in_group("squishy"):
			velocity = Vector3.UP * 20
			scoob = 0.9
			print("Goober")
			state = STATES.SLIME_JUMP
			play_animation("Jump")
			leaving_floor = true
		else:
			velocity -= Vector3.UP * 20
			scoob = 0.0
			state = STATES.RUN
		#global_position = thing.global_position
		
		return

func give_score (give : int) -> void:
	score += give
	#model.flash(Color(0.81, 0.755, 0.259, 0.776))

func going_down () -> bool:
	if ( (up_direction*velocity).normalized() == up_direction ):
		return false
	else:
		return true

# Attain which gravity
func get_the_gravity() -> float:
	
	return (fall_gravity)# if going_down() else jump_gravity)
#

func apply_friction (force : Vector3, friction_value : float, delta : float) -> Vector3:
	var friction := 1 / (1 + (delta * friction_value))
	
	force.x *= friction
	force.z *= friction
	
	return force

func play_animation (anim_name : StringName,
		sm : AnimationNodeStateMachinePlayback = state_machine, save_current : = true) -> void:
	
	if not is_instance_valid(state_machine):
		if not is_node_ready():
			await ready
	
	if anim_name.begins_with("@"):
		sm.start(anim_name.replace("@",""))
		
	else:
		sm.travel(anim_name)

func stop_animation (sm : AnimationNodeStateMachinePlayback = state_machine) -> void:
	sm.stop()

func get_animation () -> StringName:
	return state_machine.get_current_node()
