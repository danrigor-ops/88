class_name Synth
extends RefCounted
## Offline PCM synthesis: sound effects and looping music for the radio stations.

const RATE := 22050

static func wav(buf: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(buf.size() * 2)
	for i in buf.size():
		var v: float = buf[i]
		v = v / (1.0 + absf(v) * 0.6)  # soft clip
		bytes.encode_s16(i * 2, int(clampf(v, -1.0, 1.0) * 30000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = buf.size()
	return s

static func mtof(m: float) -> float:
	return 440.0 * pow(2.0, (m - 69.0) / 12.0)

static func osc(kind: int, ph: float) -> float:
	var p: float = ph - floorf(ph)
	match kind:
		0: return 1.0 if p < 0.5 else -1.0                 # square
		1: return p * 2.0 - 1.0                            # saw
		2: return absf(p * 4.0 - 2.0) - 1.0                # triangle
		3: return sin(p * TAU)                             # sine
		4: return 1.0 if p < 0.25 else -1.0                # pulse
	return 0.0

## Add a tone with an exponential-ish envelope into buf.
static func tone(buf: PackedFloat32Array, start: int, dur: float, freq: float, kind: int, vol: float, attack: float = 0.004, decay: float = 6.0, vib: float = 0.0, slide: float = 0.0) -> void:
	var n: int = int(dur * RATE)
	var ph: float = 0.0
	var total: int = buf.size()
	for i in n:
		var idx: int = start + i
		if idx >= total:
			idx -= total  # wrap for loops
			if idx >= total:
				break
		var t: float = float(i) / RATE
		var f: float = freq * (1.0 + slide * t) * (1.0 + vib * sin(t * 36.0))
		ph += f / RATE
		var env: float = minf(1.0, t / maxf(attack, 0.0005)) * exp(-decay * t) * minf(1.0, (dur - t) * 40.0)
		buf[idx] += osc(kind, ph) * vol * env

static func noise_burst(buf: PackedFloat32Array, start: int, dur: float, vol: float, decay: float, hp: float = 0.0, rng: RandomNumberGenerator = null) -> void:
	var n: int = int(dur * RATE)
	var total: int = buf.size()
	var prev: float = 0.0
	var r: RandomNumberGenerator = rng if rng != null else RandomNumberGenerator.new()
	for i in n:
		var idx: int = (start + i) % total
		var t: float = float(i) / RATE
		var x: float = r.randf() * 2.0 - 1.0
		var y: float = x - prev * hp
		prev = x
		buf[idx] += y * vol * exp(-decay * t)

static func kick(buf: PackedFloat32Array, start: int, vol: float = 0.9) -> void:
	tone(buf, start, 0.22, 130.0, 3, vol, 0.001, 14.0, 0.0, -9.0)

static func snare(buf: PackedFloat32Array, start: int, rng: RandomNumberGenerator, vol: float = 0.5) -> void:
	noise_burst(buf, start, 0.16, vol, 22.0, 0.0, rng)
	tone(buf, start, 0.1, 190.0, 2, vol * 0.5, 0.001, 30.0)

static func hat(buf: PackedFloat32Array, start: int, rng: RandomNumberGenerator, vol: float = 0.18, open: bool = false) -> void:
	noise_burst(buf, start, 0.12 if open else 0.045, vol, 14.0 if open else 70.0, 0.97, rng)

# ---- sound effects ----------------------------------------------------------
static func make_sfx() -> Dictionary:
	var out := {}
	var rng := RandomNumberGenerator.new()
	rng.seed = 88
	var b: PackedFloat32Array
	b = PackedFloat32Array(); b.resize(int(0.16 * RATE)); tone(b, 0, 0.15, 440.0, 0, 0.5, 0.002, 6.0); out["beep"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.5 * RATE)); tone(b, 0, 0.45, 880.0, 0, 0.5, 0.002, 3.5); out["go"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.55 * RATE))
	for k in 4:
		tone(b, int(k * 0.07 * RATE), 0.2, mtof(72 + [0, 4, 7, 12][k]), 4, 0.35, 0.002, 7.0)
	out["checkpoint"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.18 * RATE)); tone(b, 0, 0.08, mtof(84), 0, 0.3, 0.001, 12.0); tone(b, int(0.07 * RATE), 0.1, mtof(91), 0, 0.3, 0.001, 12.0); out["overtake"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.9 * RATE)); noise_burst(b, 0, 0.8, 0.9, 5.0, 0.2, rng); tone(b, 0, 0.6, 90.0, 1, 0.5, 0.001, 6.0, 0.0, -1.2); out["crash"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.07 * RATE)); tone(b, 0, 0.05, 660.0, 0, 0.25, 0.001, 30.0); out["move"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.2 * RATE)); tone(b, 0, 0.07, 660.0, 0, 0.3, 0.001, 20.0); tone(b, int(0.07 * RATE), 0.12, 990.0, 0, 0.3, 0.001, 14.0); out["select"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.15 * RATE)); tone(b, 0, 0.1, 330.0, 0, 0.3, 0.001, 20.0); out["back"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.12 * RATE)); tone(b, 0, 0.1, 1200.0, 3, 0.4, 0.001, 25.0); out["tick"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(2.2 * RATE))
	var mel := [72, 76, 79, 84, 79, 84, 88]
	for k in mel.size():
		tone(b, int(k * 0.15 * RATE), 0.3 if k < mel.size() - 1 else 1.0, mtof(mel[k]), 4, 0.35, 0.003, 3.0 if k == mel.size() - 1 else 6.0)
		tone(b, int(k * 0.15 * RATE), 0.3 if k < mel.size() - 1 else 1.0, mtof(mel[k] - 12), 2, 0.3, 0.003, 3.0)
	out["fanfare"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(1.6 * RATE))
	for k in 4:
		tone(b, int(k * 0.3 * RATE), 0.5, mtof([67, 64, 60, 55][k]), 2, 0.4, 0.003, 3.0)
	out["gameover"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.9 * RATE)); noise_burst(b, 0, 0.9, 0.6, 3.0, 0.5, rng); out["thunder"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.5 * RATE)); tone(b, 0, 0.45, 520.0, 1, 0.4, 0.01, 5.0, 0.0, 0.8); out["unlock"] = wav(b)
	b = PackedFloat32Array(); b.resize(int(0.35 * RATE)); tone(b, 0, 0.3, 300.0, 4, 0.4, 0.002, 5.0, 0.0, 1.5); out["horn"] = wav(b)
	return out

