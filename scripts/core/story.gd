class_name Story
extends RefCounted
## Story beats shown before each stage in the journey, plus rival banter.
## {D} / {P} are replaced by the current crew's driver / passenger names.

const NAMES := {
	"ah_seng": "AH SENG", "mak_cik": "MAK CIK", "dracula": "COUNT", "bride_v": "COUNTESS", "frank": "FRANKIE", "bride_f": "BRIDE",
	"mummy": "MUMMY", "cat": "MOGGY", "wolf": "WOLF", "hood": "RED HOOD", "pontianak": "PONTI", "pocong": "POCONG", "witch": "WITCH",
	"pumpkin": "PUMPKIN", "ghost": "GHOST", "skeleton": "BONES", "clown": "CLOWN", "robot": "ROBOT", "alien": "ZORP", "alien2": "BLIP",
}

# each line: [speaker, text]; speaker "" = narrator. Keep text under 50 characters.
const BEATS := {
	"s1": {"title": "MELAKA, 1988", "lines": [
		["", "The Kinabalu Summit Rally starts in five days."],
		["{P}", "The old Kampung 1.3 will make it. I trust her."],
		["{D}", "Sabah is 6 stages away. Hold on tight."],
		["ROCKET", "Nice banger. Try to keep up, will you?"]]},
	"s2a": {"title": "CAMERON HIGHLANDS", "lines": [
		["", "Mist rolls over the tea terraces."],
		["{D}", "I can barely see the next bend."],
		["{P}", "Slow in the fog. Fast on the straights."]]},
	"s2b": {"title": "EAST COAST DASH", "lines": [
		["", "The sun sinks into the South China Sea."],
		["{P}", "Look at that sky! Do not look at the speedo."],
		["ROCKET", "East coast is MY road. Eat dust."]]},
	"s3a": {"title": "KLANG HARBOUR", "lines": [
		["", "Neon, cranes and midnight lorries."],
		["{D}", "Heavy traffic. Stay in the left lane."],
		["RANI", "I am Rimba Rani. The city is just a detour."]]},
	"s3b": {"title": "PAHANG MONSOON", "lines": [
		["", "The monsoon turns the jungle road to glass."],
		["{P}", "Grip is everything tonight."],
		["RANI", "Rain? My tyres were BORN for this."]]},
	"s4a": {"title": "PENANG BRIDGE", "lines": [
		["", "Eight kilometres of bridge over black water."],
		["{D}", "No shoulder. No mistakes."],
		["TIGER", "Tiger Tok never loses on a bridge."]]},
	"s4b": {"title": "TITIWANGSA RIDGE", "lines": [
		["", "Dawn breaks on the mountain spine."],
		["{P}", "Steep, sharp and beautiful."],
		["TIGER", "Race you to the summit, kampung boy."]]},
	"s5": {"title": "SABAH SUMMIT ROAD", "lines": [
		["", "The final climb. The rally awaits."],
		["{D}", "This is it. Everything we have."],
		["RAJA", "I am Raja Gunung. Nobody has beaten me here."],
		["{P}", "Then today we change that."]]},
}

const WIN := {
	"rocket": ["Lucky. It will not happen twice!", "Impossible... that old car?"],
	"rani": ["Hmph. The jungle taught you well.", "You beat the Rani. Respect."],
	"tiger": ["Roar! Next time I bite back.", "Fine. You earned that one."],
	"raja": ["The mountain has a new king.", "Magnificent. Truly magnificent."],
}
const LOSE := {
	"rocket": ["Too slow, banger! Dust!", "Is that all the Kampung has?"],
	"rani": ["The Rani is never caught!", "Rain suits me. Not you."],
	"tiger": ["Tiger Tok takes the road again.", "Out of my way, slowcoach."],
	"raja": ["The summit remains mine.", "Come back when you are ready."],
}

static func beat(stage_id: String) -> Dictionary:
	return BEATS.get(stage_id, {"title": "", "lines": []})

static func fill(text: String, crew_id: String) -> String:
	var c: Dictionary = ArtCrew.get_crew(crew_id)
	return text.replace("{D}", String(NAMES.get(c["driver"], "DRIVER"))).replace("{P}", String(NAMES.get(c["pass"], "FRIEND")))

static func rival_for(stage_id: String) -> Dictionary:
	return Rival.DEFS[String(Rival.STAGE_RIVAL.get(stage_id, "rocket"))]

static func banter(rival_id: String, won: bool) -> String:
	var arr: Array = (WIN if won else LOSE)[rival_id]
	return String(arr[randi() % arr.size()])
