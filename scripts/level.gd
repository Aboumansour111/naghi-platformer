extends Node2D
## Level 1 "روستای سرسبز" (green village). The whole level is built from the
## data tables below. Other levels extend this script and replace the tables in
## _setup() (see level2.gd); the tables are vars for that reason.

const Effects = preload("res://scripts/effects.gd")
const BgTex = preload("res://scripts/bg_tex.gd")
const Story = preload("res://scripts/story.gd")
const PlayerScript = preload("res://scripts/player.gd")
const GooseScript = preload("res://scripts/goose.gd")
const HudScript = preload("res://scripts/hud.gd")
const CrowScript = preload("res://scripts/crow.gd")
const GullScript = preload("res://scripts/gull.gd")
const GoonScript = preload("res://scripts/goon.gd")
const BossScript = preload("res://scripts/boss_goose.gd")
const RamScript = preload("res://scripts/ram.gd")

const GY := 600.0             # ground walking surface (y)
const GROUND_TOP_INSET := 28.0  # distance from the ground tile's top edge to the walking surface
var LEVEL_END := 11700.0

# Solid ground segments [x_from, x_to]; gaps between them are pits.
var GROUND: Array = [[0, 1950], [2160, 3550], [3800, 5300], [5510, 7400], [7650, 9700], [9910, 11700]]
# One-way floating grass platforms [center_x, top_y].
var PLATFORMS: Array = [[1720, 420], [3675, 470], [4020, 450], [4330, 330], [7525, 460], [9220, 430], [9480, 320]]
# Rock pillars standing on the ground [center_x]; optional sheep on top.
var PILLARS: Array = [[2520, true], [6820, false], [7120, true], [10700, false]]
# Crates [center_x, stack_height].
var CRATES: Array = [[900, 1], [1150, 1], [1246, 2], [2370, 1], [5020, 1], [5116, 2], [10350, 1], [10446, 2], [10542, 3]]
# Floating brick blocks [center_x, top_y] (solid).
var BRICKS: Array = [[3000, 370], [3110, 370], [3220, 370], [8000, 519], [8110, 519], [8110, 438], [8220, 519], [8220, 438], [8220, 357], [8330, 519], [8330, 438], [8440, 519]]
# Geese: x, or [x, patrol_min, patrol_max]. Without explicit bounds a goose patrols its ground
# segment minus GOOSE_EDGE_MARGIN on each side, so it turns before any pit edge.
const GOOSE_EDGE_MARGIN := 70.0
var GEESE: Array = [1520, 2900, 3250, 4450, 4700, 4950, 6200, 6550, 8700, 8950, 9100, 10150, 10900]
var TEA: Array = [Vector2(4330, 270)]
var CHECKPOINT_X := 5760.0
var GOAL_X := 11250.0
var HOUSES: Array = [[600, 1], [3330, 2], [6080, 1], [8800, 2], [11560, 1]]
var BUSHES: Array = [180, 1380, 2350, 3480, 3950, 5020, 5650, 6450, 7800, 9050, 9990, 10820]

# Bricks that pay out coins when bumped from below [center_x, top_y, coins].
var COIN_BRICKS: Array = []
# Invisible bonus blocks, revealed by jumping into them from below [center_x, top_y, coins].
var SECRETS: Array = []
# Sticky paddy mud on the ground [x_from, x_to]: slows Naghi down.
var MUD: Array = []
# v0.1.3 (level 3 bazaar): shop awnings = springy one-way platforms [center_x, top_y]
var AWNINGS: Array = []
# hand carts = moving one-way platforms [x_from, x_to, top_y, seconds_one_way]
var CARTS: Array = []
## crumbling planks: [center_x, top]. They shake when Naghi lands, drop after CRUMBLE_DELAY and come back.
var CRUMBLES: Array = []
const CRUMBLE_DELAY := 0.8
const CRUMBLE_BACK := 2.6
## v0.12 level 42 (Isfahan pigeon towers): PIGEON_FLOCKS = [[x0, top0, x1, top1, secs(, arc)]]: a flock
## of pigeons hovering in a tight bunch is a one-way perch. Land on it and it flies Naghi from
## (x0, top0) to (x1, top1) in `secs` (bowing up by `arc` px mid-flight), flaps hard for PIGEON_HOLD s
## at the far end (step off!), scatters, and gathers again at the start after PIGEON_BACK s.
var PIGEON_FLOCKS: Array = []
const PIGEON_HOLD := 1.2
const PIGEON_BACK := 2.4
const FLOCK_W := 240.0         # width of the perch
var _flocks: Array = []       # [{body, cs, birds, x0, y0, x1, y1, secs, arc, state}]
## v0.12 level 44 (Fars, Persepolis gardens): COLUMNS = [[x0, x1]]: an old stone column standing on the
## near bank (its base at x0) leans, wobbles for COLUMN_WOBBLE s and topples across the gap when Naghi
## comes near on foot; it lies flat with its top at GY from x0 to x1 and stays down as a bridge.
## Upright it is only scenery (no wall to climb).
var COLUMNS: Array = []
const COLUMN_WOBBLE := 0.7
const COLUMN_FALL := 0.55
const COLUMN_NEAR := 300.0     # how close (px before the base) Naghi wakes it
const COLUMN_THICK := 64.0
var _columns: Array = []      # [{x0, x1, pivot, body, cs, state}] state: up / wobble / fall / down
var column_falls := 0
## v0.12 level 46 (Shiraz, Eram garden): SWINGS = [[a, b, period(, phase)]]: a big garden swing hangs from a
## wooden frame over the wide gap a..b and swings on its own. At each end of its swing its seat hangs
## just past the bank, a little above the ground: jump on at the near end, ride, step off at the far
## end. A ridden seat never drops you; missing it is an ordinary fall into the gap.
var SWINGS: Array = []
const SWING_L := 360.0         # rope length (pivot to seat top)
const SWING_SEAT_W := 180.0
const SWING_LOW := 30.0        # seat top this far above GY at the bottom of the swing
var _swings: Array = []       # [{a, b, cx, py, amp, period, phase, body, ropes}]
var swing_clock := 0.0
## v0.13 world 12 (Golestan): ROPES = [[x, top_y, length]]: a vine hangs from a branch at (x, top_y).
## Naghi grabs it by touching it in the air (player.gd rope), swings, and jumps off with the swing.
var ROPES: Array = []
const ROPE_GRAB := 34.0       # hands within this many px of the vine grab it
var _ropes: Array = []        # [{pivot, length, line, leaf}]
var flock_rides := 0          # read by the smoke test
# --- v0.2 (levels 4-7) ---------------------------------------------------------------
## crows [x, y] or [x, y, patrol_half_width, dives(bool)]
var CROWS: Array = []
## extra checkpoints (x). Empty = the single CHECKPOINT_X. Respawn only ever moves forward.
var CHECKPOINTS: Array = []
## sea in the pits instead of dark soil (level 5)
var PIT_WATER := false
## rolling surf waves on the beach [x_from, x_to, period_s, phase_s]: a foam crest rolls
## right-to-left over the sand; touching it on the ground hurts, so you jump it.
var WAVES: Array = []
const WAVE_SPEED := 300.0
## fishing boats = moving one-way platforms with a gentle bob [x_from, x_to, top_y, seconds_one_way]
var BOATS: Array = []
## falling rocks on a rhythm [x, period_s, phase_s]: shadow warning, drop, rubble, reset
var ROCKS: Array = []
const ROCK_WARN := 0.8
## road tunnels [x_from, x_to]: dark inside, low ceiling (solid) at TUNNEL_CEIL
var TUNNELS: Array = []
const TUNNEL_CEIL := 170.0
## timed lantern runs [x_from, x_to, seconds]: get through before the lanterns die; failing
## costs NO heart - you are put back at the start of the run (instant retry, Celeste-style)
var TIMED: Array = []
## night tint for the whole world (level 6)
var NIGHT := false
const NIGHT_TINT := Color(0.7, 0.76, 1.0)   # v0.13.1: moonlit blue, readable
const WorldLook = preload("res://scripts/world_look.gd")
var look: Dictionary = {}   # what scripts/world_look.gd added (tests read it)
## light boss: [arena_min, arena_max]. A gate right of the arena stays shut until it gives up.
var BOSS: Array = []
var boss: Node = null
var timed_active := -1        # index into TIMED while a run is going
var timed_left := 0.0
var timed_fails := 0          # read by the smoke test
var timed_done: Array = []
var _timed_label: Label
# --- v0.3 (levels 8-10) ---------------------------------------------------------------
## the vehicle waiting at the goal (front faces left, toward the hero)
var GOAL_SPRITE := "res://assets/sprites/camper.png"
## warp pipes [x, coins_in_room]: stand on top + press down -> a hidden cellar full of bonus
## coins and a cinnamon tea (+1 heart); the exit pipe there brings you back next to the pipe.
var PIPES: Array = []
## v0.11: how the secret-room entrance looks: "pipe" (village water main), "well" (a stone cistern
## well-head with a wooden windlass; the room is a cistern) or "lenj" (the stern of an old beached
## wooden lenj with a deck hatch; the room is its hold). Same geometry, only the look and toast.
var PIPE_STYLE := "pipe"
## mountain gusts [x_from, x_to, strength_px_s (negative = against you), period_s, phase_s]:
## the wind blows for the first 55% of each period; streaks show it (and warn 0.6 s before).
var WINDS: Array = []
## oil slicks on the road [x_from, x_to]: almost no grip, Naghi slides.
var OIL: Array = []
## traffic [x_start, x_end, seconds, sprite_path, delay_s]: a car drives right -> left along the
## road, again and again. Its side hurts; its roof is a ride.
var TRAFFIC: Array = []
## construction lifts = vertical moving one-way platforms [x, top_low, top_high, seconds]
var LIFTS: Array = []
# --- v0.4 (Turkey world) ---------------------------------------------------------------
## seagulls (third enemy) [x, y] or [x, y, patrol_half_width]: they strafe flat across the road
var GULLS: Array = []
## hot-air balloons [x, top_low, top_high]: stand in the basket and it RISES (to high routes);
## step off and it sinks back. A balloon you leave mid-air drifts down slowly - ride it back.
var BALLOONS: Array = []
## the level's hidden souvenir [x, y, sprite_path, name] (one per Turkey level, kept forever)
var SOUVENIR: Array = []
## v0.5 world 4 (Syria): henchmen [x, "chase", x_trigger] or [x, "shoot", period_s]
var GOONS: Array = []
## blaster pickups [x, y]: +AMMO_PACK cork shots; a fire button shows while you have any
var BLASTERS: Array = []
const AMMO_PACK := 12
var ammo := 0
# ---- v0.6 world 5 "آذربایجان" (levels 15-18)
## ICE = [[x0, x1]]: frozen ground, grip 0.14 (you keep sliding; a touch more grip than oil at 0.12)
var ICE: Array = []
const ICE_GRIP := 0.14
## v0.15: false = the ice patches do not switch the default outfit to the jacket (levels 16-18: the
## Azerbaijan default outfit stays as it was until the owner decides)
var ICE_COLD := true
## GEYSERS = [[x, period, phase]]: hot-spring vent; steam warning, then a water column that
## launches Naghi high (never hurts). Timed: it erupts GEYSER_ERUPT s at the end of every period.
var GEYSERS: Array = []
const GEYSER_WARN := 0.9
const GEYSER_ERUPT := 1.1
const GEYSER_LAUNCH := -1700.0   # ~570 px rise
var _geysers: Array = []      # [{x, period, phase, col, steam, launched, erupting}]
var geyser_launches := 0      # read by the smoke test
## CHANDELIERS = [[pivot_x, pivot_y, rope_len, period, amplitude_rad]]: a brass chandelier on a rope
## swinging like a pendulum; its crown is a one-way platform that carries Naghi.
var CHANDELIERS: Array = []
var _chandeliers: Array = []  # [{body, px, py, len, period, amp, rope}]
## CARPETS = [[x_from, x_to, top, secs]]: a rolled-up carpet carried back and forth (like CARTS)
var CARPETS: Array = []
## RAMS = [x] or [x, min_x, max_x]: mountain rams (scripts/ram.gd), telegraph then charge
var RAMS: Array = []
## texture of CRATES stacks (ice blocks on Sabalan, castle stones at Babak)
var CRATE_TEX := "res://assets/sprites/crate.png"
## tint of the ground strip (snow on Sabalan)
var GROUND_TINT := Color(1, 1, 1)
var GROUND_TEX := "res://assets/sprites/ground.png"
var SOIL_COLOR := Color(0.33, 0.21, 0.13)   # v0.9: moon / Mars dust variants (world 8)
## snow cap drawn over the ground strip (Sabalan)
var SNOW := false
## the camera may climb above y = 0 (vertical climb, level 18); sky colour shown above the far image
var CAM_TOP := 0.0
var SKY_TOP := Color(0.55, 0.75, 0.95)
## FAR_BG2 = [x, path]: a second far backdrop that cross-fades in around x (a second landmark
## in one level, e.g. Lake Urmia after Sabalan, El-Goli before the Tabriz bazaar halls)
var FAR_BG2: Array = []
## top of the far backdrop in world y (-140 for all older levels; 0 shows a landmark near the image top)
var FAR_Y := -140.0
var _far2: Parallax2D
## STONE_WALLS = [[x0, x1, top]]: solid castle masonry from `top` down to the ground (stairs, ramparts)
var STONE_WALLS: Array = []
## v0.7 HANG_WALLS = [[x0, x1, top, bottom]]: masonry hanging from `top` to `bottom` (Naghi walks
## under it); with a STONE_WALL beside it, it makes a wall-jump chimney with a safe floor
var HANG_WALLS: Array = []
## texture for STONE_WALLS / HANG_WALLS (level 22: palm trunks)
var WALL_TEX := "res://assets/sprites/stone_block.png"
## CHIMNEYS = [[x0, x1, top]]: wall-jump shaft interiors (data only: the bot and the smoke use them)
var CHIMNEYS: Array = []
## v0.7 level 21: AUTO_RUN = Naghi rides the donkey (always runs right; jump + dash only)
var AUTO_RUN := false
## v0.12 level 41: BIKE = Naghi rides a motorbike the whole level (player.gd: right = throttle, no
## input = it rolls on, left / down = brake; never backwards). RAMPS = [[x, w, h]] wooden wedges on the
## ground rising from (x, GY) to (x + w, GY - h); riding off the top at >= player.BIKE_RAMP_MIN launches
## the bike ~384 px up (a jump is ~259). Put a ramp's top at a pit edge to clear a wide gap, or before
## a tall stack; a slow bike just rolls off its end.
var BIKE := false
var RAMPS: Array = []
const RAMP_LAUNCH_W := 70.0   # the last px of a ramp's slope that launch a fast bike
## FLARES = [[x, period, phase]]: a gas-flare stack in the ground; it sputters FLARE_WARN s
## (sparks + flicker), then a flame column burns FLARE_BURN s and hurts Naghi inside it
var FLARES: Array = []
const FLARE_WARN := 0.8
const FLARE_BURN := 0.9
var _flares: Array = []
## v0.11: a chaser may be [start_x, "truck", trigger_x, stop_x]: it waits parked at start_x until Naghi
## passes trigger_x, then chases; at stop_x it brakes and parks for good (level 29).
## CHASERS = [[start_x, kind("goose"|"ram")]]: they run after Naghi at CHASER_SPEED (the donkey
## runs 390); a bump hurts. After a respawn they restart CHASER_GAP px behind him.
var CHASERS: Array = []
## v0.15 world mechanic (worlds 1-2): ROLLERS = [[x0, x1, period_s, "melon"|"tire", phase_s]]: a
## watermelon / lorry tyre rolls right -> left along a clear stretch of ground, again every period.
## FINAL coordinates (after the remix stretch). See scripts/roller.gd.
var ROLLERS: Array = []
var _rollers: Array = []
var roller_hits := 0          # read by the smoke test
var roller_bonks := 0         # read by the smoke test
## v0.16 second world mechanic (worlds 3+): GADGETS = [[kind, x0, x1, p, q]] - swinging lanterns,
## spring pads, falling icicles, conveyor belts... FINAL coordinates. See scripts/gadget.gd.
var GADGETS: Array = []
var _gadgets: Array = []
var gadget_hits := 0          # read by the smoke test
var gadget_launches := 0      # read by the smoke test
## v0.7.1: how much slower the pack runs than the donkey (390). A catch costs ONE heart (+1.6 s of
## invulnerability) and that chaser drops back CHASER_GAP px behind Naghi; it never falls more than
## CHASER_GAP + 200 px behind. 50 is the current (untested-on-phone) value; 70 would give 320 px/s.
const CHASER_SLOWER := 50.0
const CHASER_SPEED := 390.0 - CHASER_SLOWER   # = 340; 390 is player.RUN_SPEED
const CHASER_GAP := 520.0
var _chasers: Array = []
## v0.11 level 29: STOPLIGHTS = [[x0, x1, period_s, green_s, phase_s]]: a road crossing. Green = safe to walk;
## then STOP_AMBER s of amber (warning); then red: cross traffic streams through [x0, x1] and hits Naghi
## on the road (y > GY - STOP_SAFE_H). A footbridge (PLATFORMS) above it is always safe.
var STOPLIGHTS: Array = []
const STOP_AMBER := 1.0
const STOP_SAFE_H := 150.0
var _stoplights: Array = []
## v0.11 level 30: GONDOLAS = [[x0, top0, x1, top1, secs]]: a cable-car cabin whose floor (one-way, 200 px)
## rides a straight cable from (x0, top0) to (x1, top1) and back (0.8 s at each station). The cable is
## drawn CABLE_H above the floor. Stations are ground or a STONE_WALL top flush with the floor.
var GONDOLAS: Array = []
const CABLE_H := 190.0
## v0.11 level 31: SLIDES = [[x0, top0, x1, top1]]: a wet travertine slope (solid) from (x0, top0) down to
## (x1, top1). On it there is almost no grip and the water pushes Naghi downhill at SLIDE_PUSH px/s:
## you cannot stop, only jump. At the bottom you keep the speed for a long jump.
var SLIDES: Array = []
const SLIDE_PUSH := 560.0
## v0.11 level 32: QUAKE_WALLS = [[x0, x1, top, period, phase]]: an old masonry bridge / rampart walk
## (solid, x0..x1, top..top+QUAKE_THICK). Each period ends with an earthquake: QUAKE_WARN s of rumble
## (the wall shakes, dust falls, the screen trembles), then the wall drops away for QUAKE_DOWN s and
## is back for the rest of the period.
var QUAKE_WALLS: Array = []
const QUAKE_WARN := 1.0
const QUAKE_DOWN := 2.2
const QUAKE_THICK := 90.0
var _quakes: Array = []   # [{x0, x1, top, period, t, body, cs, spr, dust, state}]
## v0.11 level 33: WHEELS = [[cx, cy, radius, n_buckets, secs_per_turn(, phase_s)]]: a wooden water wheel
## (Hama noria) turning clockwise around (cx, cy). Its n buckets are one-way floors (WHEEL_BUCKET_W wide)
## that stay level while they orbit: the left side climbs, the top carries right, the right side comes
## down. A bucket that dips below the ground line over a pit (into the river) dunks a rider: that is a
## fall (one heart, back to the checkpoint). Buckets are in group "wheel_buckets".
var WHEELS: Array = []
const WHEEL_BUCKET_W := 150.0
const WHEEL_DUNK := 30.0     # bucket floor this far below GY over water = dunked
var _wheels: Array = []   # [{cx, cy, r, n, period, t, spin, buckets}]
var wheel_dunks := 0      # read by the smoke test   # [{x0, x1, period, green, t, lamps, cars}]
## v0.7 world 6 moves: per-level switches (older levels keep them off, so nothing changes there)
var DASH := false
## v0.7: hero outfit for the level ("" = red singlet, "suit" = dark suit + yellow tie, world 6)
var HERO_SKIN := ""
## v0.7: one-time teaching popups [[x, text]] shown when Naghi first passes x
var HINTS: Array = []
var _hints_done: Dictionary = {}
var WALL_JUMP := false
var BOSS_SCRIPT := "res://scripts/boss_goose.gd"
var BOSS_GATE_TEX := "res://assets/sprites/crate.png"
var BOSS_SKIN := ""   # v0.7: boss_ram.gd skin (level 22: "buffalo")
var shots_fired := 0
var _balloons: Array = []     # [{body, low, high, x}]
var souvenir_got := false
var in_room := -1
var _pipes: Array = []        # [{x, top, room, exit(bool), back_x}]
var _rooms_x: Array = []      # left x of each bonus room
var _wind_fx: Array = []      # CPUParticles2D per wind zone
## v0.9 world 7 (Hormozgan): the SEA. SEA = [[x0, x1]] is a gap in GROUND filled with water from
## SEA_SURFACE (just under the quay, GY) down to a sand sea bed at SEA_BED; inside it Naghi swims (player.swimming) and his AIR runs down while his head is under.
## AIR_BUBBLES = [[x, y]] refill the air (back after 5 s); JELLIES = [[x, y, amp, period]] bob up and
## down and sting; URCHINS = [x] sit on the sea bed and prick; CURRENTS = [[x0, x1, y0, y1, vx]] push.
var SEA: Array = []
const SEA_SURFACE := 640.0
const SEA_BED := 1180.0
var SEA_BG := "res://assets/bg/bg_far_kish.webp"   # the underwater view drawn behind the water
## v0.12 (world 10, Isfahan): the water tint top / deep and the bed colour (a river is greener)
var WATER_TOP := Color(0.3, 0.8, 0.9, 0.12)
var WATER_DEEP := Color(0.02, 0.2, 0.4, 0.38)
var SEA_SAND := Color(0.86, 0.76, 0.52)
const AIR_MAX := 10.0
var AIR_BUBBLES: Array = []
var JELLIES: Array = []
var URCHINS: Array = []
var CURRENTS: Array = []
var air := AIR_MAX
var air_outs := 0             # read by the smoke test
## v0.11 (level 34, Qeshm): the TIDE. TIDES = [[x0, x1, low_y, high_y, period, phase]]: the SEA zone
## [x0, x1] gets a moving surface: high water (high_y) for TIDE_HIGH_HOLD of the period, an ebb
## (TIDE_FALL), low water (low_y) for TIDE_LOW_HOLD (its last TIDE_WARN s = "turning": the foam line
## flashes and bubbles), then the flood (the rest). Keep high_y >= SEA_SURFACE (the water stays
## in its bay) and low_y <= SEA_BED - 120 (channels stay swimmable). tide_clock runs in physics.
## SANDBARS = [[x0, x1, top]] solid sand banks rising from the sea bed: dry and walkable at low
## water, under water at high water. FLOATS = [[x, rest_top]] wooden rafts (one-way, 220 px) riding
## the surface; when the water drops under rest_top they rest there (on a bar or the bed). A raft at
## high water lifts Naghi to high ledges; a swimmer near the surface is carried up by the flood.
var TIDES: Array = []
var SANDBARS: Array = []
var FLOATS: Array = []
const TIDE_HIGH_HOLD := 0.3
const TIDE_FALL := 0.15
const TIDE_LOW_HOLD := 0.35
const TIDE_WARN := 2.0
const RAFT_W := 220.0
var tide_clock := 0.0
var tide_lifts := 0           # read by the smoke test (swimmer carried up by the flood)
var _tides: Array = []        # [{x0, x1, low, high, period, phase, y, state, warned}]
## v0.11 (level 35, Hormuz sea cave): AIR_POCKETS = [[x0, x1, roof_y, line_y]] trapped air under a
## dome of a flooded cave roof (HANG_WALLS). While the sea outside stands above line_y the pocket holds
## its own water line at line_y: a swimmer floats there (player.swim_surface = line_y) with his head in
## the air and his air refills POCKET_REFILL x faster than it drains. When the tide drops under line_y
## the whole cave is open air anyway. Keep roof_y <= line_y - 180 (room for Naghi's head).
var AIR_POCKETS: Array = []
const POCKET_REFILL := 8.0
var pocket_breaths := 0       # read by the smoke test (ticks spent breathing in a pocket)
var _pockets: Array = []      # [{x0, x1, roof, line, air, ripple}]
## FOG_GLOW: coins and jellyfish inside a FOG zone glow through the dark (drawn over the fog).
## GLOW_FISH = [[x, y], ...]: waypoints of a little glowing guide fish; it waits at the next waypoint
## ahead of Naghi (and swims on to the next one when he comes close), showing the way through a dark cave.
## v0.11 space (levels 36-37). ASTEROIDS = [[cx, cy, r, pull_r]]: a little round rock floating over the
## void (solid; you stand on its top). Its PULL catches a falling Naghi within pull_r of its top and draws
## him onto it (a near miss below the rim is lifted back up) (only while he is not rising and his feet are above its centre, so a jump always leaves; the rock
## he jumped from never pulls him back). ANTIGRAV = [[x0, x1, top(, period, on_s, phase)]]: an anti-gravity
## beam from an emitter pad: inside it Naghi floats up to `top` and hovers there (he can walk and jump in it);
## walk out to drop. A timed beam is on for on_s of each period (its last BEAM_WARN s flicker), then off.
var ASTEROIDS: Array = []
const ASTEROID_PULL := 4000.0
var ANTIGRAV: Array = []
var asteroid_catches := 0     # read by the smoke test (ticks pulled)
var beam_ticks := 0           # read by the smoke test
var beam_clock := 0.0
const BEAM_WARN := 0.8
var _asteroids: Array = []    # [{cx, cy, r, pull, body}]
var _beams: Array = []        # [{x0, x1, top, fx}]
var _last_rock := -1          # the asteroid Naghi last stood on (it does not pull him back)
var FOG_GLOW := false
## v0.11.1 FOG_GLOW_ALIENS: aliens (level 28: scorpions) inside a FOG zone carry a small warm glow
## drawn over the dark, so they are seen before they step into the clear circle.
var FOG_GLOW_ALIENS := false
var GLOW_FISH: Array = []
var _glow_layer: CanvasLayer
var _glows: Array = []        # [{node, src, kind}]
var _fish: Node2D
var fish_target := -1         # index into GLOW_FISH the fish is at (read by the smoke test)
var _seas: Array = []         # [{x0, x1, back, water, line, foam, tide}]
var _rafts: Array = []        # [{body, x, rest}]
var _bubbles: Array = []
var _jellies: Array = []
var _currents_fx: Array = []
var _air_bar: Control
var _air_fill: ColorRect
var _air_warned := false
## v0.9 world 8 (space): GRAVITY_MUL < 1 = low gravity; jumps go JUMP_HEIGHT_MUL x higher and float
## much longer (moon 0.4: ~2x the distance). HELMET = a glass bubble helmet on Naghi.
## METEORS = [[x, period, phase]]: a red target ring glows on the ground METEOR_WARN s, then a meteor
## strikes there (hurts within 80 px). ALIENS = [[x, min, max]]: little hopping blobs; stomp them.
var GRAVITY_MUL := 1.0
const JUMP_HEIGHT_MUL := 1.45
var HELMET := false
var METEORS: Array = []
const METEOR_WARN := 1.1
const METEOR_FALL := 0.55
var ALIENS: Array = []
var _meteors: Array = []
var _aliens: Array = []
var meteor_hits := 0          # read by the smoke test
var aliens_stomped := 0       # read by the smoke test
## v0.10 world 9 (Kerman): QUICKSAND = [[x0, x1]] on the ground: walking is slow and Naghi sinks;
## after QUICKSAND_TIME s without a jump he is swallowed (one heart, popped back up). FOG = [[x0, x1]]
## a sand storm (FOG_COLOR) or a dark qanat (black): only a circle around Naghi stays visible.
## ALIEN_TEX / ALIEN_HOP / ALIEN_STOMP make ALIENS into other critters (scorpions: walk, sting on top).
var QUICKSAND: Array = []
const QUICKSAND_TIME := 1.5
var sink := 0.0
var swallowed := 0            # read by the smoke test
var _sand_fx: Array = []
var FOG: Array = []
var FOG_COLOR := Color(0.85, 0.66, 0.4)
var FOG_RADIUS := 300.0
var _fog: TextureRect
var _fog_a := 0.0
var ALIEN_TEX := "res://assets/sprites/alien.png"
var ALIEN_HOP := true
var ALIEN_STOMP := true
## v0.11 Kerman (level 38). MIRAGES = [[cx, top]]: a false platform hanging in the heat (no collision at
## all). From afar it looks like a floating ledge (a little paler, a shimmer of hot air over it); within
## MIRAGE_NEAR of Naghi it wavers and melts away, so a jump onto it drops straight through.
var MIRAGES: Array = []
const MIRAGE_NEAR := 320.0
var _mirages: Array = []      # [{node, haze, cx, top, a, gone}]
var mirage_fades := 0         # read by the smoke test (mirages that melted as Naghi came near)
## v0.11 Kerman (level 39): midday heat. THIRST = true shows a water bar (like the breath bar): it drains
## THIRST_DRAIN per second in the sun, THIRST_SHADE_MUL of that under SHADES = [[x0, x1]] (a palm grove,
## an awning, a cliff overhang; drawn as a canopy and a cool shadow), not at all in a secret room.
## CANTEENS = [[x, y]] fill it at once (back after CANTEEN_BACK s); SPRINGS = [x] a spring pool on the
## ground: standing at it fills it fast. Empty = one heart, then it starts again at half.
var THIRST := false
const THIRST_MAX := 20.0
const THIRST_DRAIN := 1.0
const THIRST_SHADE_MUL := 0.2
const SPRING_FILL := 10.0
const CANTEEN_BACK := 12.0
var SHADES: Array = []
var CANTEENS: Array = []
var SPRINGS: Array = []
var thirst := THIRST_MAX
var thirst_outs := 0          # read by the smoke test
var shade_ticks := 0          # read by the smoke test
var spring_ticks := 0         # read by the smoke test
var canteens_drunk := 0       # read by the smoke test
var _canteens: Array = []     # [{node, pos, cd}]
var _thirst_bar: Control
var _thirst_fill: ColorRect
var _thirst_warned := false
var FAR_BG := "res://assets/bg/bg_far.webp"
var MID_TINT := Color(0.92, 0.95, 1.0)
var START_TOAST := "برو که رفتیم!"

var player: CharacterBody2D
var hud
var coins := 0
var total_coins := 0
var elapsed := 0.0
var finished := false
var hearts_lost := false
var _shake := 0.0
var _world: Node2D
var _fx: Node2D
var _goal_reached := false
var _checkpoint_flag: Sprite2D
var _checkpoint_done := false
var _combo := 0  # geese stomped since Naghi last touched the ground
var _coin_sprs: Array[Sprite2D] = []  # spin/bob driven from one loop, only near the camera
var _coin_x := PackedFloat32Array()     # sorted x of _coin_sprs (window lookup by binary search)
var bonus_coins := 0  # combo bonus: shown separately, never counts toward total / the 75% star


## Override in later levels to replace the data tables above.
func _setup() -> void:
	pass


## v0.7.1: levels whose ledges rise high (wall-jump chimneys of 20/22, high platforms) let the camera
## climb above y = 0, so Naghi never leaves the top of the screen (owner's test report). Only when
## the level did not set CAM_TOP itself; then the camera lifts only near the top (cam_lead 150), so
## ordinary jumps from the ground keep the camera still as before.
var _auto_cam := false
const AUTO_CAM_LEDGE := 250.0   # a standable top higher than this (smaller y) needs room above
const AUTO_CAM_ROOM := 460.0    # jump apex (~260) + Naghi's height (~185) + a little sky
func _auto_cam_top() -> void:
	if CAM_TOP != 0.0:
		return
	var top := INF
	for p in PLATFORMS:
		top = minf(top, float(p[1]))
	for b in BRICKS:
		top = minf(top, float(b[1]))
	for c in CRATES:
		top = minf(top, GY - 96.0 * float(c[1]))
	for w in STONE_WALLS:
		top = minf(top, float(w[2]))
	for w in HANG_WALLS:
		top = minf(top, float(w[2]))
	for wh in WHEELS:   # v0.11: the top of a water wheel's bucket ride
		top = minf(top, float(wh[1]) - float(wh[2]))
	if top < AUTO_CAM_LEDGE:
		CAM_TOP = floorf(top - AUTO_CAM_ROOM)
		_auto_cam = true