# ---- music ------------------------------------------------------------------
const STATIONS := {
	"kampung": {"name": "KAMPUNG FM", "bpm": 118, "root": 60, "minor": false, "prog": [0, 3, 4, 5], "lead": 4, "pad": 2, "bass": 0, "arp": false, "drums": 1, "melody_seed": 11},
	"pantai": {"name": "PANTAI 88", "bpm": 100, "root": 62, "minor": false, "prog": [0, 5, 3, 4], "lead": 2, "pad": 3, "bass": 2, "arp": false, "drums": 0, "melody_seed": 23},
	"neon": {"name": "NEON KL", "bpm": 126, "root": 57, "minor": true, "prog": [0, 5, 2, 6], "lead": 1, "pad": 1, "bass": 1, "arp": true, "drums": 2, "melody_seed": 37},
	"rimba": {"name": "RIMBA RHYTHM", "bpm": 94, "root": 64, "minor": true, "prog": [0, 6, 5, 6], "lead": 2, "pad": 3, "bass": 2, "arp": false, "drums": 3, "melody_seed": 41},
	"sabah": {"name": "SABAH SUMMIT", "bpm": 112, "root": 55, "minor": false, "prog": [0, 4, 5, 3], "lead": 4, "pad": 1, "bass": 0, "arp": true, "drums": 1, "melody_seed": 53},
}
const MAJOR := [0, 2, 4, 5, 7, 9, 11]
const MINOR := [0, 2, 3, 5, 7, 8, 10]

