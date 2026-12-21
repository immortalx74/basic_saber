local util = require( "util" )
local textfx = require( "textfx" )
local particles = require( "particles" )
local res = require( "res" )
local util = require( "util" )

local collision = {}

function collision.wall_handler( game, level )
	local obstacles = level.collection[ level.active_index ].session_data.obstacles
	local is_outside = true

	for i, wall in ipairs( obstacles ) do
		if util.point_in_AABB( game.head_point.x, game.head_point.y, game.head_point.z, wall.x, wall.y, wall.z, wall.width, wall.height, wall.depth ) then
			if game.head_in_wall.entered then
				local now = lovr.timer.getTime()
				game.player_energy = game.player_energy - ((ENERGY_WALL * (now - game.head_in_wall.timestamp)) / 60)
			else
				game.head_in_wall.entered = true
				game.head_in_wall.timestamp = lovr.timer.getTime()
			end

			is_outside = false
			break
		end
	end

	if is_outside then
		game.head_in_wall.entered = false
		game.head_in_wall.timestamp = 0
		level.collection[ level.active_index ].session_data.source:setVolume( 1.0 )
		res.msk_drone:stop()
	else
		level.collection[ level.active_index ].session_data.source:setVolume( 0.2 )
		res.msk_drone:play()
	end
end

function collision.note_handler( collider, saber, level, game )
	local tag = collider:getTag()

	if tag == "note_good" then
		local note_data = collider:getUserData()

		if note_data.type == NOTE_TYPE.BOMB then
			local notes = level.collection[ level.active_index ].session_data.notes

			for i = #notes, 1, -1 do
				if collider == notes[ i ].collider_good then -- good cut
					game.player_energy = game.player_energy - ENERGY_BOMB

					if game.player_energy < 0 then
						game.player_energy = 0
						if not game.no_fail then
							game.fail.timestamp = lovr.timer.getTime()
						end
					end

					local x, y, z = notes[ i ].x, notes[ i ].y, notes[ i ].z
					particles.generate_hit( x, y, z )

					local source = res.sfx_hits.good[ saber.hand ][ lovr.math.random( 1, 10 ) ]:clone()
					source:setVolume( game.sfx_volume )
					game.scheduled_sounds[ #game.scheduled_sounds + 1 ] = { timestamp = notes[ i ].hit_time, source = source, triggered = false, finished_timestamp = source:getDuration() }

					notes[ i ].collider_good:destroy()
					table.remove( notes, i )
					break
				end
			end
		else
			local note_cut_direction = note_data.cut_direction
			local color_match = note_data.type == saber.color
			local valid_cut, val = util.is_valid_cut_direction( saber, note_cut_direction )

			if color_match and valid_cut then
				local notes = level.collection[ level.active_index ].session_data.notes

				for i = #notes, 1, -1 do
					if collider == notes[ i ].collider_good then -- good cut
						game.player_energy = game.player_energy + ENERGY_GOOD_CUT

						if game.player_energy > 1.0 then
							game.player_energy = 1.0
						end

						notes[ i ].score = math.floor( val * 100 )
						game.player_score = game.player_score + notes[ i ].score
						local x, y, z = notes[ i ].x, notes[ i ].y, notes[ i ].z
						textfx( x, y, z, tostring( notes[ i ].score ), nil, nil, 1.2, 0.3 )
						particles.generate_hit( x, y, z )

						local source = res.sfx_hits.good[ saber.hand ][ lovr.math.random( 1, 10 ) ]:clone()
						source:setVolume( game.sfx_volume )
						game.scheduled_sounds[ #game.scheduled_sounds + 1 ] = { timestamp = notes[ i ].hit_time, source = source, triggered = false, finished_timestamp = source:getDuration() }

						if game.haptics then
							lovr.headset.vibrate( saber.hand, 0.5, 0.25 )
						end

						notes[ i ].collider_bad:destroy()
						notes[ i ].collider_good:destroy()
						table.remove( notes, i )
						break
					end
				end
			end
		end
	elseif tag == "note_bad" then
		local note_data = collider:getUserData()
		local note_cut_direction = note_data.cut_direction
		local color_match = note_data.type == saber.color
		local valid_cut, val = util.is_valid_cut_direction( saber, note_cut_direction )

		if not color_match or not valid_cut then
			local notes = level.collection[ level.active_index ].session_data.notes

			for i = #notes, 1, -1 do
				if collider == notes[ i ].collider_bad then -- bad cut
					game.player_energy = game.player_energy - ENERGY_BAD_CUT

					if game.player_energy < 0 then
						game.player_energy = 0
						if not game.no_fail then
							game.fail.timestamp = lovr.timer.getTime()
						end
					end

					local x, y, z = notes[ i ].x, notes[ i ].y, notes[ i ].z
					textfx( x, y, z, "×" )
					particles.generate_hit( x, y, z )

					local source = res.sfx_hits.bad[ lovr.math.random( 1, 4 ) ]:clone()
					source:setVolume( game.sfx_volume )
					game.scheduled_sounds[ #game.scheduled_sounds + 1 ] = { timestamp = notes[ i ].hit_time, source = source, triggered = false, finished_timestamp = source:getDuration() }

					notes[ i ].collider_bad:destroy()
					notes[ i ].collider_good:destroy()
					table.remove( notes, i )
					break
				end
			end
		end
	end
end

return collision
