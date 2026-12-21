local res = require( "res" )
local util = require( "util" )
local level = require( "level" )
local settings = require( "settings" )

local menu = {}

local col_btn = { 0.1, 0.1, 0.1 }
local col_btn_highlight = { 0.3, 0.1, 0.6 }
local col_btn_text = { 0.9, 0.9, 0.9 }
local col_btn_text_start = { 0.2, 0.9, 0.2 }
local menu_w = 1926
local menu_h = 1024
local list_selected_index = 1
local list_scroll = 0
local list_count = 0
local dominant_hand = "right"

menu.state = MENU_STATE.HOME
menu.tex = lovr.graphics.newTexture( 1926, 1024 )
menu.pass = lovr.graphics.newPass( menu.tex )
menu.btn_home_play = { x = menu_w / 2, y = 300, w = 380, h = 120, text = "PLAY" }
menu.btn_settings = { x = menu_w / 2, y = 480, w = 380, h = 120, text = "SETTINGS" }
menu.btn_exit = { x = menu_w / 2, y = 660, w = 380, h = 120, text = "EXIT" }
menu.btn_back = { x = 110, y = 86, w = 100, h = 100 }
menu.btn_list_up = { x = 1210, y = 86, w = 100, h = 100 }
menu.btn_list_down = { x = 1210, y = 86 + (8 * 100) + (7 * 20) - 100, w = 100, h = 100 }
menu.btn_start_level = { x = 1600, y = 86 + (8 * 100) + (7 * 20) - 100, w = 300, h = 60, text = "START" }

menu.btn_njbo_close = { x = 720, y = 86, w = 240, h = 100, text = "CLOSE" }
menu.btn_njbo_closer = { x = 720 + 260, y = 86, w = 240, h = 100, text = "CLOSER" }
menu.btn_njbo_default = { x = 720 + (260 * 2), y = 86, w = 240, h = 100, text = "DEFAULT" }
menu.btn_njbo_further = { x = 720 + (260 * 3), y = 86, w = 240, h = 100, text = "FURTHER" }
menu.btn_njbo_far = { x = 720 + (260 * 4), y = 86, w = 240, h = 100, text = "FAR" }

menu.btn_player_height_left = { x = 650, y = 86 + 120, w = 100, h = 100 }
menu.btn_player_height_right = { x = 950, y = 86 + 120, w = 100, h = 100 }

menu.btn_music_volume_left = { x = 650, y = 86 + (2 * 120), w = 100, h = 100 }
menu.btn_music_volume_right = { x = 950, y = 86 + (2 * 120), w = 100, h = 100 }
menu.btn_sfx_volume_left = { x = 650, y = 86 + (3 * 120), w = 100, h = 100 }
menu.btn_sfx_volume_right = { x = 950, y = 86 + (3 * 120), w = 100, h = 100 }

menu.chk_haptics = { x = 650, y = 86 + (4 * 120), w = 100, h = 100 }
menu.chk_no_fail = { x = 650, y = 86 + (5 * 120), w = 100, h = 100 }

menu.ray = { pos = vector(), dir = vector(), transform = mat4() }
menu.thumb_tex = nil
menu.thumb_tex_size = { w = 0, h = 0, plane_w = 0, plane_h = 0 }
menu.preview = { source = nil, timestamp = 0, duration = 0 }
menu.logo = { timestamp = 0, duration = 0, state = true }

function menu.start_play( game )
	game.player_score = 0
	game.player_energy = 0.5
	game.fail = { started = false, timestamp = nil }
	game.state = GAME_STATE.PLAY
	menu.state = MENU_STATE.HOME
	local active_level = level.collection[ level.active_index ]
	active_level:init( game.note_jump_beat_offset, game.player_height, game.world, game.music_volume )
end

