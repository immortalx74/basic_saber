if lovr.filesystem.isFused() then
	local base = lovr.filesystem.getSource():match( '(.+)[/\\].-' )
	assert( lovr.filesystem.mount( base, "", true ) )
end

local game = require( "game" )

function lovr.load()
	game.init()
end

function lovr.update( dt )
	game.update( dt )
end

function lovr.draw( pass )
	game.draw( pass )
end
