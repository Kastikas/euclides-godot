extends Node
## Sintetizador procedural estilo piano suave (sem arquivos externos).
## Quanto mais perto de uma descoberta, mais aguda e luminosa a nota.

var enabled: bool = true
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _sample_rate: float = 22050.0
var _voices: Array[Dictionary] = []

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


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = _sample_rate
	stream.buffer_length = 0.25
	_player.stream = stream
	_player.volume_db = -9.0
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func play_piano(freq: float, duration: float = 1.9, amp: float = 0.16, delay: float = 0.0) -> void:
	if not enabled:
		return
	_voices.append({
		"freq": freq,
		"age": -delay,
		"duration": duration,
		"amp": amp,
		"ph1": 0.0,
		"ph2": 0.0,
		"ph3": 0.0,
	})


## Toca uma nota de piano proporcional à proximidade (0.0 = longe, 1.0 = quase descobrindo).
func play_proximity(prox: float) -> void:
	var idx := clampi(int(round(clampf(prox, 0.0, 1.0) * float(PIANO_SCALE.size() - 1))), 0, PIANO_SCALE.size() - 1)
	play_piano(float(PIANO_SCALE[idx]), 1.6, 0.15)


func play_tone(freq: float, duration: float = 1.6, amp: float = 0.14, delay: float = 0.0) -> void:
	play_piano(freq, duration, amp, delay)


func play_chord(freqs: Array, duration: float = 2.8, amp: float = 0.095) -> void:
	if not enabled:
		return
	for i in range(freqs.size()):
		play_piano(float(freqs[i]), duration, amp, float(i) * 0.055)


func _process(_delta: float) -> void:
	if _playback == null:
		return
	var frames_available := _playback.get_frames_available()
	if frames_available <= 0:
		return

	var dt := 1.0 / _sample_rate
	for _i in range(frames_available):
		var sample := 0.0
		var v := _voices.size() - 1
		while v >= 0:
			var voice: Dictionary = _voices[v]
			var age: float = float(voice["age"]) + dt
			voice["age"] = age
			var dur: float = float(voice["duration"])
			if age >= dur:
				_voices.remove_at(v)
				v -= 1
				continue
			if age >= 0.0:
				var f: float = float(voice["freq"])
				var ph1: float = float(voice["ph1"]) + f * TAU * dt
				var ph2: float = float(voice["ph2"]) + f * 2.0 * TAU * dt
				var ph3: float = float(voice["ph3"]) + f * 3.0 * TAU * dt
				voice["ph1"] = ph1
				voice["ph2"] = ph2
				voice["ph3"] = ph3

				# Envelope de piano: ataque macio porém rápido + harmônicos que decaem antes
				var attack := clampf(age / 0.008, 0.0, 1.0)
				var env_fund := attack * exp(-age * (2.6 / maxf(dur, 0.35)))
				var env_h2 := attack * exp(-age * (5.2 / maxf(dur, 0.35)))
				var env_h3 := attack * exp(-age * (8.5 / maxf(dur, 0.35)))
				var wave := sin(ph1) * env_fund + 0.32 * sin(ph2) * env_h2 + 0.12 * sin(ph3) * env_h3
				sample += wave * float(voice["amp"])
			v -= 1

		sample = clampf(sample, -0.95, 0.95)
		_playback.push_frame(Vector2(sample, sample))
