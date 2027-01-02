--items

items = {}

ixp = class:new({
	frame = 0,
	lt = 60,
	behavior = "seek",
	is_dormant = true
})

function drop_xp(pos, num)
	local i, xpval = 1, 1
	while i <= num do
		-- local x, y = pos.x, pos.y
		--set initial tgt pos away from player a random amount
		-- x = (x > 63) and x + rndf(2, 6) or x - rndf(2, 6)
		-- y = (y > 63) and y + rndf(2, 6) or y - rndf(2, 6)
		--generate bigger xp orbs
		if i % 11 == 0 then
			xpval, i = 11, i + 11
		elseif i % 5 == 0 then
			xpval, i = 5, i + 5
		end
		local xp = ixp:new({
			x = pos.x,
			y = pos.y,
			spd = rndf(.25, .75),
			tgt = pos,
			val = xpval
		})
		add(items, xp)
		i += 1
	end
end

function update_items()
	update_units({ items })
end

function draw_items()
	draw_units({ items })
end

function ixp:update()
	local _ENV = self
	frame += 1
	sync_pos(self)
	-- self:update_pos()
	--xp dropped and is on ground
	if is_dormant then
		--set a random pos to fly to
		x = (x > 63) and x + rndi(2, 6) or x - rndi(3, 6)
		y = (y > 63) and y + rndi(2, 6) or y - rndi(3, 6)
		tgt, frame, is_dormant = vector(x, y), 0, false
	else
		--xp has flown for X frames, now change tgt to player
		if (frame > 15) tgt = vector(px, py)
		--heading to player so check for collision again
		if col(self, 2, p, p.r) then
			addxp(val)
			sfx(_G.sfxt.ixp)
			del(_G.items, self)
		end
	end
	spd += .05
	self:move_to(tgt.x, tgt.y)
end

function ixp:draw()
	local _ENV = self
	if val == 11 then
		circfill(x, y, 2, 2)
		circfill(x, y, 1, 7)
	elseif val == 5 then
		circfill(x, y, 1, 15)
		pset(x, y, 7)
	else
		circfill(x, y, 1, 2)
		pset(x, y, 7)
	end
	-- trail_fx(pos.x, pos.y - 1)
	if (frame % 10 < 5) pset(x, y, 11)
end