function menu.raycast( origin, dir )
	local RADIUS = 4.0
	local HEIGHT = 2.5
	local HALF_ANGLE = (4.7 / RADIUS) / 2

	local miss_end = origin + dir * 6.0

	local a = dir.x * dir.x + dir.z * dir.z
	local b = 2 * (origin.x * dir.x + origin.z * dir.z)
	local c = (origin.x * origin.x + origin.z * origin.z) - (RADIUS * RADIUS)

	local disc = b * b - 4 * a * c
	if a < 1e-6 or disc < 0 then return false, nil, nil, miss_end end

	local sqrtDisc = math.sqrt( disc )
	local t = (-b - sqrtDisc) / (2 * a)
	if t <= 0 then t = (-b + sqrtDisc) / (2 * a) end
	if t <= 0 then return false, nil, nil, miss_end end

	local hit = origin + dir * t
	local angle = math.atan2( hit.x, -hit.z )

	if hit.y < 0 or hit.y > HEIGHT or math.abs( angle ) > HALF_ANGLE then
		return false, nil, nil, miss_end
	end

	local px = math.floor( ((angle + HALF_ANGLE) / (HALF_ANGLE * 2)) * 1926 )
	local py = math.floor( (1.0 - (hit.y / HEIGHT)) * 1024 )

	return true, px, py, hit
end

function menu.play_preview( game )
	local song_path = level.collection[ level.active_index ].song_path
	local song_filename = level.collection[ level.active_index ].song_filename
	local preview_start_time = level.collection[ level.active_index ].preview_start_time

	if menu.preview.source then
		menu.preview.source:stop()
		menu.preview.source:release()
	end

	menu.preview.source = lovr.audio.newSource( song_path .. song_filename )
	menu.preview.source:setLooping( false )
	menu.preview.timestamp = lovr.timer.getTime()
	menu.preview.duration = level.collection[ level.active_index ].preview_duration
	menu.preview.source:seek( preview_start_time )
	menu.preview.source:play()
	menu.preview.source:setVolume( game.music_volume )
	res.msk_theme:stop()
end

function menu.set_active_thumb()
	local song_path = level.collection[ level.active_index ].song_path
	local cover_image_filename = level.collection[ level.active_index ].cover_image

	if menu.thumb_tex then
		menu.thumb_tex:release()
	end

	menu.thumb_tex = lovr.graphics.newTexture( song_path .. "/" .. cover_image_filename )
	menu.thumb_tex_size.w, menu.thumb_tex_size.h = menu.thumb_tex:getDimensions()

	if menu.thumb_tex_size.w > menu.thumb_tex_size.h then
		local ratio = menu.thumb_tex_size.w / menu.thumb_tex_size.h
		menu.thumb_tex_size.plane_w = 300
		menu.thumb_tex_size.plane_h = 300 / ratio
	elseif menu.thumb_tex_size.h > menu.thumb_tex_size.w then
		local ratio = menu.thumb_tex_size.h / menu.thumb_tex_size.w
		menu.thumb_tex_size.plane_h = 300
		menu.thumb_tex_size.plane_w = 300 / ratio
	elseif menu.thumb_tex_size.h == menu.thumb_tex_size.w then
		menu.thumb_tex_size.plane_h = 300
		menu.thumb_tex_size.plane_w = 300
	end
end

