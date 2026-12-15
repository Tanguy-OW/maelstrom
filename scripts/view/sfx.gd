class_name Sfx
extends Node
## Sons de travail, fabriqués à la volée (aucun fichier son, aucun asset sous licence).
## Volume plafonné : au plus MAX_VOICES sons simultanés.

const MAX_VOICES := 10
const RATE := 22050

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next: int = 0


func _ready() -> void:
	for i in MAX_VOICES:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_streams["cannon"] = _make(0.7, 6.5, 0.07, 3.2, 52.0, 0.45, 1)
	_streams["hit"] = _make(0.32, 13.0, 0.35, 1.6, 140.0, 0.25, 2)
	_streams["splash"] = _make(0.45, 7.0, 0.55, 0.45, 0.0, 0.0, 3)
	_streams["thud"] = _make(0.3, 14.0, 0.12, 1.8, 80.0, 0.3, 4)
	_streams["ram"] = _make(0.5, 8.0, 0.15, 2.4, 70.0, 0.35, 5)
	_streams["sink"] = _make(1.4, 2.2, 0.2, 1.3, 45.0, 0.3, 6)
	_streams["pop"] = _make(0.25, 10.0, 0.6, 0.3, 660.0, 0.6, 7)


func play(name: String, volume_db: float = 0.0) -> void:
	if not _streams.has(name):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[name]
	p.volume_db = volume_db
	p.pitch_scale = randf_range(0.9, 1.1)
	p.play()


## Bruit filtré à décroissance exponentielle, mêlé d'un peu de son grave.
func _make(duration: float, decay: float, lowpass: float, gain: float, tone_hz: float, tone_mix: float, noise_seed: int) -> AudioStreamWAV:
	var n := int(duration * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var r := RandomNumberGenerator.new()
	r.seed = noise_seed
	var y := 0.0
	for i in n:
		var t := float(i) / RATE
		var env := exp(-t * decay) * minf(1.0, t * 300.0)
		y += (r.randf_range(-1.0, 1.0) - y) * lowpass
		var s := y * (1.0 - tone_mix) * 2.0 + sin(TAU * tone_hz * t * (1.0 - t * 0.4)) * tone_mix
		data.encode_s16(i * 2, int(clampf(s * env * gain, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = data
	return w
