extends CharacterBody2D

@export var move_speed : float = 50
@export var animator : AnimatedSprite2D
@export var bullet_sence : PackedScene
var is_game_over : bool = false
@onready var fire_sound: AudioStreamPlayer = $FireSound
@onready var game_over_sound: AudioStreamPlayer = $GameOverSound
@onready var running_sound: AudioStreamPlayer = $RunningSound
@onready var restart_timer: Timer = $RestartTimer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass
func _process(delta: float) -> void:
	if velocity == Vector2.ZERO or is_game_over:
		running_sound.stop()
	elif not running_sound.playing:
		running_sound.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if not is_game_over:	
		var movement := Input.get_vector("left","right","up","down")
		velocity = movement * move_speed;
		
		#如果速度为0，播放待机动画，否则播放跑步动画
		if velocity == Vector2.ZERO:
			animator.play("idle")
		else:
			animator.play("run")
		
		if velocity.x < 0:
			animator.flip_h = true
		elif velocity.x > 0:
			animator.flip_h = false
		move_and_slide()
	
func game_over()->void:
	if not is_game_over:
		is_game_over = true
		#播放玩家game 死亡动画
		animator.play("game_over")
		#播放玩家game over 声音
		game_over_sound.play()
		#调用主场景的show game over
		get_tree().current_scene.show_game_over()
		restart_timer.start()
		
		
	


func _on_fire() -> void:
	#print("fire")
	if velocity != Vector2.ZERO or is_game_over:
		return
	var bullet_node = bullet_sence.instantiate()	
	if animator.flip_h :
		bullet_node.position = position + Vector2(-16,-10)
		bullet_node.set_direction(-1)
	else:
		bullet_node.position = position + Vector2(16,-10)
		bullet_node.set_direction(1)
	fire_sound.play()
	get_tree().current_scene.add_child(bullet_node)
	


func _reload_scene() -> void:
	get_tree().reload_current_scene()
