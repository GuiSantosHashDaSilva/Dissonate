extends AudioStreamPlayer

signal beat(beat_index: int)

@export var bpm: float = 125.0
@export var start_offset: float = 0.0
# Índice 0: Apenas metrônomo | Índice 1: Faixa 2 | Índice 2: Faixa 3 | Índice 3: Faixa 4
@export var phase_tracks: Array[AudioStream] = []

var sec_per_beat: float = 0.48
var last_reported_beat: int = -1
var loop_offset: float = 0.0
var prev_raw_pos: float = 0.0

func _ready() -> void:
	sec_per_beat = 60.0 / bpm
	set_phase(0)

func _process(_delta: float) -> void:
	if not playing or not stream:
		return

	var raw_pos := get_playback_position()
	
	# Detecta quando o áudio reinicia o loop para não perder a contagem de batidas
	if raw_pos < prev_raw_pos:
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

	# Calcula o tempo atual exato para a nova faixa entrar no mesmo ponto da batida
	var current_total_time := loop_offset + get_playback_position()
	var stream_len := next_stream.get_length()
	var synced_pos := fmod(current_total_time, stream_len) if stream_len > 0.0 else 0.0

	stream = next_stream
	loop_offset = current_total_time - synced_pos
	prev_raw_pos = synced_pos
	play(synced_pos)
