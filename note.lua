local beamfx = require( "beamfx" )
local res = require( "res" )

local note = {}

function note:new( data )
	local obj = data
	setmetatable( obj, { __index = self } )

	obj.beamfx_spawned = false
	obj.miss_spawned = false
	obj.beam = nil
	obj.score = 0

	return obj
end

function note:create_colliders( world )
	if self.cut_direction == 8 then
		self.collider_good = world:newBoxCollider( 0, 0, -100, NOTE_HITBOX.DOT.W, NOTE_HITBOX.DOT.H, NOTE_HITBOX.DOT.D )
		self.collider_good:setUserData( { type = self.type, cut_direction = self.cut_direction, hitbox_type = NOTE_HITBOX_TYPE.DOT, offset = NOTE_HITBOX.DOT.OFFSET } )
		self.collider_bad = world:newBoxCollider( 0, 0, -100, NOTE_HITBOX.BAD_CUT.W, NOTE_HITBOX.BAD_CUT.H, NOTE_HITBOX.BAD_CUT.D )
		self.collider_bad:setUserData( { type = self.type, cut_direction = self.cut_direction, hitbox_type = NOTE_HITBOX_TYPE.BAD_CUT } )
		self.collider_bad:setKinematic( true )
		self.collider_bad:setTag( "note_bad" )
	else
		if self.type == NOTE_TYPE.BOMB then
			self.collider_good = world:newSphereCollider( 0, 0, -100, NOTE_HITBOX.BOMB.RADIUS )
			self.collider_good:setUserData( {
				type = self.type,
				cut_direction = self.cut_direction,
				hitbox_type = NOTE_HITBOX_TYPE.BOMB,
				offset = NOTE_HITBOX.BOMB
					.OFFSET
			} )
		else
			self.collider_good = world:newBoxCollider( 0, 0, -100, NOTE_HITBOX.ARROW.W, NOTE_HITBOX.ARROW.H, NOTE_HITBOX.ARROW.D )
			self.collider_good:setUserData( {
				type = self.type,
				cut_direction = self.cut_direction,
				hitbox_type = NOTE_HITBOX_TYPE.ARROW,
				offset = NOTE_HITBOX.ARROW
					.OFFSET
			} )
			self.collider_bad = world:newBoxCollider( 0, 0, -100, NOTE_HITBOX.BAD_CUT.W, NOTE_HITBOX.BAD_CUT.H, NOTE_HITBOX.BAD_CUT.D )
			self.collider_bad:setUserData( { type = self.type, cut_direction = self.cut_direction, hitbox_type = NOTE_HITBOX_TYPE.BAD_CUT } )
			self.collider_bad:setKinematic( true )
			self.collider_bad:setTag( "note_bad" )
		end
	end

	self.collider_good:setKinematic( true )
	self.collider_good:setTag( "note_good" )
end

function note:draw( pass, elapsed, dt )
	if elapsed >= self.spawn_time then
		if self.flip then
			self.x = self.tweenX:progress()
		end

		if self.has_two_step_Y_tween then
			self.y = (not self.tweenY1.completed) and self.tweenY1:progress() or self.tweenY2:progress()
		else
			self.y = self.tweenY:progress()
		end
		self.z = (not self.tweenZ1.completed) and self.tweenZ1:progress() or self.tweenZ2:progress()

		if self.z < NOTE_DESPAWN_Z then
			if self.tweenZ1.completed and not self.beamfx_spawned then
				self.beamfx_spawned = true
				self.beam = beamfx( self.x, self.y, self.z )
			end

			if self.beamfx_spawned then
				pass:push( "state" )
				pass:setMaterial( res.tex_beamfx )
				local color = self.type == NOTE_TYPE.RED and COLOR_BEAM_RED or COLOR_BEAM_BLUE
				self.beam:draw( pass, dt, color )
				pass:pop( "state" )
			end

			local mdl = self.type == NOTE_TYPE.RED and res.mdl_cube_red or res.mdl_cube_blue
			if self.type == NOTE_TYPE.BOMB then mdl = res.mdl_bomb end
			if self.cut_direction == 8 then
				mdl = self.type == NOTE_TYPE.RED and res.mdl_cube_red_dot or res.mdl_cube_blue_dot
			end

			local m = mat4( vector( self.x, self.y, self.z ) )
			m:rotate( self.tweenrotZ:progress(), 0, 0, 1 )
			pass:draw( mdl, m )

			local col_data = self.collider_good:getUserData()
			local angle, ax, ay, az = m:getOrientation()
			self.collider_good:setPose( self.x, self.y, self.z + col_data.offset, angle, ax, ay, az )
			if self.collider_bad then
				self.collider_bad:setPose( self.x, self.y, self.z, angle, ax, ay, az )
			end
		else
			self.alive = false
		end
	end
end

setmetatable( note, { __call = function( self, ... ) return self:new( ... ) end } )

return note
