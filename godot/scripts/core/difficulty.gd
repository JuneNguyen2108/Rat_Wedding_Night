extends Node
## Autoload "Difficulty": Easy / Medium / Hard / Hell (requirements §6). Gameplay reads values with Difficulty.value("key").

signal changed(level: int)

enum { EASY, MEDIUM, HARD, HELL }
const KEYS := ["easy", "medium", "hard", "hell"]

const TABLE := {
	"cat_speed":          [0.8, 1.0, 1.15, 1.3],
	"cat_sight_distance": [2.5, 3.5, 4.5, 6.0],     # metres
	"cat_sight_angle":    [30.0, 38.0, 45.0, 55.0], # degrees, half cone
	"cat_hearing":        [0.7, 1.0, 1.3, 1.6],     # x noise radius
	"cat_reaction":       [1.5, 0.8, 0.4, 0.0],     # seconds before reacting to a sighting
	"cat_search_time":    [6.0, 12.0, 20.0, 35.0],
	"cats_call_others":   [false, false, false, true],
	"extra_cats":         [-1, 0, 1, 2],
	"sleepers":           ["deep", "normal", "light", "none"],
	"swipe_damage":       [20.0, 34.0, 50.0, 100.0],
	"regen_delay":        [4.0, 7.0, 12.0, -1.0],   # -1 = no regeneration
	"stamina_drain":      [0.7, 1.0, 1.2, 1.4],
	"ghosts":             [0.5, 1.0, 1.5, 2.5],     # count / speed multiplier
	"ghosts_follow":      [false, false, false, true],
	"traps":              [0.5, 1.0, 1.5, 2.0],
	"traps_highlighted":  [true, false, false, false],
	"blood_moon_random":  [0.0, 0.0, 0.25, 1.0],    # chance a non-story night is a Blood Moon (Hell: always)
	"gaze_interval":      [150.0, 90.0, 70.0, 45.0],
	"checkpoints":        ["all_autosave", "all", "per_area", "chapter_start"],
	"hud_noise_rings":    [true, true, false, false],
	"hud_objective_marker": [true, false, false, false],
	"hud_alert_arrows":   [true, true, false, false],
	"hud_minimal":        [false, false, false, true],
	"crumbs":             [1.5, 1.0, 0.5, 0.0],
}

var level := MEDIUM

func value(key: String) -> Variant:
	return TABLE[key][level]

func set_level(l: int) -> void:
	level = clampi(l, EASY, HELL)
	changed.emit(level)

## Lowering is allowed any time; raising only at the start of a chapter (requirements §6).
func can_change_to(l: int, at_chapter_start: bool) -> bool:
	return l <= level or at_chapter_start

func name_key(l: int = -1) -> String:
	return "DIFF_" + KEYS[level if l < 0 else l].to_upper()
