local json = require( "json" )

local settings = {}

settings.data = {
	player_height = 1.80,
	haptics = true,
	no_fail = false,
	note_jump_beat_offset = NOTE_JUMP_BEAT_OFFSET.DEFAULT,
	music_volume = 1.0,
	sfx_volume = 0.8
}

function settings.load()
	local contents, error = lovr.filesystem.read( "settings.json" )

	if error == "Not found" then
		local success, write_error = lovr.filesystem.write( "settings.json", json.encode( settings.data ) )
	else
		settings.data = json.decode( contents )
	end
end

function settings.save()
	local success, write_error = lovr.filesystem.write( "settings.json", json.encode( settings.data ) )
end

return settings
