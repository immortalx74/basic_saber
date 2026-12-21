local res = {}

function res.load()
	res.font = lovr.graphics.newFont( "res/Nexa-Heavy.ttf" )

	res.mdl_cube_blue = lovr.graphics.newModel( "res/cube_blue.glb" )
	res.mdl_cube_red = lovr.graphics.newModel( "res/cube_red.glb" )
	res.mdl_cube_blue_dot = lovr.graphics.newModel( "res/cube_blue_dot.glb" )
	res.mdl_cube_red_dot = lovr.graphics.newModel( "res/cube_red_dot.glb" )
	res.mdl_bomb = lovr.graphics.newModel( "res/bomb.glb" )
	res.mdl_player_column = lovr.graphics.newModel( "res/player_column.glb" )
	res.mdl_player_platform = lovr.graphics.newModel( "res/player_platform.glb" )
	res.mdl_saber_blue = lovr.graphics.newModel( "res/saber_blue.glb" )
	res.mdl_saber_red = lovr.graphics.newModel( "res/saber_red.glb" )
	res.mdl_track = lovr.graphics.newModel( "res/track.glb" )
	res.mdl_track_top = lovr.graphics.newModel( "res/track_top.glb" )
	res.mdl_rings_small = lovr.graphics.newModel( "res/rings_small.glb" )
	res.mdl_rings_big = lovr.graphics.newModel( "res/rings_big.glb" )
	res.mdl_arena = lovr.graphics.newModel( "res/arena.glb" )
	res.mdl_menu = lovr.graphics.newModel( "res/menu.glb" )

	res.sdr_lights = lovr.graphics.newShader( "unlit", "res/lights.fs" )
	res.sdr_probe = lovr.graphics.newShader( "unlit", "res/probe.fs" )

	res.tex_beamfx = lovr.graphics.newTexture( "res/beam.png" )
	res.tex_feet = lovr.graphics.newTexture( "res/feet.png" )
	res.tex_logo = lovr.graphics.newTexture( "res/logo.png" )
	res.tex_logo_a = lovr.graphics.newTexture( "res/logo_a.png" )
	res.tex_skybox = lovr.graphics.newTexture( "res/skybox.png" )

	res.msk_theme = lovr.audio.newSource( "res/backgroundmusicmaster-clean-tech-ambient-voiceover-bed-515246.mp3" )
	res.msk_drone = lovr.audio.newSource( "res/bretbernhoft-rumbling-23-441042.mp3" )

	res.sfx_hits = {
		good = {
			left = {
				lovr.audio.newSource( "res/HitLongLeft1.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitLongLeft2.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitLongLeft3.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitLongLeft4.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitLongLeft5.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortLeft1.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortLeft2.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortLeft3.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortLeft4.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortLeft5.wav", { decode = true, spatial = true, pitchable = false } ),
			},
			right = {
				lovr.audio.newSource( "res/HitLongRight1.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitLongRight2.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitLongRight3.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitLongRight4.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitLongRight5.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortRight1.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortRight2.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortRight3.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortRight4.wav", { decode = true, spatial = true, pitchable = false } ),
				lovr.audio.newSource( "res/HitShortRight5.wav", { decode = true, spatial = true, pitchable = false } ),
			}
		},
		bad = {
			lovr.audio.newSource( "res/BadCut0.wav", { decode = true, spatial = true, pitchable = false } ),
			lovr.audio.newSource( "res/BadCut1.wav", { decode = true, spatial = true, pitchable = false } ),
			lovr.audio.newSource( "res/BadCut2.wav", { decode = true, spatial = true, pitchable = false } ),
			lovr.audio.newSource( "res/BadCut3.wav", { decode = true, spatial = true, pitchable = false } ),
		}
	}

	for i, v in ipairs( res.sfx_hits.good.left ) do
		v:setSpatialization( 1.0 )
	end

	for i, v in ipairs( res.sfx_hits.good.right ) do
		v:setSpatialization( 1.0 )
	end

	for i, v in ipairs( res.sfx_hits.bad ) do
		v:setSpatialization( 1.0 )
	end
end

return res
