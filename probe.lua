local res = require( "res" )

local probe = {}

local INTENSITY_SCALE = 1000

function probe.init()
	local center = vector( 0, 0, 0 )
	local x, y, z = vector( 1, 0, 0 ), vector( 0, 1, 0 ), vector( 0, 0, 1 )

	probe.texture = lovr.graphics.newTexture( 512, 512, 6, { type = "cube", format = "rgba16f", mipmaps = true } )
	probe.pass = lovr.graphics.newPass( probe.texture )
	probe.pass:setClear( 0, 0, 0, 1 )

	probe.projection = mat4():perspective( math.rad( 90 ), 1, .1, 0 )
	probe.faces = {
		mat4():lookAt( center, center - x, y ),
		mat4():lookAt( center, center + x, y ),
		mat4():lookAt( center, center + y, -z ),
		mat4():lookAt( center, center - y, z ),
		mat4():lookAt( center, center + z, y ),
		mat4():lookAt( center, center - z, y ),
	}
end

function probe.draw( lights_collection )
	probe.pass:reset()

	for i = 1, 6 do
		probe.pass:setProjection( i, probe.projection )
		probe.pass:setViewPose( i, probe.faces[ i ], true )
	end

	probe.pass:setShader( res.sdr_probe )

	for _, light in ipairs( lights_collection ) do
		probe.pass:setColor( light.color[ 1 ], light.color[ 2 ], light.color[ 3 ], light.intensity / INTENSITY_SCALE )
		probe.pass:box( mat4( light.transform ):scale( light.size ) )
	end
end

return probe
