--ui

function init_ui()
	uix, uiy, uiw, uih = 0, 0, 127, 8
	uif, uisel, uixp, uispr = 1, 1, 0, { 5, 6 }
	bgclr, bgx, bgy, bgw, bgh = 1, 0, 0, 127, 44
	txtx, txty = 18, 9
	hudx, hudy = 3, 3
	lvlup_f, lvlup_clr, stxt_clr = 0, 7, 6
	heals_spr = split("22,23,24,25,26")
	stat_spr = split("18,19,20,21")
	ts, tm = 0, 0
	all_es = {}
end

function update_ui()
	uif += 1
	if (uif > 30) uif = 1
	uix, uiy = camx, camy
	uixp = min((curxp / xpmax) * uiw, uiw)
	--playtime display
	if (playtime % 30 == 0) ts += 1
	if playtime % 1800 == 0 then
		ts = 0
		tm += 1
	end
end

function update_lvlup()
	if (lvlup_f > 0) lvlup_f += 1
	if (lvlup_f > 60) lvlup_f = 0
	--up
	if (btnp(2)) uisel = max(uisel - 1, 1)
	--down
	if (btnp(3)) uisel = min(uisel + 1, 3)
	--x
	if btn(5) then
		if not is_empty(lvlup_options) then
			--if heal already acquired, increase lvl
			--otherwise add it to currrent heals
			if count(curr_heals, lvlup_options[uisel]) > 0 then
				heal_upgrade(lvlup_options[uisel])
			else
				add(curr_heals, lvlup_options[uisel])
			end
		end
		resume_game()
	end
end

function draw_ui()
	--time played
	local s = tostr(ts) .. "S"
	if (ts < 10) s = "0" .. s
	local t = s
	if (tm > 0) t = tostr(tm) .. "M" .. s
	print(t, 1, 121, 2)
	--version
	print(version, 112, 121, 2)
end

function draw_hud()
	draw_ui()
	--bars
	d_xp_bar()
	d_hp_bar(p)
	--offscreen marker
	all_es = { entities, spawning_es }
	for k, v in inext, all_es do
		for i, e in inext, v do
			d_hp_bar(e)
			d_offscreen_marker(e.x, e.y, 4)
		end
	end
	line()
	--
	-- local hudx, hudy = uix + 3, uiy + 3
	--current live entities
	spr(uispr[2], hudx, hudy - 2)
	print(":" .. tostr(#entities), hudx + 8, hudy, 7)
	--level text
	print("LVL" .. tostr(plvl), hudx + 51, hudy, 1)
	--currrent heals icons
	for i = 1, #curr_heals do
		spr(curr_heals[i].spr, 118 - 10 * (i - 1), hudy - 1)
	end
end

function draw_lvlup()
	if lvlup_f > 0 then
		lvlup_fx()
		lvlup_clr = (lvlup_f % 7 < 4) and 11 or 7
		print("LVL UP!", px - 12, py + 12 - (lvlup_f / 2), lvlup_clr)
	end
	--background
	fillp(0xa5a5)
	rectfill(bgx, bgy, bgw, bgh, 0)
	fillp()
	--select text
	stxt_clr = (uif % 30 < 10) and 6 or 7
	print("⬆️⬇️ select -> ❎ upgrade", txtx - 6, txty - 3, stxt_clr)
	--heal options text
	for i = 1, #lvlup_options do
		--token saving caching
		local lvlup_option = lvlup_options[i]
		local lvlup_name, lvlup_stats = lvlup_option.name, lvlup_option.stats
		local lvl_info = " NEW!"
		--if player already has this heal, show the next level of the heal
		if count(curr_heals, lvlup_option) > 0 then
			lvl_info = " LVL" .. tostr(lvlup_option.lvl + 1)
		end
		--heal icons
		spr(lvlup_option.spr, txtx - 11, txty - 2 + (i * 9))
		--ui selection styling
		if (i == uisel) then
			print(lvlup_name .. lvl_info, txtx + 1, txty + 1 + (i * 9), bgclr)
			print(lvlup_name .. lvl_info, txtx, txty + (i * 9), 11)
		else
			print(lvlup_name .. lvl_info, txtx, txty + (i * 9), 7)
		end
		--stats
		local statx, staty = txtx + 44, txty + (i * 9) - 1
		--heal amount
		spr(27, statx + 20, staty)
		spr(stat_spr[lvlup_stats[2]], statx + 8, staty)
		--speed/cd
		spr(28, statx, staty)
		spr(stat_spr[lvlup_stats[1]], statx + 28, staty)
		--area
		spr(29, statx + 40, staty)
		spr(stat_spr[lvlup_stats[3]], statx + 48, staty)
		-- print(lvlup_stats, txtx + 44, txty + (i * 9), 1)
	end
end

function d_xp_bar()
	line(0, 0, uiw, 0, 2)
	line(0, 0, uixp, 0, 11)
end

function d_hp_bar(a)
	local _ENV = a
	if ((hp >= hpmax) or (state == "spawning")) return
	--caching for token savings
	local x, y, w, wh = x - r, y - r * 2, r * 2, r
	if (self == p) y += 2
	local _hp, clr = min((hp / hpmax) * w, w), 8
	if (state == "decaying") clr = 6
	line(x, y, x + w, y, 1)
	--flash bar if hp is low
	if hp <= hpmax * .25 and uif % 10 < 5 then
		rect(x - 1, y - 1, x + w + 1, y + 1, 1)
		clr = 7
	end
	line(x, y, x + _hp, y, clr)
end

--p=padding
function d_offscreen_marker(x, y, p)
	p = p or 16
	local r = 128 - p
	local offr, offl, offt, offb = x > r, x < p, y < p, y > r
	local x, y = mid(p, x, r), mid(p + uih, y, r)
	if offr or offl or offt or offb then
		circfill(x, y, 1, 7)
		pset(x, y, 11)
	end
end