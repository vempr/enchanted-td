extends Node

enum TOWER { MEEPLE, HEIDI, ORPHEUS, BEACON, WELL }

const TOWER_COSTS := {
	TOWER.MEEPLE: 15,
	TOWER.HEIDI: 50,
	TOWER.ORPHEUS: 200,
	TOWER.BEACON: 100,
	TOWER.WELL: 150
}


func tower_name(tower: TOWER) -> String:
	return TOWER.keys()[tower].capitalize()
