extends Node

func _ready():
	var music_player = AudioStreamPlayer.new()
	add_child(music_player)

	# music_player.stream = load("res://assets/sfx/CELTIC FANTASY MUSIC.mp3")
	# cant use old music bc too big for web export, it was so good :(
	music_player.stream = load("res://assets/sfx/Epic Heroic Fantasy Music (Copyright Free).mp3")
	music_player.volume_db = -20.0
	music_player.play()


var easy_mode := false
const STARTING_MANA = 60
const STARTING_EASY_MODE_MANA = 100000
const STARTING_HEALTH = 150
const MAX_WAVE = 30
const WAVE_MAX_TIME := 40.0

var wave = 1
var enemies_in_wave = 0
var PLAYER := {
	"mana": STARTING_MANA,
	"health": STARTING_HEALTH
}

const FIRE_RATE_NUMERATOR = 1.0
const FIRE_RATE_NUMERATOR_FROZEN = 1.5

const RANGE_MULTIPLIER = 30

enum TOWER { MEEPLE, HEIDI, ORPHEUS, BEACON, WELL }

const TOWER_COSTS := {
	TOWER.MEEPLE: 15,
	TOWER.HEIDI: 50,
	TOWER.ORPHEUS: 200,
	TOWER.BEACON: 100,
	TOWER.WELL: 150
}

const TOWER_INTRODUCTIONS := {
	TOWER.MEEPLE: "A loyal novice meeple who throws fire with surprising accuracy. Cheap, cheerful, and your first line of defense.",
	TOWER.HEIDI: "A cunning raccoon witch who casts hexed acorns that explode on impact. Deadly against groups.",
	TOWER.ORPHEUS: "An ancient dinosaur mage whose devastating spells shake the battlefield. Pricey but unstoppable.",
	TOWER.BEACON: "H.O.P.E: A magical beacon that channels energy, inspiring nearby towers to fight harder. Stands for Harmony Of Protection & Energy.",
	TOWER.WELL: "A mystical mana well, bubbling with pure magical energy. Generates mana over time."
}

const TOWER_STATS := {
	TOWER.MEEPLE: "Damage per hit: 2.0\nFiring rate: 1.0 shot/sec\nRange: Short",
	TOWER.HEIDI: "Damage per hit: 4.0 (AoE)\nFiring rate: 0.8 shots/sec\nRange: Medium",
	TOWER.ORPHEUS: "Damage per hit: 15.0 (large AoE)\nFiring rate: 0.5 shots/sec\nRange: Long",
	TOWER.BEACON: "Buff stacking: Does not stack with other Beacons\nUpgrade scaling: Attack speed, damage, range bonuses applied additively",
	TOWER.WELL: "Base generation: 1.0 mana/sec\nEffects: No damage or attack ability"
}

const TOWER_UPGRADES := {
	TOWER.MEEPLE: [
		{"name": "Ember Toss", "type": "damage", "damage": 2, "firing_rate": 1.0, "range": 3, "aoe_radius": 0, "cost": 0},
		{"name": "Spark Burst", "type": "damage", "damage": 3, "firing_rate": 1.2, "range": 3.5, "aoe_radius": 0, "cost": 20},
		{"name": "Flare Lobber", "type": "damage", "damage": 4, "firing_rate": 1.4, "range": 4, "aoe_radius": 1, "cost": 40}
	],
	
	TOWER.HEIDI: [
		{"name": "Hexed Acorns", "type": "damage", "damage": 4, "firing_rate": 0.8, "range": 5, "aoe_radius": 1, "cost": 0},
		{"name": "Densely Packed Photons", "type": "damage", "damage": 6, "firing_rate": 0.9, "range": 5.5, "aoe_radius": 1.5, "cost": 70},
		{"name": "Lunar Convergence", "type": "damage", "damage": 8, "firing_rate": 1.0, "range": 6, "aoe_radius": 2, "cost": 100}
	],
	
	TOWER.ORPHEUS: [
		{"name": "Arcane Blast", "type": "damage", "damage": 15, "firing_rate": 0.5, "range": 7, "aoe_radius": 2, "cost": 0},
		{"name": "Mana Burst", "type": "damage", "damage": 20, "firing_rate": 0.55, "range": 7.5, "aoe_radius": 2.5, "cost": 300},
		{"name": "Cosmic Mana Bomb", "type": "damage", "damage": 30, "firing_rate": 0.6, "range": 8, "aoe_radius": 3, "cost": 450}
	],
	
	TOWER.BEACON: [
		{"name": "Glow Beacon", "type": "buff", "buff_rate": 0.10, "buff_damage": 0.0, "effect_radius": 5, "cost": 0},
		{"name": "Shine Beacon", "type": "buff", "buff_rate": 0.15, "buff_damage": 0.10, "effect_radius": 5, "cost": 120},
		{"name": "Radiant Beacon", "type": "buff", "buff_rate": 0.20, "buff_damage": 0.20, "effect_radius": 6, "cost": 180}
	],
	
	TOWER.WELL: [
		{"name": "Mana Trickle", "type": "generator", "mana_gen": 1.0, "cost": 0},
		{"name": "Mana Stream", "type": "generator", "mana_gen": 1.4, "cost": 100},
		{"name": "Aether Surge", "type": "generator", "mana_gen": 1.8, "cost": 150}
	]
}