static func degree(root: int, minor: bool, deg: int) -> int:
	var sc: Array = MINOR if minor else MAJOR
	var o: int = int(floor(float(deg) / 7.0))
	return root + sc[posmod(deg, 7)] + 12 * o

static func make_music(id: String, bars: int = 8) -> AudioStreamWAV:
	var st: Dictionary = STATIONS[id]
	var rng := RandomNumberGenerator.new()
	rng.seed = int(st["melody_seed"])
	var bpm: float = float(st["bpm"])
	var step: float = 60.0 / bpm / 4.0
	var sn: int = int(step * RATE)
	var steps: int = bars * 16
	var buf := PackedFloat32Array()
	buf.resize(sn * steps)
	var root: int = int(st["root"])
	var minor: bool = bool(st["minor"])
	var prog: Array = st["prog"]
	var drums: int = int(st["drums"])
	var drng := RandomNumberGenerator.new()
	drng.seed = 5
	var lead_deg: int = 7
	for s in steps:
		var bar: int = s / 16
		var sb: int = s % 16
		var chord_deg: int = int(prog[bar % prog.size()])
		var at: int = s * sn
		# drums
		var kick_on: bool = false
		match drums:
			0: kick_on = sb == 0 or sb == 8
			1: kick_on = sb % 4 == 0
			2: kick_on = sb % 4 == 0
			3: kick_on = sb == 0 or sb == 6 or sb == 10
		if kick_on:
			kick(buf, at, 0.8)
		if drums != 3 and (sb == 4 or sb == 12):
			snare(buf, at, drng, 0.35)
		elif drums == 3 and (sb == 4 or sb == 12 or sb == 14):
			tone(buf, at, 0.14, 160.0 + (sb % 3) * 30.0, 3, 0.4, 0.001, 20.0, 0.0, -2.0)
		if drums == 2 or drums == 1:
			if sb % 2 == 0:
				hat(buf, at, drng, 0.14, sb % 4 == 2)
		elif drums == 3 and sb % 4 == 2:
			hat(buf, at, drng, 0.12)
		# bass
		var bass_on: bool = false
		var bd: int = chord_deg
		match int(st["bass"]):
			0: bass_on = sb % 4 == 0 or sb == 6 or sb == 14
			1: bass_on = sb % 2 == 0
			2: bass_on = sb == 0 or sb == 6 or sb == 10
		if bass_on:
			if sb == 6 or sb == 14:
				bd += 4
			tone(buf, at, step * (1.8 if int(st["bass"]) != 1 else 1.0), mtof(degree(root - 24, minor, bd)), 0 if int(st["bass"]) == 0 else (1 if int(st["bass"]) == 1 else 2), 0.30, 0.004, 3.5)
		# pad / chords
		if sb == 0:
			for k in [0, 2, 4]:
				tone(buf, at, step * 15.5, mtof(degree(root, minor, chord_deg + k)), int(st["pad"]), 0.07, 0.15, 0.0)
		if bool(st["arp"]):
			var ak: int = [0, 2, 4, 2][s % 4]
			tone(buf, at, step * 0.9, mtof(degree(root + 12, minor, chord_deg + ak + (7 if (s / 4) % 2 == 1 else 0))), 4, 0.10, 0.002, 9.0)
		# lead melody on 8ths with rests, random walk constrained to chord tones on strong beats
		if sb % 2 == 0 and bar >= 0:
			var r: float = rng.randf()
			if sb == 0 or r < 0.62:
				var move: int = rng.randi_range(-2, 2)
				lead_deg = clampi(lead_deg + move, 4, 13)
				if sb % 8 == 0:
					var tgt: int = chord_deg + [0, 2, 4, 7][rng.randi() % 4]
					lead_deg = clampi(tgt + 7, 4, 14)
				var len_steps: float = [1.8, 1.8, 3.6, 5.4][rng.randi() % 4]
				tone(buf, at, step * len_steps, mtof(degree(root + 12, minor, lead_deg)), int(st["lead"]), 0.16, 0.006, 2.5, 0.004)
	return wav(buf, true)
