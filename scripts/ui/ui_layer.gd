class_name UiLayer
extends Node2D
## Thin canvas that delegates drawing to the game controller.

var drawer: Callable

func _process(_dt: float) -> void:
	queue_redraw()

func _draw() -> void:
	if drawer.is_valid():
		drawer.call(self)
