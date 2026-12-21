local json = require( "json" )
local note = require( "note" )
local obstacle = require( "obstacle" )
local event = require( "event" )
local globals = require( "globals" )
local tweener = require( "tweener" )
local audio_timer = require( "audio_timer" )
local util = require( "util" )
local rings = require( "rings" )

local level = { collection = {}, active_index = 0, difficulty_index = 0 }

function level:set_tweens_start_time( half_jump_duration, music_volume )
	if not audio_timer.has_started() then
		self.session_data.source = lovr.audio.newSource( self.song_path .. self.song_filename )
		self.session_data.source:play()
		self.session_data.source:setVolume( music_volume )

		local duration                                           = self.session_data.source:getDuration()
		self.session_data.song_mins, self.session_data.song_secs = util.secs_to_time( duration )

		audio_timer.start( self.session_data.source )

		local song_start_time = lovr.timer.getTime()
		local notes = self.session_data.notes
		rings.init( song_start_time )

		for i, note in ipairs( notes ) do
			note.tweenZ1:start( song_start_time + note.spawn_time )
			note.tweenZ2:start( song_start_time + note.jump_start_time )
			note.tweenY:start( song_start_time + note.jump_start_time )
			note.tweenrotZ:start( song_start_time + note.jump_start_time )

			if note.flip then
				note.tweenX:start( song_start_time + note.jump_start_time )
			end

			if note.has_two_step_Y_tween then
				note.tweenY1:start( song_start_time + note.jump_start_time )
				note.tweenY2:start( song_start_time + note.jump_start_time + (half_jump_duration / 4) )
			end
		end

		local obstacles = self.session_data.obstacles
		for i, obstacle in ipairs( obstacles ) do
			obstacle.tweenZ1:start( song_start_time + obstacle.spawn_time )
			obstacle.tweenZ2:start( song_start_time + obstacle.jump_start_time )
		end
	end
end

