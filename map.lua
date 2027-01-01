-- map

function init_map()
	mapx, mapy = 0, 0
	-- redraw_map = true
	tiles = rand_in_circlefill(63, 63, 128)
	for i, t in inext, tiles do
		t.spr = mid(1, ceil(rnd(4)), 4)
	end
end

function update_map()
	mapx += psx
	mapy += psy
	for i, t in inext, tiles do
		tx, ty = t.x, t.y
		sync_pos(t)
		if tx > 172 or tx < -44 or ty > 172 or ty < -44 then
			local r = rand_in_circle(63, 63, 64)
			tx, ty = r.x, r.y
		end
	end
end

function draw_map()
	for i = 1, #tiles do
		local tile = tiles[i]
		if (i < 128) spr(tile.spr, tile.x, tile.y)
	end
end