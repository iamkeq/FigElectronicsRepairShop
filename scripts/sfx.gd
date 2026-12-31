extends Node
## Autoload "Sfx": small sounds made in code, so the project needs no audio files yet.

const RATE := 22050
const VOLUME_DB := -10.0  ## overall volume: sounds about half as loud as full. A settings menu can change it later.
## name: list of [frequency, seconds, volume]; frequency 0 is noise.
const SOUNDS := {
	"click": [[900.0, 0.03, 0.25]],
	"screw": [[320.0, 0.04, 0.2], [380.0, 0.04, 0.2], [440.0, 0.05, 0.2]],
	"place": [[220.0, 0.06, 0.35]],
	"scrub": [[0.0, 0.09, 0.15]],
	"bad": [[180.0, 0.12, 0.3], [130.0, 0.2, 0.3]],
	"good": [[523.0, 0.09, 0.25], [659.0, 0.09, 0.25], [784.0, 0.2, 0.25]],
	"cash": [[1175.0, 0.06, 0.25], [1568.0, 0.22, 0.25]],
	"coin": [[988.0, 0.06, 0.12], [1319.0, 0.14, 0.12]],
	"ding": [[2093.0, 0.16, 0.24], [2093.0, 0.55, 0.24]],
	"bell": [[1318.0, 0.16, 0.22], [1046.0, 0.35, 0.22]],
}

## The song on the record: a small waltz. Each entry is a note and how many beats it lasts; 0 is a rest.
const SONG := [[392.0, 1], [523.0, 1], [659.0, 1], [784.0, 2], [659.0, 1], [698.0, 1], [587.0, 1], [494.0, 1], [523.0, 3],
	[440.0, 1], [523.0, 1], [698.0, 1], [659.0, 2], [523.0, 1], [587.0, 1], [494.0, 1], [440.0, 1], [392.0, 3]]
const BASS := [131.0, 131.0, 98.0, 131.0, 175.0, 131.0, 98.0, 98.0]  ## one for each bar of three beats
const BEAT := 0.3

var _song: AudioStreamWAV
var _streams := {}
var _players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	AudioServer.set_bus_volume_db(0, VOLUME_DB)
	for id in SOUNDS:
		_streams[id] = _make(SOUNDS[id])
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)


func play(id: String) -> void:
	for p in _players:
		if not p.playing:
			p.stream = _streams[id]
			p.play()
			return


## What the record player plays, round and round.
func song() -> AudioStreamWAV:
	if _song:
		return _song
	var beats := 0
	for n in SONG:
		beats += n[1]
	var data := PackedByteArray()
	data.resize(int(beats * BEAT * RATE) * 2)
	var at := 0
	for n in SONG:
		for i in int(n[1] * BEAT * RATE):
			var t := float(i) / RATE
			var beat := float(at) / RATE / BEAT
			var in_bar := fmod(beat, 3.0) * BEAT
			var wave := (sin(TAU * n[0] * t) + 0.3 * sin(TAU * n[0] * 2.0 * t)) * minf(1.0, i / 200.0) * exp(-t * 2.4) * 0.16
			wave += sin(TAU * BASS[int(beat / 3.0) % BASS.size()] * in_bar) * minf(1.0, in_bar * 90.0) * exp(-in_bar * 3.0) * 0.16
			if at * 2 + 1 < data.size():
				data.encode_s16(at * 2, int(clampf(wave, -1, 1) * 32000))
			at += 1
	_song = AudioStreamWAV.new()
	_song.format = AudioStreamWAV.FORMAT_16_BITS
	_song.mix_rate = RATE
	_song.data = data
	_song.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_song.loop_end = data.size() / 2
	return _song


func _make(notes: Array) -> AudioStreamWAV:
	var data := PackedByteArray()
	for n in notes:
		var count := int(n[1] * RATE)
		for i in count:
			var t := float(i) / RATE
			var env := minf(1.0, i / 60.0) * pow(1.0 - float(i) / count, 1.6)
			var wave := randf_range(-1, 1)
			if n[0] > 0.0:
				wave = sin(TAU * n[0] * t) + 0.25 * sin(TAU * n[0] * 2.0 * t)
			var at := data.size()
			data.resize(at + 2)
			data.encode_s16(at, int(clampf(wave * env * n[2], -1, 1) * 32000))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.data = data
	return s