func _ready() -> void:
	_setup()
	# v0.12: a level's _build_coins may read its arrays (coins on crates ...): take its coins from
	# the level's own data, before the remix stretch adds to / shifts them
	_capturing = true
	_build_coins()
	_capturing = false
	var own_coins: Array = _captured.duplicate()
	_captured.clear()
	_apply_ext()
	_auto_cam_top()
	_build_parallax()
	if Game.nowruz_active():
		call_deferred("_nowruz_petals")
	_world = Node2D.new()
	_world.name = "World"
	add_child(_world)
	_build_decor()
	_build_ground()
	for td in TIDES:   # v0.11: before the seas, which look their tide up
		_tides.append({"x0": float(td[0]), "x1": float(td[1]), "low": float(td[2]), "high": float(td[3]),
			"period": float(td[4]), "phase": float(td[5]), "y": float(td[3]), "state": "high", "warned": 0})
	for z in SEA:   # v0.9: right after the ground, so coins, walls and enemies draw over the sea painting
		_add_sea(z[0], z[1])
	for sb in SANDBARS:
		_add_sandbar(float(sb[0]), float(sb[1]), float(sb[2]))
	for fl in FLOATS:
		_add_raft(float(fl[0]), float(fl[1]))
	if not _tides.is_empty():
		_place_tides()
	for p in PLATFORMS:
		_add_platform(p[0], p[1])
	for p in PILLARS:
		_add_pillar(p[0], p[1])
	# v0.1.3c: one collision box per crate stack / brick column (separate stacked boxes left seams
	# that the hero's capsule could catch on while sliding up or along a wall); sprites unchanged.
	for c in CRATES:
		for i in c[1]:
			_add_block(CRATE_TEX, Vector2(c[0], GY - 48 - 96 * i), Vector2(96, 96), false)
		_add_solid(Vector2(c[0], GY - 48 * c[1]), Vector2(96, 96 * c[1]))
	var cols := {}
	for b in BRICKS:
		_add_block("res://assets/sprites/bricks.png", Vector2(b[0], b[1] + 40.5), Vector2(110, 81), false)
		var col: Array = cols.get(b[0], [])
		col.append(float(b[1]))
		cols[b[0]] = col
	for x in cols:
		var tops: Array = cols[x]
		tops.sort()
		var start: float = tops[0]
		var prev: float = tops[0]
		for k in range(1, tops.size() + 1):
			if k < tops.size() and absf(tops[k] - prev - 81.0) < 1.0:
				prev = tops[k]
				continue
			_add_solid(Vector2(x, (start + prev + 81.0) / 2.0), Vector2(110, prev + 81.0 - start))
			if k < tops.size():
				start = tops[k]
				prev = tops[k]
	for w in STONE_WALLS:
		_add_stone_wall(w[0], w[1], w[2])
	for w in HANG_WALLS:
		_add_hang_wall(w[0], w[1], w[2], w[3])
	for f in FLARES:
		_add_flare(f[0], f[1], f[2])
	for p in own_coins:
		_add_coin(Vector2(p.x + (ext_len if p.x >= ext_cut else 0.0), p.y))
	total_coins = own_coins.size()
	for p in _ext_coins:   # v0.12 remix: the coins of the added stretch (scripts/level_ext.gd)
		_add_coin(p)
	total_coins += _ext_coins.size()
	for c in COIN_BRICKS:
		_add_coin_brick(c[0], c[1], c[2])
	for c in SECRETS:
		_add_secret(c[0], c[1], c[2])
	for m in MUD:
		_add_mud(m[0], m[1])
	for t in TEA:
		_add_tea(t)
	for a in AWNINGS:
		_add_awning(a[0], a[1])
	for cr in CRUMBLES:
		_add_crumble(cr[0], cr[1])
	for fl in PIGEON_FLOCKS:
		_add_flock(float(fl[0]), float(fl[1]), float(fl[2]), float(fl[3]), float(fl[4]), float(fl[5]) if fl.size() > 5 else 0.0)
	for co in COLUMNS:
		_add_column(float(co[0]), float(co[1]))
	for rp in ROPES:
		_add_rope(float(rp[0]), float(rp[1]), float(rp[2]))
	for sw in SWINGS:
		_add_swing(float(sw[0]), float(sw[1]), float(sw[2]), float(sw[3]) if sw.size() > 3 else 0.0)
	for c in CARTS:
		_add_cart(c[0], c[1], c[2], c[3])
	for b in BOATS:
		_add_boat(b[0], b[1], b[2], b[3])
	for w in WAVES:
		_add_wave(w[0], w[1], w[2], w[3])
	for t in TUNNELS:
		_add_tunnel(t[0], t[1])
	for r in ROCKS:
		_add_rock(r[0], r[1], r[2])
	for i in TIMED.size():
		_add_timed(i)
	for o in OIL:
		_add_oil(o[0], o[1])
	for w in WINDS:
		_add_wind_fx(w)
	for l in LIFTS:
		_add_lift(l[0], l[1], l[2], l[3])
	for b in BALLOONS:
		_add_balloon(b[0], b[1], b[2])
	for ic in ICE:
		_add_ice(ic[0], ic[1])
	for gz in GEYSERS:
		_add_geyser(gz[0], gz[1], gz[2])
	for ch in CHANDELIERS:
		_add_chandelier(ch[0], ch[1], ch[2], ch[3], ch[4])
	for cp in CARPETS:
		_add_carpet(cp[0], cp[1], cp[2], cp[3])
	for b in AIR_BUBBLES:
		_add_air_bubble(Vector2(b[0], b[1]))
	for j in JELLIES:
		_add_jelly(j)
	for u in URCHINS:
		_add_urchin(float(u))
	for c in CURRENTS:
		_add_current(c)
	if not SOUVENIR.is_empty():
		_add_souvenir()
	for tr in TRAFFIC:
		_add_traffic(tr[0], tr[1], tr[2], tr[3], tr[4])
	for i in PIPES.size():
		_add_pipe(PIPES[i][0], i, PIPES[i][1])
	if CHECKPOINTS.is_empty():
		CHECKPOINTS = [CHECKPOINT_X]
	for cx in CHECKPOINTS:
		_add_checkpoint(cx)
	_add_goal()
	_add_walls()
	_index_coins()

	player = PlayerScript.new()
	player.name = "Player"
	player.level = self
	player.position = Vector2(220, GY)
	player.spawn_point = player.position
	player.can_dash = DASH
	player.can_wall_jump = WALL_JUMP
	player.grav_mul = GRAVITY_MUL
	player.jump_mul = sqrt(JUMP_HEIGHT_MUL * GRAVITY_MUL) if GRAVITY_MUL < 1.0 else 1.0
	if _auto_cam:
		player.cam_lead = 150.0
	_world.add_child(player)
	if AUTO_RUN:
		player.set_mount(true)
	if BIKE:
		player.set_mount(true, "bike")
	for rp in RAMPS:
		_add_ramp(float(rp[0]), float(rp[1]), float(rp[2]))
	for c in CHASERS:
		_add_chaser(float(c[0]), str(c[1]))
		if c.size() >= 4:
			_chasers[-1]["trigger"] = float(c[2])
			_chasers[-1]["stop"] = float(c[3])
			_chasers[-1]["state"] = "parked"
	for rl in ROLLERS:
		var ro := Node2D.new()
		ro.set_script(preload("res://scripts/roller.gd"))
		ro.name = "Roller"
		ro.setup(float(rl[0]), float(rl[1]), float(rl[2]), str(rl[3]), float(rl[4]) if rl.size() > 4 else 0.0)
		_world.add_child(ro)
		_rollers.append(ro)
	for gd in GADGETS:
		var ga := Node2D.new()
		ga.set_script(preload("res://scripts/gadget.gd"))
		ga.name = "Gadget"
		ga.setup(str(gd[0]), float(gd[1]), float(gd[2]), float(gd[3]) if gd.size() > 3 else 0.0, float(gd[4]) if gd.size() > 4 else 0.0)
		_world.add_child(ga)
		_gadgets.append(ga)
	for sl in STOPLIGHTS:
		_add_stoplight(sl)
	for qw in QUAKE_WALLS:
		_add_quake_wall(qw)
	for sd in SLIDES:
		_add_slide(float(sd[0]), float(sd[1]), float(sd[2]), float(sd[3]))
	for g in GONDOLAS:
		_add_gondola(float(g[0]), float(g[1]), float(g[2]), float(g[3]), float(g[4]))
	for wh in WHEELS:
		_add_wheel(wh)
	player.camera.limit_right = int(LEVEL_END)
	player.camera.limit_top = int(CAM_TOP)
	if not SEA.is_empty():
		player.camera.limit_bottom = int(SEA_BED + 80.0)
		player.pit_y = SEA_BED + 300.0
	player.hurt.connect(_on_player_hurt)
	player.died.connect(_on_player_died)
	for gd in GOONS:
		var go := GoonScript.new()
		go.position = Vector2(gd[0], GY)
		go.mode = gd[1]
		if gd[1] == "chase":
			go.x_trigger = gd[2]
		else:
			go.period = gd[2]
		go.player = player
		go.level = self
		_world.add_child(go)
	for bl in BLASTERS:
		_add_blaster(Vector2(bl[0], bl[1]))
	for q in QUICKSAND:
		_add_quicksand(q[0], q[1])
	if not FOG.is_empty():
		_add_fog()
	for ad in ASTEROIDS:   # v0.11 level 36
		_add_asteroid(ad)
	for bd in ANTIGRAV:   # v0.11 level 37
		_add_beam(bd)
	for md in MIRAGES:   # v0.11 level 38
		_add_mirage(float(md[0]), float(md[1]))
	for sh in SHADES:   # v0.11 level 39
		_add_shade(float(sh[0]), float(sh[1]))
	for sp in SPRINGS:
		_add_spring(float(sp))
	for cn in CANTEENS:
		_add_canteen(Vector2(float(cn[0]), float(cn[1])))
	for ap in AIR_POCKETS:   # v0.11 level 35
		_add_air_pocket(ap)
	if FOG_GLOW or not GLOW_FISH.is_empty():
		_add_glow_layer()
	for m in METEORS:
		_add_meteor(m)
	for al in ALIENS:
		_add_alien(al)
	if FOG_GLOW_ALIENS:
		_add_alien_glows()
	if HELMET:
		_add_helmet()
	for gl in GULLS:
		var gu := GullScript.new()
		gu.position = Vector2(gl[0], gl[1])
		if gl.size() > 2:
			gu.span = gl[2]
		gu.player = player
		gu.level = self
		_world.add_child(gu)
	for c in CROWS:
		var cr := CrowScript.new()
		cr.position = Vector2(c[0], c[1])
		if c.size() > 2:
			cr.span = c[2]
		if c.size() > 3:
			cr.dives = c[3]
		cr.player = player
		cr.level = self
		_world.add_child(cr)
	if not BOSS.is_empty():
		_add_boss(BOSS[0], BOSS[1])
	for rd in RAMS:
		var rx: float = rd[0] if rd is Array else float(rd)
		var ram := RamScript.new()
		ram.position = Vector2(rx, GY)
		if rd is Array:
			ram.patrol_min = rd[1]
			ram.patrol_max = rd[2]
			if rd.size() > 3:   # a ram on a rampart / ledge instead of the ground
				ram.position.y = rd[3]
		else:
			var rb := _goose_bounds(rx)
			ram.patrol_min = rb.x
			ram.patrol_max = rb.y
			if rb.x < rb.y:
				ram.position.x = clampf(rx, rb.x, rb.y)
		ram.player = player
		ram.level = self
		_world.add_child(ram)
	if NIGHT:
		var cm := CanvasModulate.new()
		cm.color = NIGHT_TINT   # v0.13.1: ~35% brighter moonlight (was 0.5, 0.56, 0.82)
		add_child(cm)

	for ge in GEESE:
		var gx: float = ge[0] if ge is Array else float(ge)
		var g := GooseScript.new()
		g.position = Vector2(gx, _ground_y_at(gx))
		if ge is Array:
			g.patrol_min = ge[1]
			g.patrol_max = ge[2]
		else:
			var b := _goose_bounds(gx)
			g.patrol_min = b.x
			g.patrol_max = b.y
			# a goose placed against a crate/pillar starts inside its range instead of touching it
			if b.x < b.y:
				g.position.x = clampf(gx, b.x, b.y)
		g.player = player
		g.level = self
		_world.add_child(g)

	_fx = Node2D.new()
	_fx.z_index = 20
	_world.add_child(_fx)

	_add_vignette()
	look = WorldLook.apply(self)   # v0.13: per-world grade, haze, particles, coin glow, ground edges
	hud = HudScript.new()
	hud.level = self
	add_child(hud)
	var toast := START_TOAST
	if Game.use_item("heart"):   # v0.8 shop: one extra heart for this level (used up now)
		player.hearts += 1
		hud.ensure_heart_slots(player.hearts)
		toast = "دل اضافه! " + toast
	if Game.use_item("tea"):   # v0.8 shop: start the level with a glass of tea (the usual power-up)
		player.power_up()
		toast = "چای اضافه! " + toast
	hud.set_hearts(player.hearts)
	hud.set_coins(0)
	hud.set_dash_visible(DASH)
	if not Game.tutorial_seen and not Game.screenshot_mode:   # v0.13.1: first play ever: show the controls
		hud.show_tutorial()
	var wi: int = Story.world_starting_at(level_id())   # v0.15: the world intro card, once per world
	if wi >= 0 and not Game.intro_seen.has(wi) and not Game.screenshot_mode and not Game.daily_active:
		Game.intro_seen[wi] = true
		Game._save()
		Story.world_card(hud.root, wi)
	Game.play_music()
	hud.show_toast(toast)


func _process(delta: float) -> void:
	_animate_coins()
	if _far2 != null:   # cross-fade over 1400 px of camera travel around FAR_BG2's x
		_far2.modulate.a = clampf((player.camera.global_position.x - (float(FAR_BG2[0]) - 700.0)) / 1400.0, 0.0, 1.0)
	if not finished:
		elapsed += delta
		hud.set_time(elapsed)
	if _shake > 0.0:
		_shake = maxf(_shake - delta * 40.0, 0.0)
		player.camera.offset = Vector2(randf_range(-_shake, _shake), randf_range(-_shake, _shake))
	else:
		player.camera.offset = Vector2.ZERO


func _index_coins() -> void:
	var pairs := []
	for spr in _coin_sprs:
		pairs.append([(spr.get_parent() as Node2D).position.x, spr])
	pairs.sort_custom(func(p, q): return p[0] < q[0])
	_coin_sprs.clear()
	_coin_x.resize(pairs.size())
	for i in pairs.size():
		_coin_x[i] = pairs[i][0]
		_coin_sprs.append(pairs[i][1])


## Number of coin sprites the last _animate_coins() touched (smoke test / debug overlay).
var coins_animated := 0


func _animate_coins() -> void:
	var cam: Camera2D = player.camera
	var cx: float = cam.get_screen_center_position().x
	var v := Time.get_ticks_msec() * 0.001 * TAU / 1.6
	coins_animated = 0
	# only the coins inside the camera window [cx-900, cx+900]: binary search, then walk right
	var i := _coin_x.bsearch(cx - 900.0)
	var n := _coin_x.size()
	while i < n and _coin_x[i] <= cx + 900.0:
		var spr := _coin_sprs[i]
		i += 1
		if spr == null:
			continue
		var phase: float = _coin_x[i - 1] * 0.01
		spr.scale.x = 0.25 + 0.75 * absf(cos(v + phase))
		spr.position.y = sin(v * 0.5 + phase) * 5.0
		coins_animated += 1


# ------------------------------------------------------------------ build

func _build_parallax() -> void:
	var far_tex: Texture2D = BgTex.load_tex(FAR_BG)
	var far := Parallax2D.new()
	far.scroll_scale = Vector2(0.12, 1.0)
	var k := 860.0 / far_tex.get_height()
	far.repeat_size = Vector2(far_tex.get_width() * k, 0)
	far.repeat_times = 3
	var fs := Sprite2D.new()
	fs.texture = far_tex
	fs.centered = false
	fs.scale = Vector2(k, k)
	fs.position = Vector2(0, FAR_Y)
	if CAM_TOP < 0.0:   # v0.6: vertical climb - fill the sky above the far image with its own colour
		var sky := Polygon2D.new()
		var w := far_tex.get_width() * k
		var top := CAM_TOP - 900.0
		sky.polygon = PackedVector2Array([Vector2(0, top), Vector2(w, top), Vector2(w, FAR_Y + 2.0), Vector2(0, FAR_Y + 2.0)])
		var c0 := SKY_TOP.darkened(0.25)
		sky.vertex_colors = PackedColorArray([c0, c0, SKY_TOP, SKY_TOP])
		far.add_child(sky)
		if _auto_cam:   # v0.7.1: sky continues the image's own top colour, with a soft blend band
			var c := _top_colour(far_tex)
			sky.vertex_colors = PackedColorArray([c.darkened(0.18), c.darkened(0.18), c, c])
		else:
			_add_climb_sky(far, w, top)
	far.add_child(fs)
	if CAM_TOP < 0.0 and _auto_cam:
		var c2 := _top_colour(far_tex)
		var band := Polygon2D.new()
		band.polygon = PackedVector2Array([Vector2(0, FAR_Y), Vector2(w2(far_tex, k), FAR_Y), Vector2(w2(far_tex, k), FAR_Y + 140.0), Vector2(0, FAR_Y + 140.0)])
		band.vertex_colors = PackedColorArray([c2, c2, Color(c2, 0.0), Color(c2, 0.0)])
		far.add_child(band)
	add_child(far)

	if not FAR_BG2.is_empty():
		var t2: Texture2D = BgTex.load_tex(FAR_BG2[1])
		_far2 = Parallax2D.new()
		_far2.scroll_scale = Vector2(0.12, 1.0)
		var k2 := 860.0 / t2.get_height()
		_far2.repeat_size = Vector2(t2.get_width() * k2, 0)
		_far2.repeat_times = 3
		var s2 := Sprite2D.new()
		s2.texture = t2
		s2.centered = false
		s2.scale = Vector2(k2, k2)
		s2.position = Vector2(0, -140)
		_far2.add_child(s2)
		_far2.modulate.a = 0.0
		add_child(_far2)

	var mid_tex: Texture2D = load("res://assets/bg/bg_mid.png")
	var mid := Parallax2D.new()
	mid.scroll_scale = Vector2(0.4, 1.0)
	mid.repeat_size = Vector2(mid_tex.get_width(), 0)
	mid.repeat_times = 3
	var ms := Sprite2D.new()
	ms.texture = mid_tex
	ms.centered = false
	ms.position = Vector2(0, GY - mid_tex.get_height() + 40)
	ms.modulate = MID_TINT
	mid.add_child(ms)
	add_child(mid)


func _build_ground() -> void:
	var tex: Texture2D = load(GROUND_TEX)
	# v0.1.3b: the lower camera shows what is under the ground strip: soil below each segment
	# and a dark shaded depth inside each pit (otherwise the sky colour would show through).
	var deep := ColorRect.new()
	deep.color = Color(0.07, 0.045, 0.03)
	deep.position = Vector2(-200, GY + 230)
	deep.size = Vector2(LEVEL_END + 400, 400)
	_world.add_child(deep)
	for i in range(GROUND.size() - 1):
		var a: float = GROUND[i][1]
		var b: float = GROUND[i + 1][0]
		if in_sea((a + b) / 2.0):
			continue   # v0.9: a sea gap draws its own water, rock walls and sand bed (_add_sea)
		var pit := Polygon2D.new()
		pit.polygon = PackedVector2Array([Vector2(a, GY + 20), Vector2(b, GY + 20), Vector2(b, GY + 240), Vector2(a, GY + 240)])
		var top_c := Color(0.22, 0.15, 0.1, 0.0)
		var bot_c := Color(0.07, 0.045, 0.03, 1.0)
		if PIT_WATER:
			top_c = Color(0.25, 0.5, 0.62, 0.95)
			bot_c = Color(0.05, 0.16, 0.25, 1.0)
		pit.vertex_colors = PackedColorArray([top_c, top_c, bot_c, bot_c])
		_world.add_child(pit)
		if PIT_WATER:
			_add_sea_surface(a, b)
	for seg in GROUND:
		var soil := ColorRect.new()
		soil.color = SOIL_COLOR
		soil.position = Vector2(seg[0] + 4, GY - GROUND_TOP_INSET + 150)
		soil.size = Vector2(seg[1] - seg[0] - 8, 120)
		_world.add_child(soil)
	for seg in GROUND:
		var x0: float = seg[0]
		var x1: float = seg[1]
		var body := StaticBody2D.new()
		body.collision_layer = 1
		var cs := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(x1 - x0, 400)
		cs.shape = r
		cs.position = Vector2((x0 + x1) / 2.0, GY + 200)
		body.add_child(cs)
		_world.add_child(body)
		var spr := Sprite2D.new()
		spr.texture = tex
		spr.centered = false
		spr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		spr.region_enabled = true
		spr.region_rect = Rect2(x0 * 0.37, 0, x1 - x0, tex.get_height())
		spr.position = Vector2(x0, GY - GROUND_TOP_INSET)
		spr.modulate = GROUND_TINT
		_world.add_child(spr)
		if SNOW:   # v0.6: a soft snow cap with a wavy lower edge over the grass strip
			var snow := Polygon2D.new()
			var sp := PackedVector2Array([Vector2(x0 + 2, GY - 30), Vector2(x1 - 2, GY - 30)])
			var xx := x1 - 2.0
			while xx > x0 + 2.0:
				sp.append(Vector2(xx, GY - 6 + 7.0 * sin(xx * 0.05)))
				xx -= 24.0
			sp.append(Vector2(x0 + 2, GY - 6))
			snow.polygon = sp
			snow.color = Color(0.96, 0.98, 1.0)
			snow.z_index = 1
			_world.add_child(snow)
		# soft rounded edges at the pit borders
		for edge_x in [x0, x1]:
			if edge_x <= 0.0 or edge_x >= LEVEL_END:
				continue
			var cap := Sprite2D.new()
			cap.texture = load("res://assets/sprites/pillar.png")
			cap.region_enabled = true
			cap.region_rect = Rect2(0, 0, 170, 218)
			cap.scale = Vector2(0.55, 1.0)
			cap.position = Vector2(edge_x, GY + 95)
			cap.z_index = 1
			_world.add_child(cap)


## Patrol range for a goose standing at gx: its ground segment minus GOOSE_EDGE_MARGIN, cut by
## the nearest crate stack / pillar on either side (so it turns before touching them too).
func _goose_bounds(gx: float) -> Vector2:
	var lo := -INF
	var hi := INF
	for seg in GROUND:
		if gx >= seg[0] and gx <= seg[1]:
			lo = seg[0] + GOOSE_EDGE_MARGIN
			hi = seg[1] - GOOSE_EDGE_MARGIN
	var obst := []  # [center_x, half_width]
	for c in CRATES:
		obst.append([c[0], 48.0])
	for p in PILLARS:
		obst.append([p[0], 70.0])
	for p in PIPES:
		obst.append([p[0], 66.0])
	for w in STONE_WALLS:
		obst.append([(w[0] + w[1]) / 2.0, (w[1] - w[0]) / 2.0])
	for o in obst:
		if o[0] < gx:
			lo = maxf(lo, o[0] + o[1] + 45.0)
		else:
			hi = minf(hi, o[0] - o[1] - 45.0)
	return Vector2(lo, hi)


func _ground_y_at(_x: float) -> float:
	return GY


