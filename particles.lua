local util = require( "util" )
local particles = { dust = {}, hits = {} }

local particle_scale = 0.001
local gravity = -3.0
local drag = 0.96

function particles.generate_dust()
	particles.dust = {}

	local hx, hy, hz = lovr.headset.getPosition( "head" )

	for i = 1, 1000 do
		local x = util.random_float( -12, 12 )
		local y = util.random_float( -12, 12 )
		local z = util.random_float( -20, 4 )

		local particle = {
			transform = mat4( vector( x, y, z ), vector( vector.distance( vector( hx, hy, hz ), vector( x, y, z ) ) * particle_scale ) ),
			velocity = vector( lovr.math.randomNormal( 0.05, 0 ), lovr.math.randomNormal( 0.05, 0.02 ), lovr.math.randomNormal( 0.05, 0 ) ),
			age = util.random_float( 0, 6 ),
			lifetime = util.random_float( 5, 9 )
		}

		particles.dust[ #particles.dust + 1 ] = particle
	end
end

function particles.generate_hit( x, y, z )
	local batch = {}
	for i = 1, 200 do
		local px = util.random_float( x - 0.2, x + 0.2 )
		local py = util.random_float( y - 0.2, y + 0.2 )
		local pz = util.random_float( z - 0.2, z + 0.2 )

		local particle = {
			transform = mat4( vector( px, py, pz ), vector( particle_scale * 5 ) ),
			velocity = vector( util.random_float( -1.5, 1.5 ), util.random_float( 1.0, 3.0 ), util.random_float( -1.5, 1.5 ) ),
			age = util.random_float( 0, 0.3 ),
			lifetime = util.random_float( 0.3, 0.7 )
		}

		batch[ #batch + 1 ] = particle
	end

	particles.hits[ #particles.hits + 1 ] = batch
end

function particles.destroy()
	particles.dust = {}
end

function particles.draw_hits( pass, dt )
	for _, batch in ipairs( particles.hits ) do
		for i = #batch, 1, -1 do
			local p = batch[ i ]
			p.age = p.age + dt

			if p.age >= p.lifetime then
				table.remove( batch, i )
			else
				p.velocity.y = p.velocity.y + gravity * dt

				local damping = math.pow( drag, dt * 60 )
				p.velocity.x = p.velocity.x * damping
				p.velocity.z = p.velocity.z * damping

				p.transform:translate( p.velocity ):rotate( dt, 0, 1, 0 )

				local alpha = 1.0 - (p.age / p.lifetime)
				pass:setColor( 1, 1, 1, alpha )
				pass:plane( p.transform )
			end
		end
	end

	for i = #particles.hits, 1, -1 do
		if #particles.hits[ i ] == 0 then
			table.remove( particles.hits, i )
		end
	end
end

function particles.draw_dust( pass, dt )
	for i, p in ipairs( particles.dust ) do
		p.age = (p.age + dt) % p.lifetime

		if p.age >= p.lifetime then
			while true do
				local x = util.random_float( -12, 12 )
				local y = util.random_float( -12, 12 )
				local z = util.random_float( -4, 30 )

				if y < 1 and y > 2 and z < -1 and z > 1 then
					break
				end
			end

			p.transform = mat4( vector( x, y, z ), vector( vector.distance( vector( hx, hy, hz ), vector( x, y, z ) ) * particle_scale ) )
		end

		p.transform:translate( p.velocity ):rotate( dt, 0, 1, 0 )
		local alpha = math.sin( (p.age / p.lifetime) * math.pi * 6 ) * 0.7
		pass:setColor( 1, 1, 1, alpha )

		pass:plane( p.transform )
	end
end

return particles
