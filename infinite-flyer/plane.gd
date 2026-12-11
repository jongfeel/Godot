extends CharacterBody3D

@export var pitch_speed = 1.1
@export var roll_speed = 2.5
@export var level_speed = 4.0
@export var forward_speed = 25
@export var fuel_burn = 1.0

var max_fuel = 10.0
var fuel = 10.0:
	set = set_fuel
var score = 0:
	set = set_score

var roll_input = 0
var pitch_input = 0
var max_altitude = 20
var is_dead = false

signal dead
signal score_changed
signal fuel_changed

func get_input(delta) -> void:
	pitch_input = Input.get_axis("pitch_down", "pitch_up")
	roll_input = Input.get_axis("roll_left", "roll_right")
	if position.y >= max_altitude and pitch_input > 0:
		position.y = max_altitude
		pitch_input = 0
	
func _physics_process(delta: float) -> void:
	get_input(delta)
	rotation.x = lerpf(rotation.x, pitch_input, pitch_speed * delta)
	rotation.x = clamp(rotation.x, deg_to_rad(-45), deg_to_rad(45))
	$cartoon_plane.rotation.z = lerpf($cartoon_plane.rotation.z, roll_input, roll_speed * delta)
	velocity = -transform.basis.z * forward_speed
	velocity += transform.basis.x * $cartoon_plane.rotation.z / deg_to_rad(45) * forward_speed / 2.0
	move_and_slide()
	if get_slide_collision_count() > 0:
		die()
	fuel -= fuel_burn * delta

func die() -> void:
	if is_dead:
		return
	is_dead = true
	if score > Global.high_score:
		Global.high_score = score
		Global.save_score()
	set_physics_process(false)
	$cartoon_plane.hide()
	$Explosion.show()
	$Explosion.play("default")
	$AudioStreamPlayer.play()
	await $Explosion.animation_finished
	$Explosion.hide()
	if $AudioStreamPlayer.playing:
		await $AudioStreamPlayer.finished
	dead.emit()
	get_tree().change_scene_to_file("res://title_screen.tscn")

func set_fuel(value):
	fuel = min(value, max_fuel)
	fuel_changed.emit(fuel)
	if fuel <= 0:
		die()

func set_score(value):
	score = value
	score_changed.emit(score)
