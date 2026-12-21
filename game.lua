local globals = require( "globals" )
local util = require( "util" )
local lights = require( "lights" )
local res = require( "res" )
local level = require( "level" )
local particles = require( "particles" )
local phywire = require( "phywire" )
local audio_timer = require( "audio_timer" )
local textfx = require( "textfx" )
local sabers = require( "sabers" )
local hud = require( "hud" )
local menu = require( "menu" )
local settings = require( "settings" )
local collision = require( "collision" )
local rings = require( "rings" )
local probe = require( "probe" )

local game = {}

function game.init()
	game.state = GAME_STATE.INIT
	settings.load()

	game.player_height = settings.data.player_height
	game.haptics = settings.data.haptics
	game.no_fail = settings.data.no_fail
	game.note_jump_beat_offset = settings.data.note_jump_beat_offset
	game.music_volume = settings.data.music_volume
	game.sfx_volume = settings.data.sfx_volume

	game.player_score = 0
	game.player_energy = 0.5
	game.fail = { started = false, timestamp = nil }

	game.head_point = vector()
	game.head_in_wall = { entered = false, timestamp = 0 }
	game.scheduled_sounds = {}
	game.world = lovr.physics.newWorld( { tags = { "note_good", "note_bad", "saber", "wall" } } )
	game.world:disableCollisionBetween( "note_good", "wall" )
	game.world:disableCollisionBetween( "note_bad", "wall" )
	game.world:disableCollisionBetween( "saber", "wall" )

	res.load()
	lights.init()
	probe.init()
	sabers.init()
	level.load_collection()
	particles.generate_dust()

	game.state = GAME_STATE.MENU
	level.difficulty_index = 1
	phywire.options.wireframe = true
	menu.set_active_thumb()
end

function game.stop_level( active_level )
	active_level.session_data.source:stop()
	res.msk_drone:stop()
	audio_timer.stop()
	textfx.clear_collection()
	game.player_score = 0
	game.player_energy = 0.5
	game.fail = { started = false, timestamp = nil }
	game.state = GAME_STATE.MENU
end

function game.play_scheduled_sounds()
	for i, sound in ipairs( game.scheduled_sounds ) do
		if audio_timer.get_elapsed() >= sound.timestamp then
			sound.triggered = true
			sound.source:play()
		end
	end

	for i = #game.scheduled_sounds, 1, -1 do
		local sound = game.scheduled_sounds[ i ]
		if sound.triggered and audio_timer.get_elapsed() >= sound.timestamp + sound.finished_timestamp - 0.1 then
			table.remove( game.scheduled_sounds, i )
		end
	end
end

function game.update( dt )
	if game.state == GAME_STATE.PLAY then
		game.world:update( dt )
		game.head_point.x, game.head_point.y, game.head_point.z = lovr.headset.getPosition( "head" )
		collision.wall_handler( game, level )
		audio_timer.update()
		lights.rotate()

		local active_level = level.collection[ level.active_index ]
		sabers.update( dt, game.world, active_level, game )

		if lovr.system.wasKeyPressed( "escape" ) or lovr.headset.wasPressed( "right", "thumbstick" ) then
			game.stop_level( active_level )
		end

		if game.fail.timestamp then
			if game.fail.started then
				local src = active_level.session_data.source
				local pitch = src:getPitch()
				local diff = lovr.timer.getTime() - game.fail.timestamp

				if diff >= 1 then
					src:stop()
					game.fail = { started = false, timestamp = nil }
					src:setPitch( 1.0 )
					game.stop_level( active_level )
				else
					local val = 1 - (0.8 * diff)
					if pitch <= 0.1 then val = 0.1 end
					src:setPitch( val )
				end
			else
				game.fail.started = true
				textfx( 0, 1, -5, "FAILED", 2, 0.06, 0, 2, true )
			end
		end

		local notes = level.collection[ level.active_index ].session_data.notes
		for i, note in ipairs( notes ) do
			if note.type ~= NOTE_TYPE.BOMB then
				if note.z > 0 and not note.miss_spawned then
					game.player_energy = game.player_energy - ENERGY_MISS

					if game.player_energy < 0 then
						game.player_energy = 0
						if not game.no_fail then
							game.fail.timestamp = lovr.timer.getTime()
						end
					end

					note.miss_spawned = true
					local x, y, z = notes[ i ].x, notes[ i ].y, notes[ i ].z
					textfx( x, y, z + BEAT_Z, "MISS", 0.7, 0.4, nil, 0.3 )
				end
			end
		end

		game.play_scheduled_sounds()
	end
end

function game.draw( pass )
	local dt = lovr.timer.getDelta()
	pass:setFont( res.font )

	if game.state == GAME_STATE.MENU then
		pass:skybox( res.tex_skybox )
		particles.draw_dust( pass, dt )
		menu.draw( pass, game )
	end

	if game.state == GAME_STATE.PLAY then
		pass:skybox( res.tex_skybox )
		pass:setShader( res.sdr_lights )


		probe.draw( lights.collection )
		pass:send( "probe", probe.texture )
		pass:send( "ambient", { .1, .1, .1 } )

		pass:draw( res.mdl_track, 0, 0, 0 )
		pass:draw( res.mdl_track_top, 0, 0, 0 )
		pass:draw( res.mdl_player_column, 0, 0, 0 )
		pass:draw( res.mdl_player_platform, 0, 0, 0 )
		sabers.draw( pass )
		lights.draw( pass )

		pass:setColor( 1, 1, 1, 1 )
		rings.draw( audio_timer, pass )
		local active_level = level.collection[ level.active_index ]
		active_level:draw( pass, dt )

		pass:setShader()
		pass:setColor( 1, 1, 1 )
		pass:setMaterial( res.tex_feet )
		pass:plane( 0, 0.01, 0, 0.5, 0.5, -math.pi / 2, 1, 0, 0 )
		pass:setMaterial()

		particles.draw_dust( pass, dt )
		particles.draw_hits( pass, dt )
		textfx.draw_collection( pass, dt )

		local sd = active_level.session_data
		local src = sd.source
		local song_mins, song_secs = sd.song_mins, sd.song_secs
		local elapsed_secs = src:tell()
		hud.draw( pass, game.player_score, game.player_energy, song_mins, song_secs, elapsed_secs )
		-- phywire.draw( pass, game.world )
	end

	return lovr.graphics.submit( pass, probe.pass, menu.pass )
end

return game
