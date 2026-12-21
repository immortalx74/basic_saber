local textfx = { collection = {} }

local DURATION = 0.6
local SPEED = 0.1
local GRAVITY = 0
local SCALE = 0.5

function textfx:new( x, y, z, text, duration, speed, gravity, scale, red )
	local obj = {}
	setmetatable( obj, { __index = self } )

	obj.x = x
	obj.y = y
	obj.z = z
	obj.text = text
	obj.finished = false
	obj.time = 0
	obj.duration = duration or DURATION
	obj.speed = speed or SPEED
	obj.gravity = gravity or GRAVITY
	obj.scale = scale or SCALE
	obj.alpha = 1
	obj.red = red or false

	textfx.collection[ #textfx.collection + 1 ] = obj

	return obj
end

function textfx:draw( pass, dt )
	self.time = self.time + dt

	if self.time <= self.duration then
		local progress = self.time / self.duration
		self.z = self.z - (progress * self.speed)
		self.y = self.y - (self.gravity * dt)
		self.alpha = 1 - progress
		if self.red then pass:setColor( 1, 0, 0 ) end
		pass:text( self.text, self.x, self.y, self.z, self.scale )
		pass:setColor( 1, 1, 1 )
	else
		self.finished = true
	end
end

function textfx.draw_collection( pass, dt )
	pass:push( "state" )
	pass:setShader()
	pass:setDepthTest( "none" )

	for i = #textfx.collection, 1, -1 do
		local item = textfx.collection[ i ]
		if item.finished then
			table.remove( textfx.collection, i )
		else
			pass:setColor( 0.5, 0.5, 0.5, item.alpha )
			item:draw( pass, dt )
		end
	end

	pass:pop( "state" )
end

function textfx.clear_collection()
	textfx.collection = {}
end

setmetatable( textfx, { __call = function( self, ... ) return self:new( ... ) end } )

return textfx
