--manager

--entity counters
max_es, live_es_c, spawning_es_c, dead_es_c, healed_es_c = 3, 0, 0, 0, 0
--enemy counters
max_ens, live_ens_c, spawning_ens_c, dead_ens_c, en_wave_c = 5, 0, 0, 0, 0
--manager stats
e_timer, en_timer, xpmax, xpmod, lvl_cap, boss_is_active = 90, 180, 5, 1, 25, false

function init_manager()
	lvlup_options = {}
end

function resume_game()
	_update = update_game
	_draw = draw_game
end

function update_spawner()
	--entity spawning
	if ((playtime % e_timer == 0) and (live_es_c + spawning_es_c < max_es)) spawn_rnd_es()
	--enemy spawning
	if ((playtime % en_timer == 0) and (live_ens_c + spawning_ens_c < max_ens)) spawn_rnd_ens()
	-- debug --
	if (btnp(🅾️)) spawn_rnd_es()
	if (btnp(❎)) spawn_rnd_ens()
end

function spawn_rnd_ens()
	for i = 1, max_ens - live_ens_c + spawning_ens_c do
		local r = rndf(0, 1)
		if r >= .5 then
			spawn_ens("s")
		elseif r < .5 and r > .1 then
			spawn_ens("t")
		else
			spawn_ens("m")
		end
	end
	en_wave_c += 1
end

function spawn_rnd_es()
	local r = rndf(0, 1)
	if r > .3 then
		spawn_es("turret")
	else
		spawn_es("tank")
	end
end

function spawn_ens(class, num)
	num = num or 1
	for i = 1, num do
		local e, pos = {}, rand_in_circle(px, py, 64)
		if class == "s" then
			e = en_small:new(pos)
		elseif class == "m" then
			e = en_medium:new(pos)
		elseif class == "t" then
			e = en_turret:new(pos)
		elseif class == "b" then
			e = en_boss:new(pos)
		end
		e:level_up()
		add(spawning_ens, e)
	end
end

function spawn_es(class, num)
	num = num or 1
	for i = 1, num do
		if #entities < 48 then
			local pos = rand_in_circle(63, 63, 64)
			local e, _e = {}, {
				x = pos.x,
				y = pos.y,
				flip = rnd() < .5,
				main_clrs = split("7, 7, 7, 15")
			}
			if class == "tank" then
				e = e_tank:new(_e)
				e.tentacles = create_tentacles(4, e.x, e.y, 2.5, 1, 7, e.main_clrs)
				-- elseif class == "m" then
				-- 	e = e_melee:new(_e)
				-- 	e.tentacles = create_tentacles(6, e.x, e.y, 2, 1, 6, e.main_clrs)
			elseif class == "turret" then
				e = e_turret:new(_e)
				e.tentacles = create_tentacles(6, e.x, e.y, 1.75, 1, 6, e.main_clrs)
			end
			e:level_up()
			local n = ceil(e.hpmax * .2)
			e.hp = rndi(n, e.hpmax - n)
			add(spawning_es, e)
		end
	end
end

-- leveling functions ---------

function addxp(n)
	n = n or 1
	if (plvl == lvl_cap) return
	local ovrxp = 0
	n *= xpmod
	--check for lvl up and overflow
	if curxp + n >= xpmax then
		ovrxp = (curxp + n) - xpmax
		curxp = ovrxp
		lvlup()
	else
		curxp += n
	end
	totalxp += n
end

--increases stat using leveling curve
function level_up_stat(steepness, factor, base_stat)
	base_stat = base_stat or 1
	return (steepness * log2(factor + 1) - 10) + base_stat
end

function heal_upgrade(h, stat)
	stat = stat or h.pwr
	h.lvl += 1
	h.pwr = level_up_stat(10, h.lvl, stat)
	if (h.type == "orb") max_h_orbs = min(max_h_orbs + 1, 8)
	if (h.type == "aoe") h.range = min(h.range + 2, 64)
end

function lvlup()
	sfx(-1)
	sfx(sfxt.lvlup)
	lvlup_f = 1
	plvl += 1
	hrange = level_up_stat(5, plvl, hrange)
	xpmax = round(level_up_stat(10, plvl, xpmax))
	p.hpmax = round(level_up_stat(10, plvl, p.hpmax))
	--p.regen = round(level_up_stat(10, plvl, p.regen))
	if (plvl % 3 == 0) then
		--increase max # of entities and enemies
		max_es += 1
		max_ens += 3
		-- add(p.tentacles, create_tentacle(59, 59, 2.2, 1, 7, split("7, 7, 7, 9")))
		--lengthen tentacles
		for i, t in inext, p.tentacles do
			t.length += 1
			t.max_length += 1
		end
	end
	--lvl up current active entities
	for i, e in inext, entities do
		e:level_up()
	end
	--create list of random lvl up uptions
	lvlup_options = {}
	while #lvlup_options < 3 do
		local r = rnd(all_heals)
		if (count(lvlup_options, r) == 0) add(lvlup_options, r)
	end
	--change states
	_update, _draw = update_upgrade, draw_upgrade
end

function game_over()
	_update, _draw = update_gameover, draw_gameover
end

function update_gameover_screen()
	if btnp(4) or btnp(5) then
		reset_game()
		_update, _draw = update_game, draw_game
	end
end

function draw_gameover_screen()
	print("you died...", uix + 4, uiy + 46, 8)
	print("press 🅾️ or ❎ to restart", uix + 4, uiy + 54, 7)
	line(uix + 4, uiy + 63, uix + 120, uiy + 63, 1)
	print("level reached: " .. tostr(plvl), uix + 4, uiy + 70, 13)
	print("time lasted: " .. tostr(round(playtime / 60)) .. " seconds")
	print("units rezzed: " .. tostr(healed_es_c))
	-- print("units perished: " .. tostr(dead_es_c))
end