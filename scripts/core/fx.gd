class_name Fx
extends RefCounted
## Pooled screen-space particles. kinds: 0 dust, 1 smoke, 2 spark, 3 -, 4 confetti, 5 spray

const N := 110
var x := PackedFloat32Array()
var y := PackedFloat32Array()
var vx := PackedFloat32Array()
var vy := PackedFloat32Array()
var life := PackedFloat32Array()
var maxlife := PackedFloat32Array()
var kind := PackedInt32Array()
var size := PackedInt32Array()
var idx: int = 0

func _init() -> void:
	for a: PackedFloat32Array in [x, y, vx, vy, life, maxlife]:
		a.resize(N)
	kind.resize(N)
	size.resize(N)

func clear() -> void:
	life.fill(0.0)

func spawn(k: int, px: float, py: float, pvx: float, pvy: float, l: float, s: int) -> void:
	idx = (idx + 1) % N
	x[idx] = px
	y[idx] = py
	vx[idx] = pvx
	vy[idx] = pvy
	life[idx] = l
	maxlife[idx] = l
	kind[idx] = k
	size[idx] = s

func update(dt: float) -> void:
	for i in N:
		if life[i] <= 0.0:
			continue
		life[i] -= dt
		x[i] += vx[i] * dt
		y[i] += vy[i] * dt
		if kind[i] == 2 or kind[i] == 4:
			vy[i] += 260.0 * dt
