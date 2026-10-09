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
## words in node names -> kind. MATERIAL words win over OBJECT words ("climb_wall_wood" is wood, "wall" alone is plaster).
const MATERIAL_WORDS := {
	"wood": "wood", "plank": "wood", "bamboo": "wood", "bark": "bark", "cloth": "cloth", "fabric": "cloth", "sack": "cloth", "straw": "straw",
	"hay": "straw", "thatch": "straw", "rope": "rope", "brick": "brick", "stone": "stone", "rock": "stone",
	"tile": "tile", "plaster": "plaster", "glazed": "glazed", "glaze": "glazed", "lacquer": "glazed", "metal": "metal", "iron": "metal",
	"glass": "glass", "mud": "mud", "dirt": "dirt", "grass": "grass", "mat": "mat", "water": "water",
}
const OBJECT_WORDS := {
	"pillar": "wood", "door": "wood", "table": "wood", "chair": "wood", "stool": "wood", "bed": "wood", "shelf": "wood",
	"crate": "wood", "cart": "wood", "broom": "wood", "chest": "wood", "barrel": "wood", "beam": "wood", "rafter": "wood",
	"post": "wood", "lintel": "wood", "log": "wood", "stump": "bark", "root": "bark", "tree": "bark", "curtain": "cloth",
	"basket": "straw", "fence": "brick", "well": "brick", "paving": "brick", "kerb": "brick", "step": "stone",
	"floor": "tile", "veranda": "tile", "wall": "plaster", "jar": "glazed", "pot": "glazed", "bowl": "glazed",
	"trap": "metal", "lamp": "glass", "ground": "mud",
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
		var k := of_name(String(n.name))
		if k != "":
			return k
		n = n.get_parent()
		depth += 1
	return "stone"

## The kind named by a word in `name` ("floor_tiles" -> floor, tiles -> tile), or "" if none.
static func of_name(name: String) -> String:
	if _re == null:
		_re = RegEx.create_from_string("[a-z]+")
	var tokens := _re.search_all(name.to_snake_case()).map(func(m): return m.get_string())
	for words in [MATERIAL_WORDS, OBJECT_WORDS]:                     # material words win
		for token in tokens:
			for w in words:
				if token.begins_with(w):
					return words[w]
	return ""

static func climbable(kind: String) -> bool:
	return KINDS.get(kind, KINDS.stone)[0]

static func step_noise(kind: String) -> float:
	return KINDS.get(kind, KINDS.stone)[1]

static func drag_noise(kind: String) -> float:
	return KINDS.get(kind, KINDS.stone)[2]
