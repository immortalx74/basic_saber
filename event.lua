local event = {}

function event:new( data )
	local obj = data
	setmetatable( obj, { __index = self } )

	return obj
end

function event:draw()

end

setmetatable( event, { __call = function( self, ... ) return self:new( ... ) end } )

return event
