local PAGE = "berry_inventory:main"
local W, H = 17.5, 13.0

local function build_fs(player)
	local p = {}
	-- Sabuk Alat (10) — kiri
	p[#p + 1] = "label[0.5,0.5;Sabuk Alat (10)]"
	p[#p + 1] = "list[current_player;berry_belt;0.5,1.0;10,1;]"
	-- Kantong Universal (10) — kanan
	p[#p + 1] = "label[6.8,0.5;Kantong Universal (10)]"
	p[#p + 1] = "list[current_player;berry_pouch;6.8,1.0;10,1;]"
	-- Tangan Kiri — pojok kanan
	p[#p + 1] = "label[13.5,0.5;Tangan Kiri]"
	p[#p + 1] = "list[current_player;berry_offhand;14.0,1.0;1,1;0]"
	-- Separator
	p[#p + 1] = "box[0.5,2.5;16.5,0.05;#E7C9FF44]"
	-- Tas Ransel 128 slot (scroll: 4 baris visible dari 8)
	p[#p + 1] = "label[0.5,2.9;Tas Ransel (128 slot — scroll)]"
	p[#p + 1] = "scroll_container[0.5,3.4;16,4.6;bp_scroll;vertical]"
	p[#p + 1] = "list[current_player;berry_backpack;0,0;16,8;]"
	p[#p + 1] = "scroll_container_end[]"
	p[#p + 1] = "scrollbar[16.6,3.4;0.4,4.6;vertical;bp_scroll;0;4]"
	-- Player inventory (tengah dengan box)
	p[#p + 1] = "box[4.5,8.5;8.5,4.2;#291A38EE]"
	p[#p + 1] = "label[4.75,8.7;Inventory kamu]"
	p[#p + 1] = "list[current_player;main;4.75,9.1;8,1;]"
	p[#p + 1] = "list[current_player;main;4.75,10.3;8,3;8]"
	return table.concat(p)
end

sfinv.register_page(PAGE, {
	title = "Berry Inventory",
	is_in_nav = function() return false end,
	on_enter = function(self, player, context)
		local inv = player:get_inventory()
		if inv:get_size("berry_belt") == -1 then inv:set_size("berry_belt", 10) end
		if inv:get_size("berry_pouch") == -1 then inv:set_size("berry_pouch", 10) end
		if inv:get_size("berry_offhand") == -1 then inv:set_size("berry_offhand", 1) end
		if inv:get_size("berry_backpack") == -1 then inv:set_size("berry_backpack", 128) end
	end,
	get = function(self, player, context)
		return sfinv.make_formspec(player, context, build_fs(player), false, "size[" .. W .. "," .. H .. "]")
	end,
})
