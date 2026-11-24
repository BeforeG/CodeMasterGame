extends EffectBase
class_name AudioEffectBase

const MIN_PITCH := 0.5
const MAX_PITCH := 1.5

const DEFAULT_MIN_PITCH := 0.9
const DEFAULT_MAX_PITCH := 1.1

const DEFAULT_MIN_DISTANCE := 180.0
const DEFAULT_MAX_DISTANCE := 384.0

const DEFAULT_VOLUME := 0.25
const MAX_VOLUME := 1.0

const MAX_SPREAD := 150.0

@export var group: AudioGroup

@export var clips: Array[AudioStream] = []
@export var use_weights: bool = false
@export var weights:PackedFloat32Array = []

@export var loop: bool = false
@export var spatialize: bool = true

@export var dont_destroy_on_load: bool = false
@export var destroy_on_finished_playing: bool = false

@export var fade_in_on_play: bool = false
@export var fade_in_duration: float = 0.5

@export_range(0.0, 1.0, 0.01)
var chance_to_play: float = 1.0

@export var play_on_ready: bool = false

@export var min_pitch: float = DEFAULT_MIN_PITCH
@export var max_pitch: float = DEFAULT_MAX_PITCH

@export_range(0.0, 1.0, 0.01)
var volume: float = 1.0

@export var delay: float = 0.0

@export var min_distance: float = DEFAULT_MIN_DISTANCE
@export var max_distance: float = DEFAULT_MAX_DISTANCE

var _player: AudioStreamPlayer2D

var _active_tween: Tween = null
var _fading_out: bool = false
var _stop_after_fade: bool = false
var _paused: bool = false

var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	# 初始化AudioStreamPlayer
	for child in get_children():
		if child is AudioStreamPlayer2D:
			_player = child

	if _player == null:
		_player = AudioStreamPlayer2D.new()
		_player.name = "AudioStreamPlayer2D"
		_player.autoplay = false
		add_child(_player)

	# 连接信号
	if group != null:
		if not group.volume_changed.is_connected(on_volume_changed):
			group.volume_changed.connect(on_volume_changed)
	else:
		push_warning("AudioEffect: group 未配置。%s" % name)

	if play_on_ready:
		play()

func on_play() -> void:
	if not is_inside_tree():
		push_error("AudioEffect 只能在场景树中播放。%s" % name)
		return
	if group == null:
		push_error("Audio group is missing! %s" % name)
		return
	if clips.is_empty():
		push_error("Audio clip is missing! %s" % name)
		return
	if chance_to_play < 1.0 and randf() > chance_to_play:
		return
	var clip := _roll_clip()
	if clip == null:
		push_error("AudioEffect 没有可播放的 AudioStream。%s" % name)
		return

	var stream := clip.duplicate() as AudioStream
	if stream == null:
		stream = clip

	_apply_loop(stream, loop)

	_player.set("stream", stream)
	_player.set("pitch_scale", _roll_pitch())
	_player.set("bus", group.bus)
	_player.set("max_polyphony", group.max_channels)
	_player.set("stream_paused", false)

	if group.ignore_pause:
		_player.process_mode = Node.PROCESS_MODE_ALWAYS
	else:
		_player.process_mode = Node.PROCESS_MODE_INHERIT

	_paused = false
	_fading_out = false
	_stop_after_fade = false

	if fade_in_on_play:
		_set_current_volume_db(_linear_to_db(0.0))
		_player.call("play")
		fade_in(fade_in_duration, delay)
	elif delay > 0.0:
		_set_current_volume_db(_linear_to_db(volume * group.volume))
		_play_delayed(delay)
	else:
		_set_current_volume_db(_linear_to_db(volume * group.volume))
		_player.call("play")

	if dont_destroy_on_load:
		if get_parent() != get_tree().root:
			call_deferred("reparent", get_tree().root)

	if destroy_on_finished_playing:
		var length := clip.get_length()
		if length > 0.0:
			get_tree().create_timer(length + 0.1).timeout.connect(_destroy_self)
	
