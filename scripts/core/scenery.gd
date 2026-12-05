class_name Scenery
extends RefCounted
## Data-driven roadside decoration. Item: [keys, every, phase, side, omin, omax, flags]
## side: "r" right, "l" left, "b" random side, "lr" both sides. flags: "nosea", "seaonly".

const PROFILES := {
	"coast": [
		[["palmA", "palmB"], 4, 0, "r", 1.55, 1.8, ""], [["palmB", "palmA"], 4, 2, "l", 1.55, 1.8, "nosea"],
		[["bush", "flower"], 3, 1, "b", 1.35, 2.95, ""], [["banana"], 9, 5, "b", 2.0, 3.8, ""],
		[["palmA"], 7, 3, "b", 2.6, 5.6, "nosea"], [["boat"], 90, 45, "l", 5.5, 7.5, "seaonly"],
		[["warung", "house2"], 38, 6, "b", 3.1, 4.6, "nosea"]],
	"kampung": [
		[["palmA", "palmB"], 4, 0, "r", 1.55, 1.8, ""], [["palmB", "palmA"], 4, 2, "l", 1.55, 1.8, "nosea"],
		[["bush", "flower"], 3, 1, "b", 1.35, 2.95, ""], [["banana"], 9, 5, "b", 2.0, 3.8, ""], [["palmA"], 7, 3, "b", 2.6, 5.6, ""],
		[["house1", "house2", "house1", "warung", "house3"], 13, 6, "b", 3.1, 4.6, ""]],
	"town": [
		[["palmA", "palmB"], 6, 0, "r", 1.55, 1.8, ""], [["bush", "flower"], 3, 1, "b", 1.35, 2.5, ""],
		[["shop1", "shop2", "shop3", "kopi", "warung"], 11, 6, "b", 3.1, 4.6, ""], [["lamp"], 8, 2, "lr", 1.3, 1.34, ""],
		[["petrol"], 600, 300, "r", 3.9, 4.0, ""]],
	"pine": [
		[["pineA", "pineB"], 3, 0, "b", 1.5, 4.0, ""], [["fern"], 3, 1, "b", 1.35, 3.0, ""], [["chalet"], 34, 9, "b", 3.4, 5.0, ""],
		[["rockB"], 40, 20, "b", 1.6, 3.0, ""], [["stall"], 55, 30, "r", 2.2, 2.6, ""]],
	"tea": [
		[["tea"], 2, 0, "b", 1.6, 4.5, ""], [["pineA", "pineB"], 9, 3, "b", 2.0, 4.0, ""], [["chalet"], 36, 9, "b", 3.5, 5.0, ""],
		[["stall"], 40, 20, "r", 2.2, 2.6, ""], [["fern"], 5, 2, "b", 1.35, 2.6, ""]],
	"city": [
		[["lamp"], 6, 0, "lr", 1.28, 1.32, ""], [["tower0", "tower1", "tower2"], 9, 4, "b", 4.5, 8.0, ""],
		[["shopc0", "shopc1", "shopc2"], 12, 5, "b", 3.2, 4.2, ""], [["bill1", "bill2"], 70, 35, "b", 3.6, 4.0, ""]],
	"port": [
		[["lamp"], 6, 0, "lr", 1.28, 1.32, ""], [["cont0", "cont1", "cont2", "cont3", "cont4"], 7, 3, "r", 2.8, 4.8, ""],
		[["cont2", "cont4", "cont0"], 9, 5, "l", 2.8, 4.8, "nosea"], [["crane"], 80, 40, "r", 7.0, 9.0, ""], [["tower0", "tower2"], 40, 22, "r", 6.0, 9.0, ""]],
	"bridge": [
		[["guard"], 2, 0, "lr", 1.22, 1.22, ""], [["lamp"], 6, 1, "lr", 1.48, 1.5, ""], [["pylon"], 70, 30, "lr", 1.6, 1.62, ""]],
	"jungle": [
		[["jtreeA", "jtreeB"], 3, 0, "b", 1.7, 4.5, ""], [["bigleaf"], 2, 1, "b", 1.35, 2.6, ""], [["fern"], 4, 2, "b", 1.35, 3.0, ""],
		[["palmA"], 9, 5, "b", 2.6, 4.0, ""], [["rockB"], 30, 14, "b", 1.6, 3.0, ""]],
	"village": [
		[["jtreeA", "jtreeB"], 5, 0, "b", 1.9, 4.5, ""], [["bigleaf"], 3, 1, "b", 1.35, 2.6, ""], [["banana"], 6, 3, "b", 1.8, 3.4, ""],
		[["hut"], 12, 6, "b", 3.2, 4.5, ""], [["warung"], 40, 20, "r", 3.2, 3.6, ""]],
	"rocks": [
		[["rockA", "rockB"], 4, 0, "b", 1.5, 4.0, ""], [["cliff"], 5, 1, "l", 2.4, 2.6, ""], [["pineB"], 8, 4, "b", 2.5, 5.0, ""]],
	"mountain": [
		[["rockA", "rockB"], 6, 0, "b", 1.5, 4.0, ""], [["pineA", "pineB"], 5, 2, "b", 2.0, 5.0, ""], [["cliff"], 7, 3, "l", 2.5, 2.7, ""],
		[["jtreeA"], 10, 5, "b", 2.6, 5.0, ""]],
}