func upgrade_stats_to_string(upgrade: Dictionary) -> String:
	var parts := []
	match upgrade.get("type", ""):
		"damage":
			parts.append("Damage: %s" % upgrade.get("damage", 0))
			parts.append("Firing rate: %s/sec" % upgrade.get("firing_rate", 0))
			parts.append("Range: %s" % upgrade.get("range", 0))
			if upgrade.get("aoe_radius", 0) > 0:
				parts.append("AoE Radius: %s" % upgrade.get("aoe_radius", 0))
		"buff":
			if upgrade.get("buff_rate", 0) > 0:
				parts.append("Buff Rate: +%s%% firing rate" % int(upgrade["buff_rate"] * 100))
			if upgrade.get("buff_damage", 0) > 0:
				parts.append("Buff Damage: +%s%% damage" % int(upgrade["buff_damage"] * 100))
			parts.append("Effect Radius: %s" % upgrade.get("effect_radius", 0))
		"generator":
			parts.append("Mana Generation: %s mana/sec" % upgrade.get("mana_gen", 0))
	
	return "\n".join(parts)


var selected_tower_stats: Node = null


func tower_name(tower: TOWER) -> String:
	return TOWER.keys()[tower].capitalize()


func reset_game() -> void:
	Engine.time_scale = 1.0
	enemies_in_wave = 0
	PLAYER.health = STARTING_HEALTH
	
	if easy_mode:
		PLAYER.mana = STARTING_EASY_MODE_MANA
	else:
		PLAYER.mana = STARTING_MANA

# Enemies

enum ENEMY { MINIMEEPLE, EEPLE, ICICLE, GOLIATH, OLIVE }

const ENEMIES := {
	ENEMY.MINIMEEPLE: {
		"name": "Minimeeple",
		"health": 6,
		"speed": 80,
		"mana": 10,
		"description": "Tiny meeples. Weak individually, but dangerous in swarms."
	},
	ENEMY.EEPLE: {
		"name": "Eeple",
		"health": 20,
		"speed": 100,
		"mana": 20,
		"description": "Meeple with fragile wings. Moves quickly and evades Meeple fire attacks."
	},
	ENEMY.ICICLE: {
		"name": "Icicle",
		"health": 50,
		"speed": 60,
		"mana": 40,
		"description": "Shards of frozen mana that chill the battlefield. Freezes and slows nearby damage towers down."
	},
	ENEMY.GOLIATH: {
		"name": "Goliath",
		"health": 400,
		"speed": 40,
		"mana": 100,
		"description": "A massive meeple with incredible durability. Slow but very hard to bring down."
	},
	ENEMY.OLIVE: {
		"name": "Overlord of Looming Interdimensional Void Entities",
		"health": 5000,
		"speed": 30,
		"mana": 10000,
		"description": "O.L.I.V.E: The final boss who can spawn any other troop type."
	}
}