func on_stop() -> void:
	_kill_active_tween()

	_fading_out = false
	_stop_after_fade = false
	_paused = false

	if _player != null:
		_player.call("stop")
	
	
func _fade(should_fade_out: bool, duration: float, fade_delay: float) -> void:
	if _player == null or group == null:
		return

	_kill_active_tween()

	_fading_out = should_fade_out

	var target_linear := 0.0 if should_fade_out else volume * group.volume
	var target_db := _linear_to_db(target_linear)

	_active_tween = create_tween()
	_active_tween.set_trans(Tween.TRANS_SINE)
	_active_tween.set_ease(Tween.EASE_IN_OUT)
	_active_tween.tween_property(
		_player,
		"volume_db",
		target_db,
		duration
	).set_delay(fade_delay)

	_active_tween.finished.connect(_on_fade_finished.bind(should_fade_out))


func _on_fade_finished(should_fade_out: bool) -> void:
	_active_tween = null

	if should_fade_out and _stop_after_fade:
		_stop_after_fade = false
		stop()

func fade_in(duration: float, fade_delay: float = 0.0) -> void:
	_fade(false, duration, fade_delay)


func fade_out(duration: float, fade_delay: float = 0.0) -> void:
	_fade(true, duration, fade_delay)


func fade_out_and_stop(duration: float, fade_delay: float = 0.0) -> void:
	if duration <= 0.0:
		stop()
		return

	_stop_after_fade = true
	fade_out(duration, fade_delay)
	
func _apply_loop(stream: AudioStream, should_loop: bool) -> void:
	if stream is AudioStreamWAV:
		stream.loop_mode = (
			AudioStreamWAV.LOOP_FORWARD if should_loop
			else AudioStreamWAV.LOOP_DISABLED
		)
	elif stream is AudioStreamOggVorbis:
		stream.loop = should_loop
	elif stream is AudioStreamMP3:
		stream.loop = should_loop	
	
func _roll_clip() -> AudioStream:
	if clips.is_empty():
		return null

	if not use_weights:
		return clips[randi_range(0, clips.size() - 1)]

	var index := _rng.rand_weighted(weights)
	if index < 0 or index >= clips.size():
		push_error("AudioEffect 权重索引无效：%d，%s" % [index, name])
		return null

	return clips[index]
	
func _roll_pitch() -> float:
	if group != null and group.force_pitch_disabled:
		return 1.0

	var min_value := clampf(min_pitch, MIN_PITCH, MAX_PITCH)
	var max_value := clampf(max_pitch, MIN_PITCH, MAX_PITCH)

	if min_value > max_value:
		var temp := min_value
		min_value = max_value
		max_value = temp

	return randf_range(min_value, max_value)
	
func on_volume_changed() -> void:
	if _active_tween != null:
		return
	if _player == null or group == null:
		return
	_set_current_volume_db(_linear_to_db(volume * group.volume))
	
func _set_current_volume_db(db:float) -> void:
	if _player != null:
		_player.set("volume_db", db)
		
func _linear_to_db(linear:float) -> float:
	if linear <= 0.0001:
		return -80.0
	return linear_to_db(linear)
	
func _destroy_self() -> void:
	if is_instance_valid(self):
		queue_free()

func _play_delayed(wait_time: float) -> void:
	get_tree().create_timer(wait_time).timeout.connect(_on_delayed_play.bind(_player))

func _on_delayed_play(player: Node) -> void:
	if not is_instance_valid(player):
		return
	if player != _player:
		return
	_player.call("play")
	
func _exit_tree() -> void:
	if group != null and group.volume_changed.is_connected(on_volume_changed):
		group.volume_changed.disconnect(on_volume_changed)

	_kill_active_tween()

	if _player != null:
		_player.call("stop")
		
func _kill_active_tween() -> void:
	if _active_tween != null:
		_active_tween.kill()
		_active_tween = null
