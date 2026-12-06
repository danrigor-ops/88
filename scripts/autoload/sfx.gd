extends Node
## Audio: SFX pool, procedural engine, and the retro radio (music rendered in a thread).

signal station_changed(index: int)
const STATION_IDS := ["kampung", "pantai", "neon", "rimba", "sabah"]
var sfx_streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _pool_i: int = 0
var music_player: AudioStreamPlayer
var engine_player: AudioStreamPlayer
var _engine_pb: AudioStreamGeneratorPlayback
var _music_cache: Dictionary = {}
var _render_busy: bool = false
var _thread: Thread
var _want: String = ""
var station: int = 0
var music_on: bool = true
var _eng_ph: float = 0.0
var _eng_rpm: float = 0.2
var _eng_on: bool = false
var _eng_skid: float = 0.0
var _eng_noise := RandomNumberGenerator.new()
var ready_ok: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus_name in ["Music", "SFX", "Engine"]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			var idx: int = AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
	sfx_streams = Synth.make_sfx()
	for i in 8:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	music_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(music_player)
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = 22050.0
	gen.buffer_length = 0.12
	engine_player = AudioStreamPlayer.new()
	engine_player.stream = gen
	engine_player.bus = "Engine"
	engine_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(engine_player)
	apply_volumes()
	engine_player.play()
	_engine_pb = engine_player.get_stream_playback() as AudioStreamGeneratorPlayback
	_eng_noise.seed = 3
	ready_ok = true
	station = clampi(Settings.station, 0, STATION_IDS.size() - 1)

func apply_volumes() -> void:
	var mi: int = AudioServer.get_bus_index("Music")
	var si: int = AudioServer.get_bus_index("SFX")
	var ei: int = AudioServer.get_bus_index("Engine")
	AudioServer.set_bus_volume_db(mi, linear_to_db(maxf(0.0001, Settings.music_vol * 0.8)))
	AudioServer.set_bus_volume_db(si, linear_to_db(maxf(0.0001, Settings.sfx_vol)))
	AudioServer.set_bus_volume_db(ei, linear_to_db(maxf(0.0001, Settings.sfx_vol * 0.55)))
	AudioServer.set_bus_mute(mi, Settings.music_vol <= 0.001)
	AudioServer.set_bus_mute(si, Settings.sfx_vol <= 0.001)
	AudioServer.set_bus_mute(ei, Settings.sfx_vol <= 0.001)

func play(sound: String, vol: float = 1.0) -> void:
	if not ready_ok or not sfx_streams.has(sound):
		return
	var p: AudioStreamPlayer = _pool[_pool_i]
	_pool_i = (_pool_i + 1) % _pool.size()
	p.stream = sfx_streams[sound]
	p.volume_db = linear_to_db(maxf(0.01, vol))
	p.play()

func engine(rpm: float, on: bool, skid: float) -> void:
	_eng_rpm = rpm
	_eng_on = on
	_eng_skid = skid

func station_id() -> String:
	return STATION_IDS[station]

func station_name() -> String:
	return String(Synth.STATIONS[station_id()]["name"])

func has_track(id: String) -> bool:
	return ResourceLoader.exists("res://assets/music/%s.mp3" % id)

func _load_track(id: String) -> bool:
	var st = load("res://assets/music/%s.mp3" % id) if has_track(id) else null
	if st == null:
		return false
	st.loop = true
	_music_cache[id] = st
	return true

func play_station(id: String) -> void:
	_want = id
	if not _music_cache.has(id) and not _load_track(id) and not Synth.STATIONS.has(id):
		return
	if _music_cache.has(id):
		_start_music(id)
	elif not _render_busy:
		_render(id)

func set_station(i: int) -> void:
	station = posmod(i, STATION_IDS.size())
	Settings.station = station
	station_changed.emit(station)
	play_station(station_id())

func next_station() -> void:
	set_station(station + 1)

func stop_music() -> void:
	_want = ""
	music_player.stop()

func _start_music(id: String) -> void:
	if _want != id:
		return
	if music_player.stream == _music_cache[id] and music_player.playing:
		return
	music_player.stream = _music_cache[id]
	music_player.play()

func _render(id: String) -> void:
	_render_busy = true
	if OS.has_feature("web"):
		_music_cache[id] = Synth.make_music(id, 4)
		_render_busy = false
		_start_music(id)
		return
	if _thread != null and _thread.is_started():
		_thread.wait_to_finish()
	_thread = Thread.new()
	_thread.start(_render_thread.bind(id))

func _render_thread(id: String) -> void:
	var s: AudioStreamWAV = Synth.make_music(id, 8)
	call_deferred("_render_done", id, s)

func _render_done(id: String, s: AudioStreamWAV) -> void:
	_music_cache[id] = s
	_render_busy = false
	if _thread != null and _thread.is_started():
		_thread.wait_to_finish()
	if _want != "" and not _music_cache.has(_want):
		_render(_want)
	else:
		_start_music(_want if _want != "" else id)

func _process(_dt: float) -> void:
	if _engine_pb == null:
		return
	var n: int = _engine_pb.get_frames_available()
	if n <= 0:
		return
	var f0: float = 38.0 + _eng_rpm * 150.0
	var amp: float = 0.0 if not _eng_on else 0.22
	for i in n:
		_eng_ph += f0 / 22050.0
		var p: float = _eng_ph - floorf(_eng_ph)
		var v: float = (p * 2.0 - 1.0) * 0.5 + (1.0 if p < 0.3 else -1.0) * 0.25 + sin(_eng_ph * TAU * 2.0) * 0.3
		v += (_eng_noise.randf() - 0.5) * (0.08 + _eng_skid * 0.5)
		v *= amp * (0.5 + _eng_rpm * 0.5)
		_engine_pb.push_frame(Vector2(v, v))

func _exit_tree() -> void:
	if _thread != null and _thread.is_started():
		_thread.wait_to_finish()
