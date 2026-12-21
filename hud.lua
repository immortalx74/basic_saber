local util = require( "util" )

local hud = {}

function hud.draw( pass, score, energy, song_mins, song_secs, elapsed_secs )
	pass:push( "state" )
	pass:setShader()
	pass:setDepthTest( "none" )
	pass:setColor( 0.5, 0.5, 0.5, 1 )
	pass:text( "SCORE: " .. score, 3, 3.0, -10, 0.3 )
	pass:text( "ENERGY: " .. string.format( "%.2f", energy ), 3, 2.8, -10, 0.3 )

	local elapsed_mins, elapsed_secs = util.secs_to_time( elapsed_secs )
	local t1, t2, t3, t4 = util.format_time( song_mins, song_secs )
	local e1, e2, e3, e4 = util.format_time( elapsed_mins, elapsed_secs )
	pass:text( e1 .. e2 .. ":" .. e3 .. e4 .. "/" .. t1 .. t2 .. ":" .. t3 .. t4, 3, 2.6, -10, 0.3 )

	pass:pop( "state" )
end

return hud
