extends Node
## Audio facade. Real synthesis is added in audio.gd; this stays safe if audio is unavailable.

func play(_name: String, _vol: float = 1.0) -> void:
	pass

func engine(_rpm: float, _on: bool, _skid: float) -> void:
	pass
