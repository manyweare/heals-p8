--ui

function init_ui()
	uix, uiy, uih, uiw = 0, 0, 8, 127
	uif, uisel, uixp, uispr = 1, 1, 0, { 5, 6 }
	lvlup_f, lvlup_clr, lvlup_tgl = 0, 7, true
	heals_spr = { 22, 23, 24, 25, 26 }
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
	if (lvlup_f > 30) lvlup_f = 0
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
	local s = tostr(ts) .. "S"
	if (ts < 10) s = "0" .. s
	local t = s
	if (tm > 0) t = tostr(tm) .. "M" .. s
	print(t, uix + 1, uiy + 121, 2)
	print(version, uix + 111, uiy + 121, 2)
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
	local hudx, hudy = uix + 3, uiy + 3
	--current live entities
	spr(uispr[2], hudx, hudy - 2)
	print(":" .. tostr(#entities), hudx + 8, hudy, 7)
	--level text
	print("lvl:" .. tostr(plvl), hudx + 51, hudy, 7)
	--currrent heals icons
	for i = 1, #curr_heals do
		spr(curr_heals[i].spr, 118 - 10 * (i - 1), hudy)
	end
end

function draw_lvlup()
	if lvlup_f > 0 then
		lvlup_fx()
		lvlup_clr = 7
		if (lvlup_tgl) lvlup_clr = 11
		print("lvl up!", px - 8, py - 5 - (lvlup_f / 2), lvlup_clr)
		if (lvlup_f % 3 == 0) lvlup_tgl = not lvlup_tgl
	end
	--backgrounds
	local bgclr, bgx, bgy, bgw, bgh = 1, uix + 4, uiy + 4, uix + 122, uiy + 40
	--options bg
	rectfill(bgx, bgy, bgw, bgh, 0)
	rect(bgx, bgy, bgw, bgh, bgclr)
	--text
	local txtx, txty = bgx + 4, bgy + 4
	local txt_clr = 13
	if (uif % 30 < 15) txt_clr = 12
	print("select upgrade:", txtx, txty, txt_clr)
	--heal options
	for i = 1, #lvlup_options do
		--token saving caching
		local lvlup_option = lvlup_options[i]
		local lvlup_name, lvlup_desc = lvlup_option.name, lvlup_option.desc
		local lvl_info = " (new)"
		--if player already has this heal, show the next level of the heal
		if count(curr_heals, lvlup_option) > 0 then
			lvl_info = " lvl" .. tostr(lvlup_option.lvl + 1)
		end
		if (i == uisel) then
			print(
				lvlup_name .. lvl_info .. " (" .. lvlup_desc .. ")",
				txtx + 1, txty + 1 + (i * 8), bgclr
			)
			print(
				lvlup_name .. lvl_info .. " (" .. lvlup_desc .. ")",
				txtx, txty + (i * 8), 11
			)
		else
			print(
				lvlup_name .. lvl_info,
				txtx, txty + (i * 8), 7
			)
		end
		--descriptions
		-- print(
		-- 	lvlup_name .. ": " .. lvlup_desc,
		-- 	bgx + 4, bgy + 78 + (i * 8), 1
		-- )
	end
end

function d_xp_bar()
	line(uix, uiy, uix + uiw, uiy, 2)
	line(uix, uiy, uix + uixp, uiy, 11)
end

function d_hp_bar(a)
	if (a.hp >= a.hpmax) return
	if (a.state == "spawning") return
	--caching for token savings
	local x, y, w, wh = a.x - a.r, a.y - a.r * 2, a.r * 2, a.r
	if (a == p) y += 2
	local _hp = min((a.hp / a.hpmax) * w, w)
	local clr = 8
	if (a.state == "decaying") clr = 6
	line(x, y, x + w, y, 1)
	--flash bar if hp is low
	if a.hp <= a.hpmax * .25 and uif % 10 < 5 then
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