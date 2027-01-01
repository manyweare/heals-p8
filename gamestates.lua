--gamestates

--init--------------------------

function init_game()
	playtime = 0
	call("init_map,init_player,init_ui,init_heals,init_entities,init_enemies,init_fx,init_cam")
end

function reset_game()
	call("init_manager,init_map,init_player,init_entities,init_enemies,init_fx,init_cam")
end

--update------------------------

function update_start()
	get_inputs()
	update_ui()
end

function update_game()
	playtime += 1
	call("get_inputs,update_player,update_spawner,update_entities,update_enemies,update_heals,update_items,update_bullets,update_ui,update_fx,update_cam,update_map")
end

function update_upgrade()
	call("get_inputs,update_ui,update_fx,update_lvlup")
end

function update_gameover()
	get_inputs()
	update_gameover_screen()
end

--draw-----------------------------

function draw_start()
	cls()
	draw_ui()
end

function draw_game()
	cls()
	call("draw_map,draw_dead_ens,draw_dead_es,draw_items,draw_entities,draw_enemies,draw_player,draw_fx,draw_heals,draw_bullets,draw_range,draw_hud")
	camera(camx, camy)
	print(live_ens_c, 0, 64, 7)
	-- printh("mem:" .. tostr(stat(0)), "log.p8l", true)
	-- printh(
	--     "units: " .. tostr(live_ens_c + live_es_c) .. "\n"
	--             .. "cpu: " .. tostr(round(stat(1) * 100)) .. "\n"
	--             .. "cpu/unit: " .. tostr(round(stat(1) * 100 / (live_ens_c + live_es_c))) .. "\n"
	--             .. "-----",
	--     "log.p8l", true
	-- )
end

function draw_upgrade()
	cls()
	call("draw_map,draw_fx,draw_player,draw_lvlup")
	camera(camx, camy)
end

function draw_gameover()
	cls()
	draw_gameover_screen()
end