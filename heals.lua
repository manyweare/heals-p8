--heals

--range for non aura heals
base_hrange, hrange = 42, 42

-- heal class
heal = class:new()
quickset(
	heal,
	"lvl,lt,tmr,clrs,heal_sfx",
	"1,8,0,{9|11|10|3},4"
)

-- sub-classes --

-- BEAM --
beam = heal:new({
	range = hrange,
	src = p,
	new_heal = function() new_beam_heal() end,
	draw = function(self) self:d_beam_heal() end
})
quickset(
	beam,
	"type,name,stats,pwr,freq,spr",
	"beam,beam,{3|3|1},1,15,22"
)

-- CHAIN --
chain = heal:new({
	range = hrange,
	new_heal = function() new_chain_heal() end,
	draw = function(self) self:d_chain_heal() end
})
quickset(
	chain,
	"type,name,stats,pwr,freq,src,num_chains,lt,spr",
	"chain,chain,{2|2|2},2,60,{},3,20,23"
)

-- AURA --
aoe = heal:new({
	range = hrange,
	new_heal = function() new_aoe_heal() end
})
quickset(
	aoe,
	"type,name,stats,pwr,freq,clrs,spr",
	"aoe,aura,{1|3|4},.25,30,{10|3|15},26"
)

-- BOMB --
proj = heal:new({
	range = min(hrange * 1.5, 86),
	new_heal = function() new_proj_heal() end,
	draw = function(self) self:d_proj_heal() end
})
quickset(
	proj,
	"type,name,stats,pwr,freq,spd,spr,lt,range,burst_range,spr",
	"projectile,bomb,{4|1|3},4,90,.25,53,90,128,24,25"
)

-- ORBS --
orb = heal:new({
	range = min(hrange, 128) * .1,
	new_heal = function() new_orb_heal() end,
	draw = function(self) self:d_orb_heal() end
})
quickset(
	orb,
	"type,name,stats,pwr,freq,spd,lt,burst_range,orb_index,size,spr",
	"orb,orbs,{2|3|2},2,30,.35,300,18,1,1,24"
)

function init_heals()
	-- player abilities
	all_heals = { beam, aoe, proj, chain, orb }
	curr_heals = { beam }
	--current heals in the queue
	heals = {}
	--eye orb glow lt
	cast_lt = 12
	--orb heals
	h_orbs, max_h_orbs, orb_indexes = 0, 3, split("1,2,3,4,5,6,7,8")
end

function update_heals()
	-- update timer and check ellapsed for all current heals
	-- if ellapsed, add heal to queue
	for i, h in inext, curr_heals do
		h.tmr += 1
		if h.tmr >= h.freq then
			h.tmr = 0
			h.new_heal()
		end
	end
	for i, h in inext, heals do
		h:animate()
	end
	-- printh("---------------", "log.p8l", true)
	-- for i = 1, #orb_indexes do
	-- 	printh(orb_indexes[i], "log.p8l", true)
	-- end
end

function draw_heals()
	for i, h in inext, heals do
		if (h.type != "aoe") then
			d_cast_fx()
			h:draw()
		end
	end
	--out of for loop because it isn't drawn
	--when heals are fired, but constantly
	if (count(curr_heals, aoe) == 1) aoe_fx(px, py, aoe.range, aoe.clrs)
end

function new_beam_heal()
	-- must find target entity
	local in_range = nearby(p, entities, beam.range)
	local _tgt = most_hurt(in_range)
	-- local _tgt = closest_hurt(p, in_range)
	if not is_empty(_tgt) then
		local h = beam:new({
			tgt = _tgt,
			x = px,
			y = py,
			tx = _tgt.x,
			ty = _tgt.y,
			pwr = beam.pwr,
			tmr = beam.freq
		})
		add(heals, h)
		h:fire_heal()
		cast_glow()
	end
end

function new_chain_heal()
	local range, pwr = chain.range, chain.pwr
	--source starts with player, changes chain to chain
	local _src, _tgt, chains = p, {}, {}
	--subset of entities minus last heal target
	local _entities = cat(_entities, entities)
	--create all heals in the chain
	for i = 1, chain.num_chains do
		_tgt = closest_hurt(_src, _entities)
		if not is_empty(_tgt) and is_in_range(_src, _tgt, max(16, range)) then
			local h = chain:new({
				src = _src,
				tgt = _tgt,
				x = _src.x,
				y = _src.y,
				tx = _tgt.x,
				ty = _tgt.y,
				pwr = pwr,
				tmr = beam.freq
			})
			add(chains, h)
			del(_entities, _tgt)
			_src = _tgt
			--range and power reduced with each jump
			range *= .9
			pwr *= .75
		end
	end
	--fire off heals added to chain
	--TODO: add delay between each jump?
	for i, h in inext, chains do
		add(heals, h)
		h:fire_heal()
	end
	if (not is_empty(chain)) cast_glow()
end