func _add_platform(cx: float, top: float) -> void:
	var body := StaticBody2D.new()
	body.position = Vector2(cx, top)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(220, 24)
	cs.shape = r
	cs.position = Vector2(0, 12)
	cs.one_way_collision = true
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/platform_float.png")
	spr.centered = false
	spr.position = Vector2(-130, -18)
	body.add_child(spr)
	_world.add_child(body)
	# idle bob for life
	var tw := body.create_tween().set_loops()
	tw.tween_property(spr, "position:y", -14.0, 1.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(spr, "position:y", -18.0, 1.4).set_trans(Tween.TRANS_SINE)


func _add_crumble(cx: float, top: float) -> void:
	var body := StaticBody2D.new()
	body.add_to_group("crumbles")
	body.position = Vector2(cx, top)
	body.collision_layer = 1
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(200, 24)
	cs.shape = r
	cs.position = Vector2(0, 12)
	cs.one_way_collision = true
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/platform_float.png")
	spr.centered = false
	spr.scale = Vector2(0.9, 1.0)
	spr.position = Vector2(-117, -18)
	spr.modulate = Color(0.95, 0.72, 0.5)   # warmer, cracked-looking: tells it apart from safe platforms
	body.add_child(spr)
	_world.add_child(body)
	var sense := Area2D.new()
	sense.collision_layer = 0
	sense.collision_mask = 2
	var ss := CollisionShape2D.new()
	var sr := RectangleShape2D.new()
	sr.size = Vector2(190, 16)
	ss.shape = sr
	ss.position = Vector2(0, -8)
	sense.add_child(ss)
	body.add_child(sense)
	var state := {"busy": false}
	sense.body_entered.connect(func(b):
		if b != player or state.busy or player.velocity.y < -10.0:
			return
		state.busy = true
		var tw := body.create_tween()
		for i in 5:   # warning shake
			tw.tween_property(spr, "position:x", -117.0 + (6.0 if i % 2 == 0 else -6.0), CRUMBLE_DELAY / 5.0)
		tw.tween_callback(func():
			cs.set_deferred("disabled", true)
			Game.play_sfx("stomp", 0.1, -6.0))
		tw.tween_property(spr, "position:y", 260.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.parallel().tween_property(spr, "modulate:a", 0.0, 0.45)
		tw.tween_interval(CRUMBLE_BACK)
		tw.tween_callback(func():
			spr.position = Vector2(-117, -18)
			cs.set_deferred("disabled", false)
			state.busy = false)
		tw.tween_property(spr, "modulate:a", 1.0, 0.3))


## v0.12: one cartoon pigeon (grey-blue body, white wing, pink-orange beak) drawn with polygons.
func _make_pigeon(scale_k: float) -> Node2D:
	var p := Node2D.new()
	var body := Polygon2D.new()
	var pts := PackedVector2Array()
	for k in 16:
		var a := k * TAU / 16.0
		pts.append(Vector2(cos(a) * 22.0, sin(a) * 13.0))
	body.polygon = pts
	body.color = Color(0.62, 0.66, 0.75)
	p.add_child(body)
	var head := Polygon2D.new()
	var hp := PackedVector2Array()
	for k in 12:
		var a := k * TAU / 12.0
		hp.append(Vector2(20.0 + cos(a) * 9.0, -9.0 + sin(a) * 9.0))
	head.polygon = hp
	head.color = Color(0.45, 0.55, 0.62)
	p.add_child(head)
	var beak := Polygon2D.new()
	beak.polygon = PackedVector2Array([Vector2(28, -11), Vector2(36, -8), Vector2(28, -6)])
	beak.color = Color(0.95, 0.6, 0.45)
	p.add_child(beak)
	var eye := Polygon2D.new()
	eye.polygon = PackedVector2Array([Vector2(22, -12), Vector2(25, -12), Vector2(25, -9), Vector2(22, -9)])
	eye.color = Color(0.1, 0.1, 0.1)
	p.add_child(eye)
	var tail := Polygon2D.new()
	tail.polygon = PackedVector2Array([Vector2(-18, -3), Vector2(-34, -8), Vector2(-34, 6), Vector2(-18, 4)])
	tail.color = Color(0.4, 0.44, 0.52)
	p.add_child(tail)
	var wing := Polygon2D.new()
	wing.name = "Wing"
	wing.polygon = PackedVector2Array([Vector2(-8, -2), Vector2(10, -2), Vector2(-2, -26), Vector2(-16, -20)])
	wing.color = Color(0.95, 0.96, 1.0)
	p.add_child(wing)
	p.scale = Vector2(scale_k, scale_k)
	return p


## v0.12 level 42: a pigeon flock perch that carries Naghi (see PIGEON_FLOCKS).
func _add_flock(x0: float, y0: float, x1: float, y1: float, secs: float, arc: float) -> void:
	var body := AnimatableBody2D.new()
	body.sync_to_physics = true
	body.position = Vector2(x0, y0)
	body.add_to_group("flocks")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(FLOCK_W, 20)
	cs.shape = r
	cs.position = Vector2(0, 10)
	cs.one_way_collision = true
	body.add_child(cs)
	var birds := Node2D.new()
	birds.name = "Birds"
	body.add_child(birds)
	var spots := [Vector2(-90, 22), Vector2(-30, 26), Vector2(30, 22), Vector2(90, 26), Vector2(-60, 44), Vector2(0, 46), Vector2(60, 44)]
	for i in spots.size():
		var pg := _make_pigeon(1.0 if i < 4 else 0.85)
		pg.position = spots[i]
		if i % 2 == 1:
			pg.scale.x = -pg.scale.x
		birds.add_child(pg)
		var wing: Polygon2D = pg.get_node("Wing")
		var wt := wing.create_tween().set_loops()
		wt.tween_property(wing, "scale:y", -0.6, 0.12 + 0.02 * i)
		wt.tween_property(wing, "scale:y", 1.0, 0.12 + 0.02 * i)
	_world.add_child(body)
	var f := {"body": body, "cs": cs, "birds": birds, "x0": x0, "y0": y0, "x1": x1, "y1": y1, "secs": secs, "arc": arc, "state": "rest"}
	_flocks.append(f)
	var sense := Area2D.new()
	sense.collision_layer = 0
	sense.collision_mask = 2
	var ss := CollisionShape2D.new()
	var sr := RectangleShape2D.new()
	sr.size = Vector2(FLOCK_W - 10.0, 16)
	ss.shape = sr
	ss.position = Vector2(0, -8)
	sense.add_child(ss)
	body.add_child(sense)
	sense.body_entered.connect(func(b):
		if b != player or f.state != "rest" or player.velocity.y < -10.0:
			return
		_fly_flock(f))


## v0.12: the flock data of a flock body, or {} (the bot and the smoke test read it).
func flock_of(body: Node) -> Dictionary:
	for f in _flocks:
		if f.body == body:
			return f
	return {}


func _fly_flock(f: Dictionary) -> void:
	f.state = "fly"
	flock_rides += 1
	Game.play_sfx("powerup", 0.2, -10.0)
	var body: AnimatableBody2D = f.body
	var birds: Node2D = f.birds
	var tw := body.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_method(func(t: float):
		body.position = Vector2(lerpf(f.x0, f.x1, t), lerpf(f.y0, f.y1, t) - sin(PI * t) * float(f.arc)),
		0.0, 1.0, float(f.secs)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_callback(func(): f.state = "hold")
	for i in 6:   # flapping hard: step off now
		tw.tween_property(birds, "position:y", -8.0 if i % 2 == 0 else 0.0, PIGEON_HOLD / 6.0)
	tw.tween_callback(func():
		f.state = "gone"
		f.cs.set_deferred("disabled", true)
		Game.play_sfx("stomp", 0.3, -12.0))
	tw.tween_property(birds, "position:y", -320.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(birds, "modulate:a", 0.0, 0.6)
	tw.tween_interval(PIGEON_BACK)
	tw.tween_callback(func():
		body.position = Vector2(f.x0, f.y0)
		birds.position = Vector2(0, -120))
	tw.tween_property(birds, "position:y", 0.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(birds, "modulate:a", 1.0, 0.5)
	tw.tween_callback(func():
		f.cs.set_deferred("disabled", false)
		f.state = "rest")


## v0.12 level 44: an old sandstone column (see COLUMNS), drawn with polygons around its base pivot.
func _add_column(x0: float, x1: float) -> void:
	var length := x1 - x0
	var h := COLUMN_THICK / 2.0
	var pivot := Node2D.new()
	pivot.position = Vector2(x0, GY + h)
	pivot.z_index = -1
	var stone := Color(0.86, 0.72, 0.52)
	var shade := Color(0.72, 0.57, 0.39)
	var shaft := Polygon2D.new()
	shaft.polygon = PackedVector2Array([Vector2(-h, 0), Vector2(h, 0), Vector2(h - 6, -length + 46), Vector2(-h + 6, -length + 46)])
	shaft.color = stone
	pivot.add_child(shaft)
	for k in 3:   # flutes
		var fx := -16.0 + 16.0 * k
		var fl := Polygon2D.new()
		fl.polygon = PackedVector2Array([Vector2(fx - 3, -8), Vector2(fx + 3, -8), Vector2(fx + 3, -length + 52), Vector2(fx - 3, -length + 52)])
		fl.color = shade
		pivot.add_child(fl)
	var base := Polygon2D.new()
	base.polygon = PackedVector2Array([Vector2(-h - 12, 0), Vector2(h + 12, 0), Vector2(h + 6, -26), Vector2(-h - 6, -26)])
	base.color = shade
	pivot.add_child(base)
	var cap := Polygon2D.new()
	cap.polygon = PackedVector2Array([Vector2(-h - 22, -length + 46), Vector2(h + 22, -length + 46), Vector2(h + 30, -length + 6), Vector2(h + 30, -length), Vector2(-h - 30, -length), Vector2(-h - 30, -length + 6)])
	cap.color = stone.darkened(0.08)
	pivot.add_child(cap)
	for sx in [-1.0, 1.0]:   # cartoon scrolls on the capital
		var sc := Polygon2D.new()
		var pts := PackedVector2Array()
		for k in 12:
			var a := k * TAU / 12.0
			pts.append(Vector2(sx * (h + 18) + cos(a) * 13.0, -length + 26 + sin(a) * 13.0))
		sc.polygon = pts
		sc.color = shade
		pivot.add_child(sc)
	var crack := Line2D.new()   # cracks low on the shaft: this one is going to fall
	crack.points = PackedVector2Array([Vector2(-h + 4, -70), Vector2(-6, -90), Vector2(4, -78), Vector2(h - 6, -104)])
	crack.width = 3.0
	crack.default_color = Color(0.4, 0.28, 0.18)
	pivot.add_child(crack)
	_world.add_child(pivot)
	var body := StaticBody2D.new()
	body.add_to_group("column_bridges")
	body.position = Vector2(x0, GY)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(length, COLUMN_THICK)
	cs.shape = r
	cs.position = Vector2(length / 2.0, h)
	cs.disabled = true
	body.add_child(cs)
	_world.add_child(body)
	_columns.append({"x0": x0, "x1": x1, "pivot": pivot, "body": body, "cs": cs, "state": "up"})


## v0.12: the column of a gap (spans it from its near bank), or {} (the bot and the smoke test read it).
func column_for(gx0: float, gx1: float) -> Dictionary:
	for c in _columns:
		if float(c.x0) <= gx0 + 1.0 and float(c.x0) > gx0 - 200.0 and float(c.x1) >= gx1:
			return c
	return {}


## v0.12: true when a fallen column lies under x.
func on_column(x: float) -> bool:
	for c in _columns:
		if c.state == "down" and x >= float(c.x0) and x <= float(c.x1):
			return true
	return false


## v0.13: a forest vine hanging from a branch (see ROPES).
func _add_rope(x: float, top_y: float, length: float) -> void:
	var branch := Polygon2D.new()   # a mossy branch the vine hangs from
	branch.polygon = PackedVector2Array([Vector2(x - 150, top_y - 22), Vector2(x + 90, top_y - 14), Vector2(x + 110, top_y + 2), Vector2(x - 150, top_y - 2)])
	branch.color = Color(0.36, 0.24, 0.14)
	branch.z_index = 1
	_world.add_child(branch)
	for k in 3:
		var lf := Polygon2D.new()
		var lx := x - 120.0 + 80.0 * k
		lf.polygon = PackedVector2Array([Vector2(lx - 30, top_y - 16), Vector2(lx, top_y - 46), Vector2(lx + 32, top_y - 18), Vector2(lx, top_y - 6)])
		lf.color = Color(0.2, 0.55, 0.22) if k % 2 == 0 else Color(0.28, 0.65, 0.25)
		lf.z_index = 1
		_world.add_child(lf)
	var line := Line2D.new()
	line.width = 7.0
	line.default_color = Color(0.3, 0.5, 0.18)
	line.z_index = 1
	_world.add_child(line)
	var leaf := Polygon2D.new()   # a leafy tuft at the vine's end
	leaf.polygon = PackedVector2Array([Vector2(-16, 0), Vector2(0, -10), Vector2(16, 0), Vector2(0, 22)])
	leaf.color = Color(0.25, 0.62, 0.22)
	leaf.z_index = 1
	_world.add_child(leaf)
	var rp := {"pivot": Vector2(x, top_y), "length": length, "line": line, "leaf": leaf, "phase": x * 0.01}
	_ropes.append(rp)
	_draw_rope(rp, 0.0)


## v0.13: the vine whose line passes within ROPE_GRAB of `hand`, or {}.
func rope_near(hand: Vector2) -> Dictionary:
	for rp in _ropes:
		var piv: Vector2 = rp.pivot
		var d := hand - piv
		if d.y < 60.0 or d.y > float(rp.length) + 10.0:
			continue
		if absf(d.x) < ROPE_GRAB:
			return rp
	return {}


## v0.13: the vine nearest after x (its pivot x), or {}.
func rope_after(x: float) -> Dictionary:
	var best := {}
	for rp in _ropes:
		if rp.pivot.x > x and (best.is_empty() or rp.pivot.x < best.pivot.x):
			best = rp
	return best


func _draw_rope(rp: Dictionary, th: float) -> void:
	var piv: Vector2 = rp.pivot
	var end := piv + Vector2(sin(th), cos(th)) * float(rp.length)
	var mid := (piv + end) / 2.0 + Vector2(cos(th), -sin(th)) * 10.0
	var line: Line2D = rp.line
	line.points = PackedVector2Array([piv, mid, end])
	var leaf: Polygon2D = rp.leaf
	leaf.position = end
	leaf.rotation = -th


func _tick_ropes() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for rp in _ropes:
		if player and player.rope == rp:
			var hand: Vector2 = player.global_position + Vector2(0, -player.ROPE_HAND)
			var piv: Vector2 = rp.pivot
			var th := atan2(hand.x - piv.x, hand.y - piv.y)
			_draw_rope(rp, th)
		else:
			_draw_rope(rp, 0.05 * sin(t * 1.3 + float(rp.phase)))


## v0.12 level 46: a garden swing over a wide gap (see SWINGS).
func _add_swing(a: float, b: float, period: float, phase: float) -> void:
	var cx := (a + b) / 2.0
	var py := GY - SWING_LOW - SWING_L
	var reach := (b - a) / 2.0 - 20.0   # the seat centre at either end, 20 px past the bank edge
	var amp := asin(clampf(reach / SWING_L, 0.0, 0.98))
	var wood := Color(0.55, 0.33, 0.17)
	var frame := Node2D.new()   # scenery only: a wooden frame with a tiled-looking top beam
	frame.z_index = -1
	for sx in [-1.0, 1.0]:
		var leg := Polygon2D.new()
		leg.polygon = PackedVector2Array([Vector2(cx + sx * 40.0 - 9.0, py - 10.0), Vector2(cx + sx * 40.0 + 9.0, py - 10.0), Vector2(cx + sx * 150.0 + 9.0, GY + 300.0), Vector2(cx + sx * 150.0 - 9.0, GY + 300.0)])
		leg.color = wood.darkened(0.15)
		frame.add_child(leg)
	var beam := Polygon2D.new()
	beam.polygon = PackedVector2Array([Vector2(cx - 90, py - 26), Vector2(cx + 90, py - 26), Vector2(cx + 90, py + 4), Vector2(cx - 90, py + 4)])
	beam.color = wood
	frame.add_child(beam)
	for k in 5:   # little turquoise tiles along the beam
		var tl := Polygon2D.new()
		var tx := cx - 72.0 + 36.0 * k
		tl.polygon = PackedVector2Array([Vector2(tx - 9, py - 20), Vector2(tx + 9, py - 20), Vector2(tx + 9, py - 4), Vector2(tx - 9, py - 4)])
		tl.color = Color(0.2, 0.65, 0.7) if k % 2 == 0 else Color(0.95, 0.8, 0.35)
		frame.add_child(tl)
	_world.add_child(frame)
	var ropes := Line2D.new()
	ropes.width = 4.0
	ropes.default_color = Color(0.85, 0.75, 0.55)
	ropes.z_index = 1
	_world.add_child(ropes)
	var body := AnimatableBody2D.new()
	body.sync_to_physics = true
	body.add_to_group("swings")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(SWING_SEAT_W, 20)
	cs.shape = r
	cs.position = Vector2(0, 10)
	cs.one_way_collision = true
	body.add_child(cs)
	var hw := SWING_SEAT_W / 2.0
	var seat := Polygon2D.new()
	seat.polygon = PackedVector2Array([Vector2(-hw, 0), Vector2(hw, 0), Vector2(hw - 8, 22), Vector2(-hw + 8, 22)])
	seat.color = wood
	body.add_child(seat)
	var rug := Polygon2D.new()   # a small red rug on the seat
	rug.polygon = PackedVector2Array([Vector2(-hw + 16, -4), Vector2(hw - 16, -4), Vector2(hw - 16, 6), Vector2(-hw + 16, 6)])
	rug.color = Color(0.75, 0.15, 0.18)
	body.add_child(rug)
	var sw := {"a": a, "b": b, "cx": cx, "py": py, "amp": amp, "period": period, "phase": phase, "body": body, "ropes": ropes}
	body.position = swing_seat(sw)
	_world.add_child(body)
	_swings.append(sw)
	_place_swing(sw)


## v0.12: the swing angle (0 = hanging straight down, - = toward the near bank) `ahead` s from now.
func swing_angle(sw: Dictionary, ahead := 0.0) -> float:
	return float(sw.amp) * sin(TAU * (swing_clock + ahead) / float(sw.period) + float(sw.phase))


## v0.12: the seat top centre `ahead` s from now.
func swing_seat(sw: Dictionary, ahead := 0.0) -> Vector2:
	var th := swing_angle(sw, ahead)
	return Vector2(float(sw.cx) + SWING_L * sin(th), float(sw.py) + SWING_L * cos(th))


## v0.12: seconds until the seat next reaches its near (left) end.
func swing_to_near(sw: Dictionary) -> float:
	var w := TAU / float(sw.period)
	var ph := fposmod(w * swing_clock + float(sw.phase), TAU)
	return fposmod(1.5 * PI - ph, TAU) / w


## v0.12: the swing over a gap, or {}.
func swing_for(gx0: float, gx1: float) -> Dictionary:
	for sw in _swings:
		if absf(float(sw.a) - gx0) < 2.0 and absf(float(sw.b) - gx1) < 2.0:
			return sw
	return {}


func _place_swing(sw: Dictionary) -> void:
	var p := swing_seat(sw)
	var body: AnimatableBody2D = sw.body
	body.position = p
	var hw := SWING_SEAT_W / 2.0 - 10.0
	var piv := Vector2(float(sw.cx), float(sw.py))
	var ropes: Line2D = sw.ropes
	ropes.points = PackedVector2Array([p + Vector2(-hw, 0), piv + Vector2(-12, 0), piv + Vector2(12, 0), p + Vector2(hw, 0)])


func _tick_swings(delta: float) -> void:
	swing_clock += delta
	for sw in _swings:
		_place_swing(sw)


func _tick_columns() -> void:
	var x := player.global_position.x
	for c in _columns:
		if c.state == "up" and x >= float(c.x0) - COLUMN_NEAR and x <= float(c.x0) + 40.0:
			topple_column(c)


func topple_column(c: Dictionary) -> void:
	if c.state != "up":
		return
	c.state = "wobble"
	var pv: Node2D = c.pivot
	var tw := pv.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for i in 4:   # creak and wobble
		tw.tween_property(pv, "rotation", 0.05 if i % 2 == 0 else -0.02, COLUMN_WOBBLE / 4.0)
	tw.tween_callback(func():
		c.state = "fall"
		Game.play_sfx("hurt", 0.2, -14.0))
	tw.tween_property(pv, "rotation", PI / 2.0, COLUMN_FALL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		c.state = "down"
		c.cs.set_deferred("disabled", false)
		column_falls += 1
		Game.play_sfx("stomp", 0.0, -2.0)
		shake(10.0))
	tw.tween_property(pv, "rotation", PI / 2.0 - 0.03, 0.08)
	tw.tween_property(pv, "rotation", PI / 2.0, 0.1)


func _add_pillar(cx: float, with_sheep: bool) -> void:
	var tex: Texture2D = load("res://assets/sprites/pillar.png")
	var top := GY - tex.get_height() + 16 + 20
	var body := StaticBody2D.new()
	body.position = Vector2(cx, top)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(140, GY - top + 20)
	cs.shape = r
	cs.position = Vector2(0, r.size.y / 2.0)
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.centered = false
	spr.position = Vector2(-85, -16)
	body.add_child(spr)
	_world.add_child(body)
	if with_sheep:
		_add_sheep(Vector2(cx, top))


func _add_sheep(feet: Vector2) -> void:
	var sheep := StaticBody2D.new()
	sheep.position = feet
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(110, 70)
	cs.shape = r
	cs.position = Vector2(0, -35)
	sheep.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/sheep.png")
	spr.offset = Vector2(0, -spr.texture.get_height() / 2.0 + 6)
	sheep.add_child(spr)
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var acs := CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(100, 20)
	acs.shape = ar
	acs.position = Vector2(0, -78)
	area.add_child(acs)
	sheep.add_child(area)
	_world.add_child(sheep)
	area.body_entered.connect(func(b):
		if b == player and player.velocity.y >= 0.0:
			player.super_bounce()
			Game.play_sfx("jump", 0.0, 0.0)
			spr.scale = Vector2(1.25, 0.75)
			var tw := spr.create_tween()
			tw.tween_property(spr, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			spawn_puff(feet + Vector2(0, -70), 1.2))


## Shop awning: a striped canvas roof; landing on it from above launches Naghi high.
func _add_awning(cx: float, top: float) -> void:
	const W := 210.0
	var body := StaticBody2D.new()
	body.position = Vector2(cx, top)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(W, 18)
	cs.shape = r
	cs.position = Vector2(0, 9)
	cs.one_way_collision = true
	body.add_child(cs)
	var vis := Node2D.new()
	body.add_child(vis)
	# poles down to the ground so it reads as a stall
	for sx in [-W / 2 + 14, W / 2 - 14]:
		var pole := Line2D.new()
		pole.points = PackedVector2Array([Vector2(sx, 10), Vector2(sx, GY - top)])
		pole.width = 9
		pole.default_color = Color(0.42, 0.26, 0.13)
		body.add_child(pole)
		body.move_child(pole, 0)
	var n := 7
	var sw := W / n
	for i in n:
		var stripe := Polygon2D.new()
		var x0 := -W / 2 + i * sw
		stripe.polygon = PackedVector2Array([Vector2(x0 + 6, -14), Vector2(x0 + sw + 6, -14),
			Vector2(x0 + sw, 16), Vector2(x0 + sw * 0.5, 26), Vector2(x0, 16)])
		stripe.color = Color(0.86, 0.2, 0.17) if i % 2 == 0 else Color(0.98, 0.93, 0.8)
		vis.add_child(stripe)
	var edge := Line2D.new()
	edge.points = PackedVector2Array([Vector2(-W / 2 + 6, -14), Vector2(W / 2 + 6, -14)])
	edge.width = 6
	edge.default_color = Color(0.45, 0.12, 0.08)
	vis.add_child(edge)
	_world.add_child(body)
	var area := Area2D.new()
	area.collision_layer = 0
	area.collision_mask = 2
	var acs := CollisionShape2D.new()
	var ar := RectangleShape2D.new()
	ar.size = Vector2(W - 20, 16)
	acs.shape = ar
	acs.position = Vector2(0, -10)
	area.add_child(acs)
	body.add_child(area)
	area.body_entered.connect(func(b):
		if b == player and player.velocity.y >= 0.0:
			player.spring_bounce(1.28)
			Game.play_sfx("jump", 0.1, 0.0)
			vis.scale = Vector2(1.12, 0.6)
			var tw := vis.create_tween()
			tw.tween_property(vis, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT))
	body.add_to_group("awnings")


## Hand cart: a wooden cart that rolls back and forth; Naghi rides on it (AnimatableBody2D).
func _add_cart(x_from: float, x_to: float, top: float, secs: float) -> void:
	var cart := AnimatableBody2D.new()
	cart.sync_to_physics = true
	cart.position = Vector2(x_from, top)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(190, 20)
	cs.shape = r
	cs.position = Vector2(0, 10)
	cs.one_way_collision = true
	cart.add_child(cs)
	var bed := Sprite2D.new()
	bed.texture = load("res://assets/sprites/crate.png")
	bed.scale = Vector2(2.0, 0.55)
	bed.position = Vector2(0, 26)
	cart.add_child(bed)
	for wx in [-62, 62]:
		var wheel := Polygon2D.new()
		var pts := PackedVector2Array()
		for k in 14:
			pts.append(Vector2(cos(k * TAU / 14), sin(k * TAU / 14)) * 22)
		wheel.polygon = pts
		wheel.color = Color(0.3, 0.18, 0.09)
		wheel.position = Vector2(wx, 62)
		var hub := Polygon2D.new()
		hub.polygon = PackedVector2Array([Vector2(-6, -6), Vector2(6, -6), Vector2(6, 6), Vector2(-6, 6)])
		hub.color = Color(0.75, 0.6, 0.3)
		wheel.add_child(hub)
		cart.add_child(wheel)
	_world.add_child(cart)
	cart.add_to_group("carts")
	var tw := cart.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(cart, "position:x", x_to, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.5)
	tw.tween_property(cart, "position:x", x_from, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.5)


func _add_solid(center: Vector2, size: Vector2) -> void:
	var body := StaticBody2D.new()
	body.position = center
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	cs.shape = r
	body.add_child(cs)
	_world.add_child(body)


func _add_block(tex_path: String, center: Vector2, size: Vector2, solid := true) -> void:
	if not solid:
		var s := Sprite2D.new()
		s.texture = load(tex_path)
		s.position = center
		_world.add_child(s)
		return
	var body := StaticBody2D.new()
	body.position = center
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = size
	cs.shape = r
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load(tex_path)
	body.add_child(spr)
	_world.add_child(body)


func _add_walls() -> void:
	for x in [-20.0, LEVEL_END + 20.0]:
		var body := StaticBody2D.new()
		var cs := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(40, 2000)
		cs.shape = r
		cs.position = Vector2(x, 0)
		body.add_child(cs)
		_world.add_child(body)


func _build_decor() -> void:
	for h in HOUSES:
		var s := Sprite2D.new()
		s.texture = load("res://assets/sprites/house%d.png" % h[1])
		s.position = Vector2(h[0], GY + 8 - s.texture.get_height() / 2.0)
		s.modulate = Color(0.93, 0.93, 0.93)
		_world.add_child(s)
	for bx in BUSHES:
		var s := Sprite2D.new()
		s.texture = load("res://assets/sprites/bush.png")
		s.position = Vector2(bx, GY + 6 - s.texture.get_height() / 2.0)
		_world.add_child(s)


# ------------------------------------------------------------------ coins

func _build_coins() -> void:
	var pts: Array[Vector2] = []
	# tutorial line
	for i in 5:
		pts.append(Vector2(420 + i * 70, GY - 60))
	# over crate stairs
	for i in 4:
		pts.append(Vector2(1110 + i * 70, GY - 290 - (20 if i in [1, 2] else 0)))
	# floating platform
	for i in 3:
		pts.append(Vector2(1650 + i * 70, 360))
	_arc(pts, 2055, GY - 140, 3, 90.0)       # pit 1
	# sheep bounce reward (high)
	for i in 6:
		pts.append(Vector2(2420 + i * 70, 150))
	for i in 3:
		pts.append(Vector2(3040 + i * 70 - 30, 300))   # above bricks
	_arc(pts, 3675, 330, 3, 70.0)            # pit 2
	for i in 3:
		pts.append(Vector2(3960 + i * 60, 390))
	for i in 5:
		pts.append(Vector2(4500 + i * 80, GY - 60))
	_arc(pts, 5405, GY - 150, 3, 90.0)       # pit 3
	for i in 4:
		pts.append(Vector2(6250 + i * 70, GY - 60))
	for i in 3:
		pts.append(Vector2(6750 + i * 70, 300))   # on pillar
	for i in 5:
		pts.append(Vector2(7000 + i * 75, 140))   # sheep bounce 2
	_arc(pts, 7525, 400, 3, 70.0)            # pit 4
	for i in 3:
		pts.append(Vector2(8110 + i * 110, 300 - i * 40))   # brick pyramid
	for i in 3:
		pts.append(Vector2(9160 + i * 60, 370))
	for i in 3:
		pts.append(Vector2(9420 + i * 60, 260))
	_arc(pts, 9805, GY - 170, 4, 80.0)       # pit 5
	for i in 6:
		pts.append(Vector2(10500 + i * 70, 270 - (40 if i < 3 else 0)))
	for i in 4:
		pts.append(Vector2(10950 + i * 70, GY - 60))
	for p in pts:
		_add_coin(p)
	total_coins = pts.size()


func _arc(pts: Array[Vector2], cx: float, top: float, n: int, step: float) -> void:
	for i in n:
		var t := (i - (n - 1) / 2.0)
		pts.append(Vector2(cx + t * step, top + t * t * 18.0))


func _add_coin(pos: Vector2, bonus := false) -> void:
	if _capturing:   # tools/dump_levels.gd reads a level's own coin layout
		_captured.append(pos)
		return
	var a := Area2D.new()
	a.position = pos
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 30
	cs.shape = c
	a.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/coin.png")
	a.add_child(spr)
	_world.add_child(a)
	spr.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF  # animated per frame
	_coin_sprs.append(spr)
	a.body_entered.connect(func(b):
		if b != player or a.get_meta("taken", false):
			return
		a.set_meta("taken", true)
		if bonus:   # cellar coins: separate bonus, never part of total / the 75% star
			bonus_coins += 1
			hud.set_bonus(bonus_coins)
		else:
			coins += 1
			hud.set_coins(coins)
		_coin_chime()
		Effects.burst(_fx, a.position, Color(1.0, 0.86, 0.3), 12, 220.0, 0.45, 0.7, 200.0)
		_coin_popup(a.position)
		var ci := _coin_sprs.find(spr)
		if ci >= 0:
			_coin_sprs[ci] = null  # keep indices aligned with _coin_x
		spr.scale.x = 1.0
		var t2 := a.create_tween()
		t2.tween_property(spr, "position:y", -60.0, 0.25).set_ease(Tween.EASE_OUT)
		t2.parallel().tween_property(spr, "modulate:a", 0.0, 0.25)
		t2.tween_callback(a.queue_free))


## v0.13.1 juice: a little gold «+۱» floats up from a taken coin, with a white sparkle (looks only)
var _coin_ls: LabelSettings
func _coin_popup(pos: Vector2) -> void:
	if _fx == null:
		return
	if _coin_ls == null:
		_coin_ls = LabelSettings.new()
		_coin_ls.font_size = 34
		_coin_ls.font_color = Color(1.0, 0.88, 0.35)
		_coin_ls.outline_size = 8
		_coin_ls.outline_color = Color(0.35, 0.18, 0.02)
	var l := Label.new()
	l.text = "+" + Game.fa(1)
	l.label_settings = _coin_ls
	l.position = pos + Vector2(-16, -70)
	_fx.add_child(l)
	var sp := Sprite2D.new()
	sp.texture = Effects.glow_texture(Color(1, 1, 0.9), 64)
	sp.position = pos
	sp.scale = Vector2(0.2, 0.2)
	var mt := CanvasItemMaterial.new()
	mt.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	sp.material = mt
	_fx.add_child(sp)
	var t := l.create_tween()
	t.tween_property(l, "position:y", l.position.y - 55.0, 0.6).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.6).set_delay(0.25)
	t.tween_callback(l.queue_free)
	var t2 := sp.create_tween()
	t2.tween_property(sp, "scale", Vector2(1.6, 1.6), 0.22).set_ease(Tween.EASE_OUT)
	t2.parallel().tween_property(sp, "modulate:a", 0.0, 0.25)
	t2.tween_callback(sp.queue_free)


# ------------------------------------------------------------------ bonus bricks / secrets / mud

func _physics_process(_delta: float) -> void:
	if player == null:
		return
	if _combo > 0 and player.is_on_floor():
		_combo = 0
	if not _flares.is_empty() or not _chasers.is_empty():
		_tick_v07(_delta)
	if not _stoplights.is_empty():
		_tick_stoplights(_delta)
	for ro in _rollers:
		var res: String = ro.tick(_delta, player.global_position, player.velocity.y > 0.0)
		if res == "bonk" and not finished:
			roller_bonks += 1
			player.bounce()
			Game.play_sfx("stomp")
			spawn_puff(ro.position + Vector2(0, -ro.r), 0.8)
		elif res == "hit" and player.invuln <= 0.0 and not player.is_invincible() and not finished:
			roller_hits += 1
			player.take_hit(ro.position.x)
	for ga in _gadgets:
		var gr: String = ga.tick(_delta, player.global_position, player.velocity.y, player.is_on_floor())
		if ga.push != 0.0 and not finished:
			player.position.x += ga.push * _delta
		if (gr == "launch" or gr == "whirl") and not finished:
			gadget_launches += 1
			player.spring_bounce(1.4 if gr == "launch" else 1.15)
			Game.play_sfx("stomp")
			if gr == "whirl":
				spawn_puff(player.global_position, 0.8)
		elif gr == "bonk" and not finished:
			gadget_launches += 1
			player.bounce()
			Game.play_sfx("stomp")
		elif gr == "teleport" and not finished:
			spawn_puff(player.global_position + Vector2(0, -60), 1.0)
			player.global_position.x = ga.x1 + 90.0
			player.velocity.x = maxf(player.velocity.x, 0.0)
			spawn_puff(player.global_position + Vector2(0, -60), 1.0)
			Game.play_sfx("stomp")
		elif gr == "shatter":
			var sp: Vector2 = ga.shatter_pos()
			if sp != Vector2.INF:
				spawn_puff(sp, 0.7)
		elif gr == "hit" and player.invuln <= 0.0 and not player.is_invincible() and not finished:
			gadget_hits += 1
			player.take_hit(player.global_position.x + 10.0)
	if not _quakes.is_empty():
		_tick_quakes(_delta)
	if not _wheels.is_empty():
		_tick_wheels(_delta)
	if not _columns.is_empty():
		_tick_columns()
	if not _swings.is_empty():
		_tick_swings(_delta)
	if not _ropes.is_empty():
		_tick_ropes()
	for hi in HINTS.size():
		if not _hints_done.has(hi) and player.global_position.x >= float(HINTS[hi][0]):
			_hints_done[hi] = true
			hud.show_toast(str(HINTS[hi][1]), Color(1.0, 0.85, 0.4))
	if timed_active >= 0:
		_tick_timed(_delta)
	_tick_v03()
	_tick_balloons(_delta)
	if not _geysers.is_empty():
		_tick_geysers()
	if not _chandeliers.is_empty():
		_tick_chandeliers()
	if not SEA.is_empty():
		_tick_sea(_delta)
	if not _meteors.is_empty() or not _aliens.is_empty():
		_tick_space(_delta)
	if not _asteroids.is_empty() or not _beams.is_empty():
		_tick_gravity_toys()
	if not _mirages.is_empty():
		_tick_mirages(_delta)
	if THIRST:
		_tick_thirst(_delta)
	if not QUICKSAND.is_empty() or not FOG.is_empty() or _glow_layer != null:
		_tick_desert(_delta)
	if ammo > 0 and player.controls_enabled and Input.is_action_just_pressed("shoot"):
		fire_blaster()
	if MUD.is_empty():
		return
	var mul := 1.0
	if player.is_on_floor():
		var x := player.global_position.x
		for m in MUD:
			if x >= m[0] and x <= m[1]:
				mul = 0.55
				break
	player.speed_mul = mul


func _bump_area(cx: float, bottom: float) -> Area2D:
	var a := Area2D.new()
	a.position = Vector2(cx, bottom + 9)
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(84, 16)
	cs.shape = r
	a.add_child(cs)
	_world.add_child(a)
	return a


func _pop_coin(pos: Vector2, bonus := false) -> void:
	if bonus:
		bonus_coins += 1
		hud.set_bonus(bonus_coins)
	else:
		coins = mini(coins + 1, total_coins)
		hud.set_coins(coins)
	_coin_chime()
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/coin.png")
	spr.position = pos
	_fx.add_child(spr)
	var tw := spr.create_tween()
	tw.tween_property(spr, "position:y", pos.y - 110.0, 0.28).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(spr, "scale:x", 0.3, 0.28)
	tw.tween_property(spr, "modulate:a", 0.0, 0.15)
	tw.tween_callback(spr.queue_free)


func _add_coin_brick(cx: float, top: float, n: int) -> void:
	total_coins += n
	var body := StaticBody2D.new()
	body.position = Vector2(cx, top + 40.5)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(110, 81)
	cs.shape = r
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/bricks.png")
	spr.modulate = Color(1.25, 1.05, 0.6)  # golden tint = "hit me"
	body.add_child(spr)
	_world.add_child(body)
	var a := _bump_area(cx, top + 81.0)
	var left := [n]
	a.body_entered.connect(func(b):
		if b != player or left[0] <= 0 or player.velocity.y > 60.0:
			return
		left[0] -= 1
		_pop_coin(Vector2(cx, top - 30))
		var tw := spr.create_tween()
		tw.tween_property(spr, "position:y", -14.0, 0.06)
		tw.tween_property(spr, "position:y", 0.0, 0.1)
		if left[0] <= 0:
			spr.modulate = Color(0.62, 0.55, 0.5))


func _add_secret(cx: float, top: float, n: int) -> void:
	total_coins += n
	var hint := Sprite2D.new()  # a faint shimmer: curious players will jump into it
	hint.texture = Effects.glow_texture(Color(1.0, 0.95, 0.6))
	hint.position = Vector2(cx, top + 40)
	hint.modulate.a = 0.28
	hint.scale = Vector2(1.4, 1.4)
	_world.add_child(hint)
	var a := _bump_area(cx, top + 81.0)
	a.body_entered.connect(func(b):
		if b != player or a.has_meta("open"):
			return
		a.set_meta("open", true)
		hint.queue_free()
		# adding a physics body inside a physics callback must be deferred
		_add_block.call_deferred("res://assets/sprites/bricks.png", Vector2(cx, top + 40.5), Vector2(110, 81))
		for i in n:
			get_tree().create_timer(0.07 * i, false).timeout.connect(func(): _pop_coin(Vector2(cx + randf_range(-30, 30), top - 20)))
		hud.show_toast("گنج پنهان! +%s سکه" % Game.fa(n), Color(1.0, 0.9, 0.4))
		Effects.burst(_fx, Vector2(cx, top + 40), Color(1.0, 0.88, 0.35), 22, 300.0, 0.6, 1.0, 200.0)
		shake(5.0))


func _add_mud(x0: float, x1: float) -> void:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array()
	var steps := int((x1 - x0) / 40.0)
	for i in steps + 1:  # wobbly top edge
		var x := x0 + (x1 - x0) * i / steps
		pts.append(Vector2(x, GY - 6 - sin(i * 1.7) * 3.0 - (0.0 if i == 0 or i == steps else 4.0)))
	pts.append(Vector2(x1 + 10, GY + 16))
	pts.append(Vector2(x0 - 10, GY + 16))
	poly.polygon = pts
	poly.color = Color(0.36, 0.25, 0.15)
	poly.z_index = 2
	_world.add_child(poly)
	var shine := Polygon2D.new()  # wet highlight
	shine.polygon = PackedVector2Array([Vector2(x0 + 30, GY - 6), Vector2(x1 - 30, GY - 8), Vector2(x1 - 60, GY - 2), Vector2(x0 + 60, GY - 1)])
	shine.color = Color(0.62, 0.72, 0.78, 0.45)
	shine.z_index = 2
	_world.add_child(shine)


# ------------------------------------------------------------------ pickups / goal

func _add_tea(pos: Vector2) -> void:
	var a := Area2D.new()
	a.position = pos
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 40
	cs.shape = c
	a.add_child(cs)
	var glow := Sprite2D.new()
	glow.texture = Effects.glow_texture(Color(1.0, 0.75, 0.3))
	glow.scale = Vector2(2.6, 2.6)
	a.add_child(glow)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/tea.png")
	a.add_child(spr)
	_world.add_child(a)
	var tw := a.create_tween().set_loops()
	tw.tween_property(glow, "scale", Vector2(3.2, 3.2), 0.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(spr, "position:y", -8.0, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(glow, "scale", Vector2(2.4, 2.4), 0.6).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(spr, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	a.body_entered.connect(func(b):
		if b != player:
			return
		player.power_up()
		hud.show_toast("من نوکرتم! چای قندپهلو، قدرت دوبرابر", Color(1.0, 0.8, 0.35))
		Effects.burst(_fx, a.position, Color(1.0, 0.7, 0.3), 26, 320.0, 0.7, 1.2, 100.0)
		a.queue_free())


func _add_checkpoint(cx: float) -> void:
	var a := Area2D.new()
	a.position = Vector2(cx, GY)
	a.collision_layer = 0
	a.collision_mask = 2
	a.add_to_group("checkpoints")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(80, 300)
	cs.shape = r
	cs.position = Vector2(0, -150)
	a.add_child(cs)
	var flag := Sprite2D.new()
	flag.texture = load("res://assets/sprites/checkpoint.png")
	flag.offset = Vector2(0, -flag.texture.get_height() / 2.0 + 6)
	flag.modulate = Color(0.75, 0.75, 0.75)
	a.add_child(flag)
	if _checkpoint_flag == null:
		_checkpoint_flag = flag
	_world.add_child(a)
	a.body_entered.connect(func(b):
		if b != player or a.has_meta("done"):
			return
		a.set_meta("done", true)
		_checkpoint_done = true
		if cx > player.spawn_point.x:
			player.spawn_point = Vector2(cx, GY - 10)
		Game.play_sfx("checkpoint")
		hud.show_toast("فدایی داری! ایست بازرسی ذخیره شد", Color(0.7, 1.0, 0.6))
		flag.modulate = Color.WHITE
		flag.scale = Vector2(1.2, 0.8)
		var tw := flag.create_tween()
		tw.tween_property(flag, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		Effects.burst(_fx, a.position + Vector2(0, -150), Color(0.6, 1.0, 0.5), 20, 260.0, 0.6, 1.0, 200.0))


func _add_goal() -> void:
	# goal: Arastoo's old camper bus (from the series), door side facing the hero
	var camper := Sprite2D.new()
	camper.texture = load(GOAL_SPRITE)
	camper.position = Vector2(GOAL_X, GY + 10 - camper.texture.get_height() / 2.0)
	_world.add_child(camper)
	var a := Area2D.new()
	a.position = Vector2(GOAL_X - 150, GY)
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(60, 400)
	cs.shape = r
	cs.position = Vector2(0, -200)
	a.add_child(cs)
	_world.add_child(a)
	a.body_entered.connect(func(b):
		if b == player:
			_win())


func _win() -> void:
	if _goal_reached:
		return
	_goal_reached = true
	finished = true
	player.win()
	Game.stop_music()
	Game.play_sfx("victory")
	hud.set_controls_visible(false)
	for i in 4:
		Effects.burst(_fx, player.position + Vector2(randf_range(-200, 200), randf_range(-320, -160)),
			[Color(1, 0.85, 0.3), Color(1, 0.4, 0.3), Color(0.5, 0.9, 1.0), Color(0.6, 1, 0.5)][i], 24, 380.0, 1.0, 1.1, 500.0)
	_world_end_party()
	# v0.13 stars: finish / every coin / under the par time (from the level's length)
	var bits := Game.STAR_FINISH
	if coins >= total_coins:
		bits |= Game.STAR_COINS
	if elapsed <= par_time():
		bits |= Game.STAR_FAST
	if not hearts_lost:
		bits |= Game.BIT_NOHIT
	if not BOSS.is_empty():
		bits |= Game.BIT_BOSS
	var stars := Game._popcount(bits & 7)
	var stars_before := Game.total_stars()
	if stars == 3:  # the crowd cheers (a line others shout about Naghi in the series)
		hud.show_toast("پلنگ مازندران، معمولیِ قهرمان!", Color(1.0, 0.9, 0.4))
	Game.unlock_level(Game.next_id(Game.current_level))
	var record := Game.record_result(Game.current_level, coins, elapsed, stars, bits)
	Game.note_win()
	var news: Array = []   # v0.13: what this win opened (star milestones, achievements)
	for m in Game.milestones_between(stars_before, Game.total_stars()):
		for id in Game.Outfits.ITEMS:
			var u: Array = Game.Outfits.ITEMS[id].unlock
			if str(u[0]) == "stars" and int(u[1]) == m:
				news.append("%s ستاره: %s" % [Game.fa(m), str(Game.Outfits.ITEMS[id].name)])
	for a in Game.check_achievements():
		news.append("دستاورد «%s»" % str(Game.ACHIEVEMENTS[a].name))
	var daily := Game.daily_check(coins, total_coins, elapsed, not hearts_lost)
	Game.last_result = {"coins": coins, "total": total_coins, "bonus": bonus_coins, "time": elapsed, "stars": stars, "bits": bits, "par": par_time(), "record": record, "daily": daily, "news": news}
	# a tween bound to this level node dies with it (scene change during the 1.6 s is safe)
	var tw := create_tween()
	tw.tween_interval(1.6)
	tw.tween_callback(_show_victory_delayed)


## v0.13: the par time of the third star, from the level's length (about 230 px/s + 10 s, in 5 s steps).
## v0.15 Nowruz event: spring blossom petals drift over the screen (a layer above the world).
var nowruz_on := false   # read by the smoke test
func _nowruz_petals() -> void:
	nowruz_on = true
	var layer := CanvasLayer.new()
	layer.name = "NowruzPetals"
	layer.layer = 2
	add_child(layer)
	var p := CPUParticles2D.new()
	p.position = Vector2(640, -20)
	p.amount = 26
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(760, 10)
	p.direction = Vector2(-0.3, 1)
	p.spread = 25.0
	p.initial_velocity_min = 40.0
	p.initial_velocity_max = 80.0
	p.gravity = Vector2(-6, 18)
	p.angular_velocity_min = -90.0
	p.angular_velocity_max = 90.0
	p.scale_amount_min = 4.0
	p.scale_amount_max = 7.0
	p.color = Color(1.0, 0.78, 0.86, 0.85)
	layer.add_child(p)
	if hud:
		hud.show_toast("نوروز مبارک!", Color(0.6, 1.0, 0.6))


## v0.15: the last level of a world ends with a party: waves of fireworks over Naghi and a toast.
var world_party := false   # read by the smoke test
func _world_end_party() -> void:
	var wi := Game.world_of_id(level_id())
	if wi < 0:
		return
	var w: Dictionary = preload("res://scripts/level_select.gd").WORLDS[wi]
	if Game.PLAY_ORDER[int(w.to) - 1] != level_id():
		return
	world_party = true
	if hud:
		hud.show_toast("دنیای «%s» تمام شد! هورا!" % str(w.name), Color(1.0, 0.86, 0.35))
	shake(6.0)
	var cols := [Color(1, 0.85, 0.3), Color(1, 0.4, 0.3), Color(0.5, 0.9, 1.0), Color(0.6, 1, 0.5), Color(1, 0.55, 0.9)]
	for wave in 5:
		get_tree().create_timer(0.35 + wave * 0.45, false).timeout.connect(func():
			if not is_instance_valid(player) or _fx == null:
				return
			for k in 3:
				Effects.burst(_fx, player.position + Vector2(randf_range(-420, 420), randf_range(-420, -200)),
					cols[(wave + k) % cols.size()], 30, 420.0, 1.1, 1.2, 420.0)
			Game.play_sfx("coin", 0.0, -6.0))


func par_time() -> float:
	return ceilf((LEVEL_END / 230.0 + 10.0) / 5.0) * 5.0


var revive_used := false   # v0.13: one rewarded-ad revive per level


## Back at the last checkpoint with one heart (after the revive ad).
func revive() -> bool:
	if revive_used or not player._dead:
		return false
	revive_used = true
	finished = false
	player.revive()
	hud.close_game_over()
	hud.set_hearts(player.hearts)
	hud.set_controls_visible(true)
	Game.play_music()
	return true


func _show_victory_delayed() -> void:
	if is_instance_valid(hud) and hud.is_inside_tree():
		hud.show_victory(coins, total_coins, elapsed, Game.last_result.get("stars", 1), Game.last_result.get("record", false), bonus_coins)


# ------------------------------------------------------------------ events / juice

func _on_player_hurt(hearts_left: int) -> void:
	hearts_lost = true
	_combo = 0
	hud.set_hearts(hearts_left)
	if hearts_left > 0:
		var line := "ایشه!" if player.last_hurt == "hit" else "مگه میشه؟ مگه داریم؟"
		hud.show_toast(line, Color(1.0, 0.65, 0.5))


func _on_player_died() -> void:
	Game.note_death()
	finished = true
	Game.stop_music()
	hud.show_game_over()


func on_goose_stomped(pos: Vector2) -> void:
	shake(9.0)
	Game.buzz(40)
	_combo += 1
	if _combo >= 2:  # chain stomps without landing: x2 gives 2 bonus coins, x3 gives 3...
		for i in _combo:
			get_tree().create_timer(0.06 * i, false).timeout.connect(func(): _pop_coin(pos + Vector2(0, -60), true))
		hud.show_toast("کمبو ×%s — رو به رشدی؟" % Game.fa(_combo), Color(1.0, 0.85, 0.35))
	Effects.burst(_fx, pos + Vector2(0, -30), Color(1, 1, 1), 14, 260.0, 0.5, 1.0, 300.0)


func shake(amount: float) -> void:
	if Game.screenshot_mode:
		return
	_shake = maxf(_shake, amount)


func spawn_puff(pos: Vector2, size := 1.0) -> void:
	if _fx:
		Effects.burst(_fx, pos, Color(0.92, 0.84, 0.68), int(6 * size) + 2, 90.0 * size, 0.4, 0.8 * size, -60.0)


# ------------------------------------------------------------------ v0.2: sea, boats, waves

func _add_sea_surface(a: float, b: float) -> void:
	var line := Line2D.new()
	line.width = 7
	line.default_color = Color(0.85, 0.95, 1.0, 0.85)
	var pts := PackedVector2Array()
	var n := int((b - a) / 30.0)
	for i in n + 1:
		pts.append(Vector2(a + (b - a) * i / n, GY + 46 + sin(i * 0.9) * 5.0))
	line.points = pts
	_world.add_child(line)
	var tw := line.create_tween().set_loops()
	tw.tween_property(line, "position:y", -8.0, 1.3).set_trans(Tween.TRANS_SINE)
	tw.tween_property(line, "position:y", 4.0, 1.3).set_trans(Tween.TRANS_SINE)


## Fishing boat: like the bazaar hand cart (AnimatableBody2D on a sine tween), but the hull
## bobs a little (drawing only; the deck you stand on stays level and steady).
func _add_boat(x_from: float, x_to: float, top: float, secs: float) -> void:
	var boat := AnimatableBody2D.new()
	boat.sync_to_physics = true
	boat.position = Vector2(x_from, top)
	boat.add_to_group("boats")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(200, 20)
	cs.shape = r
	# v0.11.1: a "flush" deck (top 596, 4 px over the quay) is a one-way shape a walker on the quay
	# (feet at GY) meets from inside: stepping onto a boat still gliding in fell through it into
	# the sea (level 11 smoke on CI). The deck you stand on now sits exactly at quay height.
	var flush := GY - top if absf(GY - top) < 8.0 else 0.0
	cs.position = Vector2(0, 10 + flush)
	cs.one_way_collision = true
	boat.add_child(cs)
	var vis := Node2D.new()
	boat.add_child(vis)
	var hull := Polygon2D.new()
	hull.polygon = PackedVector2Array([Vector2(-118, 0), Vector2(118, 0), Vector2(96, 54), Vector2(-90, 54)])
	hull.color = Color(0.55, 0.3, 0.16)
	vis.add_child(hull)
	var stripe := Polygon2D.new()
	stripe.polygon = PackedVector2Array([Vector2(-114, 10), Vector2(114, 10), Vector2(110, 22), Vector2(-110, 22)])
	stripe.color = Color(0.2, 0.55, 0.75)
	vis.add_child(stripe)
	var rim := Line2D.new()
	rim.points = PackedVector2Array([Vector2(-120, 0), Vector2(120, 0)])
	rim.width = 6
	rim.default_color = Color(0.95, 0.9, 0.8)
	vis.add_child(rim)
	_world.add_child(boat)
	var bob := vis.create_tween().set_loops()
	bob.tween_property(vis, "position:y", 6.0, 0.9).set_trans(Tween.TRANS_SINE)
	bob.parallel().tween_property(vis, "rotation", 0.03, 0.9).set_trans(Tween.TRANS_SINE)
	bob.tween_property(vis, "position:y", -2.0, 0.9).set_trans(Tween.TRANS_SINE)
	bob.parallel().tween_property(vis, "rotation", -0.03, 0.9).set_trans(Tween.TRANS_SINE)
	var tw := boat.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(boat, "position:x", x_to, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.6)
	tw.tween_property(boat, "position:x", x_from, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.6)


## Surf wave: a foam crest that rolls right-to-left over wet sand, then sinks back. Hurts only
## a hero standing on the sand (jump it). The wet sand band shows where waves can come.
func _add_wave(x0: float, x1: float, period: float, phase: float) -> void:
	var wet := Polygon2D.new()
	wet.polygon = PackedVector2Array([Vector2(x0, GY - 4), Vector2(x1, GY - 4), Vector2(x1, GY + 14), Vector2(x0, GY + 14)])
	wet.color = Color(0.35, 0.55, 0.7, 0.45)
	wet.z_index = 2
	_world.add_child(wet)
	var crest := Area2D.new()
	crest.collision_layer = 0
	crest.collision_mask = 2
	crest.position = Vector2(x1, GY)
	crest.add_to_group("waves")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(70, 44)
	cs.shape = r
	cs.position = Vector2(0, -22)
	crest.add_child(cs)
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([Vector2(-60, 6), Vector2(-40, -30), Vector2(-10, -52), Vector2(22, -44),
		Vector2(14, -30), Vector2(40, -12), Vector2(70, 6)])
	body.color = Color(0.3, 0.6, 0.78, 0.92)
	crest.add_child(body)
	var foam := Line2D.new()
	foam.points = PackedVector2Array([Vector2(-44, -28), Vector2(-12, -50), Vector2(20, -44), Vector2(12, -30)])
	foam.width = 9
	foam.default_color = Color(0.97, 0.99, 1.0)
	crest.add_child(foam)
	crest.z_index = 3
	crest.visible = false
	cs.disabled = true
	_world.add_child(crest)
	var travel := (x1 - x0) / WAVE_SPEED
	crest.body_entered.connect(func(b):
		if b == player and crest.visible and player.global_position.y > GY - 40.0:
			player.take_hit(crest.global_position.x + 80.0))
	var tw := crest.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_interval(maxf(0.01, phase))
	tw.tween_callback(func():
		crest.position.x = x1
		crest.scale = Vector2(0.4, 0.4)
		crest.visible = true
		cs.disabled = false)
	tw.tween_property(crest, "scale", Vector2.ONE, 0.35)
	tw.parallel().tween_property(crest, "position:x", x1 - WAVE_SPEED * 0.35, 0.35)
	tw.tween_property(crest, "position:x", x0 + 40.0, maxf(0.1, travel - 0.35))
	tw.tween_property(crest, "scale", Vector2(1.2, 0.1), 0.3)
	tw.tween_callback(func():
		crest.visible = false
		cs.disabled = true)
	tw.tween_interval(maxf(0.2, period - travel - 0.3 - phase))


# ------------------------------------------------------------------ v0.2: tunnels, rocks, timed run

func _add_tunnel(x0: float, x1: float) -> void:
	var back := ColorRect.new()
	back.color = Color(0.1, 0.1, 0.13)
	back.position = Vector2(x0, TUNNEL_CEIL)
	back.size = Vector2(x1 - x0, GY - TUNNEL_CEIL - 20)
	_world.add_child(back)
	_world.move_child(back, 0)   # behind everything in the world, in front of the parallax
	var ceil := StaticBody2D.new()
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(x1 - x0, 400)
	cs.shape = r
	cs.position = Vector2((x0 + x1) / 2.0, TUNNEL_CEIL - 200)
	ceil.add_child(cs)
	_world.add_child(ceil)
	var slab := ColorRect.new()
	slab.color = Color(0.42, 0.41, 0.4)
	slab.position = Vector2(x0 - 20, -60)
	slab.size = Vector2(x1 - x0 + 40, TUNNEL_CEIL + 60)
	_world.add_child(slab)
	var lip := ColorRect.new()
	lip.color = Color(0.85, 0.72, 0.2)   # yellow-black road tunnel stripe
	lip.position = Vector2(x0 - 20, TUNNEL_CEIL - 14)
	lip.size = Vector2(x1 - x0 + 40, 14)
	_world.add_child(lip)
	for x in range(int(x0) + 150, int(x1), 320):
		var lamp := Sprite2D.new()
		lamp.texture = Effects.glow_texture(Color(1.0, 0.78, 0.35))
		lamp.position = Vector2(x, TUNNEL_CEIL + 30)
		lamp.scale = Vector2(3.2, 3.2)
		lamp.modulate.a = 0.7
		lamp.add_to_group("tunnel_lamps")
		_world.add_child(lamp)
		var bulb := Polygon2D.new()
		bulb.polygon = PackedVector2Array([Vector2(-12, 0), Vector2(12, 0), Vector2(8, 14), Vector2(-8, 14)])
		bulb.color = Color(1.0, 0.92, 0.6)
		bulb.position = Vector2(x, TUNNEL_CEIL + 6)
		_world.add_child(bulb)


## Rock fall on a rhythm: shadow grows on the ground (ROCK_WARN s), the rock drops fast, lies
## there as harmless rubble for a moment, fades, and the cycle repeats. Learn the beat, then go.
func _add_rock(x: float, period: float, phase: float) -> void:
	var root := Node2D.new()
	root.position = Vector2(x, 0)
	root.add_to_group("rocks")
	_world.add_child(root)
	var shadow := Sprite2D.new()
	shadow.texture = Effects.glow_texture(Color(0, 0, 0))
	shadow.position = Vector2(0, GY + 2)
	shadow.scale = Vector2(0.3, 0.12)
	shadow.modulate.a = 0.0
	root.add_child(shadow)
	var rock := Polygon2D.new()
	var pts := PackedVector2Array()
	for k in 9:
		var ang := k * TAU / 9.0
		pts.append(Vector2(cos(ang), sin(ang)) * (34.0 + (8.0 if k % 2 == 0 else -2.0)))
	rock.polygon = pts
	rock.color = Color(0.48, 0.45, 0.42)
	rock.position = Vector2(0, -80)
	root.add_child(rock)
	var shade := Polygon2D.new()
	shade.polygon = PackedVector2Array([Vector2(-20, 6), Vector2(24, 2), Vector2(18, 26), Vector2(-14, 24)])
	shade.color = Color(0.32, 0.3, 0.29)
	rock.add_child(shade)
	root.set_meta("falling", false)
	root.set_meta("drops", 0)
	var tw := root.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_interval(maxf(0.01, phase))
	tw.tween_callback(func():
		rock.position.y = -80.0
		rock.modulate.a = 1.0
		shadow.scale = Vector2(0.3, 0.12))
	tw.tween_property(shadow, "modulate:a", 0.55, ROCK_WARN)
	tw.parallel().tween_property(shadow, "scale", Vector2(1.5, 0.4), ROCK_WARN)
	tw.tween_callback(func(): root.set_meta("falling", true))
	tw.tween_method(func(y: float):
		rock.position.y = y
		if root.get_meta("falling") and player != null:
			var p := player.global_position
			if absf(p.x - x) < 52.0 and p.y > y - 30.0 and p.y - 118.0 < y + 36.0:
				player.take_hit(x)
		, -80.0, GY - 36.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		root.set_meta("falling", false)
		root.set_meta("drops", int(root.get_meta("drops")) + 1)
		spawn_puff(Vector2(x, GY - 10), 1.4)
		if player != null and absf(player.global_position.x - x) < 700.0:
			shake(4.0)
			Game.play_sfx("stomp", 0.2, -10.0))
	tw.tween_interval(0.5)
	tw.tween_property(rock, "modulate:a", 0.0, 0.3)
	tw.parallel().tween_property(shadow, "modulate:a", 0.0, 0.3)
	tw.tween_interval(maxf(0.2, period - ROCK_WARN - 0.34 - 0.8 - phase))


func _add_timed(i: int) -> void:
	var t: Array = TIMED[i]
	timed_done.append(false)
	var a := Area2D.new()
	a.position = Vector2(t[0], GY)
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(40, 600)
	cs.shape = r
	cs.position = Vector2(0, -300)
	a.add_child(cs)
	_world.add_child(a)
	# a lantern post marks the start
	var post := Line2D.new()
	post.points = PackedVector2Array([Vector2(t[0] - 40, GY), Vector2(t[0] - 40, GY - 190)])
	post.width = 8
	post.default_color = Color(0.25, 0.22, 0.2)
	_world.add_child(post)
	var lg := Sprite2D.new()
	lg.texture = Effects.glow_texture(Color(1.0, 0.8, 0.3))
	lg.position = Vector2(t[0] - 40, GY - 200)
	lg.scale = Vector2(2.4, 2.4)
	_world.add_child(lg)
	a.body_entered.connect(func(b):
		if b != player or timed_done[i] or timed_active == i:
			return
		start_timed(i))


## Starts lantern run i (public for the smoke test).
func start_timed(i: int) -> void:
	timed_active = i
	timed_left = float(TIMED[i][2])
	if _timed_label == null:
		var layer := CanvasLayer.new()
		layer.layer = 5
		add_child(layer)
		_timed_label = Game.make_label("", 54, Color(1.0, 0.88, 0.4), 12)
		Game.place(_timed_label, [0.5, 0, 0.5, 0], [-200, 90, 200, 160])
		layer.add_child(_timed_label)
	_timed_label.visible = true
	hud.show_toast("فانوس‌ها روشن شد! قبل از خاموش شدن از تونل رد شو", Color(1.0, 0.85, 0.4))


func _tick_timed(delta: float) -> void:
	var t: Array = TIMED[timed_active]
	timed_left -= delta
	var px := player.global_position.x
	if px >= t[1]:
		timed_done[timed_active] = true
		timed_active = -1
		_timed_label.visible = false
		Game.play_sfx("checkpoint")
		hud.show_toast("رسیدی! فدایی داری", Color(0.7, 1.0, 0.6))
		return
	if px < t[0] - 60.0:   # fell / respawned before the run: cancel quietly
		timed_active = -1
		_timed_label.visible = false
		return
	_timed_label.text = "⏱ " + Game.fa(int(ceil(maxf(timed_left, 0.0))))
	_timed_label.modulate = Color(1, 0.45, 0.35) if timed_left < 3.0 else Color.WHITE
	for lamp in get_tree().get_nodes_in_group("tunnel_lamps"):
		lamp.modulate.a = 0.7 if timed_left >= 3.0 else (0.25 + 0.45 * float(int(timed_left * 8.0) % 2))
	if timed_left <= 0.0:
		timed_fails += 1
		timed_active = -1
		_timed_label.visible = false
		for lamp in get_tree().get_nodes_in_group("tunnel_lamps"):
			lamp.modulate.a = 0.7
		hud.show_toast("فانوس خاموش شد! مگه میشه؟ از اول تونل", Color(1.0, 0.65, 0.5))
		player.global_position = Vector2(t[0] - 140.0, GY - 10.0)
		player.velocity = Vector2.ZERO
		player.reset_physics_interpolation()
		player.snap_camera()


# ------------------------------------------------------------------ v0.2: boss

func _add_boss(amin: float, amax: float) -> void:
	var b: Node = load(BOSS_SCRIPT).new()
	if BOSS_SKIN != "":
		b.skin = BOSS_SKIN
		b.coat = Color(1, 1, 1)
	b.position = Vector2(amax - 160.0, GY)
	b.arena_min = amin
	b.arena_max = amax
	b.player = player
	b.level = self
	_world.add_child(b)
	boss = b
	var gate := StaticBody2D.new()
	gate.position = Vector2(amax + 190.0, GY)
	gate.add_to_group("boss_gate")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(90, 900)
	cs.shape = r
	cs.position = Vector2(0, -450)
	gate.add_child(cs)
	for i in 5:
		var s := Sprite2D.new()
		s.texture = load(BOSS_GATE_TEX)
		s.position = Vector2(0, -48 - 96 * i)
		s.modulate = Color(0.85, 0.75, 0.75)
		gate.add_child(s)
	_world.add_child(gate)
	b.defeated.connect(func():
		cs.set_deferred("disabled", true)
		var tw := gate.create_tween()
		tw.tween_interval(0.8)
		tw.tween_property(gate, "position:y", GY + 600.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(gate.queue_free)
		spawn_puff(gate.position + Vector2(0, -100), 2.0))


## Coins picked up in quick succession chime a little higher each time (a rising run), capped,
## so a row of coins sounds like a scale instead of the same note repeated.
var _coin_run := 0
var _coin_last_ms := -10000

func _coin_chime() -> void:
	var now := Time.get_ticks_msec()
	_coin_run = _coin_run + 1 if now - _coin_last_ms < 450 else 0
	_coin_last_ms = now
	Game.play_sfx("coin", 0.01, -3.0, 1.0 + 0.06 * mini(_coin_run, 6))


# ------------------------------------------------------------------ v0.3: pipes, wind, oil, traffic, lifts

func _tick_v03() -> void:
	if finished:
		hud.set_down_visible(false)
		return
	# wind
	var w := 0.0
	for i in WINDS.size():
		var z: Array = WINDS[i]
		var ph := fmod(elapsed + float(z[4]), float(z[3])) / float(z[3])
		var on := ph < 0.55
		var fx: CPUParticles2D = _wind_fx[i]
		fx.emitting = on or ph > 1.0 - 0.6 / float(z[3])
		if on and player.global_position.x >= z[0] and player.global_position.x <= z[1]:
			w = float(z[2]) * clampf(ph / 0.08, 0.0, 1.0)   # quick ramp-in
	player.wind = w
	# oil
	var g := 1.0
	if player.is_on_floor():
		for o in OIL:
			if player.global_position.x >= o[0] and player.global_position.x <= o[1]:
				g = 0.12
		for ic in ICE:
			if player.global_position.x >= ic[0] and player.global_position.x <= ic[1]:
				g = ICE_GRIP
		if not SLIDES.is_empty():
			var sd := slide_at(player.global_position.x)
			if not sd.is_empty() and player.global_position.y < slide_top(sd, player.global_position.x) + 12.0:
				g = ICE_GRIP
				player.wind = SLIDE_PUSH
	player.grip = g
	# pipes
	var on_pipe := -1
	if player.is_on_floor() and player.controls_enabled:
		for k in _pipes.size():
			var pp: Dictionary = _pipes[k]
			if absf(player.global_position.x - pp.x) < 46.0 and absf(player.global_position.y - pp.top) < 10.0:
				on_pipe = k
			# v0.13 fix: on the bike the exit well also works from the floor right beside it (landing a
			# bike on its narrow top is fiddly; the owner got stuck behind it)
			elif player.bike and pp.exit and in_room == int(pp.room) and absf(player.global_position.x - pp.x) < 170.0 and player.global_position.y > GY - 40.0:
				on_pipe = k
	hud.set_down_visible(on_pipe >= 0)
	if on_pipe >= 0 and Input.is_action_pressed("move_down"):
		enter_pipe(on_pipe)


func _pipe_visual(x: float, top: float, h: float, flip := false) -> Node2D:
	if PIPE_STYLE == "well":
		return _well_visual(x, top, h, flip)
	if PIPE_STYLE == "lenj":
		return _lenj_visual(x, top, h, flip)
	if PIPE_STYLE == "hatch":
		return _hatch_visual(x, top, h, flip)
	if PIPE_STYLE == "qanat":
		return _qanat_visual(x, top, h, flip)
	# painted iron water main (teal-blue, a little rust), lip on top - an Iranian village pipe
	var n := Node2D.new()
	n.position = Vector2(x, top)
	n.z_index = 6
	var body_c := Color(0.16, 0.5, 0.56)
	var dark := Color(0.08, 0.28, 0.33)
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([Vector2(-52, 26), Vector2(52, 26), Vector2(52, h), Vector2(-52, h)])
	body.vertex_colors = PackedColorArray([body_c.lightened(0.15), dark, dark, body_c.lightened(0.15)])
	n.add_child(body)
	var lip := Polygon2D.new()
	lip.polygon = PackedVector2Array([Vector2(-66, 0), Vector2(66, 0), Vector2(66, 30), Vector2(-66, 30)])
	lip.vertex_colors = PackedColorArray([body_c.lightened(0.3), body_c.darkened(0.2), body_c.darkened(0.35), body_c.lightened(0.2)])
	n.add_child(lip)
	var hi := Line2D.new()
	hi.points = PackedVector2Array([Vector2(-40, 34), Vector2(-40, h - 6)])
	hi.width = 8
	hi.default_color = Color(1, 1, 1, 0.22)
	n.add_child(hi)
	var hole := Polygon2D.new()
	hole.polygon = PackedVector2Array([Vector2(-50, 2), Vector2(50, 2), Vector2(44, 9), Vector2(-44, 9)])
	hole.color = Color(0.03, 0.05, 0.06)
	n.add_child(hole)
	for bx in [-54, 54]:   # bolts
		var b := Polygon2D.new()
		b.polygon = PackedVector2Array([Vector2(-4, -4), Vector2(4, -4), Vector2(4, 4), Vector2(-4, 4)])
		b.color = Color(0.75, 0.75, 0.7)
		b.position = Vector2(bx * 0.9, 15)
		n.add_child(b)
	var rust := Polygon2D.new()
	rust.polygon = PackedVector2Array([Vector2(10, 50), Vector2(34, 46), Vector2(40, 70), Vector2(16, 78)])
	rust.color = Color(0.6, 0.3, 0.12, 0.55)
	n.add_child(rust)
	if flip:
		n.scale.y = -1.0
	_world.add_child(n)
	return n


## v0.11 space: a half-buried old space capsule (white hull panels, a dark heat shield band, a round
## hatch with a porthole on top and a blinking beacon); the room is its cargo bay. flip = the hatch in
## the bay's ceiling.
func _hatch_visual(x: float, top: float, h: float, flip := false) -> Node2D:
	var n := Node2D.new()
	n.position = Vector2(x, top)
	n.z_index = 6
	var hull := Polygon2D.new()   # tapered capsule body
	hull.polygon = PackedVector2Array([Vector2(-46, 22), Vector2(46, 22), Vector2(70, h), Vector2(-70, h)])
	hull.vertex_colors = PackedColorArray([Color(0.96, 0.96, 0.98), Color(0.78, 0.8, 0.85), Color(0.6, 0.62, 0.68), Color(0.9, 0.9, 0.94)])
	n.add_child(hull)
	for k in 3:   # panel seams
		var seam := Line2D.new()
		var yy := 50.0 + k * (h - 60.0) / 3.0
		var half := 46.0 + 24.0 * (yy - 22.0) / (h - 22.0)
		seam.points = PackedVector2Array([Vector2(-half, yy), Vector2(half, yy)])
		seam.width = 3.0
		seam.default_color = Color(0.45, 0.47, 0.55, 0.7)
		n.add_child(seam)
	var band := Polygon2D.new()   # scorched heat-shield band
	band.polygon = PackedVector2Array([Vector2(-64, h - 34), Vector2(64, h - 34), Vector2(70, h), Vector2(-70, h)])
	band.color = Color(0.28, 0.22, 0.2)
	n.add_child(band)
	var rim := Polygon2D.new()   # the hatch ring on top
	rim.polygon = PackedVector2Array([Vector2(-58, 0), Vector2(58, 0), Vector2(52, 26), Vector2(-52, 26)])
	rim.vertex_colors = PackedColorArray([Color(0.75, 0.78, 0.85), Color(0.55, 0.58, 0.66), Color(0.45, 0.48, 0.56), Color(0.7, 0.73, 0.8)])
	n.add_child(rim)
	var hole := Polygon2D.new()
	hole.polygon = PackedVector2Array([Vector2(-44, 3), Vector2(44, 3), Vector2(38, 10), Vector2(-38, 10)])
	hole.color = Color(0.03, 0.04, 0.08)
	n.add_child(hole)
	var port := Polygon2D.new()   # round porthole with a blue glint
	var pp := PackedVector2Array()
	for k in 16:
		pp.append(Vector2(0, 70) + Vector2.from_angle(k * TAU / 16.0) * 17.0)
	port.polygon = pp
	port.color = Color(0.25, 0.55, 0.85)
	n.add_child(port)
	var glint := Line2D.new()
	glint.points = PackedVector2Array([Vector2(-7, 63), Vector2(3, 58)])
	glint.width = 4.0
	glint.default_color = Color(1, 1, 1, 0.8)
	n.add_child(glint)
	if not flip:
		var beacon := Sprite2D.new()   # blinking beacon on a short antenna
		beacon.texture = Effects.glow_texture(Color(1.0, 0.35, 0.3))
		beacon.position = Vector2(48, -34)
		n.add_child(beacon)
		var ant := Line2D.new()
		ant.points = PackedVector2Array([Vector2(48, 2), Vector2(48, -30)])
		ant.width = 3.0
		ant.default_color = Color(0.6, 0.62, 0.7)
		n.add_child(ant)
		var tw := beacon.create_tween().set_loops()
		tw.tween_property(beacon, "modulate:a", 0.15, 0.5)
		tw.tween_property(beacon, "modulate:a", 1.0, 0.5)
	if flip:
		n.scale.y = -1.0
	_world.add_child(n)
	return n


func _add_pipe(x: float, room: int, n_coins: int) -> void:
	var h := 150.0
	var top := GY - h
	_pipe_visual(x, top, h + 30.0)
	_add_solid(Vector2(x, GY - h / 2.0), Vector2(132, h))
	_pipes.append({"x": x, "top": top, "room": room, "exit": false, "back_x": x + 180.0})
	_build_room(room, n_coins, x + 180.0)


## v0.11: a stone cistern well-head (limestone blocks, dark water hole) with a wooden windlass and a
## bucket on a rope above it. flip = the shaft mouth in the cistern ceiling (no windlass).
func _well_visual(x: float, top: float, h: float, flip := false) -> Node2D:
	var n := Node2D.new()
	n.position = Vector2(x, top)
	n.z_index = 6
	var stone := Color(0.84, 0.72, 0.52)
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([Vector2(-60, 20), Vector2(60, 20), Vector2(60, h), Vector2(-60, h)])
	body.vertex_colors = PackedColorArray([stone.lightened(0.1), stone.darkened(0.15), stone.darkened(0.35), stone.darkened(0.1)])
	n.add_child(body)
	var row := 0
	var yy := 20.0
	while yy < h - 4.0:   # staggered block joints
		var ln := Line2D.new()
		ln.points = PackedVector2Array([Vector2(-60, yy), Vector2(60, yy)])
		ln.width = 3
		ln.default_color = stone.darkened(0.4)
		n.add_child(ln)
		var jx := -30.0 if row % 2 == 0 else 0.0
		while jx < 60.0:
			var j := Line2D.new()
			j.points = PackedVector2Array([Vector2(jx, yy), Vector2(jx, minf(yy + 34.0, h))])
			j.width = 3
			j.default_color = stone.darkened(0.4)
			n.add_child(j)
			jx += 60.0
		yy += 34.0
		row += 1
	var cap := Polygon2D.new()   # rounded capstone ring
	cap.polygon = PackedVector2Array([Vector2(-68, 0), Vector2(68, 0), Vector2(68, 24), Vector2(-68, 24)])
	cap.vertex_colors = PackedColorArray([stone.lightened(0.25), stone.lightened(0.05), stone.darkened(0.2), stone.lightened(0.1)])
	n.add_child(cap)
	var hole := Polygon2D.new()
	hole.polygon = PackedVector2Array([Vector2(-50, 2), Vector2(50, 2), Vector2(44, 10), Vector2(-44, 10)])
	hole.color = Color(0.04, 0.08, 0.1)
	n.add_child(hole)
	if not flip:
		var frame := Node2D.new()   # windlass: two posts, a beam and a bucket on a rope (behind Naghi)
		frame.z_index = -5
		n.add_child(frame)
		var wood := Color(0.45, 0.28, 0.14)
		for px in [-58.0, 58.0]:
			var post := Polygon2D.new()
			post.polygon = PackedVector2Array([Vector2(px - 6, 0), Vector2(px + 6, 0), Vector2(px + 6, -230), Vector2(px - 6, -230)])
			post.color = wood
			frame.add_child(post)
		var beam := Polygon2D.new()
		beam.polygon = PackedVector2Array([Vector2(-70, -238), Vector2(70, -238), Vector2(70, -222), Vector2(-70, -222)])
		beam.color = wood.darkened(0.2)
		frame.add_child(beam)
		var rope := Line2D.new()
		rope.points = PackedVector2Array([Vector2(30, -222), Vector2(30, -150)])
		rope.width = 3
		rope.default_color = Color(0.75, 0.65, 0.45)
		frame.add_child(rope)
		var pail := Polygon2D.new()
		pail.polygon = PackedVector2Array([Vector2(16, -150), Vector2(44, -150), Vector2(40, -118), Vector2(20, -118)])
		pail.color = Color(0.55, 0.36, 0.2)
		frame.add_child(pail)
	if flip:
		n.scale.y = -1.0
	_world.add_child(n)
	return n


## v0.11: the stern of a beached wooden lenj (teak planks, a pale gunwale, a dark deck hatch with a
## lifted lid) and a stubby mast with a furled sail behind. flip = the hatch in the hold's ceiling.
func _lenj_visual(x: float, top: float, h: float, flip := false) -> Node2D:
	var n := Node2D.new()
	n.position = Vector2(x, top)
	n.z_index = 6
	var teak := Color(0.58, 0.36, 0.17)
	var dark := Color(0.33, 0.19, 0.08)
	if not flip:
		var rig := Node2D.new()   # mast and furled sail (behind Naghi)
		rig.z_index = -5
		n.add_child(rig)
		var mast := Polygon2D.new()
		mast.polygon = PackedVector2Array([Vector2(-34, 0), Vector2(-24, 0), Vector2(-26, -250), Vector2(-32, -250)])
		mast.color = dark
		rig.add_child(mast)
		var yard := Line2D.new()
		yard.points = PackedVector2Array([Vector2(-110, -150), Vector2(60, -235)])
		yard.width = 7.0
		yard.default_color = dark.lightened(0.1)
		rig.add_child(yard)
		var sail := Polygon2D.new()   # furled sail bundled along the yard
		sail.polygon = PackedVector2Array([Vector2(-104, -146), Vector2(54, -226), Vector2(58, -214), Vector2(-100, -134)])
		sail.color = Color(0.95, 0.9, 0.78)
		rig.add_child(sail)
	var hull := Polygon2D.new()   # the stern: square transom, a curve toward the keel
	hull.polygon = PackedVector2Array([Vector2(-70, 18), Vector2(70, 18), Vector2(82, 30), Vector2(66, h), Vector2(-56, h), Vector2(-74, 40)])
	hull.vertex_colors = PackedColorArray([teak.lightened(0.15), teak.lightened(0.1), teak, dark, dark, teak.darkened(0.1)])
	n.add_child(hull)
	var yy := 44.0
	while yy < h - 6.0:   # plank seams
		var ln := Line2D.new()
		ln.points = PackedVector2Array([Vector2(-72, yy), Vector2(78, yy - 4.0)])
		ln.width = 3.0
		ln.default_color = dark.darkened(0.2)
		n.add_child(ln)
		yy += 26.0
	var band := Polygon2D.new()   # painted band under the gunwale
	band.polygon = PackedVector2Array([Vector2(-72, 30), Vector2(80, 30), Vector2(80, 40), Vector2(-73, 40)])
	band.color = Color(0.2, 0.55, 0.6)
	n.add_child(band)
	var deck := Polygon2D.new()   # gunwale / deck edge
	deck.polygon = PackedVector2Array([Vector2(-76, 0), Vector2(76, 0), Vector2(84, 20), Vector2(-78, 20)])
	deck.vertex_colors = PackedColorArray([Color(0.92, 0.84, 0.66), Color(0.9, 0.8, 0.6), Color(0.7, 0.58, 0.4), Color(0.72, 0.6, 0.42)])
	n.add_child(deck)
	var hatch := Polygon2D.new()   # the open hatch
	hatch.polygon = PackedVector2Array([Vector2(-44, 2), Vector2(44, 2), Vector2(40, 11), Vector2(-40, 11)])
	hatch.color = Color(0.05, 0.03, 0.02)
	n.add_child(hatch)
	var coaming := Line2D.new()
	coaming.points = PackedVector2Array([Vector2(-48, 1), Vector2(48, 1)])
	coaming.width = 4.0
	coaming.default_color = dark
	n.add_child(coaming)
	if not flip:
		var lid := Polygon2D.new()   # the lid propped open behind the hatch
		lid.polygon = PackedVector2Array([Vector2(46, 0), Vector2(52, -4), Vector2(30, -70), Vector2(22, -66)])
		lid.color = teak.lightened(0.05)
		lid.z_index = -1
		n.add_child(lid)
	if flip:
		n.scale.y = -1.0
	_world.add_child(n)
	return n


## A hidden cellar right of the level (outside the camera limits until you enter it).
func _build_room(room: int, n_coins: int, back_x: float) -> void:
	var rx := LEVEL_END + 900.0 + room * 2600.0
	_rooms_x.append(rx)
	var w := 1520.0
	var bg := Polygon2D.new()
	bg.polygon = PackedVector2Array([Vector2(rx - 800, -400), Vector2(rx + w + 800, -400), Vector2(rx + w + 800, GY + 500), Vector2(rx - 800, GY + 500)])
	bg.vertex_colors = PackedColorArray([Color(0.18, 0.12, 0.1), Color(0.18, 0.12, 0.1), Color(0.3, 0.2, 0.14), Color(0.3, 0.2, 0.14)])
	_world.add_child(bg)
	for row in 7:   # faint brick courses
		var ln := Line2D.new()
		ln.points = PackedVector2Array([Vector2(rx - 800, 80 + row * 80), Vector2(rx + w + 800, 80 + row * 80)])
		ln.width = 3
		ln.default_color = Color(0, 0, 0, 0.25)
		_world.add_child(ln)
	var lamp := Sprite2D.new()   # warm lantern glow
	lamp.texture = Effects.glow_texture(Color(1.0, 0.75, 0.4))
	lamp.scale = Vector2(9, 6)
	lamp.position = Vector2(rx + w / 2.0, 260)
	lamp.modulate = Color(1, 1, 1, 0.35)
	_world.add_child(lamp)
	var floor_v := Polygon2D.new()
	floor_v.polygon = PackedVector2Array([Vector2(rx - 60, GY), Vector2(rx + w + 60, GY), Vector2(rx + w + 60, GY + 400), Vector2(rx - 60, GY + 400)])
	floor_v.vertex_colors = PackedColorArray([Color(0.52, 0.36, 0.22), Color(0.52, 0.36, 0.22), Color(0.2, 0.13, 0.08), Color(0.2, 0.13, 0.08)])
	_world.add_child(floor_v)
	_add_solid(Vector2(rx + w / 2.0, GY + 100), Vector2(w + 200, 200))
	_add_solid(Vector2(rx - 40, GY - 400), Vector2(80, 1200))
	_add_solid(Vector2(rx + w + 40, GY - 400), Vector2(80, 1200))
	_add_solid(Vector2(rx + w / 2.0, -20), Vector2(w + 200, 80))
	if PIPE_STYLE in ["well", "lenj", "hatch", "qanat"]:
		_pipe_visual(rx + 160, 170, 150.0, true)   # the well shaft / deck hatch opens in the ceiling
	else:
		_pipe_visual(rx + 160, 170, 150.0).rotation = PI   # entry pipe hangs from the ceiling
	# coins: three arcs + a floor row, all bonus
	var pts: Array[Vector2] = []
	var per := maxi(1, n_coins / 4)
	_arc(pts, rx + 480, GY - 230, per, 70.0)
	_arc(pts, rx + 860, GY - 330, per, 70.0)
	for i in per:
		pts.append(Vector2(rx + 1080 + i * 50, GY - 200))
	for i in n_coins - pts.size():
		pts.append(Vector2(rx + 320 + i * 60, GY - 60))
	for p in pts:
		_add_coin(p, true)
	_add_block("res://assets/sprites/bricks.png", Vector2(rx + 860, GY - 140), Vector2(110, 81))
	_add_heart_tea(Vector2(rx + 860, GY - 240))
	var exit_x := rx + w - 170.0
	_pipe_visual(exit_x, GY - 150.0, 180.0)
	_add_solid(Vector2(exit_x, GY - 75.0), Vector2(132, 150))
	_pipes.append({"x": exit_x, "top": GY - 150.0, "room": room, "exit": true, "back_x": back_x})


func _add_heart_tea(pos: Vector2) -> void:
	var a := Area2D.new()
	a.position = pos
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 40
	cs.shape = c
	a.add_child(cs)
	var glow := Sprite2D.new()
	glow.texture = Effects.glow_texture(Color(1.0, 0.4, 0.45))
	glow.scale = Vector2(2.6, 2.6)
	a.add_child(glow)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/tea.png")
	spr.modulate = Color(1.0, 0.8, 0.8)
	a.add_child(spr)
	_world.add_child(a)
	var tw := a.create_tween().set_loops()
	tw.tween_property(spr, "position:y", -10.0, 0.5).set_trans(Tween.TRANS_SINE)
	tw.tween_property(spr, "position:y", 0.0, 0.5).set_trans(Tween.TRANS_SINE)
	a.body_entered.connect(func(b):
		if b != player:
			return
		if player.hearts < 3:
			player.hearts += 1
			hud.set_hearts(player.hearts)
			hud.show_toast("چای دارچین! یه قلب برگشت", Color(1.0, 0.6, 0.6))
		else:
			bonus_coins += 5
			hud.set_bonus(bonus_coins)
			hud.show_toast("چای دارچین! قلبت پره، ۵ سکهٔ جایزه", Color(1.0, 0.8, 0.5))
		Game.play_sfx("powerup")
		Effects.burst(_fx, a.position, Color(1.0, 0.5, 0.5), 26, 320.0, 0.7, 1.2, 100.0)
		a.queue_free())


## Slide down a pipe: into its cellar, or (exit pipe) back up next to the entry pipe.
func enter_pipe(k: int) -> void:
	var pp: Dictionary = _pipes[k]
	player.controls_enabled = false
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	hud.set_down_visible(false)
	Game.play_sfx("stomp", 0.0, -6.0, 0.7)
	player.global_position.x = pp.x
	var tw := create_tween()
	tw.tween_property(player, "global_position:y", pp.top + 110.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		if pp.exit:
			in_room = -1
			player.global_position = Vector2(pp.back_x, GY - 10)
			player.camera.limit_left = 0
			player.camera.limit_right = int(LEVEL_END)
			player.camera.limit_top = int(CAM_TOP)
		else:
			in_room = pp.room
			var rx: float = _rooms_x[pp.room]
			player.global_position = Vector2(rx + 160, 230)
			player.camera.limit_left = int(rx - 40)
			player.camera.limit_right = int(rx + 1560)
			player.camera.limit_top = 0
			hud.show_toast({"well": "آب‌انبار گنج!", "lenj": "انبار لنج پر از گنج!", "hatch": "انبار سفینه پر از گنج!", "qanat": "ته قنات پر از گنجه!"}.get(PIPE_STYLE, "زیرزمین گنج!"), Color(1.0, 0.85, 0.4))
		player.reset_physics_interpolation()
		player.snap_camera()
		player.set_physics_process(true)
		player.controls_enabled = true)


func _add_wind_fx(z: Array) -> void:
	var p := CPUParticles2D.new()
	p.position = Vector2((z[0] + z[1]) / 2.0, GY - 260)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2((z[1] - z[0]) / 2.0, 240)
	p.amount = 60
	p.lifetime = 0.7
	p.direction = Vector2(signf(z[2]), 0)
	p.spread = 4.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = absf(z[2]) * 3.0
	p.initial_velocity_max = absf(z[2]) * 4.0
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.0
	var img := Image.create(24, 3, false, Image.FORMAT_RGBA8)
	img.fill(Color(1, 1, 1, 0.7))
	p.texture = ImageTexture.create_from_image(img)
	p.color = Color(1, 1, 1, 0.55)
	p.emitting = false
	p.z_index = 15
	_world.add_child(p)
	_wind_fx.append(p)
	for x in [z[0], z[1]]:   # windsocks mark the zone
		var pole := Line2D.new()
		pole.points = PackedVector2Array([Vector2(x, GY), Vector2(x, GY - 170)])
		pole.width = 6
		pole.default_color = Color(0.4, 0.4, 0.42)
		_world.add_child(pole)
		var sock := Polygon2D.new()
		sock.polygon = PackedVector2Array([Vector2(0, -16), Vector2(70 * signf(z[2]), -8), Vector2(70 * signf(z[2]), 8), Vector2(0, 16)])
		sock.vertex_colors = PackedColorArray([Color(1, 0.45, 0.1), Color(1, 1, 1), Color(1, 1, 1), Color(1, 0.45, 0.1)])
		sock.position = Vector2(x, GY - 160)
		_world.add_child(sock)


func _add_oil(x0: float, x1: float) -> void:
	var o := Polygon2D.new()
	var pts := PackedVector2Array()
	var cx := (x0 + x1) / 2.0
	var hw := (x1 - x0) / 2.0
	for k in 20:
		var t := k * TAU / 20.0
		pts.append(Vector2(cx + cos(t) * hw * (1.0 + 0.06 * sin(t * 3.0)), GY - 4 + sin(t) * 9))
	o.polygon = pts
	o.color = Color(0.06, 0.05, 0.08, 0.85)
	o.z_index = 2
	_world.add_child(o)
	var sheen := Line2D.new()
	sheen.points = PackedVector2Array([Vector2(cx - hw * 0.5, GY - 6), Vector2(cx + hw * 0.3, GY - 7)])
	sheen.width = 3
	sheen.gradient = Gradient.new()
	sheen.gradient.set_color(0, Color(0.5, 0.3, 0.9, 0.7))
	sheen.gradient.set_color(1, Color(0.2, 0.8, 0.7, 0.7))
	sheen.z_index = 3
	_world.add_child(sheen)


func _add_lift(x: float, low: float, high: float, secs: float) -> void:
	var lift := AnimatableBody2D.new()
	lift.sync_to_physics = true
	lift.position = Vector2(x, low)
	lift.add_to_group("lifts")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(170, 20)
	cs.shape = r
	cs.position = Vector2(0, 10)
	cs.one_way_collision = true
	lift.add_child(cs)
	var deck := Polygon2D.new()
	deck.polygon = PackedVector2Array([Vector2(-90, 0), Vector2(90, 0), Vector2(90, 22), Vector2(-90, 22)])
	deck.color = Color(0.95, 0.68, 0.12)
	lift.add_child(deck)
	for k in 6:   # hazard stripes
		var st := Polygon2D.new()
		st.polygon = PackedVector2Array([Vector2(-84 + k * 30, 22), Vector2(-70 + k * 30, 22), Vector2(-80 + k * 30, 0), Vector2(-94 + k * 30, 0)])
		st.color = Color(0.1, 0.1, 0.1)
		lift.add_child(st)
	var rail := Line2D.new()
	rail.points = PackedVector2Array([Vector2(x, high - 60), Vector2(x, GY)])
	rail.width = 10
	rail.default_color = Color(0.35, 0.35, 0.38)
	_world.add_child(rail)
	var cable := Line2D.new()
	cable.points = PackedVector2Array([Vector2(-80, 0), Vector2(0, -60), Vector2(80, 0)])
	cable.width = 3
	cable.default_color = Color(0.2, 0.2, 0.2)
	lift.add_child(cable)
	_world.add_child(lift)
	var tw := lift.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_interval(0.8)
	tw.tween_property(lift, "position:y", high, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.8)
	tw.tween_property(lift, "position:y", low, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## A car driving right -> left along the road. Side = hurt (unless Naghi is on its roof),
## roof = one-way platform that carries him. Loops after a short pause off-screen.
func _add_traffic(x_start: float, x_end: float, secs: float, tex_path: String, delay: float) -> void:
	var tex: Texture2D = load(tex_path)
	var hw := tex.get_width() / 2.0
	var h := float(tex.get_height())
	var car := AnimatableBody2D.new()
	car.sync_to_physics = true
	car.position = Vector2(x_start, GY + 8)
	car.add_to_group("traffic")
	var roof := CollisionShape2D.new()
	var rr := RectangleShape2D.new()
	rr.size = Vector2(hw * 1.1, 16)
	roof.shape = rr
	roof.position = Vector2(hw * 0.12, -h * 0.92 + 8)
	roof.one_way_collision = true
	car.add_child(roof)
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.position = Vector2(0, -h / 2.0)
	car.add_child(spr)
	var dust_p := CPUParticles2D.new()
	dust_p.position = Vector2(hw - 10, -10)
	dust_p.amount = 14
	dust_p.lifetime = 0.6
	dust_p.direction = Vector2(1, -0.3)
	dust_p.initial_velocity_min = 60
	dust_p.initial_velocity_max = 120
	dust_p.gravity = Vector2(0, -40)
	dust_p.scale_amount_min = 6
	dust_p.scale_amount_max = 12
	dust_p.color = Color(0.85, 0.78, 0.65, 0.5)
	car.add_child(dust_p)
	var hurt := Area2D.new()
	hurt.collision_layer = 0
	hurt.collision_mask = 2
	var hc := CollisionShape2D.new()
	var hr := RectangleShape2D.new()
	hr.size = Vector2(hw * 1.8, h * 0.55)
	hc.shape = hr
	hc.position = Vector2(0, -h * 0.3)
	hurt.add_child(hc)
	car.add_child(hurt)
	hurt.body_entered.connect(func(b):
		if b == player and player.global_position.y > car.global_position.y - h * 0.62:
			player.take_hit(car.global_position.x - hw))
	_world.add_child(car)
	# hidden and not solid while it waits at the start (it must never block a pit jump there)
	car.visible = false
	roof.disabled = true
	hurt.monitoring = false
	var show := func(v: bool):
		car.visible = v
		roof.set_deferred("disabled", not v)
		hurt.set_deferred("monitoring", v)
	var tw := car.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_interval(maxf(delay, 0.01))
	tw.tween_callback(show.bind(true))
	tw.tween_property(car, "position:x", x_end, secs)
	tw.tween_callback(show.bind(false))
	tw.tween_property(car, "position:x", x_start, 0.01)


# ------------------------------------------------------------------ v0.4: balloons, souvenir

func _add_balloon(x: float, low: float, high: float) -> void:
	var b := AnimatableBody2D.new()
	b.sync_to_physics = true
	b.position = Vector2(x, low)
	b.add_to_group("balloons")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(150, 20)
	cs.shape = r
	cs.position = Vector2(0, 10)
	cs.one_way_collision = true
	b.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/balloon.png")
	spr.centered = false
	spr.position = Vector2(-75, -270)   # basket rim (y~270 in the sprite) = the deck
	b.add_child(spr)
	var flame := Sprite2D.new()
	flame.name = "Flame"
	flame.texture = Effects.glow_texture(Color(1.0, 0.6, 0.2))
	flame.position = Vector2(0, -95)
	flame.scale = Vector2(1.2, 1.6)
	flame.visible = false
	b.add_child(flame)
	_world.add_child(b)
	_balloons.append({"body": b, "low": low, "high": high, "x": x, "t": randf() * TAU})


## Stand on it -> burner on, it climbs (130 px/s) to its top; off it -> it sinks (60 px/s) home.
func _tick_balloons(delta: float) -> void:
	for d in _balloons:
		var b: AnimatableBody2D = d.body
		d.t += delta
		var px: float = player.global_position.x
		var on: bool = player.is_on_floor() and absf(px - b.global_position.x) < 80.0 \
			and absf(player.global_position.y - b.global_position.y) < 8.0
		var y := b.position.y
		if on:
			y = maxf(float(d.high), y - 130.0 * delta)
		else:
			y = minf(float(d.low), y + 60.0 * delta)
		b.position = Vector2(float(d.x) + sin(d.t * 0.9) * 10.0, y)
		var fl: Sprite2D = b.get_node("Flame")
		fl.visible = on
		if on:
			fl.modulate.a = 0.6 + 0.4 * sin(d.t * 30.0)


func _add_souvenir() -> void:
	var a := Area2D.new()
	a.name = "Souvenir"
	a.position = Vector2(SOUVENIR[0], SOUVENIR[1])
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 44
	cs.shape = c
	a.add_child(cs)
	var glow := Sprite2D.new()
	glow.texture = Effects.glow_texture(Color(0.6, 0.85, 1.0))
	glow.scale = Vector2(2.8, 2.8)
	a.add_child(glow)
	var spr := Sprite2D.new()
	spr.texture = load(SOUVENIR[2])
	a.add_child(spr)
	if Game.souvenirs.has(Game.current_level):
		spr.modulate.a = 0.45   # already in your collection: still there, just faded
	_world.add_child(a)
	var tw := a.create_tween().set_loops()
	tw.tween_property(spr, "position:y", -10.0, 0.7).set_trans(Tween.TRANS_SINE)
	tw.tween_property(spr, "position:y", 0.0, 0.7).set_trans(Tween.TRANS_SINE)
	a.body_entered.connect(func(bd):
		if bd != player:
			return
		var first := not Game.souvenirs.has(Game.current_level)
		souvenir_got = true
		Game.collect_souvenir(Game.current_level)
		Game.play_sfx("powerup", 0.0, -2.0, 1.2)
		hud.show_toast(("سوغاتی پیدا شد: %s! (%s از %s)" % [SOUVENIR[3], Game.fa(Game.souvenirs.size()), Game.fa(Game.SOUVENIR_TOTAL)]) if first else "سوغاتی رو قبلاً داشتی، ایشه!", Color(0.7, 0.9, 1.0))
		Effects.burst(_fx, a.position, Color(0.6, 0.85, 1.0), 30, 340.0, 0.8, 1.2, 100.0)
		a.queue_free())


# ------------------------------------------------------------------ v0.5: blaster (cork shots)

func _add_blaster(pos: Vector2) -> void:
	var a := Area2D.new()
	a.position = pos
	a.add_to_group("blasters")
	a.collision_layer = 0
	a.collision_mask = 2
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 40
	cs.shape = c
	a.add_child(cs)
	var glow := Sprite2D.new()
	glow.texture = Effects.glow_texture(Color(1.0, 0.6, 0.2))
	glow.scale = Vector2(2.4, 2.4)
	a.add_child(glow)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/blaster.png")
	a.add_child(spr)
	_world.add_child(a)
	var tw := a.create_tween().set_loops()
	tw.tween_property(spr, "position:y", -8.0, 0.6).set_trans(Tween.TRANS_SINE)
	tw.tween_property(spr, "position:y", 0.0, 0.6).set_trans(Tween.TRANS_SINE)
	a.body_entered.connect(func(b):
		if b != player:
			return
		ammo += AMMO_PACK
		hud.set_ammo(ammo)
		hud.show_toast("تفنگ پنبه‌ای! دکمهٔ تفنگ رو بزن", Color(1.0, 0.8, 0.4))
		Game.play_sfx("powerup", 0.0, -2.0, 1.1)
		a.queue_free())


## A cork shot flies the way Naghi faces; it knocks out henchmen and birds (not geese).
func fire_blaster() -> void:
	if ammo <= 0:
		return
	ammo -= 1
	shots_fired += 1
	hud.set_ammo(ammo)
	Game.play_sfx("cork_pop", 0.05, -2.0)  # v0.5.2: own cork pop (was the jump sound at pitch 2.2)
	var dir := -1.0 if player.sprite.flip_h else 1.0
	var s := Area2D.new()
	s.add_to_group("player_shots")
	s.collision_layer = 0
	s.collision_mask = 0
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = 14
	cs.shape = c
	s.add_child(cs)
	var dot := Polygon2D.new()
	dot.polygon = PackedVector2Array([Vector2(-14, -6), Vector2(10, -8), Vector2(14, 0), Vector2(10, 8), Vector2(-14, 6)])
	dot.color = Color(0.95, 0.8, 0.5)
	dot.scale = Vector2(dir, 1)
	s.add_child(dot)
	s.position = player.global_position + Vector2(dir * 50.0, -60.0)
	_world.add_child(s)
	var start_x := s.position.x
	var hit_check := func():
		for g in get_tree().get_nodes_in_group("goons") + get_tree().get_nodes_in_group("crows") + get_tree().get_nodes_in_group("gulls") + get_tree().get_nodes_in_group("rams"):
			if g.dead:
				continue
			var gp: Vector2 = g.global_position + (Vector2(0, -70) if g.is_in_group("goons") else Vector2.ZERO)
			if absf(gp.x - s.position.x) < 50.0 and absf(gp.y - s.position.y) < 75.0:
				if g.is_in_group("goons") and g.dizzy > 0.0:
					continue
				g.knock_out(null)
				Effects.burst(_fx, s.position, Color(1.0, 0.85, 0.5), 12, 220.0, 0.4, 0.8, 0.0)
				s.queue_free()
				return
	var tw := s.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_method(func(x: float):
		if is_instance_valid(s):
			s.position.x = x
			hit_check.call(), start_x, start_x + dir * 900.0, 0.9)
	tw.tween_callback(func():
		if is_instance_valid(s):
			s.queue_free())


# ------------------------------------------------------------------ v0.6: world 5 "آذربایجان"

## Frozen ground: a glossy pale-blue sheet over the ground strip with a few glints.
func _add_ice(x0: float, x1: float) -> void:
	var o := Polygon2D.new()
	o.polygon = PackedVector2Array([Vector2(x0, GY - 6), Vector2(x1, GY - 6), Vector2(x1, GY + 14), Vector2(x0, GY + 14)])
	var c_top := Color(0.86, 0.95, 1.0, 0.92)
	var c_bot := Color(0.55, 0.78, 0.95, 0.75)
	o.vertex_colors = PackedColorArray([c_top, c_top, c_bot, c_bot])
	o.z_index = 2
	_world.add_child(o)
	var x := x0 + 60.0
	while x < x1 - 40.0:
		var glint := Line2D.new()
		glint.points = PackedVector2Array([Vector2(x, GY - 2), Vector2(x + 46, GY - 4)])
		glint.width = 3
		glint.default_color = Color(1, 1, 1, 0.85)
		glint.z_index = 3
		_world.add_child(glint)
		x += 170.0


## Hot-spring geyser: painted vent on the ground (not solid), steam warning, water column.
func _add_geyser(x: float, period: float, phase: float) -> void:
	var vent := Sprite2D.new()
	vent.texture = load("res://assets/sprites/geyser_vent.png")
	vent.scale = Vector2(0.8, 0.8)
	vent.position = Vector2(x, GY + 10 - vent.texture.get_height() * 0.4)
	vent.z_index = 3
	_world.add_child(vent)
	var col := Node2D.new()   # the water column: layered soft glows stretched upward
	col.position = Vector2(x, GY - 40)
	col.z_index = 4
	for k in 5:
		var g := Sprite2D.new()
		g.texture = Effects.glow_texture(Color(0.85, 0.95, 1.0))
		g.position = Vector2(0, -60.0 - k * 95.0)
		g.scale = Vector2(1.5 - k * 0.12, 2.4)
		g.set_meta("sx", g.scale.x)
		col.add_child(g)
	for k in 4:   # v0.6.1 polish: a brighter wobbling core inside the column
		var core := Sprite2D.new()
		core.texture = Effects.glow_texture(Color(1.0, 1.0, 1.0))
		core.position = Vector2(0, -70.0 - k * 100.0)
		core.scale = Vector2(0.65, 2.0)
		core.modulate.a = 0.85
		core.set_meta("sx", 0.65)
		col.add_child(core)
	var spray := CPUParticles2D.new()   # droplets spilling off the top of the column
	spray.name = "Spray"
	spray.position = Vector2(0, -470)
	spray.amount = 36
	spray.lifetime = 1.0
	spray.direction = Vector2(0, -1)
	spray.spread = 75.0
	spray.initial_velocity_min = 120.0
	spray.initial_velocity_max = 260.0
	spray.gravity = Vector2(0, 900)
	spray.scale_amount_min = 4.0
	spray.scale_amount_max = 8.0
	spray.color = Color(0.82, 0.94, 1.0, 0.9)
	spray.emitting = false
	col.add_child(spray)
	var splash := CPUParticles2D.new()   # and a splash ring at the vent
	splash.name = "Splash"
	splash.position = Vector2(0, 30)
	splash.amount = 20
	splash.lifetime = 0.6
	splash.direction = Vector2(0, -1)
	splash.spread = 80.0
	splash.initial_velocity_min = 90.0
	splash.initial_velocity_max = 180.0
	splash.gravity = Vector2(0, 700)
	splash.scale_amount_min = 3.0
	splash.scale_amount_max = 6.0
	splash.color = Color(0.85, 0.95, 1.0, 0.85)
	splash.emitting = false
	col.add_child(splash)
	col.visible = false
	_world.add_child(col)
	var steam := CPUParticles2D.new()
	steam.position = Vector2(x, GY - 50)
	steam.amount = 14
	steam.lifetime = 0.9
	steam.direction = Vector2(0, -1)
	steam.spread = 18.0
	steam.initial_velocity_min = 60.0
	steam.initial_velocity_max = 130.0
	steam.gravity = Vector2(0, -40)
	steam.scale_amount_min = 6.0
	steam.scale_amount_max = 12.0
	steam.color = Color(1, 1, 1, 0.55)
	steam.emitting = false
	steam.z_index = 4
	_world.add_child(steam)
	_geysers.append({"x": x, "period": period, "phase": phase, "col": col, "steam": steam, "launched": false, "erupting": false})


## Phase of geyser i: "quiet", "warn" (GEYSER_WARN s of steam) or "erupt" (GEYSER_ERUPT s).
func geyser_state(i: int) -> String:
	var d: Dictionary = _geysers[i]
	var per: float = d.period
	var t := fmod(elapsed + float(d.phase), per)
	var erupt_at := per - GEYSER_ERUPT
	if t >= erupt_at:
		return "erupt"
	if t >= erupt_at - GEYSER_WARN:
		return "warn"
	return "quiet"


## Standing on/over the vent while it erupts launches Naghi (once per eruption, never hurts).
func _tick_geysers() -> void:
	for i in _geysers.size():
		var d: Dictionary = _geysers[i]
		var st := geyser_state(i)
		var on := st == "erupt"
		var steam: CPUParticles2D = d.steam
		steam.emitting = st != "quiet"
		var col: Node2D = d.col
		col.visible = on
		if on:
			if not d.erupting:
				d["t_on"] = elapsed
			# v0.6.1 polish (looks only): the column shoots up fast, then sways and boils
			var rise := clampf((elapsed - float(d.get("t_on", elapsed))) / 0.22, 0.12, 1.0)
			col.scale = Vector2(1.0 + 0.08 * sin(elapsed * 40.0), rise)
			var j := 0
			for ch in col.get_children():
				if ch is Sprite2D:
					var sx: float = ch.get_meta("sx", 1.0)
					ch.position.x = sin(elapsed * 9.0 + j * 1.3) * 7.0
					ch.scale.x = sx * (1.0 + 0.14 * sin(elapsed * 23.0 + j * 2.1))
					j += 1
		(col.get_node("Spray") as CPUParticles2D).emitting = on
		(col.get_node("Splash") as CPUParticles2D).emitting = on
		if on and not d.erupting and absf(player.global_position.x - float(d.x)) < 900.0:
			shake(3.0)
		d.erupting = on
		if not on:
			d.launched = false
			continue
		if d.launched or not player.controls_enabled:
			continue
		var px := player.global_position.x
		var py := player.global_position.y
		if absf(px - float(d.x)) < 56.0 and py > GY - 140.0 and py <= GY + 4.0:
			d.launched = true
			geyser_launches += 1
			player.velocity.y = GEYSER_LAUNCH
			player._squash(Vector2(0.7, 1.35))
			Game.play_sfx("jump", 0.05, 0.0, 0.7)
			spawn_puff(Vector2(float(d.x), GY - 20), 1.3)


func _add_chandelier(px: float, py: float, length: float, period: float, amp: float) -> void:
	var body := AnimatableBody2D.new()
	body.sync_to_physics = true
	body.position = Vector2(px, py + length)
	body.add_to_group("chandeliers")
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(120, 18)
	cs.shape = r
	cs.position = Vector2(0, 9)
	cs.one_way_collision = true
	body.add_child(cs)
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/chandelier.png")
	spr.centered = false
	# the brass crown plate (~y 95 in the 230 px sprite) is the deck; the chain above is the rope's job
	spr.region_enabled = true
	spr.region_rect = Rect2(0, 70, spr.texture.get_width(), spr.texture.get_height() - 70)
	spr.position = Vector2(-spr.texture.get_width() / 2.0, -25)
	body.add_child(spr)
	var rope := Line2D.new()
	rope.width = 5
	rope.default_color = Color(0.45, 0.33, 0.18)
	_world.add_child(rope)
	var hook := Polygon2D.new()
	hook.polygon = PackedVector2Array([Vector2(-26, -10), Vector2(26, -10), Vector2(18, 6), Vector2(-18, 6)])
	hook.color = Color(0.55, 0.4, 0.2)
	hook.position = Vector2(px, py)
	_world.add_child(hook)
	_world.add_child(body)
	_chandeliers.append({"body": body, "px": px, "py": py, "len": length, "period": period, "amp": amp, "rope": rope})


func _tick_chandeliers() -> void:
	for d in _chandeliers:
		var th: float = float(d.amp) * sin(elapsed * TAU / float(d.period))
		var b: AnimatableBody2D = d.body
		b.position = Vector2(float(d.px) + sin(th) * float(d.len), float(d.py) + cos(th) * float(d.len))
		var rope: Line2D = d.rope
		rope.points = PackedVector2Array([Vector2(d.px, d.py), b.position + Vector2(0, -24)])


## Rolled-up carpet carried back and forth over a gap (a CART with a carpet roll as its bed;
## in the "carts" group so the robot rides it like a cart).
func _add_carpet(x_from: float, x_to: float, top: float, secs: float) -> void:
	var cart := AnimatableBody2D.new()
	cart.sync_to_physics = true
	cart.position = Vector2(x_from, top)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(196, 20)
	cs.shape = r
	cs.position = Vector2(0, 10)
	cs.one_way_collision = true
	cart.add_child(cs)
	var roll := Sprite2D.new()
	roll.texture = load("res://assets/sprites/carpet_roll.png")
	roll.position = Vector2(0, roll.texture.get_height() / 2.0 - 8.0)
	cart.add_child(roll)
	_world.add_child(cart)
	cart.add_to_group("carts")
	cart.add_to_group("carpets")
	var tw := cart.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(cart, "position:x", x_to, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.5)
	tw.tween_property(cart, "position:x", x_from, secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.5)


## Castle masonry: one collision box per wall (no seams to snag on), stone texture tiled over it.
func _add_stone_wall(x0: float, x1: float, top: float) -> void:
	_add_solid(Vector2((x0 + x1) / 2.0, (top + GY + 20.0) / 2.0), Vector2(x1 - x0, GY + 20.0 - top))
	var spr := Sprite2D.new()
	spr.texture = load(WALL_TEX)
	spr.centered = false
	spr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	spr.region_enabled = true
	spr.region_rect = Rect2(0, 0, x1 - x0, GY + 20.0 - top)
	spr.position = Vector2(x0, top)
	spr.z_index = 1
	_world.add_child(spr)


func _add_flare(x: float, period: float, phase: float) -> void:
	var stack := Sprite2D.new()   # a short dark pipe stack
	stack.texture = load("res://assets/sprites/geyser_vent.png")
	stack.modulate = Color(0.35, 0.33, 0.32)
	stack.scale = Vector2(0.7, 0.9)
	stack.position = Vector2(x, GY + 10 - stack.texture.get_height() * 0.45)
	stack.z_index = 3
	_world.add_child(stack)
	var col := Node2D.new()
	col.name = "Flare"
	col.position = Vector2(x, GY - 40)
	col.z_index = 4
	for k in 4:   # a short column (~240 px): a timed jump clears it
		var g := Sprite2D.new()
		g.texture = Effects.glow_texture(Color(1.0, 0.55 + k * 0.1, 0.15))
		g.position = Vector2(0, -20.0 - k * 55.0)
		g.scale = Vector2(1.1 - k * 0.18, 1.4)
		col.add_child(g)
	col.visible = false
	_world.add_child(col)
	var sparks := CPUParticles2D.new()   # the warning: sputtering sparks at the stack
	sparks.position = Vector2(x, GY - 50)
	sparks.z_index = 4
	sparks.amount = 18
	sparks.lifetime = 0.5
	sparks.direction = Vector2(0, -1)
	sparks.spread = 30.0
	sparks.initial_velocity_min = 90.0
	sparks.initial_velocity_max = 200.0
	sparks.gravity = Vector2(0, 300)
	sparks.scale_amount_min = 3.0
	sparks.scale_amount_max = 6.0
	sparks.color = Color(1.0, 0.7, 0.2)
	sparks.emitting = false
	_world.add_child(sparks)
	_flares.append({"x": x, "period": period, "t": phase, "col": col, "sparks": sparks, "state": "off"})


## flare phase at time t inside its period: off, then warn (FLARE_WARN s), then burn (FLARE_BURN s)
func flare_state(f: Dictionary) -> String:
	var u := fmod(float(f.t), float(f.period))
	var b0: float = float(f.period) - FLARE_BURN
	if u >= b0:
		return "burn"
	if u >= b0 - FLARE_WARN:
		return "warn"
	return "off"


func _add_chaser(x: float, kind: String) -> void:
	var c := Sprite2D.new()
	c.name = "Chaser"
	c.texture = load("res://assets/sprites/goose_walk1.png" if kind == "goose" else ("res://assets/sprites/truck.png" if kind == "truck" else ("res://assets/sprites/boar_walk.png" if kind == "boar" else "res://assets/sprites/ram_walk.png")))
	c.scale = Vector2(0.9, 0.9) if kind == "goose" else (Vector2(1.0, 1.0) if kind == "truck" else Vector2(0.8, 0.8))
	c.flip_h = kind == "goose" or kind == "truck"   # truck.png faces left like the traffic cars
	c.position = Vector2(x, GY - c.texture.get_height() * c.scale.y * 0.5)
	c.z_index = 2
	c.add_to_group("chasers")
	_world.add_child(c)
	_chasers.append({"node": c, "off": randf() * 6.0, "kind": kind})


func _tick_v07(delta: float) -> void:
	var pp := player.global_position
	for f in _flares:
		f.t = float(f.t) + delta
		var st := flare_state(f)
		f.col.visible = st == "burn"
		f.sparks.emitting = st == "warn"
		if st == "burn":
			for g in f.col.get_children():
				g.modulate.a = 0.75 + 0.25 * sin(Time.get_ticks_msec() * 0.03 + g.position.y)
			if absf(pp.x - float(f.x)) < 46.0 and pp.y > GY - 210.0 and player.invuln <= 0.0:
				player.take_hit(float(f.x))
	for c in _chasers:
		var n: Sprite2D = c.node
		if finished:
			continue
		if c.has("state"):
			if c.state == "parked":
				n.visible = false
				if pp.x < float(c.trigger):
					continue
				c.state = "chase"
				n.visible = true
				n.global_position.x = minf(n.global_position.x, pp.x - CHASER_GAP)
				Game.play_sfx("hurt")   # the horn (no new sound file yet)
				if hud:
					hud.show_toast({"boar": "گراز وحشی! برو رو طناب‌ها!", "goose": "غازهای استانبول دنبالتن! تا خط پایان بدو!",
						"ram": "قوچ دیوونه! تا خط پایان فرار کن!"}.get(str(c.get("kind", "")), "کامیون! فرار کن!"), Color(1.0, 0.5, 0.3))
				shake(8.0)   # v0.15: the end-of-world chase starts with a jolt
			if c.state == "done":
				continue
			if n.global_position.x >= float(c.stop) or pp.x >= float(c.stop) + 300.0:
				c.state = "done"
				continue
		if n.global_position.x > pp.x + 250.0:   # Naghi respawned behind them: start again behind him
			n.global_position.x = pp.x - CHASER_GAP
		if n.global_position.x < pp.x - CHASER_GAP - 200.0:
			n.global_position.x = pp.x - CHASER_GAP - 200.0   # never fall hopelessly behind
		n.global_position.x += CHASER_SPEED * delta
		n.position.y += sin(Time.get_ticks_msec() * 0.02 + float(c.off)) * 0.8
		if absf(n.global_position.x - pp.x) < 60.0 and absf(n.global_position.y - (pp.y - 50.0)) < 90.0 and player.invuln <= 0.0:
			player.take_hit(n.global_position.x)
			n.global_position.x = pp.x - CHASER_GAP


func reset_chasers() -> void:
	var k := 0
	for c in _chasers:
		if c.has("state"):
			if c.state == "done":
				continue
			if player.global_position.x < float(c.trigger):
				c.state = "parked"
				c.node.global_position.x = float(c.trigger) - CHASER_GAP
				continue
		c.node.global_position.x = player.global_position.x - CHASER_GAP - k * 90.0
		k += 1


func _add_hang_wall(x0: float, x1: float, top: float, bottom: float) -> void:
	_add_solid(Vector2((x0 + x1) / 2.0, (top + bottom) / 2.0), Vector2(x1 - x0, bottom - top))
	var spr := Sprite2D.new()
	spr.texture = load(WALL_TEX)
	spr.centered = false
	spr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	spr.region_enabled = true
	spr.region_rect = Rect2(0, 0, x1 - x0, bottom - top)
	spr.position = Vector2(x0, top)
	spr.z_index = 1
	_world.add_child(spr)


## v0.6 polish: a soft vignette over the world (under the HUD) for depth and focus; looks only.
func _add_vignette() -> void:
	var cl := CanvasLayer.new()
	cl.name = "Vignette"
	cl.layer = 5
	var tr := TextureRect.new()
	var gt := GradientTexture2D.new()
	gt.width = 256
	gt.height = 256
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.45)
	gt.fill_to = Vector2(1.08, 0.45)
	var g := Gradient.new()
	g.set_color(0, Color(0.1, 0.06, 0.03, 0.0))
	g.set_color(1, Color(0.1, 0.06, 0.03, 0.30))
	g.add_point(0.62, Color(0.1, 0.06, 0.03, 0.0))
	gt.gradient = g
	tr.texture = gt
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cl.add_child(tr)
	add_child(cl)


## v0.6.1 polish: the climb sky above the far image is a soft evening gradient (deep blue on top,
## warm near the horizon) with slow drifting cartoon clouds instead of one flat colour; looks only.
static func w2(t: Texture2D, k: float) -> float:
	return t.get_width() * k


var _top_col_cache := {}
## average colour of the top rows of a backdrop (the sky colour the climb area continues)
func _top_colour(t: Texture2D) -> Color:
	if _top_col_cache.has(t):
		return _top_col_cache[t]
	var c := SKY_TOP
	var img := t.get_image()
	if img != null and not img.is_empty():
		if img.is_compressed():
			img.decompress()
		var acc := Color(0, 0, 0, 0)
		var n := 0
		var step := maxi(1, img.get_width() / 64)
		for y in range(0, mini(6, img.get_height())):
			for x in range(0, img.get_width(), step):
				acc += img.get_pixel(x, y)
				n += 1
		if n > 0:
			c = Color(acc.r / n, acc.g / n, acc.b / n, 1.0)
	_top_col_cache[t] = c
	return c


func _add_climb_sky(far: Node2D, w: float, top: float) -> void:
	var hi := Color(0.30, 0.38, 0.62)
	var mid := SKY_TOP.lerp(Color(0.62, 0.52, 0.72), 0.5)
	var low := SKY_TOP.lerp(Color(0.98, 0.72, 0.62), 0.35)
	var ym := (top + FAR_Y) * 0.5
	var g := Polygon2D.new()
	g.polygon = PackedVector2Array([Vector2(0, top), Vector2(w, top), Vector2(w, ym), Vector2(w, FAR_Y + 2.0),
		Vector2(0, FAR_Y + 2.0), Vector2(0, ym)])
	g.vertex_colors = PackedColorArray([hi, hi, mid, low, low, mid])
	far.add_child(g)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1818
	var n := int(w / 420.0)
	for i in n:
		var c := Node2D.new()
		c.position = Vector2(rng.randf_range(0.0, w), rng.randf_range(CAM_TOP - 260.0, FAR_Y - 90.0))
		var tint := Color(1.0, 0.93, 0.92, rng.randf_range(0.55, 0.8))
		var sz := rng.randf_range(0.7, 1.25)
		for j in 4:   # a puffy cloud: overlapping soft ellipses, flat-ish bottom
			var e := _soft_ellipse(rng.randf_range(60.0, 95.0) * sz, rng.randf_range(30.0, 46.0) * sz, tint)
			e.position = Vector2((j - 1.5) * 62.0 * sz, -absf(j - 1.5) * -8.0 * sz - (12.0 if j in [1, 2] else 0.0) * sz)
			c.add_child(e)
		far.add_child(c)
		var tw := c.create_tween().set_loops()
		var dx := rng.randf_range(40.0, 90.0)
		tw.tween_property(c, "position:x", c.position.x + dx, rng.randf_range(9.0, 14.0)).set_trans(Tween.TRANS_SINE)
		tw.tween_property(c, "position:x", c.position.x, rng.randf_range(9.0, 14.0)).set_trans(Tween.TRANS_SINE)


func _soft_ellipse(rx: float, ry: float, col: Color) -> Polygon2D:
	var poly := Polygon2D.new()
	var pts := PackedVector2Array([Vector2.ZERO])
	var cols := PackedColorArray([col])
	var edge := Color(col.r, col.g, col.b, 0.0)
	var n := 18
	for i in n + 1:
		var t := i * TAU / n
		pts.append(Vector2(cos(t) * rx, sin(t) * ry))
		cols.append(edge)
	var idx := PackedInt32Array()
	for i in n:
		idx.append_array([0, i + 1, i + 2])
	poly.polygon = pts
	poly.vertex_colors = cols
	poly.polygons = [idx]
	return poly


# ------------------------------------------------------------------ v0.9: the sea (world 7)

func in_sea(x: float) -> bool:
	for z in SEA:
		if x >= float(z[0]) and x <= float(z[1]):
			return true
	return false


func _add_sea(x0: float, x1: float) -> void:
	var td := tide_of(x0 + 1.0)
	if not td.is_empty():
		_add_tide_wall(x0, x1, td)   # the wet bay wall that shows above low water
	var h := SEA_BED + 60.0 - SEA_SURFACE
	var back := Sprite2D.new()   # the underwater painting behind everything in the gap
	back.name = "SeaBack"
	back.texture = BgTex.load_tex(SEA_BG)
	back.centered = false
	var sc := h / back.texture.get_height()
	back.scale = Vector2(sc, sc)
	back.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	back.region_enabled = true
	back.region_rect = Rect2(0, 0, (x1 - x0) / sc, back.texture.get_height())
	back.position = Vector2(x0, SEA_SURFACE)
	back.z_index = 0   # same z as the far parallax but added later, so it draws over it
	_world.add_child(back)
	# rock walls under the quays and a sand bed
	for side in [[x0 - 70.0, x0], [x1, x1 + 70.0]]:
		_add_solid(Vector2((side[0] + side[1]) / 2.0, (GY + 20.0 + SEA_BED + 60.0) / 2.0), Vector2(70.0, SEA_BED + 40.0 - GY))
		var rock := Sprite2D.new()
		rock.texture = load("res://assets/sprites/stone_block.png")
		rock.centered = false
		rock.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		rock.region_enabled = true
		rock.region_rect = Rect2(0, 0, 70.0, SEA_BED + 60.0 - GY)
		rock.position = Vector2(side[0], GY + 10.0)
		rock.modulate = Color(0.75, 0.68, 0.6)
		rock.z_index = 1
		_world.add_child(rock)
	_add_solid(Vector2((x0 + x1) / 2.0, SEA_BED + 30.0), Vector2(x1 - x0 + 140.0, 60.0))
	var sand := Polygon2D.new()
	sand.polygon = PackedVector2Array([Vector2(x0, SEA_BED), Vector2(x1, SEA_BED), Vector2(x1, SEA_BED + 120.0), Vector2(x0, SEA_BED + 120.0)])
	sand.color = SEA_SAND
	sand.z_index = 1
	_world.add_child(sand)
	var water := Polygon2D.new()   # a light tint over the world: everything in it looks wet
	water.name = "Sea"
	water.polygon = PackedVector2Array([Vector2(x0, SEA_SURFACE), Vector2(x1, SEA_SURFACE), Vector2(x1, SEA_BED + 120.0), Vector2(x0, SEA_BED + 120.0)])
	water.vertex_colors = PackedColorArray([WATER_TOP, WATER_TOP, WATER_DEEP, WATER_DEEP])
	water.z_index = 6
	_world.add_child(water)
	var n := maxi(2, int((x1 - x0) / 40.0))
	var line := Line2D.new()   # the bright, gently moving surface
	line.name = "SeaSurface"
	line.width = 6.0
	line.default_color = Color(0.85, 0.97, 1.0, 0.85)
	for k in n + 1:
		line.add_point(Vector2(x0 + (x1 - x0) * k / n, SEA_SURFACE))
	line.z_index = 7
	_world.add_child(line)
	_sea_lines.append(line)
	var foam: CPUParticles2D = null
	if not td.is_empty():
		foam = _tide_foam(x0, x1)
	_seas.append({"x0": x0, "x1": x1, "back": back, "water": water, "line": line, "foam": foam, "tide": td})
	var fx := CPUParticles2D.new()   # small bubbles rising from the sea bed
	fx.position = Vector2((x0 + x1) / 2.0, SEA_BED - 10.0)
	fx.z_index = 6
	fx.amount = int(clampf((x1 - x0) / 60.0, 8, 80))
	fx.lifetime = 4.5
	fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fx.emission_rect_extents = Vector2((x1 - x0) / 2.0, 10.0)
	fx.direction = Vector2(0, -1)
	fx.spread = 8.0
	fx.gravity = Vector2.ZERO
	fx.initial_velocity_min = 70.0
	fx.initial_velocity_max = 130.0
	fx.scale_amount_min = 2.0
	fx.scale_amount_max = 5.0
	fx.color = Color(0.9, 0.98, 1.0, 0.6)
	_world.add_child(fx)

var _sea_lines: Array = []


func spawn_bubbles(pos: Vector2) -> void:
	if _fx == null:
		return
	Effects.burst(_fx, pos, Color(0.85, 0.97, 1.0, 0.8), 6, 120.0, 0.5, 0.7, -260.0)


func _add_air_bubble(pos: Vector2) -> void:
	var b := Sprite2D.new()
	b.name = "AirBubble"
	b.texture = Effects.glow_texture(Color(0.8, 0.97, 1.0))
	b.scale = Vector2(1.6, 1.6)
	b.position = pos
	b.z_index = 5
	var ring := Line2D.new()
	ring.width = 4.0
	ring.default_color = Color(1, 1, 1, 0.9)
	for k in 25:
		ring.add_point(Vector2(cos(k * TAU / 24.0), sin(k * TAU / 24.0)) * 22.0)
	b.add_child(ring)
	_world.add_child(b)
	_bubbles.append({"node": b, "pos": pos, "cd": 0.0})


func _add_jelly(j: Array) -> void:
	var s := Sprite2D.new()
	s.name = "Jelly"
	s.texture = load("res://assets/sprites/jellyfish.png")
	s.position = Vector2(j[0], j[1])
	s.z_index = 4
	s.add_to_group("jellies")
	_world.add_child(s)
	_jellies.append({"node": s, "y": float(j[1]), "amp": float(j[2]), "period": float(j[3]), "ph": randf() * TAU})


func _add_urchin(x: float) -> void:
	var s := Sprite2D.new()
	s.name = "Urchin"
	s.texture = load("res://assets/sprites/urchin.png")
	var base := SEA_BED if in_sea(x) else GY
	for sb in SANDBARS:   # v0.11: an urchin on a sandbar sits on its top
		if x >= float(sb[0]) and x <= float(sb[1]):
			base = float(sb[2])
	s.position = Vector2(x, base - s.texture.get_height() * 0.5 + 8.0)
	s.set_meta("base", base)
	s.z_index = 3
	s.add_to_group("urchins")
	_world.add_child(s)


func _add_current(c: Array) -> void:
	var fx := CPUParticles2D.new()   # streaks drifting with the flow
	fx.position = Vector2((float(c[0]) + float(c[1])) / 2.0, (float(c[2]) + float(c[3])) / 2.0)
	fx.z_index = 6
	fx.amount = 40
	fx.lifetime = 1.6
	fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fx.emission_rect_extents = Vector2((float(c[1]) - float(c[0])) / 2.0, (float(c[3]) - float(c[2])) / 2.0)
	fx.direction = Vector2(signf(float(c[4])), 0)
	fx.spread = 4.0
	fx.gravity = Vector2.ZERO
	fx.initial_velocity_min = absf(float(c[4])) * 1.2
	fx.initial_velocity_max = absf(float(c[4])) * 1.8
	fx.scale_amount_min = 2.0
	fx.scale_amount_max = 3.0
	fx.color = Color(1, 1, 1, 0.45)
	_world.add_child(fx)
	_currents_fx.append(fx)


func _build_air_bar() -> void:
	_air_bar = Control.new()
	_air_bar.name = "AirBar"
	Game.place(_air_bar, [0.5, 0, 0.5, 0], [-160, 92, 160, 128])
	_air_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := ColorRect.new()
	bg.color = Color(0, 0.1, 0.2, 0.55)
	Game.full(bg)
	_air_bar.add_child(bg)
	_air_fill = ColorRect.new()
	_air_fill.color = Color(0.55, 0.9, 1.0)
	Game.place(_air_fill, [0, 0, 1, 1], [3, 3, -3, -3])
	_air_bar.add_child(_air_fill)
	var l := Game.make_label("نفس", 22, Color.WHITE, 5)
	Game.full(l)
	_air_bar.add_child(l)
	hud.add_child(_air_bar)


func _tick_sea(delta: float) -> void:
	if _air_bar == null:
		_build_air_bar()
	if not _tides.is_empty():
		_tick_tides(delta)
	var pp := player.global_position
	var surf := sea_surface_at(pp.x)
	var wet := in_sea(pp.x) and pp.y > surf + 40.0
	player.swim_surface = surf   # v0.11: every tick (a tide moves it)
	player.deep_cam = in_sea(pp.x) and pp.y > GY + 60.0
	if wet != player.swimming:
		player.swimming = wet
		if wet:
			spawn_puff(Vector2(pp.x, surf), 1.0)
			Game.play_sfx("stomp", 0.05, -8.0, 0.6)
	# v0.11: the flood carries a swimmer near the surface up with it (to the quay, to a ledge)
	var td := tide_of(pp.x)
	if wet and not td.is_empty() and float(td.get("dy", 0.0)) < 0.0 and pp.y - surf < 300.0:
		player.move_and_collide(Vector2(0.0, float(td.dy)))
		tide_lifts += 1
		pp = player.global_position
	var t := Time.get_ticks_msec() / 1000.0
	for sz in _seas:   # the surface ripples (at the zone's own, maybe tidal, surface)
		var ln: Line2D = sz.line
		var sy: float = SEA_SURFACE if sz.tide.is_empty() else float(sz.tide.y)
		for k in ln.get_point_count():
			var p: Vector2 = ln.get_point_position(k)
			ln.set_point_position(k, Vector2(p.x, sy + sin(t * 2.2 + p.x * 0.02) * 4.0))
	for pkd in _pockets:   # v0.11: a pocket shows only while the sea outside is above its line
		var on: bool = sea_surface_at((float(pkd.x0) + float(pkd.x1)) / 2.0) < float(pkd.line) - 5.0
		pkd.air.visible = on
		var rl: Line2D = pkd.ripple
		for k in rl.get_point_count():
			var q: Vector2 = rl.get_point_position(k)
			rl.set_point_position(k, Vector2(q.x, float(pkd.line) + sin(t * 2.6 + q.x * 0.03) * 3.0))
	# air: drains with the head under water, refills fast at the surface or out of the sea
	var under := wet and pp.y - 160.0 > surf
	if finished:
		under = false
	var pk := pocket_at(pp)   # v0.11: trapped air under a cave dome
	if wet and not pk.is_empty():
		player.swim_surface = float(pk.line)
		if pp.y - 160.0 < float(pk.line):
			under = false
			pocket_breaths += 1
			air = minf(air + delta * POCKET_REFILL, AIR_MAX)
	if under:
		air = maxf(air - delta, 0.0)
	else:
		air = minf(air + delta * 4.0, AIR_MAX)
	if air <= 3.0 and under and not _air_warned:
		_air_warned = true
		hud.show_toast("نفسم داره تموم میشه! حباب یا برو بالا!", Color(0.7, 0.95, 1.0))
	if air > 6.0:
		_air_warned = false
	if air <= 0.0:
		air_outs += 1
		player.take_hit(pp.x)
		air = AIR_MAX * 0.5
	_air_bar.visible = wet or air < AIR_MAX
	_air_fill.anchor_right = air / AIR_MAX
	_air_fill.offset_right = -3.0
	_air_fill.color = Color(0.55, 0.9, 1.0) if air > 3.0 else Color(1.0, 0.45 + 0.3 * sin(t * 12.0), 0.35)
	# air bubbles
	for b in _bubbles:
		b.cd = maxf(float(b.cd) - delta, 0.0)
		var nd: Sprite2D = b.node
		nd.visible = b.cd <= 0.0
		nd.position = b.pos + Vector2(0, sin(t * 2.0 + b.pos.x) * 8.0)
		if nd.visible and nd.position.distance_to(pp + Vector2(0, -100)) < 80.0:
			b.cd = 5.0
			air = AIR_MAX
			Game.play_sfx("coin", 0.05, -4.0, 0.7)
			Effects.burst(_fx, nd.position, Color(0.85, 0.97, 1.0), 14, 220.0, 0.5, 0.8, -200.0)
	# jellyfish
	for j in _jellies:
		var s: Sprite2D = j.node
		s.position.y = float(j.y) + sin(t * TAU / float(j.period) + float(j.ph)) * float(j.amp)
		s.scale = Vector2(1.0 + sin(t * 5.0 + float(j.ph)) * 0.05, 1.0 - sin(t * 5.0 + float(j.ph)) * 0.05)
		if s.position.distance_to(pp + Vector2(0, -90)) < 72.0 and player.invuln <= 0.0:
			player.take_hit(s.position.x)
	for u in get_tree().get_nodes_in_group("urchins"):
		if absf(u.position.x - pp.x) < 52.0 and pp.y > float(u.get_meta("base")) - 70.0 and pp.y < float(u.get_meta("base")) + 20.0 and player.invuln <= 0.0:
			player.take_hit(u.position.x)
	# currents (only in the water)
	if not CURRENTS.is_empty():
		var w := 0.0
		for c in CURRENTS:
			if wet and pp.x >= float(c[0]) and pp.x <= float(c[1]) and pp.y - 90.0 >= float(c[2]) and pp.y - 90.0 <= float(c[3]):   # v0.11: only in the water (a low tide leaves bars dry)
				w = float(c[4])
		player.wind = w


# ------------------------------------------------------------------ v0.9: space (world 8)

func _add_helmet() -> void:
	var h := Node2D.new()
	h.name = "Helmet"
	h.position = Vector2(4, -150)
	var glass := _soft_ellipse(62.0, 58.0, Color(0.75, 0.9, 1.0, 0.18))
	h.add_child(glass)
	var rim := Line2D.new()
	rim.width = 5.0
	rim.default_color = Color(0.9, 0.97, 1.0, 0.8)
	for k in 33:
		rim.add_point(Vector2(cos(k * TAU / 32.0) * 62.0, sin(k * TAU / 32.0) * 58.0))
	h.add_child(rim)
	var shine := Line2D.new()
	shine.width = 6.0
	shine.default_color = Color(1, 1, 1, 0.7)
	for k in 7:
		var an := -2.4 + k * 0.12
		shine.add_point(Vector2(cos(an) * 46.0, sin(an) * 42.0))
	h.add_child(shine)
	player.visual.add_child(h)


func _add_meteor(m: Array) -> void:
	var ring := Line2D.new()   # the warning: a pulsing red target on the ground
	ring.width = 6.0
	ring.default_color = Color(1.0, 0.3, 0.2, 0.9)
	for k in 33:
		ring.add_point(Vector2(cos(k * TAU / 32.0) * 70.0, sin(k * TAU / 32.0) * 16.0))
	ring.position = Vector2(m[0], GY - 4.0)
	ring.z_index = 3
	ring.visible = false
	_world.add_child(ring)
	var rock := Sprite2D.new()
	rock.name = "Meteor"
	rock.texture = load("res://assets/sprites/meteor.png")
	rock.z_index = 5
	rock.visible = false
	_world.add_child(rock)
	_meteors.append({"x": float(m[0]), "period": float(m[1]), "t": float(m[2]), "ring": ring, "rock": rock, "hit": false})


func meteor_state(m: Dictionary) -> String:
	var u := fmod(float(m.t), float(m.period))
	var f0: float = float(m.period) - METEOR_FALL
	if u >= f0:
		return "fall"
	if u >= f0 - METEOR_WARN:
		return "warn"
	return "off"


func _add_alien(a: Array) -> void:
	var s := Sprite2D.new()
	s.name = "Alien"
	s.texture = load(ALIEN_TEX)
	s.position = Vector2(a[0], GY - s.texture.get_height() * 0.5 + 4.0)
	s.z_index = 2
	s.add_to_group("aliens")
	_world.add_child(s)
	_aliens.append({"node": s, "min": float(a[1]), "max": float(a[2]), "dir": -1.0, "vy": 0.0, "y": 0.0, "dead": false})


func _tick_space(delta: float) -> void:
	var pp := player.global_position
	for m in _meteors:
		m.t = float(m.t) + delta
		var st := meteor_state(m)
		var ring: Line2D = m.ring
		var rock: Sprite2D = m.rock
		ring.visible = st != "off"
		rock.visible = st == "fall"
		if st == "warn":
			var k := sin(Time.get_ticks_msec() * 0.02) * 0.5 + 0.5
			ring.default_color = Color(1.0, 0.3 + 0.3 * k, 0.2, 0.6 + 0.4 * k)
			m.hit = false
		elif st == "fall":
			var u := (fmod(float(m.t), float(m.period)) - (float(m.period) - METEOR_FALL)) / METEOR_FALL
			rock.position = Vector2(float(m.x) + 420.0 * (1.0 - u), GY - 60.0 - 900.0 * (1.0 - u))
			if u > 0.92 and not m.hit:
				m.hit = true
				shake(8.0)
				spawn_puff(Vector2(float(m.x), GY - 10.0), 2.0)
				Game.play_sfx("stomp", 0.05, -2.0, 0.5)
				if absf(pp.x - float(m.x)) < 80.0 and pp.y > GY - 150.0 and player.invuln <= 0.0:
					meteor_hits += 1
					player.take_hit(float(m.x))
	for a in _aliens:
		if a.dead:
			continue
		var s: Sprite2D = a.node
		# hop along the patrol: little low-gravity hops
		if ALIEN_HOP:
			a.vy = float(a.vy) + 900.0 * GRAVITY_MUL * delta
			a.y = minf(float(a.y) + float(a.vy) * delta, 0.0)
			if float(a.y) >= 0.0:
				a.vy = -380.0
		s.position.x += float(a.dir) * 90.0 * delta
		if s.position.x < float(a.min):
			a.dir = 1.0
		elif s.position.x > float(a.max):
			a.dir = -1.0
		s.flip_h = float(a.dir) > 0.0
		s.position.y = GY - s.texture.get_height() * 0.5 + 4.0 + float(a.y)
		var d := (pp + Vector2(0, -60)) - s.position
		if absf(d.x) < 60.0 and absf(d.y) < 80.0:
			if ALIEN_STOMP and player.velocity.y > 50.0 and pp.y < s.position.y - 10.0:
				a.dead = true
				aliens_stomped += 1
				player.bounce()
				Game.play_sfx("stomp")
				Effects.burst(_fx, s.position, Color(0.6, 1.0, 0.4), 18, 260.0, 0.6, 1.0, 200.0)
				_pop_coin(s.position + Vector2(0, -40), true)
				s.queue_free()
			elif player.invuln <= 0.0:
				player.take_hit(s.position.x)


# ------------------------------------------------------------------ v0.10: desert (world 9)

func _add_quicksand(x0: float, x1: float) -> void:
	var p := Polygon2D.new()   # a darker, rippling sand patch on the ground strip
	p.name = "Quicksand"
	var pts := PackedVector2Array()
	var n := maxi(2, int((x1 - x0) / 30.0))
	for k in n + 1:
		pts.append(Vector2(x0 + (x1 - x0) * k / n, GY - 6.0 + sin(k * 1.7) * 3.0))
	pts.append(Vector2(x1, GY + 30.0))
	pts.append(Vector2(x0, GY + 30.0))
	p.polygon = pts
	p.color = Color(0.58, 0.4, 0.2)
	p.z_index = 3
	_world.add_child(p)
	var fx := CPUParticles2D.new()   # grains swirling down into the sand
	fx.position = Vector2((x0 + x1) / 2.0, GY - 4.0)
	fx.z_index = 3
	fx.amount = int(clampf((x1 - x0) / 25.0, 6, 40))
	fx.lifetime = 1.2
	fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fx.emission_rect_extents = Vector2((x1 - x0) / 2.0, 3.0)
	fx.direction = Vector2(0, 1)
	fx.spread = 60.0
	fx.gravity = Vector2(0, 30)
	fx.initial_velocity_min = 10.0
	fx.initial_velocity_max = 30.0
	fx.scale_amount_min = 2.0
	fx.scale_amount_max = 4.0
	fx.color = Color(0.5, 0.35, 0.18, 0.8)
	_world.add_child(fx)


func in_quicksand(x: float) -> bool:
	for q in QUICKSAND:
		if x >= float(q[0]) and x <= float(q[1]):
			return true
	return false


func _add_fog() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 4   # over the world, under the vignette (5) and the HUD
	add_child(layer)
	var g := Gradient.new()
	g.set_offset(0, 0.0)
	g.set_color(0, Color(FOG_COLOR, 0.0))
	g.set_offset(1, 1.0)
	g.set_color(1, Color(FOG_COLOR, 1.0))
	g.add_point(0.18, Color(FOG_COLOR, 0.0))
	g.add_point(0.34, Color(FOG_COLOR, 0.97))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 512
	gt.height = 512
	_fog = TextureRect.new()
	_fog.name = "Fog"
	_fog.texture = gt
	_fog.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fog.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var size := FOG_RADIUS / 0.18 * 2.0   # the clear circle (offset 0.18 of the half size) = FOG_RADIUS
	_fog.size = Vector2(size, size)
	_fog.modulate.a = 0.0
	layer.add_child(_fog)


func _tick_desert(delta: float) -> void:
	var pp := player.global_position
	if not QUICKSAND.is_empty():
		var on := player.is_on_floor() and in_quicksand(pp.x) and not finished
		if on:
			sink += delta
			player.speed_mul = 0.45
			if sink >= QUICKSAND_TIME:
				sink = 0.0
				swallowed += 1
				player.take_hit(pp.x)
				spawn_puff(pp, 1.4)
		else:
			sink = maxf(sink - delta * 4.0, 0.0)
			if MUD.is_empty():
				player.speed_mul = 1.0
		player.sprite.offset.y = -100.0 + sink / QUICKSAND_TIME * 60.0   # sinking into the sand (base offset -100)
		if on and int(sink * 10.0) % 4 == 0:
			spawn_puff(pp + Vector2(randf_range(-30, 30), -6), 0.35)
		if on and sink > QUICKSAND_TIME * 0.6 and not _hints_done.has("qs"):
			_hints_done["qs"] = true
			hud.show_toast("داری فرو میری! بپر!", Color(1.0, 0.8, 0.4))
	if _fog != null:
		var want := 0.0
		for f in FOG:
			var d: float = minf(pp.x - float(f[0]), float(f[1]) - pp.x)
			if d > -300.0:
				want = maxf(want, clampf((d + 300.0) / 600.0, 0.0, 1.0))
		_fog_a = move_toward(_fog_a, want, delta * 1.5)
		_fog.modulate.a = _fog_a
		_fog.visible = _fog_a > 0.01
		var sp := player.get_global_transform_with_canvas().origin + Vector2(0, -90)
		_fog.position = sp - _fog.size / 2.0
	if _glow_layer != null:
		_tick_glow(delta)


# ------------------------------------------------------------------ v0.11: stoplights (level 29)

## state of a crossing at its own clock: "green", "amber" or "red"
func stop_state(sl: Dictionary) -> String:
	var u := fmod(float(sl.t), float(sl.period))
	if u < float(sl.green):
		return "green"
	if u < float(sl.green) + STOP_AMBER:
		return "amber"
	return "red"


func _add_stoplight(d: Array) -> void:
	var x0 := float(d[0])
	var x1 := float(d[1])
	var root := Node2D.new()
	root.position = Vector2(x0 - 50.0, GY)
	root.z_index = 1
	var pole := Polygon2D.new()
	pole.polygon = PackedVector2Array([Vector2(-6, 0), Vector2(6, 0), Vector2(6, -250), Vector2(-6, -250)])
	pole.color = Color(0.25, 0.27, 0.3)
	root.add_child(pole)
	var box := Polygon2D.new()
	box.polygon = PackedVector2Array([Vector2(-26, -360), Vector2(26, -360), Vector2(26, -236), Vector2(-26, -236)])
	box.color = Color(0.12, 0.13, 0.15)
	root.add_child(box)
	var lamps: Array = []
	var cols := [Color(1, 0.2, 0.15), Color(1, 0.75, 0.1), Color(0.2, 0.95, 0.35)]
	for i in 3:
		var l := Polygon2D.new()
		var pts := PackedVector2Array()
		for k in 16:
			pts.append(Vector2(cos(k * TAU / 16), sin(k * TAU / 16)) * 15)
		l.polygon = pts
		l.color = cols[i]
		l.position = Vector2(0, -340 + i * 40)
		root.add_child(l)
		lamps.append(l)
	# zebra stripes on the crossing
	var zx := x0
	while zx < x1 - 20.0:
		var z := Polygon2D.new()
		z.polygon = PackedVector2Array([Vector2(zx, GY - 4), Vector2(zx + 36, GY - 4), Vector2(zx + 36, GY + 6), Vector2(zx, GY + 6)])
		z.color = Color(1, 1, 1, 0.8)
		z.z_index = 1
		_world.add_child(z)
		zx += 72.0
	_world.add_child(root)
	var cars: Array = []
	for i in 2:
		var car := Sprite2D.new()
		car.texture = load("res://assets/sprites/goal_pars.png" if i == 0 else "res://assets/sprites/truck.png")
		car.position = Vector2(x1, GY - car.texture.get_height() / 2.0 + 6.0)
		car.z_index = 3
		car.visible = false
		_world.add_child(car)
		cars.append(car)
	root.add_to_group("stoplights")
	_stoplights.append({"x0": x0, "x1": x1, "period": float(d[2]), "green": float(d[3]), "t": float(d[4]), "lamps": lamps, "cars": cars})


func _tick_stoplights(delta: float) -> void:
	var pp := player.global_position
	for sl in _stoplights:
		sl.t = float(sl.t) + delta
		var st := stop_state(sl)
		var on: int = {"red": 0, "amber": 1, "green": 2}[st]
		for i in 3:
			sl.lamps[i].modulate = Color(1, 1, 1, 1) if i == on else Color(0.25, 0.25, 0.25, 1)
		if st == "amber":
			sl.lamps[1].modulate.a = 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
		var red_t := fmod(float(sl.t), float(sl.period)) - float(sl.green) - STOP_AMBER
		var w := float(sl.x1) - float(sl.x0) + 400.0
		for i in sl.cars.size():
			var car: Sprite2D = sl.cars[i]
			car.visible = st == "red"
			if car.visible:
				car.position.x = float(sl.x1) + 200.0 - fmod(red_t * 1100.0 + i * w * 0.5, w)
		if st == "red" and player.invuln <= 0.0 and not finished:
			if pp.x > float(sl.x0) - 10.0 and pp.x < float(sl.x1) + 10.0 and pp.y > GY - STOP_SAFE_H:
				player.take_hit(float(sl.x1) + 200.0)   # knocked back toward the curb you came from... or past


# ------------------------------------------------------------------ v0.11: cable car (level 30)

func _add_gondola(x0: float, t0: float, x1: float, t1: float, secs: float) -> void:
	var cable := Line2D.new()
	var d := Vector2(x1 - x0, t1 - t0).normalized()
	cable.points = PackedVector2Array([Vector2(x0, t0 - CABLE_H) - d * 160.0, Vector2(x1, t1 - CABLE_H) + d * 160.0])
	cable.width = 4.0
	cable.default_color = Color(0.2, 0.2, 0.22)
	cable.z_index = 1
	_world.add_child(cable)
	for e in [[x0, t0], [x1, t1]]:   # pylon heads at both ends
		var head := Polygon2D.new()
		var ex: float = e[0]
		var ey: float = e[1] - CABLE_H
		var off := -d * 160.0 if e[0] == x0 else d * 160.0
		head.polygon = PackedVector2Array([Vector2(-22, -14), Vector2(22, -14), Vector2(22, 14), Vector2(-22, 14)])
		head.position = Vector2(ex, ey) + off
		head.color = Color(0.85, 0.55, 0.1)
		head.z_index = 1
		_world.add_child(head)
	var g := AnimatableBody2D.new()
	g.sync_to_physics = true
	g.position = Vector2(x0, t0)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(200, 20)
	cs.shape = r
	cs.position = Vector2(0, 10)
	cs.one_way_collision = true
	g.add_child(cs)
	var red := Color(0.82, 0.16, 0.14)
	var parts := [
		[Vector2(-104, 0), Vector2(104, 0), Vector2(104, 26), Vector2(-104, 26), red],          # floor
		[Vector2(-104, -150), Vector2(-92, -150), Vector2(-92, 0), Vector2(-104, 0), red],     # posts
		[Vector2(92, -150), Vector2(104, -150), Vector2(104, 0), Vector2(92, 0), red],
		[Vector2(-112, -166), Vector2(112, -166), Vector2(104, -150), Vector2(-104, -150), Color(0.95, 0.92, 0.85)],   # roof
		[Vector2(-4, -CABLE_H), Vector2(4, -CABLE_H), Vector2(4, -166), Vector2(-4, -166), Color(0.2, 0.2, 0.22)],      # hanger
		[Vector2(-92, -140), Vector2(92, -140), Vector2(92, -60), Vector2(-92, -60), Color(0.7, 0.88, 1.0, 0.25)],     # glass
	]
	for pt in parts:
		var poly := Polygon2D.new()
		poly.polygon = PackedVector2Array([pt[0], pt[1], pt[2], pt[3]])
		poly.color = pt[4]
		g.add_child(poly)
	g.z_index = 1
	_world.add_child(g)
	g.add_to_group("carts")
	g.add_to_group("gondolas")
	var tw := g.create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tw.tween_property(g, "position", Vector2(x1, t1), secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.8)
	tw.tween_property(g, "position", Vector2(x0, t0), secs).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_interval(0.8)


# ------------------------------------------------------------------ v0.11: travertine slides (level 31)

func slide_at(x: float) -> Array:
	for sd in SLIDES:
		if x >= float(sd[0]) and x <= float(sd[2]):
			return sd
	return []


func slide_top(sd: Array, x: float) -> float:
	return lerpf(float(sd[1]), float(sd[3]), (x - float(sd[0])) / (float(sd[2]) - float(sd[0])))


func _add_slide(x0: float, t0: float, x1: float, t1: float) -> void:
	var body := StaticBody2D.new()
	var cp := CollisionPolygon2D.new()
	cp.polygon = PackedVector2Array([Vector2(x0, t0), Vector2(x1, t1), Vector2(x1, GY + 60), Vector2(x0, GY + 60)])
	body.add_child(cp)
	_world.add_child(body)
	var rock := Polygon2D.new()
	rock.polygon = cp.polygon
	rock.color = Color(0.96, 0.95, 0.9)
	rock.z_index = 1
	_world.add_child(rock)
	for k in 3:   # soft cream bands on the terrace face
		var band := Line2D.new()
		var dy := 60.0 + k * 70.0
		band.points = PackedVector2Array([Vector2(x0 + 10, minf(t0 + dy, GY)), Vector2(x1 - 10, minf(t1 + dy, GY + 40))])
		band.width = 6.0
		band.default_color = Color(0.88, 0.84, 0.74)
		band.z_index = 1
		_world.add_child(band)
	var water := Line2D.new()
	water.points = PackedVector2Array([Vector2(x0, t0 + 3), Vector2(x1, t1 + 3)])
	water.width = 8.0
	water.default_color = Color(0.45, 0.82, 0.95, 0.85)
	water.z_index = 1
	_world.add_child(water)


# ------------------------------------------------------------------ v0.11: earthquake walls (level 32)

func quake_state(q: Dictionary) -> String:
	var u := fmod(float(q.t), float(q.period))
	var down0 := float(q.period) - QUAKE_DOWN
	if u >= down0:
		return "down"
	if u >= down0 - QUAKE_WARN:
		return "warn"
	return "up"


func _add_quake_wall(d: Array) -> void:
	var x0 := float(d[0])
	var x1 := float(d[1])
	var top := float(d[2])
	var body := StaticBody2D.new()
	body.position = Vector2((x0 + x1) / 2.0, top + QUAKE_THICK / 2.0)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(x1 - x0, QUAKE_THICK)
	cs.shape = r
	body.add_child(cs)
	_world.add_child(body)
	var spr := Sprite2D.new()
	spr.texture = load(WALL_TEX)
	spr.centered = false
	spr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	spr.region_enabled = true
	spr.region_rect = Rect2(0, 0, x1 - x0, QUAKE_THICK)
	spr.position = Vector2(x0, top)
	spr.modulate = Color(0.95, 0.85, 0.75)
	spr.z_index = 1
	_world.add_child(spr)
	for cx in [x0 + (x1 - x0) * 0.3, x0 + (x1 - x0) * 0.7]:   # cracks
		var c := Line2D.new()
		c.points = PackedVector2Array([Vector2(cx, top + 4), Vector2(cx + 12, top + 30), Vector2(cx - 6, top + 55), Vector2(cx + 8, top + 84)])
		c.width = 3.0
		c.default_color = Color(0.25, 0.18, 0.12)
		spr.add_child(c)
		c.position = -spr.position
	var dust := CPUParticles2D.new()
	dust.position = Vector2((x0 + x1) / 2.0, top)
	dust.amount = 26
	dust.lifetime = 0.9
	dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	dust.emission_rect_extents = Vector2((x1 - x0) / 2.0, 6)
	dust.direction = Vector2(0, 1)
	dust.spread = 30.0
	dust.initial_velocity_min = 20.0
	dust.initial_velocity_max = 70.0
	dust.gravity = Vector2(0, 260)
	dust.scale_amount_min = 4.0
	dust.scale_amount_max = 9.0
	dust.color = Color(0.8, 0.7, 0.55, 0.8)
	dust.emitting = false
	dust.z_index = 2
	_world.add_child(dust)
	body.add_to_group("quake_walls")
	_quakes.append({"x0": x0, "x1": x1, "top": top, "period": float(d[3]), "t": float(d[4]), "body": body, "cs": cs, "spr": spr, "dust": dust, "state": "up"})


func _tick_quakes(delta: float) -> void:
	var rumble := false
	for q in _quakes:
		q.t = float(q.t) + delta
		var st := quake_state(q)
		var near := absf(player.global_position.x - (float(q.x0) + float(q.x1)) / 2.0) < 900.0
		q.dust.emitting = st == "warn" or (st == "down" and q.state == "warn")
		if st == "warn":
			q.spr.position = Vector2(float(q.x0) + sin(Time.get_ticks_msec() * 0.09) * 4.0, float(q.top))
			rumble = rumble or near
		elif st == "down":
			if q.state != "down":
				q.cs.set_deferred("disabled", true)
				var tw: Tween = q.spr.create_tween()
				tw.tween_property(q.spr, "position:y", float(q.top) + 260.0, 0.45).set_ease(Tween.EASE_IN)
				tw.parallel().tween_property(q.spr, "modulate:a", 0.0, 0.45)
		else:
			if q.state != "up":
				q.cs.set_deferred("disabled", false)
				q.spr.position = Vector2(float(q.x0), float(q.top))
				q.spr.modulate.a = 0.0
				q.spr.create_tween().tween_property(q.spr, "modulate:a", 1.0, 0.3)
		q.state = st
	if rumble:
		shake(3.0)


# ------------------------------------------------------------------ v0.11: water wheels (level 33)

## Floor centre of bucket k of wheel w (Dictionary from _wheels) at the wheel's current time.
func wheel_bucket_pos(w: Dictionary, k: int) -> Vector2:
	var a := TAU * float(w.t) / float(w.period) + TAU * k / float(w.n)
	return Vector2(float(w.cx) + float(w.r) * cos(a), float(w.cy) + float(w.r) * sin(a))


## Angle (0..TAU, 0 = rightmost, PI/2 = bottom, PI = leftmost, 3PI/2 = top) of bucket k.
func wheel_bucket_angle(w: Dictionary, k: int) -> float:
	return fposmod(TAU * float(w.t) / float(w.period) + TAU * k / float(w.n), TAU)


## The bucket body Naghi stands on, or null.
func bucket_under_player() -> Node2D:
	if not player.is_on_floor():
		return null
	for w in _wheels:
		for b in w.buckets:
			if absf(player.global_position.x - b.global_position.x) < WHEEL_BUCKET_W / 2.0 + 20.0 and absf(player.global_position.y - b.global_position.y) < 16.0:   # v0.11.1: 10 -> 16 (a faster bucket leads its rider by a tick)
				return b
	return null


## v0.12: true while x is on the launching top part of a ramp (player.gd asks, on the floor only).
func ramp_boost(x: float) -> bool:
	for rp in RAMPS:
		var top_x := float(rp[0]) + float(rp[1])
		if x >= top_x - RAMP_LAUNCH_W and x <= top_x + 8.0:
			return true
	return false


func _add_ramp(x: float, w: float, h: float) -> void:
	var body := StaticBody2D.new()
	body.name = "Ramp"
	body.add_to_group("ramps")
	var cp := CollisionPolygon2D.new()
	var poly := PackedVector2Array([Vector2(x, GY + 20.0), Vector2(x, GY), Vector2(x + w, GY - h), Vector2(x + w, GY + 20.0)])
	cp.polygon = poly
	body.add_child(cp)
	_world.add_child(body)
	var wood := Polygon2D.new()   # a cartoon plank wedge on two trestles
	wood.polygon = PackedVector2Array([Vector2(x, GY + 2.0), Vector2(x + w, GY - h), Vector2(x + w, GY - h + 16.0), Vector2(x + 18.0, GY + 2.0)])
	wood.color = Color(0.72, 0.5, 0.28)
	wood.z_index = 3
	_world.add_child(wood)
	for k in 5:
		var ln := Line2D.new()
		var f := (k + 1) / 6.0
		ln.add_point(Vector2(x + w * f, GY - h * f))
		ln.add_point(Vector2(x + w * f, GY - h * f + 16.0))
		ln.width = 3.0
		ln.default_color = Color(0.45, 0.3, 0.16)
		ln.z_index = 3
		_world.add_child(ln)
	for f in [0.5, 0.95]:
		var leg := Line2D.new()
		leg.add_point(Vector2(x + w * f, GY - h * f + 14.0))
		leg.add_point(Vector2(x + w * f, GY + 2.0))
		leg.width = 8.0
		leg.default_color = Color(0.5, 0.34, 0.18)
		leg.z_index = 2
		_world.add_child(leg)
	var edge := Line2D.new()   # a bright painted lip at the launch end
	edge.add_point(Vector2(x + w - RAMP_LAUNCH_W, GY - h * (1.0 - RAMP_LAUNCH_W / w) - 2.0))
	edge.add_point(Vector2(x + w, GY - h - 2.0))
	edge.width = 6.0
	edge.default_color = Color(1.0, 0.8, 0.2)
	edge.z_index = 4
	_world.add_child(edge)


func _over_ground(x: float) -> bool:
	for seg in GROUND:
		if x >= float(seg[0]) and x <= float(seg[1]):
			return true
	return false


func _add_wheel(d: Array) -> void:
	var cx := float(d[0])
	var cy := float(d[1])
	var r := float(d[2])
	var n := int(d[3])
	var period := float(d[4])
	var wood := Color(0.45, 0.28, 0.14)
	var wood_dark := Color(0.3, 0.18, 0.09)
	var stone := Color(0.86, 0.72, 0.5)
	var pier := Polygon2D.new()   # stone pier carrying the axle
	pier.polygon = PackedVector2Array([Vector2(cx - 34, cy - 10), Vector2(cx + 34, cy - 10), Vector2(cx + 70, GY + 240), Vector2(cx - 70, GY + 240)])
	pier.color = stone
	pier.z_index = -1
	_world.add_child(pier)
	for k in 4:   # stone courses on the pier
		var ln := Line2D.new()
		var yy := cy + 40.0 + k * ((GY + 200.0 - cy) / 4.0)
		var hw := lerpf(34.0, 70.0, (yy - cy) / (GY + 240.0 - cy))
		ln.points = PackedVector2Array([Vector2(cx - hw, yy), Vector2(cx + hw, yy)])
		ln.width = 3.0
		ln.default_color = stone.darkened(0.25)
		ln.z_index = -1
		_world.add_child(ln)
	var spin := Node2D.new()
	spin.position = Vector2(cx, cy)
	spin.z_index = 0
	_world.add_child(spin)
	for rr in [r - 18.0, r + 6.0]:   # double rim
		var rim := Line2D.new()
		var pts := PackedVector2Array()
		for k in 49:
			pts.append(Vector2(cos(k * TAU / 48.0), sin(k * TAU / 48.0)) * rr)
		rim.points = pts
		rim.width = 9.0
		rim.default_color = wood
		spin.add_child(rim)
	var spokes := maxi(8, n * 2)
	for k in spokes:   # spokes
		var sp := Line2D.new()
		var a := k * TAU / spokes
		sp.points = PackedVector2Array([Vector2.ZERO, Vector2(cos(a), sin(a)) * (r - 14.0)])
		sp.width = 7.0
		sp.default_color = wood_dark
		spin.add_child(sp)
	for k in spokes * 2:   # little paddles on the rim
		var pd := Polygon2D.new()
		pd.polygon = PackedVector2Array([Vector2(-7, -14), Vector2(7, -14), Vector2(7, 14), Vector2(-7, 14)])
		pd.color = wood.lightened(0.1)
		var a := k * TAU / (spokes * 2)
		pd.position = Vector2(cos(a), sin(a)) * (r + 14.0)
		pd.rotation = a
		spin.add_child(pd)
	var hub := Polygon2D.new()
	var hp := PackedVector2Array()
	for k in 12:
		hp.append(Vector2(cos(k * TAU / 12.0), sin(k * TAU / 12.0)) * 30.0)
	hub.polygon = hp
	hub.color = wood_dark
	hub.position = Vector2(cx, cy)
	hub.z_index = 0
	_world.add_child(hub)
	var buckets: Array = []
	for k in n:
		var b := AnimatableBody2D.new()
		b.sync_to_physics = true
		var cs := CollisionShape2D.new()
		var rs := RectangleShape2D.new()
		rs.size = Vector2(WHEEL_BUCKET_W, 20)
		cs.shape = rs
		cs.position = Vector2(0, 10)
		cs.one_way_collision = true
		b.add_child(cs)
		var box := Polygon2D.new()   # the wooden trough under the floor
		box.polygon = PackedVector2Array([Vector2(-WHEEL_BUCKET_W / 2.0 - 4, 0), Vector2(WHEEL_BUCKET_W / 2.0 + 4, 0), Vector2(WHEEL_BUCKET_W / 2.0 - 10, 40), Vector2(-WHEEL_BUCKET_W / 2.0 + 10, 40)])
		box.color = wood.lightened(0.15)
		b.add_child(box)
		var lip := Line2D.new()
		lip.points = PackedVector2Array([Vector2(-WHEEL_BUCKET_W / 2.0 - 6, 2), Vector2(WHEEL_BUCKET_W / 2.0 + 6, 2)])
		lip.width = 7.0
		lip.default_color = wood_dark
		lip.name = "Lip"
		b.add_child(lip)
		var water := Line2D.new()   # a little water sloshing in the trough
		water.points = PackedVector2Array([Vector2(-WHEEL_BUCKET_W / 2.0 + 12, 30), Vector2(WHEEL_BUCKET_W / 2.0 - 12, 30)])
		water.width = 8.0
		water.default_color = Color(0.45, 0.78, 0.92, 0.85)
		b.add_child(water)
		for sx in [-1.0, 1.0]:   # iron hangers to the rim
			var hg := Line2D.new()
			hg.points = PackedVector2Array([Vector2(sx * (WHEEL_BUCKET_W / 2.0 - 4), 0), Vector2(sx * 22.0, -26)])
			hg.width = 3.0
			hg.default_color = Color(0.25, 0.22, 0.2)
			b.add_child(hg)
		b.z_index = 1
		_world.add_child(b)
		b.add_to_group("wheel_buckets")
		buckets.append(b)
	var drip := CPUParticles2D.new()   # water pouring off the climbing side
	drip.position = Vector2(cx - r * 0.7, cy - r * 0.3)
	drip.amount = 18
	drip.lifetime = 0.8
	drip.direction = Vector2(0, 1)
	drip.spread = 8.0
	drip.initial_velocity_min = 40.0
	drip.initial_velocity_max = 90.0
	drip.gravity = Vector2(0, 600)
	drip.scale_amount_min = 3.0
	drip.scale_amount_max = 5.0
	drip.color = Color(0.7, 0.9, 1.0, 0.8)
	drip.z_index = 1
	_world.add_child(drip)
	var w := {"cx": cx, "cy": cy, "r": r, "n": n, "period": period, "t": float(d[5]) if d.size() > 5 else 0.0, "spin": spin, "buckets": buckets,
		"river": not _over_ground(cx), "wood": wood_dark}
	_wheels.append(w)
	_place_wheel(w)
	for b in buckets:
		b.reset_physics_interpolation()


func _place_wheel(w: Dictionary) -> void:
	w.spin.rotation = TAU * float(w.t) / float(w.period)
	for k in w.buckets.size():
		w.buckets[k].position = wheel_bucket_pos(w, k)
		if w.get("river", false):   # v0.11.1: the bucket's lip shows when to board / ride / step off
			var lip: Line2D = w.buckets[k].get_node("Lip")
			match wheel_bucket_mark(w, k):
				"ride":
					lip.default_color = WHEEL_RIDE_COLOR
				"off":
					var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.018)
					lip.default_color = WHEEL_OFF_COLOR.lerp(Color(1.0, 0.95, 0.6), pulse * 0.5)
				_:
					lip.default_color = w.wood


## v0.11.1 river-wheel marker: "ride" (green lip) from the moment the bucket climbs out of the water on
## the near bank over the top until its far side comes down to WHEEL_OFF_ANGLE; then "off" (a pulsing
## orange lip: step off onto the far bank now) until it reaches the water; "wet" (plain wood) under water.
const WHEEL_RIDE_COLOR := Color(0.35, 0.95, 0.35)
const WHEEL_OFF_COLOR := Color(1.0, 0.55, 0.1)
const WHEEL_OFF_ANGLE := TAU - 0.5
func wheel_bucket_mark(w: Dictionary, k: int) -> String:
	var a := wheel_bucket_angle(w, k)
	var dip := asin(clampf((GY + WHEEL_DUNK - float(w.cy)) / float(w.r), -1.0, 1.0))   # angle where it dunks
	if a >= PI - dip and a < WHEEL_OFF_ANGLE:
		return "ride"
	if a >= WHEEL_OFF_ANGLE or a < dip:
		return "off"
	return "wet"


func _tick_wheels(delta: float) -> void:
	for w in _wheels:
		w.t = fmod(float(w.t) + delta, float(w.period))
		_place_wheel(w)
	# a rider carried down into the river is dunked: a fall
	var b := bucket_under_player()
	if b != null and b.global_position.y > GY + WHEEL_DUNK and not _over_ground(b.global_position.x) and player.controls_enabled:
		wheel_dunks += 1
		Effects.burst(_fx, player.global_position, Color(0.6, 0.85, 1.0), 24, 300.0, 0.6, 1.0, 300.0)
		Game.play_sfx("stomp", 0.0, -4.0, 0.6)
		hud.show_toast("شلپ! رفتی تو رودخونه", Color(0.6, 0.85, 1.0))
		player.fell_in_pit()


# ------------------------------------------------------------------ v0.11: the tide (level 34)

## The tide dict (from _tides) whose bay holds x, or {}.
func tide_of(x: float) -> Dictionary:
	for td in _tides:
		if x >= float(td.x0) and x <= float(td.x1):
			return td
	return {}


## Water surface y at x: the tide's current level in a tidal bay, else SEA_SURFACE.
func sea_surface_at(x: float) -> float:
	var td := tide_of(x)
	return SEA_SURFACE if td.is_empty() else float(td.y)


## 0..1 through the tide's period (0 = high water just reached).
func tide_phase(td: Dictionary) -> float:
	return fposmod(tide_clock + float(td.phase), float(td.period)) / float(td.period)


## Surface y of a tide at its current phase (smooth ebb and flood between flat high and low water).
func tide_level(td: Dictionary) -> float:
	var f := tide_phase(td)
	var k := 0.0   # 0 = high water, 1 = low water
	var a := TIDE_HIGH_HOLD
	var b := a + TIDE_FALL
	var c := b + TIDE_LOW_HOLD
	if f < a:
		k = 0.0
	elif f < b:
		k = smoothstep(0.0, 1.0, (f - a) / TIDE_FALL)
	elif f < c:
		k = 1.0
	else:
		k = 1.0 - smoothstep(0.0, 1.0, (f - c) / (1.0 - c))
	return lerpf(float(td.high), float(td.low), k)


## "high", "falling", "low", "turning" (low water, the flood starts within TIDE_WARN s), "rising".
func tide_state(td: Dictionary) -> String:
	var f := tide_phase(td)
	var a := TIDE_HIGH_HOLD
	var b := a + TIDE_FALL
	var c := b + TIDE_LOW_HOLD
	if f < a:
		return "high"
	if f < b:
		return "falling"
	if f < c:
		return "turning" if (c - f) * float(td.period) <= TIDE_WARN else "low"
	return "rising"


## Seconds of low water left before the flood starts (0 when it is not low water).
func tide_low_left(td: Dictionary) -> float:
	var f := tide_phase(td)
	var b := TIDE_HIGH_HOLD + TIDE_FALL
	var c := b + TIDE_LOW_HOLD
	if f < b or f >= c:
		return 0.0
	return (c - f) * float(td.period)


## Floor under x inside a tidal bay: a sandbar top, else the sea bed (the test bot hops by it).
func tide_floor_y(x: float) -> float:
	for sb in SANDBARS:
		if x >= float(sb[0]) and x <= float(sb[1]):
			return float(sb[2])
	return SEA_BED


## Advance the tides (each tide keeps its last move in td.dy).
func _tick_tides(delta: float) -> void:
	tide_clock += delta
	_place_tides()


## Move the water, the painting, the foam and the rafts to the tides' current levels.
func _place_tides() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for td in _tides:
		var y := tide_level(td)
		td["dy"] = y - float(td.y)
		td.y = y
		var st := tide_state(td)
		if st == "turning" and td.state != "turning" and player != null and int(td.warned) < 2 \
				and player.global_position.x > float(td.x0) - 900.0 and player.global_position.x < float(td.x1):
			td.warned = int(td.warned) + 1
			if hud != null:
				hud.show_toast("مد داره میاد! آب بالا میاد", Color(0.7, 0.95, 1.0))
		td.state = st
	for sz in _seas:
		if sz.tide.is_empty():
			continue
		var td: Dictionary = sz.tide
		var y: float = td.y
		var back: Sprite2D = sz.back
		var sc: float = back.scale.y
		back.position.y = y
		back.region_rect = Rect2(0, (y - SEA_SURFACE) / sc, back.region_rect.size.x, (SEA_BED + 60.0 - y) / sc)
		var water: Polygon2D = sz.water
		water.polygon = PackedVector2Array([Vector2(sz.x0, y), Vector2(sz.x1, y), Vector2(sz.x1, SEA_BED + 120.0), Vector2(sz.x0, SEA_BED + 120.0)])
		var ln: Line2D = sz.line
		var warn: bool = td.state == "turning" or td.state == "rising"
		ln.width = 6.0 + (8.0 + 4.0 * sin(t * 10.0) if warn else 0.0)
		ln.default_color = Color(1, 1, 1, 0.75 + 0.25 * sin(t * 10.0)) if td.state == "turning" else (Color(1, 1, 1, 0.95) if warn else Color(0.85, 0.97, 1.0, 0.85))
		var foam: CPUParticles2D = sz.foam
		if foam != null:
			foam.position.y = y - 4.0
			foam.emitting = warn
	for r in _rafts:
		var td := tide_of(float(r.x))
		var sy: float = SEA_SURFACE if td.is_empty() else float(td.y)
		var top := minf(sy - 12.0 + sin(t * 1.8 + float(r.x)) * 3.0, float(r.rest))
		var body: AnimatableBody2D = r.body
		body.position = Vector2(float(r.x), top)


## The bay wall behind the water: wet sand and rock, a dark weed line at high water and pale
## barnacles between high and low water (it shows only when the tide is out). Also a striped tide pole.
func _add_tide_wall(x0: float, x1: float, td: Dictionary) -> void:
	var wall := Polygon2D.new()
	wall.name = "TideWall"
	wall.polygon = PackedVector2Array([Vector2(x0, GY - 10.0), Vector2(x1, GY - 10.0), Vector2(x1, SEA_BED + 60.0), Vector2(x0, SEA_BED + 60.0)])
	wall.vertex_colors = PackedColorArray([Color(0.62, 0.52, 0.38), Color(0.62, 0.52, 0.38), Color(0.36, 0.3, 0.24), Color(0.36, 0.3, 0.24)])
	wall.z_index = 0
	_world.add_child(wall)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(x0)
	var hi := float(td.high)
	var lo := float(td.low)
	var weed := Line2D.new()   # high-water mark
	weed.points = PackedVector2Array([Vector2(x0, hi + 6.0), Vector2(x1, hi + 6.0)])
	weed.width = 14.0
	weed.default_color = Color(0.22, 0.32, 0.16, 0.85)
	weed.z_index = 0
	_world.add_child(weed)
	var wet := Polygon2D.new()   # darker wet band between high and low water
	wet.polygon = PackedVector2Array([Vector2(x0, hi + 13.0), Vector2(x1, hi + 13.0), Vector2(x1, lo), Vector2(x0, lo)])
	wet.color = Color(0.2, 0.18, 0.14, 0.25)
	wet.z_index = 0
	_world.add_child(wet)
	var n := int((x1 - x0) / 90.0)
	for k in n:   # barnacles
		var b := Polygon2D.new()
		var r := rng.randf_range(4.0, 9.0)
		var pts := PackedVector2Array()
		for j in 8:
			pts.append(Vector2(cos(j * TAU / 8.0), sin(j * TAU / 8.0) * 0.7) * r)
		b.polygon = pts
		b.color = Color(0.88, 0.85, 0.76, 0.8)
		b.position = Vector2(rng.randf_range(x0 + 20.0, x1 - 20.0), rng.randf_range(hi + 30.0, lo - 10.0))
		b.z_index = 0
		_world.add_child(b)
	var pole := Node2D.new()   # tide pole: red and white bands, the water climbs and drops along it
	pole.name = "TidePole"
	pole.position = Vector2(x0 + 60.0, SEA_BED)
	pole.z_index = 2
	_world.add_child(pole)
	var ptop := hi - 140.0
	var yy := 0.0
	var band := 0
	while SEA_BED - yy > ptop:
		var seg := Polygon2D.new()
		var h := minf(50.0, SEA_BED - yy - ptop)
		seg.polygon = PackedVector2Array([Vector2(-9, -yy), Vector2(9, -yy), Vector2(9, -yy - h), Vector2(-9, -yy - h)])
		seg.color = Color(0.86, 0.2, 0.16) if band % 2 == 0 else Color(0.97, 0.95, 0.9)
		pole.add_child(seg)
		yy += 50.0
		band += 1
	var cap := Polygon2D.new()
	cap.polygon = PackedVector2Array([Vector2(-14, -yy), Vector2(14, -yy), Vector2(0, -yy - 22)])
	cap.color = Color(0.45, 0.28, 0.14)
	pole.add_child(cap)


func _tide_foam(x0: float, x1: float) -> CPUParticles2D:
	var fx := CPUParticles2D.new()   # white foam spray along the surface while the flood comes
	fx.position = Vector2((x0 + x1) / 2.0, SEA_SURFACE)
	fx.z_index = 8
	fx.amount = int(clampf((x1 - x0) / 25.0, 20, 140))
	fx.lifetime = 0.7
	fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fx.emission_rect_extents = Vector2((x1 - x0) / 2.0, 4.0)
	fx.direction = Vector2(0, -1)
	fx.spread = 35.0
	fx.gravity = Vector2(0, 500)
	fx.initial_velocity_min = 60.0
	fx.initial_velocity_max = 160.0
	fx.scale_amount_min = 3.0
	fx.scale_amount_max = 7.0
	fx.color = Color(1, 1, 1, 0.85)
	fx.emitting = false
	_world.add_child(fx)
	return fx


func _add_sandbar(x0: float, x1: float, top: float) -> void:
	_add_solid(Vector2((x0 + x1) / 2.0, (top + SEA_BED + 20.0) / 2.0), Vector2(x1 - x0, SEA_BED + 20.0 - top))
	var bar := Polygon2D.new()
	bar.name = "Sandbar"
	bar.polygon = PackedVector2Array([Vector2(x0, SEA_BED + 20.0), Vector2(x0, top + 14.0), Vector2(x0 + 14.0, top), Vector2(x1 - 14.0, top), Vector2(x1, top + 14.0), Vector2(x1, SEA_BED + 20.0)])
	bar.vertex_colors = PackedColorArray([Color(0.55, 0.45, 0.3), Color(0.9, 0.8, 0.56), Color(0.93, 0.84, 0.6), Color(0.93, 0.84, 0.6), Color(0.9, 0.8, 0.56), Color(0.55, 0.45, 0.3)])
	bar.z_index = 1
	_world.add_child(bar)
	var crest := Line2D.new()   # damp ripple-marked crest
	crest.points = PackedVector2Array([Vector2(x0 + 14.0, top + 3.0), Vector2(x1 - 14.0, top + 3.0)])
	crest.width = 6.0
	crest.default_color = Color(0.98, 0.92, 0.72)
	crest.z_index = 1
	_world.add_child(crest)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(x0 * 7.0 + top)
	for k in maxi(1, int((x1 - x0) / 110.0)):   # shells and weed tufts
		var sx := rng.randf_range(x0 + 25.0, x1 - 25.0)
		if k % 2 == 0:
			var sh := Polygon2D.new()
			sh.polygon = PackedVector2Array([Vector2(-9, 0), Vector2(-5, -9), Vector2(0, -12), Vector2(5, -9), Vector2(9, 0)])
			sh.color = Color(1.0, 0.82, 0.78) if k % 4 == 0 else Color(0.98, 0.95, 0.88)
			sh.position = Vector2(sx, top + 6.0)
			sh.z_index = 1
			_world.add_child(sh)
		else:
			for j in 3:
				var wd := Line2D.new()
				wd.points = PackedVector2Array([Vector2(sx + j * 6.0, top + 4.0), Vector2(sx + j * 6.0 + (j - 1) * 5.0, top - 16.0 - j * 4.0)])
				wd.width = 4.0
				wd.default_color = Color(0.3, 0.55, 0.25)
				wd.z_index = 1
				_world.add_child(wd)


func _add_raft(x: float, rest: float) -> void:
	var b := AnimatableBody2D.new()
	b.name = "Raft"
	b.sync_to_physics = true
	var cs := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = Vector2(RAFT_W, 20)
	cs.shape = rs
	cs.position = Vector2(0, 10)
	cs.one_way_collision = true
	b.add_child(cs)
	var wood := Color(0.55, 0.36, 0.18)
	for k in 5:   # five logs side by side
		var lg := Polygon2D.new()
		var lx := -RAFT_W / 2.0 + k * RAFT_W / 5.0
		lg.polygon = PackedVector2Array([Vector2(lx + 2, 0), Vector2(lx + RAFT_W / 5.0 - 2, 0), Vector2(lx + RAFT_W / 5.0 - 2, 30), Vector2(lx + 2, 30)])
		lg.vertex_colors = PackedColorArray([wood.lightened(0.2), wood.lightened(0.1), wood.darkened(0.3), wood.darkened(0.2)])
		b.add_child(lg)
	for rx in [-RAFT_W / 2.0 + 30.0, RAFT_W / 2.0 - 30.0]:   # rope lashings
		var rope := Line2D.new()
		rope.points = PackedVector2Array([Vector2(rx, -1), Vector2(rx, 31)])
		rope.width = 6.0
		rope.default_color = Color(0.85, 0.75, 0.5)
		b.add_child(rope)
	b.z_index = 2
	_world.add_child(b)
	b.add_to_group("rafts")
	_rafts.append({"body": b, "x": x, "rest": rest})
	b.position = Vector2(x, rest)
	b.reset_physics_interpolation()


# ------------------------------------------------------------------ v0.11: sea cave (level 35)

## The air pocket around a swimmer at pos (his head under the dome, the sea outside above its line), or {}.
func pocket_at(pos: Vector2) -> Dictionary:
	for pk in _pockets:
		if pos.x >= float(pk.x0) and pos.x <= float(pk.x1) and pos.y - 160.0 > float(pk.roof) - 40.0 \
				and sea_surface_at(pos.x) < float(pk.line):
			return pk
	return {}


func _add_air_pocket(d: Array) -> void:
	var x0 := float(d[0])
	var x1 := float(d[1])
	var roof := float(d[2])
	var line := float(d[3])
	var air := Polygon2D.new()   # pale, glittering air under the dome (over the water tint)
	air.name = "AirPocket"
	air.polygon = PackedVector2Array([Vector2(x0, roof), Vector2(x1, roof), Vector2(x1, line), Vector2(x0, line)])
	air.vertex_colors = PackedColorArray([Color(0.75, 0.9, 1.0, 0.18), Color(0.75, 0.9, 1.0, 0.18), Color(0.9, 0.98, 1.0, 0.42), Color(0.9, 0.98, 1.0, 0.42)])
	air.z_index = 7
	_world.add_child(air)
	var ripple := Line2D.new()   # the pocket's own water line
	ripple.width = 5.0
	ripple.default_color = Color(0.92, 0.99, 1.0, 0.9)
	var n := maxi(2, int((x1 - x0) / 30.0))
	for k in n + 1:
		ripple.add_point(Vector2(x0 + (x1 - x0) * k / n, line))
	air.add_child(ripple)
	ripple.position = Vector2.ZERO
	for k in 3:   # drops falling from the dome
		var drip := CPUParticles2D.new()
		drip.position = Vector2(lerpf(x0 + 30.0, x1 - 30.0, (k + 0.5) / 3.0), roof + 4.0)
		drip.amount = 2
		drip.lifetime = 0.9
		drip.gravity = Vector2(0, 600)
		drip.initial_velocity_min = 0.0
		drip.initial_velocity_max = 10.0
		drip.scale_amount_min = 2.0
		drip.scale_amount_max = 4.0
		drip.color = Color(0.85, 0.97, 1.0, 0.8)
		air.add_child(drip)
	_pockets.append({"x0": x0, "x1": x1, "roof": roof, "line": line, "air": air, "ripple": ripple})


func _add_glow_layer() -> void:
	_glow_layer = CanvasLayer.new()
	_glow_layer.name = "Glow"
	_glow_layer.layer = 4   # same layer as the fog, added after it: drawn over the dark
	_glow_layer.follow_viewport_enabled = true
	add_child(_glow_layer)
	if FOG_GLOW:
		for spr in _coin_sprs:
			if spr == null:
				continue
			var a := spr.get_parent() as Node2D
			if not _in_fog_x(a.position.x):
				continue
			var g := Sprite2D.new()
			g.texture = Effects.glow_texture(Color(1.0, 0.85, 0.3))
			g.scale = Vector2(1.5, 1.5)
			var c := Sprite2D.new()
			c.texture = spr.texture
			c.modulate = Color(1, 1, 1, 0.85)
			g.add_child(c)
			c.scale = Vector2(1.0 / 1.5, 1.0 / 1.5)
			g.position = a.position
			_glow_layer.add_child(g)
			_glows.append({"node": g, "src": a, "kind": "coin"})
		for j in _jellies:
			var s: Sprite2D = j.node
			if not _in_fog_x(s.position.x):
				continue
			var g := Sprite2D.new()
			g.texture = Effects.glow_texture(Color(1.0, 0.45, 0.85))
			g.scale = Vector2(2.6, 2.6)
			var c := Sprite2D.new()
			c.texture = s.texture
			c.modulate = Color(1.0, 0.75, 0.95, 0.8)
			c.scale = Vector2(1.0 / 2.6, 1.0 / 2.6)
			g.add_child(c)
			_glow_layer.add_child(g)
			_glows.append({"node": g, "src": s, "kind": "jelly"})
	if not GLOW_FISH.is_empty():
		_fish = Node2D.new()
		_fish.name = "GlowFish"
		var halo := Sprite2D.new()
		halo.texture = Effects.glow_texture(Color(0.4, 1.0, 0.85))
		halo.scale = Vector2(2.2, 2.2)
		_fish.add_child(halo)
		var body := Polygon2D.new()   # a little cartoon fish: body, tail and an eye
		body.polygon = PackedVector2Array([Vector2(26, 0), Vector2(12, -12), Vector2(-10, -11), Vector2(-20, 0), Vector2(-10, 11), Vector2(12, 12)])
		body.color = Color(0.55, 1.0, 0.85)
		_fish.add_child(body)
		var tail := Polygon2D.new()
		tail.polygon = PackedVector2Array([Vector2(-18, 0), Vector2(-34, -13), Vector2(-30, 0), Vector2(-34, 13)])
		tail.color = Color(0.35, 0.9, 0.95)
		_fish.add_child(tail)
		var eye := Polygon2D.new()
		var ep := PackedVector2Array()
		for k in 8:
			ep.append(Vector2(15, -3) + Vector2.from_angle(k * TAU / 8.0) * 3.5)
		eye.polygon = ep
		eye.color = Color(0.05, 0.1, 0.2)
		_fish.add_child(eye)
		_fish.position = Vector2(GLOW_FISH[0][0], GLOW_FISH[0][1])
		_glow_layer.add_child(_fish)
		fish_target = 0


## v0.11.1: a warm glow (and a copy of the sprite) over the dark for each alien inside a FOG zone.
func _add_alien_glows() -> void:
	if _glow_layer == null:
		_add_glow_layer()
	for a in _aliens:
		var s: Sprite2D = a.node
		if not _in_fog_x(s.position.x):
			continue
		var g := Sprite2D.new()
		g.name = "AlienGlow"
		g.texture = Effects.glow_texture(Color(1.0, 0.55, 0.25))
		g.scale = Vector2(2.4, 2.4)
		var c := Sprite2D.new()
		c.texture = s.texture
		c.modulate = Color(1.0, 0.8, 0.6, 0.9)
		c.scale = Vector2(1.0 / 2.4, 1.0 / 2.4)
		g.add_child(c)
		g.position = s.position
		_glow_layer.add_child(g)
		_glows.append({"node": g, "src": s, "kind": "alien"})


func _in_fog_x(x: float) -> bool:
	for f in FOG:
		if x >= float(f[0]) - 100.0 and x <= float(f[1]) + 100.0:
			return true
	return false


func _tick_glow(delta: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	var a := clampf(_fog_a * 1.2, 0.0, 1.0) if not FOG.is_empty() else 1.0
	for gl in _glows:
		var nd: Sprite2D = gl.node
		if not is_instance_valid(gl.src) or (gl.kind == "coin" and gl.src.get_meta("taken", false)):
			nd.visible = false
			continue
		nd.visible = a > 0.02
		nd.modulate.a = a * (0.85 + 0.15 * sin(t * 4.0 + nd.position.x))
		if gl.kind == "jelly":
			nd.position = gl.src.position
		elif gl.kind == "alien":
			nd.visible = nd.visible and gl.src.visible
			nd.position = gl.src.position
			(nd.get_child(0) as Sprite2D).flip_h = gl.src.flip_h
	if _fish != null:
		var pp := player.global_position
		# the next waypoint ahead of Naghi; the fish swims there and waits, wiggling
		var k := 0
		while k < GLOW_FISH.size() - 1 and float(GLOW_FISH[k][0]) < pp.x + 120.0:
			k += 1
		fish_target = k
		var want := Vector2(GLOW_FISH[k][0], GLOW_FISH[k][1]) + Vector2(sin(t * 1.7) * 14.0, sin(t * 2.3) * 10.0)
		var dv := want - _fish.position
		_fish.position += dv.limit_length(320.0 * delta)
		if absf(dv.x) > 4.0:
			_fish.scale.x = signf(dv.x)
		_fish.rotation = sin(t * 9.0) * 0.08
		var near := absf(pp.x - _fish.position.x) < 1400.0
		_fish.visible = near


# ------------------------------------------------------------------ v0.11: asteroids + anti-gravity (levels 36-37)

func _add_asteroid(d: Array) -> void:
	var cx := float(d[0])
	var cy := float(d[1])
	var r := float(d[2])
	var b := StaticBody2D.new()
	b.name = "Asteroid"
	b.position = Vector2(cx, cy)
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = r
	cs.shape = c
	b.add_child(cs)
	var ring := Line2D.new()   # the faint dotted circle of its pull
	ring.width = 3.0
	ring.default_color = Color(0.7, 0.85, 1.0, 0.22)
	for k in 49:
		if k % 2 == 0:
			ring.add_point(Vector2.from_angle(k * TAU / 48.0) * float(d[3]))
		else:
			ring.add_point(Vector2.from_angle(k * TAU / 48.0) * float(d[3]) * 0.985)
	b.add_child(ring)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(cx)
	var body := Polygon2D.new()   # lumpy grey rock, lit from the top left
	var pts := PackedVector2Array()
	var cols := PackedColorArray()
	for k in 28:
		var a := k * TAU / 28.0
		pts.append(Vector2.from_angle(a) * r * rng.randf_range(0.97, 1.05))
		cols.append(Color(0.62, 0.6, 0.66).darkened(0.35 * (0.5 + 0.5 * sin(a + 0.8))))
	body.polygon = pts
	body.vertex_colors = cols
	b.add_child(body)
	for k in 4:   # craters
		var cr := Polygon2D.new()
		var cp := PackedVector2Array()
		var rr := rng.randf_range(r * 0.1, r * 0.2)
		for j in 10:
			cp.append(Vector2(cos(j * TAU / 10.0), sin(j * TAU / 10.0) * 0.7) * rr)
		cr.polygon = cp
		cr.color = Color(0.38, 0.36, 0.42, 0.9)
		cr.position = Vector2.from_angle(rng.randf_range(0.0, TAU)) * r * rng.randf_range(0.1, 0.6)
		b.add_child(cr)
	b.z_index = 2
	_world.add_child(b)
	b.add_to_group("asteroids")
	_asteroids.append({"cx": cx, "cy": cy, "r": r, "pull": float(d[3]), "body": b})


func _add_beam(d: Array) -> void:
	var x0 := float(d[0])
	var x1 := float(d[1])
	var top := float(d[2])
	var bottom := GY + 40.0
	var beam := Polygon2D.new()
	beam.name = "AntiGravBeam"
	beam.polygon = PackedVector2Array([Vector2(x0, top - 120.0), Vector2(x1, top - 120.0), Vector2(x1, bottom), Vector2(x0, bottom)])
	beam.vertex_colors = PackedColorArray([Color(0.5, 0.9, 1.0, 0.0), Color(0.5, 0.9, 1.0, 0.0), Color(0.5, 0.95, 1.0, 0.32), Color(0.5, 0.95, 1.0, 0.32)])
	beam.z_index = 3
	_world.add_child(beam)
	var pad := Polygon2D.new()   # the emitter pad: a flat metal dish with a glowing rim
	pad.polygon = PackedVector2Array([Vector2(x0 - 10.0, bottom), Vector2(x1 + 10.0, bottom), Vector2(x1 - 10.0, bottom + 26.0), Vector2(x0 + 10.0, bottom + 26.0)])
	pad.color = Color(0.45, 0.5, 0.6)
	pad.z_index = 3
	_world.add_child(pad)
	var rim := Line2D.new()
	rim.points = PackedVector2Array([Vector2(x0 - 10.0, bottom), Vector2(x1 + 10.0, bottom)])
	rim.width = 6.0
	rim.default_color = Color(0.6, 1.0, 1.0)
	rim.z_index = 3
	_world.add_child(rim)
	var fx := CPUParticles2D.new()   # sparkles rising up the beam
	fx.position = Vector2((x0 + x1) / 2.0, bottom)
	fx.z_index = 3
	fx.amount = 30
	fx.lifetime = (bottom - top) / 260.0
	fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fx.emission_rect_extents = Vector2((x1 - x0) / 2.0 - 8.0, 4.0)
	fx.direction = Vector2(0, -1)
	fx.spread = 2.0
	fx.gravity = Vector2.ZERO
	fx.initial_velocity_min = 220.0
	fx.initial_velocity_max = 300.0
	fx.scale_amount_min = 2.0
	fx.scale_amount_max = 4.0
	fx.color = Color(0.8, 1.0, 1.0, 0.8)
	_world.add_child(fx)
	_beams.append({"x0": x0, "x1": x1, "top": top, "fx": fx, "beam": beam, "rim": rim,
		"period": float(d[3]) if d.size() > 3 else 0.0, "on": float(d[4]) if d.size() > 4 else 0.0, "phase": float(d[5]) if d.size() > 5 else 0.0})


## "on", "warn" (flickering, still lifting) or "off" (a timed beam's rest).
func beam_state(bm: Dictionary) -> String:
	if float(bm.period) <= 0.0:
		return "on"
	var f := fposmod(beam_clock + float(bm.phase), float(bm.period))
	if f < float(bm.on) - BEAM_WARN:
		return "on"
	return "warn" if f < float(bm.on) else "off"


## Seconds a beam keeps lifting (INF for a steady one, 0 while off).
func beam_on_left(bm: Dictionary) -> float:
	if float(bm.period) <= 0.0:
		return INF
	var f := fposmod(beam_clock + float(bm.phase), float(bm.period))
	return maxf(float(bm.on) - f, 0.0)


## The lifting beam around x (and Naghi's height), or {}.
func beam_at(pos: Vector2) -> Dictionary:
	for bm in _beams:
		if pos.x >= float(bm.x0) and pos.x <= float(bm.x1) and pos.y > float(bm.top) - 60.0 and beam_state(bm) != "off":
			return bm
	return {}


func _tick_gravity_toys() -> void:
	var pp := player.global_position
	beam_clock += get_physics_process_delta_time()
	var tt := Time.get_ticks_msec() / 1000.0
	for b in _beams:   # timed beams: bright, flickering, then a dim pad
		var st := beam_state(b)
		var bp: Polygon2D = b.beam
		bp.modulate.a = 1.0 if st == "on" else (0.35 + 0.65 * absf(sin(tt * 18.0)) if st == "warn" else 0.06)
		var bf: CPUParticles2D = b.fx
		bf.emitting = st != "off"
		var rl: Line2D = b.rim
		rl.default_color = Color(0.6, 1.0, 1.0) if st != "off" else Color(0.3, 0.4, 0.5)
	var pl := Vector2.ZERO
	if player.is_on_floor():   # the rock he stands on (or -1 on the ground) never pulls him back
		_last_rock = -1
		for i in _asteroids.size():
			var a: Dictionary = _asteroids[i]
			if Vector2(float(a.cx), float(a.cy)).distance_to(pp) < float(a.r) + 30.0:
				_last_rock = i
	elif player.velocity.y > -150.0:
		var best := INF
		for i in _asteroids.size():
			var a: Dictionary = _asteroids[i]
			if i == _last_rock or pp.y > float(a.cy):
				continue
			var c := Vector2(float(a.cx), float(a.cy) - float(a.r) - 10.0)   # it draws him onto its top
			var dv := c - pp
			var dist := dv.length()
			if dist < float(a.pull) and dist < best:
				best = dist
				pl = dv.normalized() * ASTEROID_PULL * clampf(1.15 - dist / float(a.pull), 0.25, 1.0)
	if pl != Vector2.ZERO:
		asteroid_catches += 1
	player.pull = pl
	var bm := beam_at(pp)
	player.lift_y = INF if bm.is_empty() else float(bm.top)
	if not bm.is_empty():
		beam_ticks += 1


# ------------------------------------------------------------------ v0.11: Kerman mirages (level 38)

## v0.11 Kerman: a qanat shaft mouth (a ring mound of dug-out earth around a dark hole, a wooden
## tripod windlass with a leather bucket); the room is the qanat gallery under it. flip = the shaft in
## the gallery's ceiling.
func _qanat_visual(x: float, top: float, h: float, flip := false) -> Node2D:
	var n := Node2D.new()
	n.position = Vector2(x, top)
	n.z_index = 6
	var earth := Color(0.76, 0.56, 0.34)
	var mound := Polygon2D.new()   # spoil mound, wider at the foot
	mound.polygon = PackedVector2Array([Vector2(-58, 14), Vector2(-30, 0), Vector2(30, 0), Vector2(58, 14), Vector2(78, h), Vector2(-78, h)])
	mound.vertex_colors = PackedColorArray([earth.lightened(0.12), earth.lightened(0.2), earth.lightened(0.1), earth.darkened(0.05), earth.darkened(0.3), earth.darkened(0.15)])
	n.add_child(mound)
	for k in 7:   # pebbles and clods on the mound
		var c := Polygon2D.new()
		var cx := -56.0 + k * 18.0
		var cy := 40.0 + float((k * 37) % 5) * (h - 60.0) / 5.0
		c.polygon = PackedVector2Array([Vector2(cx - 6, cy), Vector2(cx, cy - 5), Vector2(cx + 7, cy), Vector2(cx, cy + 4)])
		c.color = earth.darkened(0.35)
		n.add_child(c)
	var lip := Polygon2D.new()   # rim of packed mud round the shaft
	lip.polygon = PackedVector2Array([Vector2(-50, 4), Vector2(50, 4), Vector2(44, 22), Vector2(-44, 22)])
	lip.vertex_colors = PackedColorArray([earth.lightened(0.3), earth.lightened(0.15), earth.darkened(0.2), earth.darkened(0.05)])
	n.add_child(lip)
	var hole := Polygon2D.new()
	hole.polygon = PackedVector2Array([Vector2(-40, 6), Vector2(40, 6), Vector2(34, 14), Vector2(-34, 14)])
	hole.color = Color(0.05, 0.03, 0.02)
	n.add_child(hole)
	if not flip:
		var frame := Node2D.new()   # tripod windlass behind Naghi
		frame.z_index = -5
		n.add_child(frame)
		var wood := Color(0.5, 0.33, 0.17)
		for leg in [[-62.0, 10.0], [62.0, 10.0], [-14.0, 4.0]]:
			var ln := Line2D.new()
			ln.points = PackedVector2Array([Vector2(float(leg[0]), float(leg[1])), Vector2(0, -200)])
			ln.width = 9.0
			ln.default_color = wood
			frame.add_child(ln)
		var drum := Polygon2D.new()
		drum.polygon = PackedVector2Array([Vector2(-26, -196), Vector2(26, -196), Vector2(26, -178), Vector2(-26, -178)])
		drum.color = wood.darkened(0.25)
		frame.add_child(drum)
		var rope := Line2D.new()
		rope.points = PackedVector2Array([Vector2(10, -178), Vector2(10, -110)])
		rope.width = 3.0
		rope.default_color = Color(0.78, 0.68, 0.48)
		frame.add_child(rope)
		var bag := Polygon2D.new()   # leather bucket (dalv)
		bag.polygon = PackedVector2Array([Vector2(-6, -110), Vector2(26, -110), Vector2(22, -84), Vector2(-2, -84)])
		bag.color = Color(0.42, 0.25, 0.14)
		frame.add_child(bag)
	if flip:
		n.scale.y = -1.0
	_world.add_child(n)
	return n


## A false ledge: the usual floating-platform sprite, a touch pale and sky-tinted, with wavy lines of
## hot air rising over it. It has no body at all.
func _add_mirage(cx: float, top: float) -> void:
	var n := Node2D.new()
	n.name = "Mirage"
	n.add_to_group("mirages")
	n.position = Vector2(cx, top)
	n.z_index = 2
	var spr := Sprite2D.new()
	spr.texture = load("res://assets/sprites/platform_float.png")
	spr.centered = false
	spr.position = Vector2(-130, -18)
	spr.modulate = Color(0.92, 0.95, 1.0, 0.9)
	n.add_child(spr)
	var haze := Node2D.new()   # the tell: shimmering hot air above it
	n.add_child(haze)
	for k in 3:
		var ln := Line2D.new()
		var pts := PackedVector2Array()
		for i in 13:
			pts.append(Vector2(-110 + i * 18.0, -34.0 - k * 22.0))
		ln.points = pts
		ln.width = 4.0
		ln.default_color = Color(1.0, 0.97, 0.88, 0.35 - k * 0.08)
		haze.add_child(ln)
	_world.add_child(n)
	_mirages.append({"node": n, "spr": spr, "haze": haze, "cx": cx, "top": top, "a": 1.0, "gone": false})


func mirage_alpha(m: Dictionary) -> float:
	return float(m.a)


func _tick_mirages(delta: float) -> void:
	var pp := player.global_position
	var tt := Time.get_ticks_msec() / 1000.0
	for m in _mirages:
		var d := Vector2(float(m.cx), float(m.top)).distance_to(pp + Vector2(0, -60))
		var want := clampf((d - MIRAGE_NEAR * 0.55) / (MIRAGE_NEAR * 0.45), 0.0, 1.0)
		m.a = move_toward(float(m.a), want, delta * 2.5)
		if float(m.a) < 0.1 and not m.gone:
			m.gone = true
			mirage_fades += 1
			if not _hints_done.has("mirage"):
				_hints_done["mirage"] = true
				hud.show_toast("سراب بود! هوا که می‌لرزه، سکو الکیه", Color(1.0, 0.85, 0.5))
		elif float(m.a) > 0.9:
			m.gone = false
		var nd: Node2D = m.node
		var spr: Sprite2D = m.spr
		spr.modulate.a = 0.9 * float(m.a)
		spr.scale = Vector2(1.0 + (1.0 - float(m.a)) * 0.25, 1.0 - (1.0 - float(m.a)) * 0.6)
		spr.position.x = -130.0 * spr.scale.x + sin(tt * 9.0 + float(m.cx)) * (2.0 + (1.0 - float(m.a)) * 14.0)
		var hz: Node2D = m.haze
		hz.modulate.a = 0.5 + 0.5 * float(m.a)
		for k in hz.get_child_count():
			var ln: Line2D = hz.get_child(k)
			for i in ln.get_point_count():
				var q: Vector2 = ln.get_point_position(i)
				ln.set_point_position(i, Vector2(q.x, -34.0 - k * 22.0 + sin(tt * 5.0 + i * 0.9 + k) * 4.0))
		nd.visible = float(m.a) > 0.01


# ------------------------------------------------------------------ v0.11: Kerman midday heat (level 39)

func in_shade(x: float) -> bool:
	for sh in SHADES:
		if x >= float(sh[0]) and x <= float(sh[1]):
			return true
	return false


func spring_at(x: float) -> bool:
	for sp in SPRINGS:
		if absf(x - float(sp)) < 90.0:
			return true
	return false


## a shade strip: a canopy of palm fronds / a reed awning on posts, and a cool blue shadow on the sand
func _add_shade(x0: float, x1: float) -> void:
	var n := Node2D.new()
	n.name = "Shade"
	n.z_index = -2
	var sh := Polygon2D.new()
	sh.polygon = PackedVector2Array([Vector2(x0 - 20, GY - 4), Vector2(x1 + 20, GY - 4), Vector2(x1 + 40, GY + 26), Vector2(x0 - 40, GY + 26)])
	sh.color = Color(0.2, 0.25, 0.45, 0.35)
	n.add_child(sh)
	var air := Polygon2D.new()   # a soft cool column under the canopy
	air.polygon = PackedVector2Array([Vector2(x0, GY - 330), Vector2(x1, GY - 330), Vector2(x1 + 30, GY), Vector2(x0 - 30, GY)])
	air.color = Color(0.3, 0.4, 0.6, 0.12)
	n.add_child(air)
	var wood := Color(0.45, 0.3, 0.16)
	var x := x0 + 20.0
	while x <= x1 - 10.0:   # posts
		var post := Polygon2D.new()
		post.polygon = PackedVector2Array([Vector2(x - 6, GY), Vector2(x + 6, GY), Vector2(x + 5, GY - 340), Vector2(x - 5, GY - 340)])
		post.color = wood
		n.add_child(post)
		x += maxf(160.0, (x1 - x0 - 40.0) / maxf(1.0, floorf((x1 - x0) / 220.0)))
	var reed := Polygon2D.new()   # the reed / frond roof
	var pts := PackedVector2Array()
	var k := 0
	var xx := x0 - 40.0
	while xx <= x1 + 40.0:
		pts.append(Vector2(xx, GY - 340.0 - (10.0 if k % 2 == 0 else 0.0)))
		xx += 30.0
		k += 1
	pts.append(Vector2(x1 + 40.0, GY - 312.0))
	for j in range(int((x1 - x0 + 80.0) / 40.0), -1, -1):
		pts.append(Vector2(x0 - 40.0 + j * 40.0, GY - 300.0 + (12.0 if j % 2 == 0 else 0.0)))
	reed.polygon = pts
	reed.color = Color(0.42, 0.55, 0.22)
	n.add_child(reed)
	_world.add_child(n)


## a little spring pool among stones (blue water, ripples)
func _add_spring(x: float) -> void:
	var n := Node2D.new()
	n.name = "Spring"
	n.add_to_group("springs")
	n.position = Vector2(x, GY)
	n.z_index = 3
	var pool := _soft_ellipse(80.0, 14.0, Color(0.3, 0.65, 0.9, 0.95))
	pool.position = Vector2(0, -2)
	n.add_child(pool)
	for sx in [-92.0, -70.0, 70.0, 92.0]:
		var st := _soft_ellipse(16.0, 11.0, Color(0.62, 0.55, 0.47))
		st.position = Vector2(sx, -6)
		n.add_child(st)
	var fx := CPUParticles2D.new()   # bubbling water
	fx.amount = 10
	fx.lifetime = 0.8
	fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	fx.emission_rect_extents = Vector2(50, 2)
	fx.direction = Vector2(0, -1)
	fx.spread = 25.0
	fx.gravity = Vector2(0, 300)
	fx.initial_velocity_min = 80.0
	fx.initial_velocity_max = 150.0
	fx.scale_amount_min = 3.0
	fx.scale_amount_max = 5.0
	fx.color = Color(0.75, 0.92, 1.0, 0.85)
	fx.position = Vector2(0, -6)
	n.add_child(fx)
	_world.add_child(n)


## a canteen (a felt-covered water flask) floating with a blue glow
func _add_canteen(pos: Vector2) -> void:
	var n := Node2D.new()
	n.name = "Canteen"
	n.add_to_group("canteens")
	n.position = pos
	n.z_index = 5
	var glow := Sprite2D.new()
	glow.texture = Effects.glow_texture(Color(0.45, 0.8, 1.0))
	glow.scale = Vector2(2.0, 2.0)
	n.add_child(glow)
	var body := _soft_ellipse(24.0, 26.0, Color(0.55, 0.42, 0.28))
	n.add_child(body)
	var felt := Polygon2D.new()
	felt.polygon = PackedVector2Array([Vector2(-22, -4), Vector2(22, -4), Vector2(20, 6), Vector2(-20, 6)])
	felt.color = Color(0.3, 0.45, 0.7)
	n.add_child(felt)
	var neck := Polygon2D.new()
	neck.polygon = PackedVector2Array([Vector2(-6, -26), Vector2(6, -26), Vector2(6, -38), Vector2(-6, -38)])
	neck.color = Color(0.4, 0.3, 0.2)
	n.add_child(neck)
	var strap := Line2D.new()
	strap.points = PackedVector2Array([Vector2(-20, -14), Vector2(0, -44), Vector2(20, -14)])
	strap.width = 3.0
	strap.default_color = Color(0.35, 0.22, 0.12)
	n.add_child(strap)
	_world.add_child(n)
	_canteens.append({"node": n, "pos": pos, "cd": 0.0})


func _build_thirst_bar() -> void:
	_thirst_bar = Control.new()
	_thirst_bar.name = "ThirstBar"
	Game.place(_thirst_bar, [0.5, 0, 0.5, 0], [-160, 92, 160, 128])
	_thirst_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := ColorRect.new()
	bg.color = Color(0.25, 0.12, 0.02, 0.55)
	Game.full(bg)
	_thirst_bar.add_child(bg)
	_thirst_fill = ColorRect.new()
	_thirst_fill.color = Color(0.4, 0.75, 1.0)
	Game.place(_thirst_fill, [0, 0, 1, 1], [3, 3, -3, -3])
	_thirst_bar.add_child(_thirst_fill)
	var l := Game.make_label("آب", 22, Color.WHITE, 5)
	Game.full(l)
	_thirst_bar.add_child(l)
	hud.add_child(_thirst_bar)


func _tick_thirst(delta: float) -> void:
	if _thirst_bar == null:
		_build_thirst_bar()
	var pp := player.global_position
	var t := Time.get_ticks_msec() / 1000.0
	var rate := THIRST_DRAIN
	if in_room >= 0 or finished:
		rate = 0.0
	elif in_shade(pp.x):
		rate *= THIRST_SHADE_MUL
		shade_ticks += 1
	thirst = maxf(thirst - delta * rate, 0.0)
	if spring_at(pp.x) and player.is_on_floor() and in_room < 0:
		thirst = minf(thirst + delta * SPRING_FILL, THIRST_MAX)
		spring_ticks += 1
	for c in _canteens:
		c.cd = maxf(float(c.cd) - delta, 0.0)
		var nd: Node2D = c.node
		nd.visible = float(c.cd) <= 0.0
		nd.position = c.pos + Vector2(0, sin(t * 2.4 + float(c.pos.x)) * 7.0)
		if nd.visible and nd.position.distance_to(pp + Vector2(0, -90)) < 85.0:
			c.cd = CANTEEN_BACK
			thirst = THIRST_MAX
			canteens_drunk += 1
			Game.play_sfx("coin", 0.05, -4.0, 0.7)
			Effects.burst(_fx, nd.position, Color(0.6, 0.85, 1.0), 16, 240.0, 0.5, 0.9, 300.0)
	if thirst <= THIRST_MAX * 0.25 and not _thirst_warned:
		_thirst_warned = true
		hud.show_toast("تشنه‌مه! قمقمه یا سایه!", Color(0.7, 0.9, 1.0))
	if thirst > THIRST_MAX * 0.6:
		_thirst_warned = false
	if thirst <= 0.0:
		thirst_outs += 1
		player.take_hit(pp.x)
		thirst = THIRST_MAX * 0.5
	_thirst_fill.anchor_right = thirst / THIRST_MAX
	_thirst_fill.offset_right = -3.0
	_thirst_fill.color = Color(0.4, 0.75, 1.0) if thirst > THIRST_MAX * 0.25 else Color(1.0, 0.45 + 0.3 * sin(t * 12.0), 0.3)


# ---------------------------------------------------------------- v0.12 level remix (longer levels)
## scripts/level_ext.gd (generated by tools/level_remix.py) adds a stretch to every level: at `cut`
## everything to the right moves `len` px further, and the stretch (callbacks to sections of this
## world's levels, a climb, a pit run, extra checkpoints) fills the hole. Older data stays as it is.
const LevelExt = preload("res://scripts/level_ext.gd")
var ext_cut := INF
var ext_len := 0.0
var _ext_coins: Array = []
var ext_coin_count := 0   # coins the remix stretch adds (loose + in its bricks / hidden blocks); smoke test
var ext_secrets := 0
var ext_added: Dictionary = {}   # key -> how many entries the remix stretch added (smoke test)
var _capturing := false
var _captured: Array = []
## x fields of every positional array (indices into each entry); a bare number / Vector2 entry is an x.
const _XF := {"GROUND": [0, 1], "MUD": [0, 1], "CARTS": [0, 1], "PIGEON_FLOCKS": [0, 2], "COLUMNS": [0, 1],
	"SWINGS": [0, 1], "WAVES": [0, 1], "BOATS": [0, 1], "TUNNELS": [0, 1], "TIMED": [0, 1], "WINDS": [0, 1],
	"OIL": [0, 1], "TRAFFIC": [0, 1], "ICE": [0, 1], "CARPETS": [0, 1], "STONE_WALLS": [0, 1],
	"HANG_WALLS": [0, 1], "CHIMNEYS": [0, 1], "STOPLIGHTS": [0, 1], "GONDOLAS": [0, 2], "SLIDES": [0, 2],
	"QUAKE_WALLS": [0, 1], "SEA": [0, 1], "CURRENTS": [0, 1], "TIDES": [0, 1], "SANDBARS": [0, 1],
	"AIR_POCKETS": [0, 1], "ANTIGRAV": [0, 1], "QUICKSAND": [0, 1], "FOG": [0, 1], "SHADES": [0, 1],
	"ALIENS": [0, 1, 2], "GEESE": [0, 1, 2], "RAMS": [0, 1, 2], "PLATFORMS": [0], "PILLARS": [0],
	"CRATES": [0], "BRICKS": [0], "TEA": [0], "HOUSES": [0], "BUSHES": [0], "COIN_BRICKS": [0],
	"SECRETS": [0], "AWNINGS": [0], "CRUMBLES": [0], "ROPES": [0], "CROWS": [0], "CHECKPOINTS": [0],
	"ROCKS": [0], "PIPES": [0], "LIFTS": [0], "GULLS": [0], "BALLOONS": [0], "GOONS": [0], "BLASTERS": [0],
	"GEYSERS": [0], "CHANDELIERS": [0], "RAMPS": [0], "FLARES": [0], "CHASERS": [0], "WHEELS": [0],
	"HINTS": [0], "AIR_BUBBLES": [0], "JELLIES": [0], "URCHINS": [0], "FLOATS": [0], "ASTEROIDS": [0],
	"GLOW_FISH": [0], "METEORS": [0], "MIRAGES": [0], "CANTEENS": [0], "SPRINGS": [0], "BOSS": [0]}


func level_id() -> int:
	var f: String = get_script().resource_path.get_file().get_basename()   # "level12"
	return int(f.substr(5))


func _shift_entry(key: String, e, d: float):
	if e is float or e is int:
		return float(e) + d
	if e is Vector2:
		return Vector2(e.x + d, e.y)
	var out: Array = e.duplicate()
	for i in _XF[key]:
		if i < out.size() and (out[i] is float or out[i] is int):
			out[i] = float(out[i]) + d
	if key == "GOONS" and out.size() > 2 and str(out[1]) == "chase":
		out[2] = float(out[2]) + d
	if key == "CHASERS" and out.size() > 3:   # [start, kind, trigger_x, stop_x]
		out[2] = float(out[2]) + d
		out[3] = float(out[3]) + d
	return out


func _entry_x(e) -> float:
	if e is float or e is int:
		return float(e)
	if e is Vector2:
		return e.x
	return float(e[0])


func _apply_ext() -> void:
	var id := level_id()
	if _capturing or not LevelExt.EXT.has(id):
		return
	var x: Dictionary = LevelExt.EXT[id]
	var cut: float = x.cut
	var d: float = x.len
	ext_cut = cut
	ext_len = d
	if cut < LEVEL_END:   # boss levels: the arena and the goal move on
		for key in _XF:
			var arr: Array = get(key)
			if key == "BOSS":
				for i in arr.size():
					if float(arr[i]) >= cut:
						arr[i] = float(arr[i]) + d
				continue
			var res: Array = []
			for e in arr:
				if key == "GROUND" and float(e[0]) < cut and float(e[1]) > cut:
					res.append([e[0], cut])
					res.append([cut + d, float(e[1]) + d])
				elif _entry_x(e) >= cut:
					res.append(_shift_entry(key, e, d))
				else:
					res.append(e)
			set(key, res)
		for key in ["SOUVENIR", "FAR_BG2"]:
			var a2: Array = get(key)
			if a2.size() > 0 and float(a2[0]) >= cut:
				a2[0] = float(a2[0]) + d
		if CHECKPOINT_X >= cut:
			CHECKPOINT_X += d
	GOAL_X = float(x.goal)
	LEVEL_END = float(x.end)
	var add: Dictionary = x.add
	for key in add:
		ext_added[key] = add[key].size()
		var arr2: Array = get(key)
		arr2.append_array(add[key])
		set(key, arr2)
	# ground: sort and join touching segments
	GROUND.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var g: Array = []
	for seg in GROUND:
		if not g.is_empty() and float(seg[0]) <= float(g[-1][1]) + 0.5:
			g[-1] = [g[-1][0], maxf(float(g[-1][1]), float(seg[1]))]
		else:
			g.append([float(seg[0]), float(seg[1])])
	GROUND = g
	CHECKPOINTS.sort()
	for c in x.coins:
		_ext_coins.append(Vector2(c[0], c[1]))
	ext_coin_count = _ext_coins.size()
	for key in ["SECRETS", "COIN_BRICKS"]:
		for e in add.get(key, []):
			ext_coin_count += int(e[2])
	ext_secrets = add.get("SECRETS", []).size()
