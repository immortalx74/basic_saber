local res = require( "res" )

local obstacle = {}

function obstacle:new( data )
	local obj = data
	setmetatable( obj, { __index = self } )

	return obj
end

function obstacle:draw( pass, elapsed, dt )
	if elapsed >= self.spawn_time then
		self.z = (not self.tweenZ1.completed) and self.tweenZ1:progress() or self.tweenZ2:progress()
		if self.z < self.despawn_z then
			self.collider:setPosition( self.x, self.y, self.z )
			pass:push( "state" )
			pass:setShader()
			pass:setDepthTest( "none" )
			pass:setColor( 1, 0.4, 0.4, 0.01 )
			pass:box( self.x, self.y, self.z, self.width, self.height, self.depth )
			pass:setColor( 1, 1, 1, 1 )
			pass:box( self.x, self.y, self.z, self.width, self.height, self.depth, 0, 0, 0, 0, "line" )
			pass:pop( "state" )
		else
			self.alive = false
		end
	end
end

setmetatable( obstacle, { __call = function( self, ... ) return self:new( ... ) end } )

return obstacle
