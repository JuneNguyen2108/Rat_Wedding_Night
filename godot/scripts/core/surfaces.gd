class_name Surfaces
## What a collider is made of: decides climbing (MOV-4), footstep noise (NOI-1, MOV-6) and dragging noise (CAR-2).
##
## A collider's surface comes from (first match wins):
##   1. metadata "surface" on the collider or one of its parents (set in a scene or by a script)
##   2. a word in the collider's name or its parents' names (Blender: name colliders e.g. "pillar_wood", "jar_glazed")
##   3. "stone" (default)

const KINDS := {
	# kind:    [climbable, footstep noise x, drag noise x]
	"wood":    [true, 1.0, 2.5],
	"cloth":   [true, 0.4, 0.6],
	"straw":   [true, 0.5, 0.5],
	"brick":   [true, 1.1, 3.0],
	"bark":    [true, 0.8, 2.0],
	"rope":    [true, 0.6, 1.0],
	"stone":   [true, 1.1, 3.5],
	"tile":    [false, 1.3, 4.0],
	"plaster": [false, 1.0, 3.0],
	"glazed":  [false, 1.2, 4.0],
	"metal":   [false, 1.5, 4.5],
	"glass":   [false, 1.4, 4.5],
	"mud":     [false, 0.8, 1.5],
	"dirt":    [false, 0.8, 1.5],
	"grass":   [false, 0.6, 1.0],
	"mat":     [false, 0.5, 0.6],
	"water":   [false, 1.6, 2.0],
}
## words in node names -> kind
const WORDS := {
	"wood": "wood", "plank": "wood", "pillar": "wood", "door": "wood", "table": "wood", "chair": "wood", "stool": "wood",
	"bed": "wood", "shelf": "wood", "crate": "wood", "cart": "wood", "broom": "wood", "chest": "wood", "barrel": "wood",
	"beam": "wood", "rafter": "wood", "post": "wood", "lintel": "wood", "log": "wood", "stump": "bark", "bark": "bark",
	"root": "bark", "tree": "bark", "cloth": "cloth", "curtain": "cloth", "sack": "cloth", "straw": "straw",
	"hay": "straw", "basket": "straw", "thatch": "straw", "rope": "rope", "brick": "brick", "fence": "brick",
	"step": "stone", "rock": "stone", "stone": "stone", "well": "brick", "tile": "tile", "floor": "tile",
	"veranda": "tile", "paving": "brick", "plaster": "plaster", "wall": "plaster", "jar": "glazed", "glazed": "glazed",
	"pot": "glazed", "bowl": "glazed", "metal": "metal", "iron": "metal", "trap": "metal", "glass": "glass",
	"lamp": "glass", "mud": "mud", "ground": "mud", "dirt": "dirt", "grass": "grass", "mat": "mat", "water": "water",
}

static var _re: RegEx

static func of(collider: Object) -> String:
	if _re == null:
		_re = RegEx.create_from_string("[a-z]+")
	var n := collider as Node
	var depth := 0
	while n and depth < 6:
		if n.has_meta("surface"):
			return n.get_meta("surface")
		for m in _re.search_all(String(n.name).to_snake_case()):   # words of the name: "floor_tiles" -> floor, tiles
			var token := m.get_string()
			for w in WORDS:
				if token.begins_with(w):
					return WORDS[w]
		n = n.get_parent()
		depth += 1
	return "stone"

static func climbable(kind: String) -> bool:
	return KINDS.get(kind, KINDS.stone)[0]

static func step_noise(kind: String) -> float:
	return KINDS.get(kind, KINDS.stone)[1]

static func drag_noise(kind: String) -> float:
	return KINDS.get(kind, KINDS.stone)[2]