function new_aoe_heal()
	local t = all_hurt(entities)
	for i, e in inext, t do
		if is_in_range(p, e, aoe.range) then
			local h = aoe:new({
				tgt = e,
				type = "aoe",
				x = px,
				y = py,
				tx = e.x,
				ty = e.y,
				pwr = aoe.pwr,
				tmr = beam.freq
			})
			add(heals, h)
			h:fire_heal()
		end
	end
end

function new_proj_heal()
	--fires at most hurt entity or random if none found
	local _nearby = nearby(p, entities, proj.range)
	local _tgt = most_hurt(_nearby)
	if (is_empty(_tgt)) _tgt = rnd(_nearby)
	if not is_empty(_tgt) then
		local h = proj:new({
			tgt = _tgt,
			x = px,
			y = py,
			tx = _tgt.x,
			ty = _tgt.y,
			pwr = proj.pwr,
			spd = proj.spd,
			tmr = proj.freq
		})
		add(heals, h)
		cast_glow()
	end
end

function new_orb_heal()
	if (h_orbs == max_h_orbs) return
	h_orbs += 1
	local h = orb:new({
		tgt = orb.range,
		x = px,
		y = py,
		pwr = orb.pwr,
		spd = (rnd() > .5) and orb.spd or -orb.spd,
		orb_index = rnd(orb_indexes),
		tmr = orb.freq
	})
	del(orb_indexes, h.orb_index)
	add(heals, h)
	cast_glow()
end

function heal:fire_heal()
	local _ENV = self
	tgt:heal(pwr)
	heal_fx(tx, ty)
	if (type != "aoe") sfx(heal_sfx)
end

function heal:burst_heal(t)
	local _ENV = self
	t = t or all_hurt(entities)
	explode(x, y, burst_range, clrs, 8)
	sfx(sfxt.explode)
	for i, e in inext, t do
		if is_in_range(self, e, burst_range) then
			tgt, tx, ty = e, e.x, e.y
			self:fire_heal()
		end
	end
	del(_G.heals, self)
end

function heal:animate()
	local _ENV = self
	if type == "projectile" then
		local dir = get_dir(x, y, tx, ty)
		local dx, dy = cos(dir), sin(dir)
		x += dx * spd
		y += dy * spd
		spd *= 1.1
		tx += psx
		ty += psy
		if col(self, 4, vector(tx, ty), 2) then
			self:burst_heal()
		end
	elseif type == "orb" then
		local d = orb_index / max_h_orbs
		x = px + (range + (orb_index * 1.5)) * cos(d * t() * spd)
		y = py + (range + (orb_index * 1.5)) * sin(d * t() * spd)
		range = min(hrange * .75, range + .03)
		local t = all_hurt(nearby(self, _G.entities, range))
		for i, e in inext, t do
			if col(self, 4, e, e.r) then
				self:burst_heal(t)
				add(_G.orb_indexes, orb_index)
				_G.h_orbs -= 1
			end
		end
	end
	lt -= 1
	if lt < 0 then
		if type == "orb" then
			_G.h_orbs -= 1
			add(_G.orb_indexes, orb_index)
		end
		del(_G.heals, self)
	end
end

--eye cast glow
function cast_glow()
	cast_lt = 12
end

function d_cast_fx()
	local eyex = px
	if (p.flipx) eyex -= 1
	if (cast_lt > 10) then
		circ(eyex, py, 4, heal.clrs[2])
		circ(eyex, py, 2, heal.clrs[1])
	elseif (cast_lt > 6) then
		circfill(eyex, py, 1, heal.clrs[2])
	end
	cast_lt -= 1
end

function heal:d_beam_heal()
	local _ENV, clr = self, 15
	if (lt > 10) then
		clr = clrs[1]
	elseif (lt > 3) then
		clr = clrs[2]
	else
		clr = clrs[3]
	end
	line(src.x, src.y, tgt.x, tgt.y, clr)
end

function heal:d_chain_heal()
	local _ENV = self
	local start, target = src, tgt
	-- local seg = { x0 = src.x, y0 = src.y, x1 = 0, y1 = 0 }
	local sx0, sy0, sx1, sy1 = src.x, src.y, 0, 0
	local clr, segs = 15, 4
	for i = 1, segs do
		sx1 = start.x + ((target.x - start.x) * (i / segs)) + rndf(-1, 1)
		sy1 = start.y + ((target.y - start.y) * (i / segs)) + rndf(-1, 1)
		sx0, sy0 = start.x, start.y
		if (lt > 10) then
			clr = clrs[1]
		elseif (lt > 3) then
			clr = clrs[3]
		else
			clr = clrs[4]
		end
		line(sx0, sy0, sx1, sy1, clr)
		start = vector(sx1, sy1)
	end
end

function heal:d_proj_heal()
	local _ENV = self
	sync_pos(self)
	circfill(x, y, 2, clrs[2])
	circfill(x, y, 1, clrs[1])
	orb_fx(x, y)
end

function heal:d_orb_heal(h)
	local _ENV = self
	sync_pos(self)
	circfill(x, y, size, clrs[3])
	pset(x, y, clrs[1])
	orb_fx(x, y)
	-- print(orb_index, x, y, 7)
end