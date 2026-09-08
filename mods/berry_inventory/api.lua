berry_inventory = {}

function berry_inventory.is_tool(stack)
	if not stack or stack:is_empty() then return false end
	local def = stack:get_definition()
	if not def then return false end
	local g = def.groups or {}
	return (g.tool or 0) > 0 or (g.weapon or 0) > 0 or (g.armor or 0) > 0
		or stack:get_name():find("sword") or stack:get_name():find("pick")
		or stack:get_name():find("axe") or stack:get_name():find("shovel")
		or stack:get_name():find("bow") or (g.dig_tub or 0) > 0
end

function berry_inventory.open(player)
	local name = player:get_player_name()
	local inv = player:get_inventory()
	inv:set_size("berry_belt", 10)
	inv:set_size("berry_pouch", 10)
	inv:set_size("berry_offhand", 1)
	inv:set_size("berry_backpack", 128)

	local active_slot = 1
	if berry_archana then
		local profile = berry_archana.get_profile(name)
		active_slot = profile.active_belt_slot or 1
	end

	local belt_y = 1.0
	local highlight_x = 0.5 + (active_slot - 1) * 1.0

	local fs = {
		"formspec_version[6]",
		"size[17.5,15.5]",
		"bgcolor[#160E20E8;true]",
		"listcolors[#291A38EE;#4A2D64EE;#E7C9FF]",
		-- Highlight slot aktif (Tangan Kanan — Sabuk Alat)
		"box[" .. highlight_x .. "," .. belt_y .. ";1,1;#00FF0066]",
		-- Highlight Tangan Kiri (offhand)
		"box[13.5,3.0;1,1;#00FF0066]",
		-- Sabuk Alat
		"label[0.5,0.5;Sabuk Alat (10)]",
		"list[current_player;berry_belt;0.5," .. belt_y .. ";10,1;]",
		-- Kantong Universal
		"label[0.5,2.5;Kantong Universal (10)]",
		"list[current_player;berry_pouch;0.5,3.0;10,1;]",
		-- Tangan Kiri
		"label[13.5,2.5;Tangan Kiri]",
		"list[current_player;berry_offhand;13.5,3.0;1,1;]",
		-- Garis pemisah
		"box[0.5,4.3;16.5,0.05;#E7C9FF44]",
		-- Tas Ransel 128 slot
		"label[0.5,4.7;Tas Ransel (128 slot scroll)]",
		"scrollbaroptions[max=100]",
		"scroll_container[0.5,5.2;16.0,4.5;bp_scroll;vertical]",
		"list[current_player;berry_backpack;0,0;12,11;]",
		"scroll_container_end[]",
		"scrollbar[16.7,5.2;0.4,4.5;vertical;bp_scroll;0]",
		-- Player inventory (8x4 = 32 slot)
		"box[4.7,10.4;8.5,4.4;#160E20EE]",
		"label[4.9,10.6;Inventory kamu]",
		"list[current_player;main;4.9,11.1;8,4;]",
		-- Listring untuk Shift+klik
		"listring[current_player;main]",
		"listring[current_player;berry_backpack]",
		"listring[current_player;main]",
		"listring[current_player;berry_belt]",
		"listring[current_player;main]",
		"listring[current_player;berry_pouch]",
		"listring[current_player;main]",
		"listring[current_player;berry_offhand]",
	}
	minetest.show_formspec(name, "berry_inventory:main", table.concat(fs, ""))
end

minetest.register_on_joinplayer(function(player)
	local inv = player:get_inventory()
	inv:set_size("berry_belt", 10)
	inv:set_size("berry_pouch", 10)
	inv:set_size("berry_offhand", 1)
	inv:set_size("berry_backpack", 128)
end)