function menu.draw_home( pass, hit, px, py, game )
	menu.pass:setColor( col_btn )
	menu.pass:plane( menu.btn_home_play.x, menu.btn_home_play.y, 0, menu.btn_home_play.w, menu.btn_home_play.h )
	menu.pass:setColor( col_btn_text )
	menu.pass:text( menu.btn_home_play.text, menu.btn_home_play.x, menu.btn_home_play.y, 0, 60 )

	menu.pass:setColor( col_btn )
	menu.pass:plane( menu.btn_settings.x, menu.btn_settings.y, 0, menu.btn_settings.w, menu.btn_settings.h )
	menu.pass:setColor( col_btn_text )
	menu.pass:text( menu.btn_settings.text, menu.btn_settings.x, menu.btn_settings.y, 0, 60 )

	menu.pass:setColor( col_btn )
	menu.pass:plane( menu.btn_exit.x, menu.btn_exit.y, 0, menu.btn_exit.w, menu.btn_exit.h )
	menu.pass:setColor( col_btn_text )
	menu.pass:text( menu.btn_exit.text, menu.btn_exit.x, menu.btn_exit.y, 0, 60 )

	if lovr.headset.wasPressed( dominant_hand, "trigger" ) and hit then
		if util.point_in_rect( px, py, menu.btn_home_play.x - (menu.btn_home_play.w / 2), menu.btn_home_play.y - (menu.btn_home_play.h / 2), menu.btn_home_play.w, menu.btn_home_play.h ) then
			menu.state = MENU_STATE.SELECT_LEVEL
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_settings.x - (menu.btn_settings.w / 2), menu.btn_settings.y - (menu.btn_settings.h / 2), menu.btn_settings.w, menu.btn_settings.h ) then
			menu.state = MENU_STATE.SETTINGS
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_exit.x - (menu.btn_exit.w / 2), menu.btn_exit.y - (menu.btn_exit.h / 2), menu.btn_exit.w, menu.btn_exit.h ) then
			settings.save()
			lovr.event.quit( 0 )
		end
	end
end

function menu.draw_select_level( pass, hit, px, py, game )
	local y_off = 86
	list_count = #level.collection

	-- button bg
	menu.pass:setColor( col_btn )
	menu.pass:plane( 110, y_off, 0, 100, 100 )
	menu.pass:plane( 1210, y_off, 0, 100, 100 )
	menu.pass:plane( 1210, y_off + (8 * 100) + (7 * 20) - 100, 0, 100, 100 )

	-- button text
	menu.pass:setColor( col_btn_text )
	menu.pass:text( "←", 110, y_off, 0, 60 )
	menu.pass:text( "↑", 1210, y_off, 0, 60 )
	menu.pass:text( "↓", 1210, y_off + (8 * 100) + (7 * 20) - 100, 0, 60 )

	-- thumb
	menu.pass:setColor( 1, 1, 1 )
	menu.pass:setMaterial( menu.thumb_tex )
	menu.pass:plane( 1600, 186, 0, menu.thumb_tex_size.plane_w, -menu.thumb_tex_size.plane_h )
	menu.pass:setMaterial()

	-- song details
	menu.pass:setColor( col_btn_text )
	menu.pass:text( "Author: " .. level.collection[ level.active_index ].level_author, 1600, 400, 0, 50 )
	menu.pass:text( "BPM: " .. level.collection[ level.active_index ].bpm, 1600, 450, 0, 50 )

	-- start level
	menu.pass:setColor( col_btn )
	menu.pass:plane( menu.btn_start_level.x, menu.btn_start_level.y, 0, menu.btn_start_level.w, menu.btn_start_level.h )
	menu.pass:setColor( col_btn_text_start )
	menu.pass:text( menu.btn_start_level.text, menu.btn_start_level.x, menu.btn_start_level.y, 0, 50 )

	-- do list scrolling
	if lovr.headset.wasPressed( dominant_hand, "trigger" ) and hit then
		if util.point_in_rect( px, py, menu.btn_back.x - (menu.btn_back.w / 2), menu.btn_back.y - (menu.btn_back.h / 2), menu.btn_back.w, menu.btn_back.h ) then
			if menu.preview.source then
				menu.preview.source:stop()
				menu.preview.source:release()
				menu.preview.source = nil
			end
			menu.state = MENU_STATE.HOME
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_start_level.x - (menu.btn_start_level.w / 2), menu.btn_start_level.y - (menu.btn_start_level.h / 2), menu.btn_start_level.w, menu.btn_start_level.h ) then
			if menu.preview.source then
				menu.preview.source:stop()
				menu.preview.source:release()
				menu.preview.source = nil
			end
			menu.state = MENU_STATE.HOME
			res.msk_theme:stop()
			menu.start_play( game )
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_list_down.x - (menu.btn_list_down.w / 2), menu.btn_list_down.y - (menu.btn_list_down.h / 2), menu.btn_list_down.w, menu.btn_list_down.h ) then
			if list_scroll + 8 < list_count then
				list_scroll = util.clamp( 0, list_count - 8, list_scroll + 8 )
			end
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_list_up.x - (menu.btn_list_up.w / 2), menu.btn_list_up.y - (menu.btn_list_up.h / 2), menu.btn_list_up.w, menu.btn_list_up.h ) then
			if list_scroll > 0 then
				list_scroll = util.clamp( 0, math.max( 0, list_count - 8 ), list_scroll - 8 )
			end
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		end
	end

	-- song list
	local start_idx = list_scroll + 1
	local end_idx = start_idx + 7
	if end_idx > list_count then end_idx = list_count end

	for i = start_idx, end_idx do
		menu.pass:setColor( level.active_index == i and col_btn_highlight or col_btn )
		menu.pass:plane( 660, y_off, 0, 900, 100 )

		local song = level.collection[ i ]
		menu.pass:setColor( col_btn_text )
		menu.pass:text( song.song_name, 600, y_off - 20, 0, 50 )
		menu.pass:text( song.song_author, 600, y_off + 26, 0, 40 )

		if lovr.headset.wasPressed( dominant_hand, "trigger" ) and hit then
			if util.point_in_rect( px, py, 660 - 450, y_off - 50, 900, 100 ) then
				level.active_index = i
				level.difficulty_index = 1
				menu.set_active_thumb()
				menu.play_preview( game )
				if game.haptics then
					lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
				end
			end
		end

		y_off = y_off + 120
	end

	-- difficulty list
	local y_off = 530
	local difficulties = level.collection[ level.active_index ].difficulties

	for i, difficulty in ipairs( difficulties ) do
		menu.pass:setColor( level.difficulty_index == i and col_btn_highlight or col_btn )
		menu.pass:plane( 1600, y_off, 0, 300, 60 )
		menu.pass:setColor( col_btn_text )
		menu.pass:text( difficulty.type, 1600, y_off, 0, 50 )

		if lovr.headset.wasPressed( dominant_hand, "trigger" ) and hit then
			if util.point_in_rect( px, py, 1600 - 150, y_off - 30, 300, 60 ) then
				level.difficulty_index = i
				if game.haptics then
					lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
				end
			end
		end

		y_off = y_off + 80
	end