const WAVE_ENEMIES := {
	1: [
		{ "type": ENEMY.MINIMEEPLE, "count": 3 }
	],
	2: [
		{ "type": ENEMY.MINIMEEPLE, "count": 5 }
	],
	3: [
		{ "type": ENEMY.MINIMEEPLE, "count": 6 },
		{ "type": ENEMY.EEPLE, "count": 1 }
	],
	4: [
		{ "type": ENEMY.EEPLE, "count": 4 },
		{ "type": ENEMY.MINIMEEPLE, "count": 6 }
	],
	5: [
		{ "type": ENEMY.ICICLE, "count": 2 },
		{ "type": ENEMY.MINIMEEPLE, "count": 8 }
	],
	6: [
		{ "type": ENEMY.ICICLE, "count": 3 },
		{ "type": ENEMY.EEPLE, "count": 5 }
	],
	7: [
		{ "type": ENEMY.ICICLE, "count": 4 },
		{ "type": ENEMY.EEPLE, "count": 6 },
		{ "type": ENEMY.MINIMEEPLE, "count": 4 }
	],
	8: [
		{ "type": ENEMY.GOLIATH, "count": 1 },
		{ "type": ENEMY.MINIMEEPLE, "count": 10 }
	],
	9: [
		{ "type": ENEMY.GOLIATH, "count": 1 },
		{ "type": ENEMY.ICICLE, "count": 3 },
		{ "type": ENEMY.EEPLE, "count": 8 }
	],
	10: [
		{ "type": ENEMY.GOLIATH, "count": 2 },
		{ "type": ENEMY.ICICLE, "count": 3 },
		{ "type": ENEMY.EEPLE, "count": 5 }
	],
	11: [
		{ "type": ENEMY.MINIMEEPLE, "count": 12 },
		{ "type": ENEMY.EEPLE, "count": 8 }
	],
	12: [
		{ "type": ENEMY.ICICLE, "count": 5 },
		{ "type": ENEMY.EEPLE, "count": 5 }
	],
	13: [
		{ "type": ENEMY.GOLIATH, "count": 1 },
		{ "type": ENEMY.ICICLE, "count": 4 },
		{ "type": ENEMY.EEPLE, "count": 4 }
	],
	14: [
		{ "type": ENEMY.GOLIATH, "count": 2 },
		{ "type": ENEMY.MINIMEEPLE, "count": 10 }
	],
	15: [
		{ "type": ENEMY.ICICLE, "count": 5 },
		{ "type": ENEMY.EEPLE, "count": 10 }
	],
	16: [
		{ "type": ENEMY.GOLIATH, "count": 2 },
		{ "type": ENEMY.EEPLE, "count": 8 },
		{ "type": ENEMY.ICICLE, "count": 4 }
	],
	17: [
		{ "type": ENEMY.MINIMEEPLE, "count": 16 },
		{ "type": ENEMY.ICICLE, "count": 4 }
	],
	18: [
		{ "type": ENEMY.GOLIATH, "count": 3 },
		{ "type": ENEMY.EEPLE, "count": 6 }
	],
	19: [
		{ "type": ENEMY.GOLIATH, "count": 2 },
		{ "type": ENEMY.ICICLE, "count": 5 },
		{ "type": ENEMY.EEPLE, "count": 8 }
	],
	20: [
		{ "type": ENEMY.GOLIATH, "count": 3 },
		{ "type": ENEMY.MINIMEEPLE, "count": 8 }
	],
	21: [
		{ "type": ENEMY.ICICLE, "count": 6 },
		{ "type": ENEMY.GOLIATH, "count": 2 }
	],
	22: [
		{ "type": ENEMY.EEPLE, "count": 12 },
		{ "type": ENEMY.ICICLE, "count": 4 }
	],
	23: [
		{ "type": ENEMY.GOLIATH, "count": 3 },
		{ "type": ENEMY.MINIMEEPLE, "count": 12 }
	],
	24: [
		{ "type": ENEMY.ICICLE, "count": 6 },
		{ "type": ENEMY.EEPLE, "count": 8 }
	],
	25: [
		{ "type": ENEMY.GOLIATH, "count": 4 },
		{ "type": ENEMY.ICICLE, "count": 4 }
	],
	26: [
		{ "type": ENEMY.GOLIATH, "count": 3 },
		{ "type": ENEMY.EEPLE, "count": 10 }
	],
	27: [
		{ "type": ENEMY.ICICLE, "count": 8 },
		{ "type": ENEMY.GOLIATH, "count": 2 }
	],
	28: [
		{ "type": ENEMY.EEPLE, "count": 12 },
		{ "type": ENEMY.ICICLE, "count": 4 },
		{ "type": ENEMY.GOLIATH, "count": 3 }
	],
	29: [
		{ "type": ENEMY.MINIMEEPLE, "count": 15 },
		{ "type": ENEMY.ICICLE, "count": 6 },
		{ "type": ENEMY.GOLIATH, "count": 3 }
	],
	30: [
		{ "type": ENEMY.OLIVE, "count": 1 }
	]
}
