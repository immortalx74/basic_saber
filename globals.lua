BASE_HALF_JUMP_BEATS = 4.0
MAX_HALF_JUMP_DISTANCE = 18.0
BEAT_Z = -0.65
GRID_SLOT_WIDTH = 0.6
GRID_SLOT_HEIGHT = 0.55
COLOR_BEAM_RED = { 1.0, 0.6, 0.6 }
COLOR_BEAM_BLUE = { 0.6, 0.6, 1.0 }
CUT_DIRECTION_LUT = { math.pi, 0, -math.pi / 2, math.pi / 2, -3 * math.pi / 4, 3 * math.pi / 4, -math.pi / 4, math.pi / 4, 0 }
LINE_LAYER_LUT = { 0.85, 1.40, 1.95 }
LINE_INDEX_LUT = { -0.9, -0.3, 0.3, 0.9 }
ENERGY_GOOD_CUT = 0.05
ENERGY_BAD_CUT = 0.1
ENERGY_MISS = 0.1
ENERGY_BOMB = 0.15
ENERGY_WALL = 1.3
FALLBACK_NJS = { [ "Easy" ] = 10, [ "Normal" ] = 10, [ "Hard" ] = 10, [ "Expert" ] = 12, [ "Expert+" ] = 16 }
SABER_COLOR = { RED = 0, BLUE = 1 }
GAME_STATE = { INIT = 1, MENU = 2, PLAY = 3 }
MENU_STATE = { HOME = 1, SETTINGS = 2, SELECT_LEVEL = 3 }
NOTE_DESPAWN_Z = 10.0
NOTE_SLIDE_DURATION = 0.5
NOTE_INITIAL_SPEED = 100.0
NOTE_TYPE = { RED = 0, BLUE = 1, BOMB = 3 }
NOTE_JUMP_BEAT_OFFSET = { CLOSE = -0.5, CLOSER = -0.25, DEFAULT = 0, FURTHER = 0.25, FAR = 0.5 }
NOTE_HITBOX_TYPE = { ARROW = 1, BOMB = 2, DOT = 3, BAD_CUT = 4, WALL = 5 }
NOTE_HITBOX = {
	ARROW = { W = 0.8, H = 0.5, D = 1.0, OFFSET = 0.25 },
	BOMB = { RADIUS = 0.18, OFFSET = 0.0 },
	DOT = { W = 0.8, H = 0.8, D = 1.0, OFFSET = 0.25 },
	BAD_CUT = { W = 0.4, H = 0.4, D = 0.4 }
}

local s = math.sqrt( 0.5 )

CUT_VECTOR_LUT = {
	vector( 0, 1, 0 ),
	vector( 0, -1, 0 ),
	vector( -1, 0, 0 ),
	vector( 1, 0, 0 ),
	vector( -s, s, 0 ),
	vector( s, s, 0 ),
	vector( -s, -s, 0 ),
	vector( s, -s, 0 ),
	nil,
	nil
}