end

function menu.draw_settings( pass, hit, px, py, game )
	local y_off = 86
	menu.pass:setColor( col_btn )
	menu.pass:plane( 110, y_off, 0, 100, 100 )
	menu.pass:plane( menu.btn_player_height_left.x, menu.btn_player_height_left.y, 0, menu.btn_player_height_left.w, menu.btn_player_height_left.h )
	menu.pass:plane( menu.btn_player_height_right.x, menu.btn_player_height_right.y, 0, menu.btn_player_height_right.w, menu.btn_player_height_right.h )
	menu.pass:plane( menu.btn_music_volume_left.x, menu.btn_music_volume_left.y, 0, menu.btn_music_volume_left.w, menu.btn_music_volume_left.h )
	menu.pass:plane( menu.btn_music_volume_right.x, menu.btn_music_volume_right.y, 0, menu.btn_music_volume_right.w, menu.btn_music_volume_right.h )
	menu.pass:plane( menu.btn_sfx_volume_left.x, menu.btn_sfx_volume_left.y, 0, menu.btn_sfx_volume_left.w, menu.btn_sfx_volume_left.h )
	menu.pass:plane( menu.btn_sfx_volume_right.x, menu.btn_sfx_volume_right.y, 0, menu.btn_sfx_volume_right.w, menu.btn_sfx_volume_right.h )
	menu.pass:plane( menu.chk_haptics.x, menu.chk_haptics.y, 0, menu.chk_haptics.w, menu.chk_haptics.h )
	menu.pass:plane( menu.chk_no_fail.x, menu.chk_no_fail.y, 0, menu.chk_no_fail.w, menu.chk_no_fail.h )

	menu.pass:setColor( game.note_jump_beat_offset == NOTE_JUMP_BEAT_OFFSET.CLOSE and col_btn_highlight or col_btn )
	menu.pass:plane( menu.btn_njbo_close.x, menu.btn_njbo_close.y, 0, menu.btn_njbo_close.w, menu.btn_njbo_close.h )
	menu.pass:setColor( game.note_jump_beat_offset == NOTE_JUMP_BEAT_OFFSET.CLOSER and col_btn_highlight or col_btn )
	menu.pass:plane( menu.btn_njbo_closer.x, menu.btn_njbo_closer.y, 0, menu.btn_njbo_closer.w, menu.btn_njbo_closer.h )
	menu.pass:setColor( game.note_jump_beat_offset == NOTE_JUMP_BEAT_OFFSET.DEFAULT and col_btn_highlight or col_btn )
	menu.pass:plane( menu.btn_njbo_default.x, menu.btn_njbo_default.y, 0, menu.btn_njbo_default.w, menu.btn_njbo_default.h )
	menu.pass:setColor( game.note_jump_beat_offset == NOTE_JUMP_BEAT_OFFSET.FURTHER and col_btn_highlight or col_btn )
	menu.pass:plane( menu.btn_njbo_further.x, menu.btn_njbo_further.y, 0, menu.btn_njbo_further.w, menu.btn_njbo_further.h )
	menu.pass:setColor( game.note_jump_beat_offset == NOTE_JUMP_BEAT_OFFSET.FAR and col_btn_highlight or col_btn )
	menu.pass:plane( menu.btn_njbo_far.x, menu.btn_njbo_far.y, 0, menu.btn_njbo_far.w, menu.btn_njbo_far.h )

	menu.pass:setColor( col_btn_text )
	menu.pass:text( "←", 110, y_off, 0, 60 )
	menu.pass:text( "NOTE JUMP OFFSET:", 400, 86, 0, 50 )
	menu.pass:text( "CLOSE", menu.btn_njbo_close.x, 86, 0, 50 )
	menu.pass:text( "CLOSER", menu.btn_njbo_closer.x, 86, 0, 50 )
	menu.pass:text( "DEFAULT", menu.btn_njbo_default.x, 86, 0, 50 )
	menu.pass:text( "FURTHER", menu.btn_njbo_further.x, 86, 0, 50 )
	menu.pass:text( "FAR", menu.btn_njbo_far.x, 86, 0, 50 )

	menu.pass:text( "PLAYER HEIGHT:", 400, 86 + 120, 0, 50 )
	menu.pass:text( "MUSIC VOLUME:", 400, 86 + (2 * 120), 0, 50 )
	menu.pass:text( "SFX VOLUME:", 400, 86 + (3 * 120), 0, 50 )
	menu.pass:text( "ENABLE HAPTICS:", 400, 86 + (4 * 120), 0, 50 )
	menu.pass:text( "NO FAIL:", 400, 86 + (5 * 120), 0, 50 )

	if game.haptics then
		menu.pass:text( "√", 650, 86 + (4 * 120), 0, 50 )
	end

	if game.no_fail then
		menu.pass:text( "√", 650, 86 + (5 * 120), 0, 50 )
	end

	menu.pass:text( string.format( "%.2f", game.player_height ), 800, 86 + 120, 0, 50 )
	menu.pass:text( game.music_volume * 100, 800, 86 + (2 * 120), 0, 50 )
	menu.pass:text( game.sfx_volume * 100, 800, 86 + (3 * 120), 0, 50 )
	menu.pass:text( "←", menu.btn_player_height_left.x, menu.btn_player_height_left.y, 0, 60 )
	menu.pass:text( "→", menu.btn_player_height_right.x, menu.btn_player_height_right.y, 0, 60 )
	menu.pass:text( "←", menu.btn_music_volume_left.x, menu.btn_music_volume_left.y, 0, 60 )
	menu.pass:text( "→", menu.btn_music_volume_right.x, menu.btn_music_volume_right.y, 0, 60 )
	menu.pass:text( "←", menu.btn_sfx_volume_left.x, menu.btn_sfx_volume_left.y, 0, 60 )
	menu.pass:text( "→", menu.btn_sfx_volume_right.x, menu.btn_sfx_volume_right.y, 0, 60 )

	if lovr.headset.wasPressed( dominant_hand, "trigger" ) and hit then
		if util.point_in_rect( px, py, menu.btn_back.x - (menu.btn_back.w / 2), menu.btn_back.y - (menu.btn_back.h / 2), menu.btn_back.w, menu.btn_back.h ) then
			menu.state = MENU_STATE.HOME
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_njbo_close.x - (menu.btn_njbo_close.w / 2), menu.btn_njbo_close.y - (menu.btn_njbo_close.h / 2), menu.btn_njbo_close.w, menu.btn_njbo_close.h ) then
			game.note_jump_beat_offset = NOTE_JUMP_BEAT_OFFSET.CLOSE
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_njbo_closer.x - (menu.btn_njbo_closer.w / 2), menu.btn_njbo_closer.y - (menu.btn_njbo_closer.h / 2), menu.btn_njbo_closer.w, menu.btn_njbo_closer.h ) then
			game.note_jump_beat_offset = NOTE_JUMP_BEAT_OFFSET.CLOSER
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_njbo_default.x - (menu.btn_njbo_default.w / 2), menu.btn_njbo_default.y - (menu.btn_njbo_default.h / 2), menu.btn_njbo_default.w, menu.btn_njbo_default.h ) then
			game.note_jump_beat_offset = NOTE_JUMP_BEAT_OFFSET.DEFAULT
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_njbo_further.x - (menu.btn_njbo_further.w / 2), menu.btn_njbo_further.y - (menu.btn_njbo_further.h / 2), menu.btn_njbo_further.w, menu.btn_njbo_further.h ) then
			game.note_jump_beat_offset = NOTE_JUMP_BEAT_OFFSET.FURTHER
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_njbo_far.x - (menu.btn_njbo_far.w / 2), menu.btn_njbo_far.y - (menu.btn_njbo_far.h / 2), menu.btn_njbo_far.w, menu.btn_njbo_far.h ) then
			game.note_jump_beat_offset = NOTE_JUMP_BEAT_OFFSET.FAR
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_player_height_left.x - (menu.btn_player_height_left.w / 2), menu.btn_player_height_left.y - (menu.btn_player_height_left.h / 2), menu.btn_player_height_left.w, menu.btn_player_height_left.h ) then
			game.player_height = game.player_height - 0.05
			if game.player_height < 0.8 then game.player_height = 0.8 end
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_player_height_right.x - (menu.btn_player_height_right.w / 2), menu.btn_player_height_right.y - (menu.btn_player_height_right.h / 2), menu.btn_player_height_right.w, menu.btn_player_height_right.h ) then
			game.player_height = game.player_height + 0.05
			if game.player_height > 2.5 then game.player_height = 2.5 end
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_music_volume_left.x - (menu.btn_music_volume_left.w / 2), menu.btn_music_volume_left.y - (menu.btn_music_volume_left.h / 2), menu.btn_music_volume_left.w, menu.btn_music_volume_left.h ) then
			game.music_volume = game.music_volume - 0.1
			if game.music_volume < 0.1 then game.music_volume = 0.1 end
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_music_volume_right.x - (menu.btn_music_volume_right.w / 2), menu.btn_music_volume_right.y - (menu.btn_music_volume_right.h / 2), menu.btn_music_volume_right.w, menu.btn_music_volume_right.h ) then
			game.music_volume = game.music_volume + 0.1
			if game.music_volume > 1.0 then game.music_volume = 1.0 end
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_sfx_volume_left.x - (menu.btn_sfx_volume_left.w / 2), menu.btn_sfx_volume_left.y - (menu.btn_sfx_volume_left.h / 2), menu.btn_sfx_volume_left.w, menu.btn_sfx_volume_left.h ) then
			game.sfx_volume = game.sfx_volume - 0.1
			if game.sfx_volume < 0.1 then game.sfx_volume = 0.1 end
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.btn_sfx_volume_right.x - (menu.btn_sfx_volume_right.w / 2), menu.btn_sfx_volume_right.y - (menu.btn_sfx_volume_right.h / 2), menu.btn_sfx_volume_right.w, menu.btn_sfx_volume_right.h ) then
			game.sfx_volume = game.sfx_volume + 0.1
			if game.sfx_volume > 1.0 then game.sfx_volume = 1.0 end
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.chk_haptics.x - (menu.chk_haptics.w / 2), menu.chk_haptics.y - (menu.chk_haptics.h / 2), menu.chk_haptics.w, menu.chk_haptics.h ) then
			game.haptics = not game.haptics
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		elseif util.point_in_rect( px, py, menu.chk_no_fail.x - (menu.chk_no_fail.w / 2), menu.chk_no_fail.y - (menu.chk_no_fail.h / 2), menu.chk_no_fail.w, menu.chk_no_fail.h ) then
			game.no_fail = not game.no_fail
			if game.haptics then
				lovr.headset.vibrate( dominant_hand, 0.2, 0.1 )
			end
		end

		settings.data.player_height = game.player_height
		settings.data.haptics = game.haptics
		settings.data.no_fail = game.no_fail
		settings.data.note_jump_beat_offset = game.note_jump_beat_offset
		settings.data.music_volume = game.music_volume
		settings.data.sfx_volume = game.sfx_volume
	end
