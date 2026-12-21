local util = require( "util" )
local rings = require( "rings" )

local lights = {}

lights.collection = {
	{
		transform = mat4( vector( -4.25, 0, -58.1 ), quaternion( 0, 0, 1, 0 ) ),
		size = vector( 0.2, 0.2, 100 ),
		color = { 4, 4, 4 },
		intensity = 0.2
	},
	{
		transform = mat4( vector( 4.25, 0, -58.1 ), quaternion( 0, 0, 1, 0 ) ),
		size = vector( 0.2, 0.2, 100 ),
		color = { 4, 4, 4 },
		intensity = 0.2
	},
	{
		transform = mat4( vector( 1, 4.6, -65 ), quaternion( -0.645, 0, 0, 1 ) ),
		size = vector( 2.5, 0.2, 0.2 ),
		color = { 4, 4, 4 },
		intensity = 3
	},
	{
		transform = mat4( vector( -1, 4.6, -65 ), quaternion( 0.645, 0, 0, 1 ) ),
		size = vector( 2.5, 0.2, 0.2 ),
		color = { 4, 4, 4 },
		intensity = 3
	},
}

function lights.init()
	local z_off = 0
	local an = rings[ 2 ].transform:getOrientation()
	local angle = (math.pi / 4) + an

	for i = 1, 10 do
		local left = { transform = mat4( vector( -23.2, 0, z_off ), quaternion( 0, 0, 1, 0 ) ), size = vector( 0.14, 6, 0.14 ), position = vector( -23.2, 0, z_off ), color = { 4, 0, 0 }, intensity = 3 }
		local right = { transform = mat4( vector( 23.2, 0, z_off ), quaternion( 0, 0, 1, 0 ) ), size = vector( 0.14, 6, 0.14 ), position = vector( 23.2, 0, z_off ), color = { 4, 0, 0 }, intensity = 3 }
		local top = { transform = mat4( vector( 0, 23.2, z_off ), quaternion( 0, 0, 1, 0 ) ), size = vector( 6, 0.14, 0.14 ), position = vector( 0, 23.2, z_off ), color = { 4, 0, 0 }, intensity = 3 }
		local bottom = { transform = mat4( vector( 0, -23.2, z_off ), quaternion( 0, 0, 1, 0 ) ), size = vector( 6, 0.14, 0.14 ), position = vector( 0, -23.2, z_off ), color = { 4, 0, 0 }, intensity = 3 }

		local q = quaternion( angle, 0, 0, 1 )

		lights.collection[ #lights.collection + 1 ] = left
		lights.collection[ #lights.collection + 1 ] = right
		lights.collection[ #lights.collection + 1 ] = top
		lights.collection[ #lights.collection + 1 ] = bottom

		z_off = z_off - 10
		angle = angle - math.rad( 9 )
	end
end

function lights.rotate()
	local angle = (math.pi / 4) + rings[ 2 ].tween:progress()

	for i = 5, 44, 4 do
		for j = 0, 3 do
			local light = lights.collection[ i + j ]
			local q = quaternion( angle, 0, 0, 1 )
			light.transform:set( q * light.position, q )
		end
		angle = angle - math.rad( 9 )
	end
end

function lights.draw( pass )
	for i, light in ipairs( lights.collection ) do
		local now = lovr.timer.getTime()
		if math.sin( now ) > 0.5 and i > 4 then
			light.color = { 0, 0, 5 }
		elseif math.sin( now ) <= 0.5 and i > 4 then
			light.color = { 5, 0, 0 }
		else
			-- light.intensity = math.sin( now * 0.4 ) * 3
			light.intensity = 3
			light.color = { math.sin( now * 0.4 ) * 5, math.sin( now * 0.4 ) * 5, math.sin( now * 0.4 ) * 5 }
		end
		pass:setColor( unpack( light.color ) )
		pass:box( mat4( light.transform ):scale( light.size ) )
	end
end

return lights
