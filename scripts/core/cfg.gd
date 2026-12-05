class_name Cfg
extends RefCounted
## Global tuning constants. Road units: 1 km = 240000 units = 1200 segments.

const W := 480
const H := 270
const HORIZON := 112
const SEG_LEN := 200.0
const ROAD_W := 1100.0          # road half-width in world units
const CAM_H := 1000.0
const CAM_DEPTH := 0.8390996    # 1 / tan(fov/2), fov = 100
const PLAYER_Z := 839.0996      # CAM_H * CAM_DEPTH
const DRAW_DIST := 240
const RUMBLE := 3
const STEP := 1.0 / 60.0
const MAX_SPEED := 12000.0      # world units per second (= 180 km/h at stock)
const KMH_MAX := 180.0
const UNITS_PER_KM := 240000.0
const CENTRIFUGAL := 0.22
const PLAYER_W := 0.45
const OFF_LIMIT := 2.3
const CAM_FOLLOW := 0.55
const FORK_LEN := 420           # segments of the junction approach
