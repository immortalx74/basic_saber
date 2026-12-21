local tweener = require( "tweener" )
local util = {}

function util.random_float( min, max )
	return min + (max - min) * lovr.math.random()
end

function util.is_valid_cut_direction( saber, note_cut_direction )
	local note_direction_vector = CUT_VECTOR_LUT[ note_cut_direction + 1 ]

	if not note_direction_vector then
		return true, 1.0
	end

	local delta = saber.curr_tip - saber.prev_tip
	local swing_2d = vector( delta.x, delta.y, 0 )

	if swing_2d:length() < 0.0001 then
		return false
	end

	swing_2d = swing_2d:normalize()

	local val = swing_2d:dot( note_direction_vector )
	return val >= 0.5, val
end

function util.point_in_AABB( px, py, pz, bx, by, bz, bw, bh, bd )
	return math.abs( px - bx ) <= bw * 0.5
		and math.abs( py - by ) <= bh * 0.5
		and math.abs( pz - bz ) <= bd * 0.5
end

function util.point_in_AABB2( point, center, size )
	return math.abs( point.x - center.x ) <= size.x * 0.5
		and math.abs( point.y - center.y ) <= size.y * 0.5
		and math.abs( point.z - center.z ) <= size.z * 0.5
end

function util.point_in_rect( px, py, rx, ry, rw, rh )
	if px >= rx and px <= rx + rw and py >= ry and py <= ry + rh then
		return true
	end

	return false
end

function util.clamp( min, max, v )
	if v < min then v = min end
	if v > max then v = max end
	return v
end

function util.note_should_flip( cur_note, prev_note )
	if cur_note.type == NOTE_TYPE.BOMB or prev_note.type == NOTE_TYPE.BOMB then
		return false
	end

	if cur_note.raw_time == prev_note.raw_time then -- check same time
		if cur_note.type ~= prev_note.type then  -- check different note color
			local cond1 = cur_note.type == NOTE_TYPE.BLUE and cur_note.line_index < prev_note.line_index
			local cond2 = cur_note.type == NOTE_TYPE.RED and cur_note.line_index > prev_note.line_index

			if cond1 or cond2 then
				return true
			end
		end
	end

	return false
end

function util.handle_note_flip( curr_note, prev_note, raw_note, half_jump_duration, vertical_grid_offset )
	if util.note_should_flip( curr_note, prev_note ) then
		curr_note.has_two_step_Y_tween = true
		curr_note.flip = true
		prev_note.flip = true
		curr_note.x, prev_note.x = prev_note.x, curr_note.x

		curr_note.tweenX = tweener( curr_note.x, prev_note.x, half_jump_duration / 4, "linear", false )
		prev_note.tweenX = tweener( prev_note.x, curr_note.x, half_jump_duration / 4, "linear", false )
		curr_note.tweenY1 = tweener( 0.25, LINE_LAYER_LUT[ raw_note.line_layer + 1 ] + vertical_grid_offset + 1, half_jump_duration / 4, "outCubic", false )
		curr_note.tweenY2 = tweener( LINE_LAYER_LUT[ raw_note.line_layer + 1 ] + vertical_grid_offset + 1, LINE_LAYER_LUT[ raw_note.line_layer + 1 ] + vertical_grid_offset,
			half_jump_duration / 4, "outSine", false )
	end
end

function util.secs_to_time( total_secs )
	local secs = math.floor( total_secs % 60 )
	local mins = math.floor( total_secs / 60 ) % 60

	return mins, secs
end

function util.format_time( mins, secs )
	local dg1, dg2, dg3, dg4 = 0, 0, 0, 0
	if mins > 9 then
		dg1 = math.floor( mins / 10 )
		dg2 = mins % 10
	else
		dg2 = mins
	end

	if secs > 9 then
		dg3 = math.floor( secs / 10 )
		dg4 = secs % 10
	else
		dg4 = secs
	end

	return dg1, dg2, dg3, dg4
end

return util
