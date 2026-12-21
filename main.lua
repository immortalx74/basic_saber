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
