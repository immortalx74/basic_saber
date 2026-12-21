local tweener = require( "tweener" )
local util = require( "util" )
local res = require( "res" )

local rings = {
	{ transform = mat4(), angle = 0, cooldown = nil, tween = nil, animate = true, mdl = nil }, -- small
	{ transform = mat4(), angle = 0, cooldown = nil, tween = nil, animate = true, mdl = nil }
}

function rings.init( start_time )
	rings[ 1 ].mdl = res.mdl_rings_small
	rings[ 2 ].mdl = res.mdl_rings_big
	rings[ 1 ].tween = tweener( 0, math.pi / 2, util.random_float( 2.0, 5.0 ), "inOutCubic" )
	rings[ 2 ].tween = tweener( 0, -math.pi / 2, util.random_float( 4.0, 8.0 ), "inOutCubic" )
	rings[ 1 ].tween:start( start_time )
	rings[ 2 ].tween:start( start_time + 5.0 )
end

function rings.draw( audio_timer, pass )
	for i, ring in ipairs( rings ) do
		if ring.cooldown then
			if ring.tween.completed then
				ring.cooldown = nil
			end
		end

		if ring.tween.completed and not ring.cooldown then
			local cur_progress = ring.tween:progress()
			ring.tween = tweener( cur_progress, -cur_progress, util.random_float( 4.0, 8.0 ), "inOutCubic" )
			ring.cooldown = util.random_float( 6.0, 12.0 )
			ring.tween:start( lovr.timer.getTime() + ring.cooldown )
		end

		ring.transform:setOrientation( ring.tween:progress(), 0, 0, 1 )
		pass:draw( ring.mdl, ring.transform )
	end
end

return rings