function level:new( data )
	local obj = data
	setmetatable( obj, { __index = self } )

	obj.session_data = {}

	level.collection[ #level.collection + 1 ] = obj

	return obj
end

function level:init( note_jump_beat_offset, player_height, world, music_volume )
	local beat_duration = 60 / self.bpm
	local half_jump_beats = BASE_HALF_JUMP_BEATS

	local note_jump_movement_speed = self.difficulties[ level.difficulty_index ].note_jump_movement_speed
	local note_jump_start_beat_offset = self.difficulties[ level.difficulty_index ].note_jump_start_beat_offset

	while (note_jump_movement_speed * beat_duration * half_jump_beats) > MAX_HALF_JUMP_DISTANCE do
		half_jump_beats = half_jump_beats / 2.0
	end

	half_jump_beats = math.max( 0.25, half_jump_beats + note_jump_beat_offset + note_jump_start_beat_offset )
	local half_jump_duration = half_jump_beats * beat_duration
	local half_jump_distance = note_jump_movement_speed * half_jump_duration

	local move_distance = NOTE_INITIAL_SPEED * NOTE_SLIDE_DURATION
	local jump_start_z = BEAT_Z - half_jump_distance
	local spawn_z = jump_start_z - move_distance

	local despawn_distance = NOTE_DESPAWN_Z - BEAT_Z
	local despawn_duration = despawn_distance / note_jump_movement_speed

	local total_njs_duration = half_jump_duration + despawn_duration
	self.session_data = { notes = {}, obstacles = {}, events = {} }

	local vertical_grid_offset = ((player_height - 1.8) * 0.5)

	-- notes
	local raw_notes = self.difficulties[ level.difficulty_index ].notes
	for i, raw_note in ipairs( raw_notes ) do
		local hit_time = raw_note.time * beat_duration
		local jump_start_time = hit_time - half_jump_duration
		local spawn_time = jump_start_time - NOTE_SLIDE_DURATION
		local tweenZ1 = tweener( spawn_z, jump_start_z, NOTE_SLIDE_DURATION, "linear", false )
		local tweenZ2 = tweener( jump_start_z, NOTE_DESPAWN_Z, total_njs_duration, "linear", false )
		local tweenY = tweener( 0.25, LINE_LAYER_LUT[ raw_note.line_layer + 1 ] + vertical_grid_offset, half_jump_duration / 2, "outBack", false )
		local tweenrotZ = tweener( 0, CUT_DIRECTION_LUT[ raw_note.cut_direction + 1 ], half_jump_duration / 2, "outBack", false )

		local new_note = {
			type = raw_note.type,
			cut_direction = raw_note.cut_direction,
			line_index = raw_note.line_index,
			line_layer = raw_note.line_layer,
			raw_time = raw_note.time,
			spawn_time = spawn_time,
			jump_start_time = jump_start_time,
			hit_time = hit_time,
			tweenZ1 = tweenZ1,
			tweenZ2 = tweenZ2,
			tweenY = tweenY,
			tweenX = nil,
			tweenY1 = nil,
			tweenY2 = nil,
			tweenrotZ = tweenrotZ,
			alive = true,
			x = LINE_INDEX_LUT[ raw_note.line_index + 1 ],
			y = 0.25,
			z = spawn_z,
			flip = false,
			has_two_step_Y_tween = false
		}

		if i > 1 then
			local prev_note = self.session_data.notes[ #self.session_data.notes ]
			util.handle_note_flip( new_note, prev_note, raw_note, half_jump_duration, vertical_grid_offset )
		end

		self.session_data.notes[ #self.session_data.notes + 1 ] = note( new_note )
		self.session_data.notes[ #self.session_data.notes ]:create_colliders( world )
	end

	-- events
	local raw_events = self.difficulties[ level.difficulty_index ].events
	for i, raw_event in ipairs( raw_events ) do
		local hit_time = raw_event.time * beat_duration

		if raw_event.type == 1 and raw_event.value <= 8 then
			local new_event = {
				raw_time = raw_event.time,
				hit_time = hit_time,
				type = raw_event.type,
				value = raw_event.value
			}

			self.session_data.events[ #self.session_data.events + 1 ] = event( new_event )
		end
	end

	-- obstacles
	local raw_obstacles = self.difficulties[ level.difficulty_index ].obstacles
	for i, raw_obstacle in ipairs( raw_obstacles ) do
		local dsecs = raw_obstacle.duration * beat_duration
		local depth = dsecs * note_jump_movement_speed

		local half_depth = depth / 2.0
		local wall_jump_start_z = jump_start_z - half_depth
		local wall_spawn_z = spawn_z - half_depth
		local wall_despawn_z = NOTE_DESPAWN_Z + half_depth -- NOTE_DESPAWN_Z = 10.0
		local wall_total_njs_duration = total_njs_duration + dsecs

		local hit_time = raw_obstacle.time * beat_duration
		local jump_start_time = hit_time - half_jump_duration
		local spawn_time = jump_start_time - NOTE_SLIDE_DURATION -- NOTE_SLIDE_DURATION = 0.5
		local tweenZ1 = tweener( wall_spawn_z, wall_jump_start_z, NOTE_SLIDE_DURATION, "linear", false )
		local tweenZ2 = tweener( wall_jump_start_z, wall_despawn_z, wall_total_njs_duration, "linear", false )

		local x, y, height
		local width = raw_obstacle.width * GRID_SLOT_WIDTH
		x = LINE_INDEX_LUT[ raw_obstacle.line_index + 1 ] + (width - GRID_SLOT_WIDTH) * 0.5

		if raw_obstacle.type == 0 then
			y = (5 * GRID_SLOT_HEIGHT) / 2
			height = (5 * GRID_SLOT_HEIGHT)
		else
			y = (2 * GRID_SLOT_HEIGHT) + ((3 * GRID_SLOT_HEIGHT) / 2)
			height = (3 * GRID_SLOT_HEIGHT)
		end

		local collider = world:newBoxCollider( x, y, z, width, height, depth )
		collider:setKinematic( true )
		collider:setTag( "wall" )

		local new_obstacle = {
			raw_time = raw_obstacle.time,
			spawn_time = spawn_time,
			jump_start_time = jump_start_time,
			hit_time = hit_time,
			tweenZ1 = tweenZ1,
			tweenZ2 = tweenZ2,
			x = x,
			y = y,
			z = wall_spawn_z,
			width = width,
			depth = depth,
			height = height,
			despawn_z = wall_despawn_z,
			alive = true,
			collider = collider
		}

		self.session_data.obstacles[ #self.session_data.obstacles + 1 ] = obstacle( new_obstacle )
	end

	self:set_tweens_start_time( half_jump_duration, music_volume )
end

function level:draw( pass, dt )
	local elapsed = audio_timer.get_elapsed()

	local notes = self.session_data.notes
	local count = #notes

	for i = count, 1, -1 do
		if notes[ i ].alive then
			notes[ i ]:draw( pass, elapsed, dt )
		else
			if notes[ i ].collider_bad then
				notes[ i ].collider_bad:destroy()
			end
			notes[ i ].collider_good:destroy()
			table.remove( notes, i )
		end
	end

	local obstacles = self.session_data.obstacles
	local count = #obstacles

	for i = count, 1, -1 do
		if obstacles[ i ].alive then
			obstacles[ i ]:draw( pass, elapsed, dt )
		else
			obstacles[ i ].collider:destroy()
			table.remove( obstacles, i )
		end
	end
end

function level.load_collection()
	local items = lovr.filesystem.getDirectoryItems( "levels" )
	for _, folder in ipairs( items ) do
		if lovr.filesystem.isDirectory( "levels/" .. folder ) then
			local files = lovr.filesystem.getDirectoryItems( "levels/" .. folder )
			for _, file in ipairs( files ) do
				if file == "info.dat" or file == "Info.dat" then
					-- read and add level
					local contents = lovr.filesystem.read( "levels/" .. folder .. "/" .. file )
					local data = json.decode( contents )

					local new_level = { difficulties = {} }
					new_level.song_name = data._songName
					new_level.song_path = "levels/" .. folder .. "/"
					new_level.song_filename = data._songFilename
					new_level.song_author = data._songAuthorName
					new_level.level_author = data._levelAuthorName
					new_level.bpm = data._beatsPerMinute
					new_level.preview_start_time = data._previewStartTime
					new_level.preview_duration = data._previewDuration
					new_level.cover_image = data._coverImageFilename

					-- get the index of the "Standard" characteristic
					local char_index = 1
					for c, characteristic in ipairs( data._difficultyBeatmapSets ) do
						if characteristic._beatmapCharacteristicName == "Standard" then
							char_index = c
							break
						end
					end

					local diff_props = data._difficultyBeatmapSets[ char_index ]._difficultyBeatmaps
					for i = 1, #diff_props do
						local new_difficulty                    = { notes = {}, obstacles = {}, events = {} }
						new_difficulty.type                     = diff_props[ i ]._difficulty
						new_difficulty.filename                 = diff_props[ i ]._beatmapFilename
						new_difficulty.note_jump_movement_speed = diff_props[ i ]._noteJumpMovementSpeed

						-- fallback to default if njms is set to zero in the difficulty file
						if new_difficulty.note_jump_movement_speed <= 0 then
							new_difficulty.note_jump_movement_speed = FALLBACK_NJS[ new_difficulty.type ]
						end

						new_difficulty.note_jump_start_beat_offset = diff_props[ i ]._noteJumpStartBeatOffset

						-- read the actual difficulty file
						local diff_contents = lovr.filesystem.read( "levels/" .. folder .. "/" .. new_difficulty.filename )
						local diff_data = json.decode( diff_contents )

						for _, note in ipairs( diff_data._notes ) do
							local new_note = {}
							new_note.time = note._time
							new_note.line_index = note._lineIndex
							new_note.line_layer = note._lineLayer
							new_note.type = note._type
							new_note.cut_direction = note._cutDirection
							new_difficulty.notes[ #new_difficulty.notes + 1 ] = new_note
						end

						for _, event in ipairs( diff_data._events ) do
							local new_event = {}
							new_event.time = event._time
							new_event.type = event._type
							new_event.value = event._value
							new_difficulty.events[ #new_difficulty.events + 1 ] = new_event
						end

						for _, obstacle in ipairs( diff_data._obstacles ) do
							local new_obstacle = {}
							new_obstacle.time = obstacle._time
							new_obstacle.line_index = obstacle._lineIndex
							new_obstacle.type = obstacle._type
							new_obstacle.duration = obstacle._duration
							if new_obstacle.duration < 0 then new_obstacle.duration = obstacle._duration * (-1) end -- safecheck for high speed wall
							new_obstacle.width = obstacle._width
							if new_obstacle.width < 0 then new_obstacle.width = obstacle._width * (-1) end -- safecheck for mirrored wall with no collider
							new_difficulty.obstacles[ #new_difficulty.obstacles + 1 ] = new_obstacle
						end

						new_level.difficulties[ #new_level.difficulties + 1 ] = new_difficulty
					end

					level( new_level )
				end
			end
		end
	end

	if #level.collection > 0 then
		level.active_index = 1
	end
end

setmetatable( level, { __call = function( self, ... ) return self:new( ... ) end } )

return level
