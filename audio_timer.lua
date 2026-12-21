local audio_timer = {}

local started = false
local paused = false
local elapsed = 0
local source = nil

function audio_timer.start( src )
	source = src
	started = true
	paused = false
	elapsed = 0
end

function audio_timer.stop()
	started = false
	paused = false
	elapsed = 0
end

function audio_timer.set_paused( bool_paused )
	paused = bool_paused

	if paused then
		source:pause()
	else
		source:play()
	end
end

function audio_timer.update()
	if not paused then
		elapsed = source:tell()
	end
end

function audio_timer.get_elapsed()
	return elapsed
end

function audio_timer.has_started()
	return started
end

function audio_timer.get_started()
	return paused
end

return audio_timer
