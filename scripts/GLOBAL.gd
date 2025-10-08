extends Node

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
	TOWER.HEIDI: "A cunning raccoon witch who casts densely packed photons that explode on impact. Deadly against groups.",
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


func tower_name(tower: TOWER) -> String:
	return TOWER.keys()[tower].capitalize()
