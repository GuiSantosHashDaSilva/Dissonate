extends AudioStreamPlayer

signal beat(beat_index: int)

@export var bpm: float = 125.0
@export var start_offset: float = 0.0
@export var phase_tracks: Array[AudioStream] = []

var sec_per_beat: float = 0.48
var last_reported_beat: int = -1
var loop_offset: float = 0.0
var prev_raw_pos: float = 0.0
var stop_at_loop_end: bool = false

func _ready() -> void:
	sec_per_beat = 60.0 / bpm
	if stream:
		set_stream_loop(stream, true)
	set_phase(0)

func _process(_delta: float) -> void:
	if not playing or not stream:
		return

	var raw_pos := get_playback_position()
	
	if raw_pos < prev_raw_pos:
		if stop_at_loop_end:
			stop()
			stop_at_loop_end = false
			return
		loop_offset += stream.get_length()
	prev_raw_pos = raw_pos

	var song_position := loop_offset + raw_pos + AudioServer.get_time_since_last_mix()
	song_position -= AudioServer.get_output_latency() + start_offset

	var current_beat := int(floor(song_position / sec_per_beat))
	if current_beat > last_reported_beat and current_beat >= 0:
		last_reported_beat = current_beat
		beat.emit(current_beat)

func set_phase(phase_index: int) -> void:
	if phase_index < 0 or phase_index >= phase_tracks.size():
		return
	
	var next_stream := phase_tracks[phase_index]
	if not next_stream or next_stream == stream:
		return

	stop_at_loop_end = false
	set_stream_loop(next_stream, true)

	var current_total_time := loop_offset + get_playback_position()
	var stream_len := next_stream.get_length()
	var synced_pos := fmod(current_total_time, stream_len) if stream_len > 0.0 else 0.0

	stream = next_stream
	loop_offset = current_total_time - synced_pos
	prev_raw_pos = synced_pos
	play(synced_pos)

func finish_current_loop() -> void:
	if not playing or not stream:
		return
	stop_at_loop_end = true
	set_stream_loop(stream, false)

func set_stream_loop(target_stream: AudioStream, enable_loop: bool) -> void:
	if target_stream is AudioStreamOggVorbis or target_stream is AudioStreamMP3:
		target_stream.loop = enable_loop
	elif target_stream is AudioStreamWAV:
		target_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD if enable_loop else AudioStreamWAV.LOOP_DISABLED
