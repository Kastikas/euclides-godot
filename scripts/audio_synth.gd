extends Node
## Sintetizador procedural de piano usando AudioStreamWAV pré-renderizado.
## Evita 100% os travamentos e a estática do AudioStreamGenerator no Web/celular!

var enabled: bool = true
const SAMPLE_RATE: int = 22050
const POOL_SIZE: int = 6

# Escala pentatônica luminosa (C4 -> G5) para "quente/frio" musical
const PIANO_SCALE := [
	261.63, # C4
	293.66, # D4
	329.63, # E4
	392.00, # G4
	440.00, # A4
	523.25, # C5
	587.33, # D5
	659.25, # E5
	783.99, # G5
]

var _players: Array[AudioStreamPlayer] = []
var _next_player: int = 0
var _cache: Dictionary = {} # freq_key (int Hz*10) -> AudioStreamWAV


func _ready() -> void:
	for _i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.volume_db = -8.0
		add_child(p)
		_players.append(p)

	# Pré-gera as notas principais (extremamente rápido e leve!)
	for f in PIANO_SCALE:
		_get_or_build_wav(float(f), 1.8)
	_get_or_build_wav(164.81, 0.9) # E3 (erro/Rigor suave)
	_get_or_build_wav(196.00, 1.3) # G3 (tensão Rigor)
	_get_or_build_wav(233.08, 1.3) # Bb3 (tensão Rigor)


func _get_or_build_wav(freq: float, duration: float) -> AudioStreamWAV:
	var key := int(round(freq * 10.0))
	if _cache.has(key):
		return _cache[key]

	var total_samples := int(SAMPLE_RATE * duration)
	var data := PackedByteArray()
	data.resize(total_samples * 2) # 16-bit PCM mono

	var dt := 1.0 / float(SAMPLE_RATE)
	var ph1 := 0.0
	var ph2 := 0.0
	var ph3 := 0.0
	var fade_out_samples := int(SAMPLE_RATE * 0.04)

	for i in range(total_samples):
		var age := float(i) * dt
		ph1 += freq * TAU * dt
		ph2 += freq * 2.0 * TAU * dt
		ph3 += freq * 3.0 * TAU * dt

		# Envelope de piano suave com fade-out limpo no final (zero clique!)
		var attack := clampf(age / 0.01, 0.0, 1.0)
		var env1 := attack * exp(-age * (2.6 / maxf(duration, 0.4)))
		var env2 := attack * exp(-age * (5.2 / maxf(duration, 0.4)))
		var env3 := attack * exp(-age * (8.5 / maxf(duration, 0.4)))
		var tail := 1.0
		if i > total_samples - fade_out_samples:
			tail = float(total_samples - i) / float(fade_out_samples)

		var sample := (sin(ph1) * env1 + 0.30 * sin(ph2) * env2 + 0.10 * sin(ph3) * env3) * 0.45 * tail
		var pcm := clampi(int(round(sample * 32767.0)), -32768, 32767)
		data.encode_s16(i * 2, pcm)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	_cache[key] = wav
	return wav


func _play_stream_now(wav: AudioStreamWAV, amp_scale: float = 1.0) -> void:
	if _players.is_empty():
		return
	var p := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	p.stop()
	p.stream = wav
	p.volume_db = linear_to_db(clampf(0.42 * amp_scale, 0.02, 1.0))
	p.play()


func play_piano(freq: float, duration: float = 1.6, amp: float = 0.15, delay: float = 0.0) -> void:
	if not enabled:
		return
	var wav := _get_or_build_wav(freq, duration)
	var amp_scale := clampf(amp / 0.15, 0.25, 1.3)
	if delay <= 0.001:
		_play_stream_now(wav, amp_scale)
	else:
		get_tree().create_timer(delay).timeout.connect(func():
			if enabled and is_instance_valid(self):
				_play_stream_now(wav, amp_scale)
		)


func play_proximity(prox: float) -> void:
	var idx := clampi(int(round(clampf(prox, 0.0, 1.0) * float(PIANO_SCALE.size() - 1))), 0, PIANO_SCALE.size() - 1)
	play_piano(float(PIANO_SCALE[idx]), 1.8, 0.15, 0.0)


func play_tone(freq: float, duration: float = 1.6, amp: float = 0.14, delay: float = 0.0) -> void:
	play_piano(freq, duration, amp, delay)


func play_chord(freqs: Array, duration: float = 2.0, amp: float = 0.10) -> void:
	if not enabled:
		return
	for i in range(freqs.size()):
		play_piano(float(freqs[i]), duration, amp, float(i) * 0.06)