static func populate(road: RoadModel) -> void:
	var st: Dictionary = road.stage
	var rng := RandomNumberGenerator.new()
	rng.seed = int(st.get("seed", 1)) + 17
	var dest: String = String((Stages.get_stage((st["next"] as Array)[0]) if (st["next"] as Array).size() > 0 else st)["short"])
	for v in 3:
		Art.make_sign("signDist%d" % v, dest, "%d KM" % [[12, 24, 6][v]])
	for i in range(8, road.n - 6):
		var prof: String = road.zone_at(i)
		var items: Array = PROFILES.get(prof, PROFILES["coast"])
		var sea: float = road.sea_l[i]
		for it: Array in items:
			var every: int = it[1]
			if (i % every) != int(it[2]) % every:
				continue
			var flags: String = it[6]
			var keys: Array = it[0]
			var key: String = keys[rng.randi_range(0, keys.size() - 1)]
			var side: String = it[3]
			var o: float = rng.randf_range(float(it[4]), float(it[5]))
			if side == "lr":
				_put_checked(road, i, key, -o, sea, flags)
				_put_checked(road, i, key, o, sea, flags)
				continue
			var sgn: float = 1.0
			if side == "l":
				sgn = -1.0
			elif side == "b":
				sgn = -1.0 if rng.randf() < 0.5 else 1.0
			_put_checked(road, i, key, sgn * o, sea, flags)
		if i % 220 == 100:
			road.add_sprite(i, "signDist%d" % rng.randi_range(0, 2), 1.7)
		if i % 220 == 160:
			road.add_sprite(i, "signSpeed", -1.7)
		if prof != "bridge" and prof != "jungle" and i % 330 == 200 and st["time"] != "night":
			road.add_sprite(i, "bill1" if rng.randf() < 0.5 else "bill2", 3.4 * (1.0 if rng.randf() < 0.5 else -1.0))
	if road.fork:
		var fs: int = road.finish_seg
		for i in range(fs - 300, fs - 4, 3):
			road.add_sprite(i, "medianA" if (i / 3) % 2 == 0 else "medianB", 0.0)

static func _put_checked(road: RoadModel, i: int, key: String, off: float, sea: float, flags: String) -> void:
	if off < 0.0:
		if flags.contains("nosea") and sea > 0.5:
			return
		if flags.contains("seaonly") and sea < 0.5:
			return
	elif flags.contains("seaonly"):
		return
	if road.env.sea_both and off > 0.0 and road.sea_r[i] > 0.5 and key != "guard" and key != "lamp" and key != "pylon":
		return
	road.add_sprite(i, key, off)
