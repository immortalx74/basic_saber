local collision = require( "collision" )
local res = require( "res" )

local sabers = {
	{ color = SABER_COLOR.RED,  hand = "left",  mdl = nil, transform = mat4(), curr_tip = vector(), curr_hilt = vector(), prev_tip = vector(), prev_hilt = vector() },
	{ color = SABER_COLOR.BLUE, hand = "right", mdl = nil, transform = mat4(), curr_tip = vector(), curr_hilt = vector(), prev_tip = vector(), prev_hilt = vector() },
}

function sabers.init()
	sabers[ 1 ].mdl = res.mdl_saber_red
	sabers[ 2 ].mdl = res.mdl_saber_blue
end

function sabers.update( dt, world, level, game )
	for i, saber in ipairs( sabers ) do
		local x, y, z, angle, ax, ay, az = lovr.headset.getPose( saber.hand )
		saber.transform = mat4( vector( x, y, z ), quaternion( angle, ax, ay, az ) ):rotate( -0.5, 1, 0, 0 )

		saber.prev_hilt = saber.curr_hilt
		saber.prev_tip = saber.curr_tip

		saber.curr_hilt = vector( x, y, z )
		local m = mat4( saber.transform ):translate( 0, 0, -1 )
		local x, y, z = m:getPosition()
		saber.curr_tip = vector( x, y, z )

		world:raycast( saber.curr_hilt, saber.curr_tip, nil,
			function( collider, shape, x, y, z, nx, ny, nz, tri, fraction )
				collision.note_handler( collider, saber, level, game )
				-- return 0.0
			end
		)
	end
end

function sabers.draw( pass )
	for i, saber in ipairs( sabers ) do
		pass:draw( saber.mdl, saber.transform )
	end
end

return sabers
