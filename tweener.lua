local audio_timer = require( "audio_timer" )
local easing = require( "easing" )

EASING = {
	[ "linear" ]       = easing.linear,
	[ "inQuad" ]       = easing.inQuad,
	[ "outQuad" ]      = easing.outQuad,
	[ "inOutQuad" ]    = easing.inOutQuad,
	[ "outInQuad" ]    = easing.outInQuad,
	[ "inCubic" ]      = easing.inCubic,
	[ "outCubic" ]     = easing.outCubic,
	[ "inOutCubic" ]   = easing.inOutCubic,
	[ "outInCubic" ]   = easing.outInCubic,
	[ "inQuart" ]      = easing.inQuart,
	[ "outQuart" ]     = easing.outQuart,
	[ "inOutQuart" ]   = easing.inOutQuart,
	[ "outInQuart" ]   = easing.outInQuart,
	[ "inQuint" ]      = easing.inQuint,
	[ "outQuint" ]     = easing.outQuint,
	[ "inOutQuint" ]   = easing.inOutQuint,
	[ "outInQuint" ]   = easing.outInQuint,
	[ "inSine" ]       = easing.inSine,
	[ "outSine" ]      = easing.outSine,
	[ "inOutSine" ]    = easing.inOutSine,
	[ "outInSine" ]    = easing.outInSine,
	[ "inExpo" ]       = easing.inExpo,
	[ "outExpo" ]      = easing.outExpo,
	[ "inOutExpo" ]    = easing.inOutExpo,
	[ "outInExpo" ]    = easing.outInExpo,
	[ "inCirc" ]       = easing.inCirc,
	[ "outCirc" ]      = easing.outCirc,
	[ "inOutCirc" ]    = easing.inOutCirc,
	[ "outInCirc" ]    = easing.outInCirc,
	[ "inElastic" ]    = easing.inElastic,
	[ "outElastic" ]   = easing.outElastic,
	[ "inOutElastic" ] = easing.inOutElastic,
	[ "outInElastic" ] = easing.outInElastic,
	[ "inBack" ]       = easing.inBack,
	[ "outBack" ]      = easing.outBack,
	[ "inOutBack" ]    = easing.inOutBack,
	[ "outInBack" ]    = easing.outInBack,
	[ "inBounce" ]     = easing.inBounce,
	[ "outBounce" ]    = easing.outBounce,
	[ "inOutBounce" ]  = easing.inOutBounce,
	[ "outInBounce" ]  = easing.outInBounce
}

local tweener = {}

function tweener:new( initial, target, duration, ease_func, start ) -- bool start to start immediately
	local obj = {}
	setmetatable( obj, { __index = self } )

	obj.b = initial
	obj.c = target - initial
	obj.d = duration
	obj.ease = EASING[ ease_func ]
	obj.started = (start ~= nil) and start or false
	obj.start_time = start and lovr.timer.getTime() or 0
	obj.completed = false

	return obj
end

function tweener:start( custom_time ) -- start immediately or at a preset time
	if not self.started then
		self.start_time = custom_time or lovr.timer.getTime()
		self.started = true
	end
end

function tweener:stop()
	self.started = false
	self.start_time = 0
	self.completed = false
end

function tweener:reset()
	self.start_time = lovr.timer.getTime()
	self.started = true
	self.completed = false
end

function tweener:reverse()
	local end_value = self.b + self.c
	self.b = end_value
	self.c = -self.c
	self.started = false
	self.start_time = 0
	self.completed = false
end

function tweener:progress()
	if self.started then
		if self.completed then
			return self.b + self.c
		else
			local now = lovr.timer.getTime()
			if now >= self.start_time then
				local t = now - self.start_time
				if t < self.d then
					return self.ease( t, self.b, self.c, self.d )
				else
					self.completed = true
					return self.b + self.c
				end
			else
				return self.b
			end
		end
	else
		return self.b
	end

	return self.b + self.c
end

setmetatable( tweener, { __call = function( self, ... ) return self:new( ... ) end } )

return tweener