end

function menu.draw( pass, game )
	if game.state == GAME_STATE.MENU then
		if menu.preview.source and menu.preview.source:isPlaying() then
			res.msk_theme:stop()
		else
			res.msk_theme:play()
		end

		res.msk_theme:setVolume( game.music_volume )
	end

	if lovr.headset.wasPressed( "left", "trigger" ) then
		dominant_hand = "left"
	elseif lovr.headset.wasPressed( "right", "trigger" ) then
		dominant_hand = "right"
	end

	pass:setFont( res.font )
	pass:setColor( 0.3, 0.3, 0.8 )
	pass:draw( res.mdl_arena )
	pass:setColor( 1, 1, 1 )
	pass:setMaterial( menu.tex )
	pass:draw( res.mdl_menu )
	pass:setMaterial( res.tex_feet )
	pass:plane( 0, 0.01, 0, 0.5, 0.5, -math.pi / 2, 1, 0, 0 )

	pass:setMaterial( res.tex_logo )
	pass:plane( 0, 10, -16, 8, 4 )

	if lovr.timer.getTime() >= menu.logo.timestamp + menu.logo.duration then
		menu.logo.timestamp = lovr.timer.getTime()
		menu.logo.duration = util.random_float( 0.01, 0.4 )
		menu.logo.state = not menu.logo.state
	else
		if menu.logo.state == true then
			pass:setMaterial( res.tex_logo_a )
			pass:plane( -1.14, 10.9, -15.98, 2, 2 )
		end
	end

	local x, y, z = lovr.headset.getPosition( dominant_hand )
	local dx, dy, dz = lovr.headset.getDirection( dominant_hand )
	local hit, px, py, ray_end = menu.raycast( vector( x, y, z ), vector( dx, dy, dz ) )
	pass:setMaterial()
	pass:setColor( 0.6, 0.4, 0.8 )
	pass:line( vector( x, y, z ), ray_end )

	if hit then
		pass:sphere( ray_end, 0.02 )
	end

	menu.pass:reset()
	menu.pass:setProjection( "orthographic" )
	menu.pass:setClear( 0.1, 0.1, 0.3, 0.7 )
	menu.pass:setFont( res.font )

	if menu.state == MENU_STATE.HOME then
		menu.draw_home( pass, hit, px, py, game )
	elseif menu.state == MENU_STATE.SELECT_LEVEL then
		menu.draw_select_level( pass, hit, px, py, game )
	elseif menu.state == MENU_STATE.SETTINGS then
		menu.draw_settings( pass, hit, px, py, game )
	end

	if menu.preview.source and menu.preview.source:isPlaying() then
		if lovr.timer.getTime() > menu.preview.timestamp + menu.preview.duration then
			menu.preview.source:stop()
		end
	end
end

return menu
