# Highway Legends '88

An OutRun-inspired retro arcade driving game set in fictionalised 1988 Malaysia, built with **Godot 4.4** (GL Compatibility). All art, music and sound effects are generated in code.

## Play
- Open the project in Godot 4.4+ and press F5, or use the web build from the *Web build* GitHub Action.
- **Arrow keys / WASD**: steer, accelerate, brake. **Enter**: select. **Esc / P**: pause. **M / Tab**: change radio station.
- Touch pad appears automatically on touch devices (Options > Touch pad).

## What is in the game
- Pseudo-3D segment road at 480x270, fixed 60 Hz simulation.
- 5-stage journey with branching junctions (steer left or right through the final gantry): 8 stages, 4 distinct routes, day / dusk / dawn / night, rain, fog.
- Six unlockable open-top cars and ten unlockable driver crews (Dracula, Frankenstein, mummy, werewolf, pontianak and more).
- **Daily Challenge** (same stage and rule twist for everyone each day, with a streak), **Endless Run** (chain random stages with growing traffic) and **Time Attack with a ghost** of your best run.
- **Story and rivals:** every journey stage opens with a short briefing and a named rival (Datuk Rocket, Rimba Rani, Tiger Tok, Raja Gunung) who races you to the finish; beat them for bonus points and ringgit.
- **Upgrades:** earn RM from every race and spend it on engine, tyres, brakes and a lucky charm for each car.
- Eight paint jobs unlocked through play, picked in the garage (C key).
- Time attack with saved best times, three difficulties, achievements, route map, endings and credits.
- Retro radio with five synthesised stations; separate music and SFX volume.

## Tests
```
godot --headless --path . --script tests/sim_test.gd      # bot drives every stage
godot --headless --path . res://tests/modes_test.tscn   # daily, endless and ghost flows
godot --headless --path . res://tests/flow_test.tscn -- --bot --race   # full journey through the real controller
```

## Layout
`scripts/core` simulation and data, `scripts/gfx` procedural art and renderer, `scripts/audio` synthesis, `scripts/ui` HUD and helpers, `scripts/autoload` settings and audio.
