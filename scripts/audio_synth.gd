extends Node
## Sintetizador procedural leve (sem arquivos de áudio externos).
## Gera sinos e acordes harmônicos suaves para feedback sensorial.

var enabled: bool = true
var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _sample_rate: float = 22050.0
var _voices: Array[Dictionary] = []


func _ready() -> void:
	_player = AudioStreamPlayer.new()
	var stream := AudioStreamGenerator.new()
	stream.mix_rate = _sample_rate
	stream.buffer_length = 0.25
	_player.stream = stream
	_player.volume_db = -10.0
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func play_tone(freq: float, duration: float = 1.6, amp: float = 0.14, delay: float = 0.0) -> void:
	if not enabled:
		return
	_voices.append({
		"freq": freq,
		"age": -delay,
		"duration": duration,
		"amp": amp,
		"phase": 0.0,
		"phase2": 0.0,
	})


func play_chord(freqs: Array, duration: float = 2.6, amp: float = 0.09) -> void:
	if not enabled:
		return
	for i in range(freqs.size()):
		play_tone(float(freqs[i]), duration, amp, float(i) * 0.07)


func _process(delta: float) -> void:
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
			var age: float = voice["age"] + dt
			voice["age"] = age
			var dur: float = voice["duration"]
			if age >= dur:
				_voices.remove_at(v)
				v -= 1
				continue
			if age >= 0.0:
				var f: float = voice["freq"]
				var ph: float = voice["phase"] + f * TAU * dt
				var ph2: float = voice["phase2"] + f * 2.0 * TAU * dt
				voice["phase"] = ph
				voice["phase2"] = ph2
				var attack := clampf(age / 0.028, 0.0, 1.0)
				var env := attack * exp(-age * (3.6 / maxf(dur, 0.25)))
				sample += (sin(ph) + 0.18 * sin(ph2)) * env * float(voice["amp"])
			v -= 1

		sample = clampf(sample, -0.95, 0.95)
		_playback.push_frame(Vector2(sample, sample))
