local beamfx = {}

local duration = 0.2

function beamfx:new( x, y, z )
	local obj = {}
	setmetatable( obj, { __index = self } )

	obj.x = x
	obj.y = y
	obj.z = z
	obj.time = 0

	return obj
end

function beamfx:draw( pass, dt, color )
	self.time = self.time + dt
	if self.time <= duration then
		local progress = self.time / duration
		local width = 1.0 * (1 - progress)
		local ease = 1 - (1 - progress) ^ 3
		local height = 0.2 + (10 * ease)
		local alpha = 1 - progress
		local y = self.y + (height * 0.5)
		pass:setColor( color[ 1 ], color[ 2 ], color[ 3 ], alpha )
		pass:plane( self.x, y, self.z, width, height )
		pass:setColor( 1, 1, 1, 1 )
	end
end

setmetatable( beamfx, { __call = function( self, ... ) return self:new( ... ) end } )

return beamfx
