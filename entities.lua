--entities

entities, spawning_es, dead_es = {}, {}, {}

--entity class--

entity = unit:new({
	ss = split("32,33,34,35,36,37,38,39")
})
quickset(
	entity,
	"name,state,xp,decay_amount,attframe,hitframe,spr,tgl,attack_sfx,die_sfx,healed_sfx",
	"entity,spawning,1,0,0,0,33,true,6,7,2"
)

--entity types--

e_tumor = entity:new({
	update_alive = function(self)
		self.state = "dead"
		del(entities, self)
		add(dead_es, self)
	end,
	draw = function(self)
		local _ENV = self
		spr(sprite, x - 8, y - 8, 2, 2)
		if (frame % 15 < 8) pset(x + 8, y + 8, 8)
	end
})
quickset(
	e_tumor,
	"type,hpmax,spd,ss",
	"tumor,42,0,{109|77|77|109|8}"
)

e_tank = entity:new()
quickset(
	e_tank,
	"type,dmg,base_dmg,hpmax,spd,attspd,search_range",
	"tank,1,1,12,.5,35,64"
)

e_turret = entity:new()
quickset(
	e_turret,
	"type,dmg,base_dmg,hpmax,spd,attspd,search_range",
	"turret,1.5,1.5,3,.75,25,64"
)

-----------------------------------

function init_entities()
	entities, spawning_es, dead_es = {}, {}, {}
end

function update_entities()
	update_units({ entities, spawning_es, dead_es })
end

function draw_entities()
	draw_units({ entities, spawning_es })
end

--separate function to be drawn in different z-index
function draw_dead_es()
	draw_units({ dead_es })
end

function entity:update_decaying()
	local _ENV = self
	if hp < hpmax then
		decay_amount += 1
		if decay_amount == 150 then
			self:take_dmg(hpmax / 4)
			decay_amount = 0
		end
		self:tgl_anim(30, ss[2], ss[3])
		if frame % 30 == 0 then
			for i = 1, 8 do
				aoe_fx_fill(x, y, 10, split("15,1,1,2"))
				aoe_fx_fill(x, y, 12, split("15,1,2,2"))
				aoe_fx_fill(x, y, 16, split("1,2,2,2"))
			end
		end
	else
		frame = 0
		sfx(healed_sfx)
		for i = 1, 8 do
			aoe_fx_fill(x, y, 10, split("9,7,15,1"))
			aoe_fx_fill(x, y, 12, split("10,11,15,1"))
			aoe_fx_fill(x, y, 16, split("3,11,15,1"))
		end
		splatfx(x, y, split("10,11,7,7"))
		drop_xp(vector(x, y), xp)
		_G.healed_es_c += 1
		sprite = ss[4]
		state = "alive"
	end
end

function entity:update_alive()
	local _ENV = self
	local tgt = p
	local dist = approx_dist(self, tgt)
	if not is_empty(_G.enemies) and dist < 65 then
		local c = find_closest(self, _G.enemies, search_range)
		if not is_empty(c) then
			tgt = c
			dist = approx_dist(self, tgt)
		end
	end
	if type == "turret" then
		if (approx_dist(self, p) > 24) self:move_to(px, py)
		if tgt == p then
			attframe = 0
			self:anim_move(35, 36)
		else
			if (approx_dist(self, tgt) < search_range) self:attack(tgt, 37, 38, true)
		end
	else
		if tgt == p then
			attframe = 0
			if dist > 24 then
				self:move_to(px, py)
				self:anim_move(35, 36)
			end
		else
			if dist < 12 then
				self:attack(tgt, 37, 38, true)
			elseif dist > 4 then
				self:move_to(tgt.x, tgt.y)
				self:anim_move(35, 36)
			elseif dist > 12 then
				attframe = 0
			end
		end
	end
	self:move_apart(_G.entities, 10)
	self:flip_spr(tgt.x)
end

function entity:heal(hpwr)
	local _ENV = self
	hp = min(hpmax, hp + hpwr)
	decay_amount = 0
	frame = 0
end

function entity:update_dead()
	self.sprite = self.ss[1]
	if (self.frame > 360) del(dead_es, self)
end

function entity:come_alive()
	self.tgl_tentacles = true
	live_es_c += 1
	add(entities, self)
	del(spawning_es, self)
	self.state = "decaying"
end

function entity:destroy()
	local x, y = self.x, self.y
	for i = 1, 10 do
		aoe_fx_fill(x, y, 10, split("8,8,12,14"))
		aoe_fx_fill(x, y, 12, split("12,8,12,14"))
		aoe_fx_fill(x, y, 16, split("12,12,14,14"))
	end
	live_es_c -= 1
	dead_es_c += 1
	del(entities, self)
	add(dead_es, self)
end