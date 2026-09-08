local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

minetest.register_node("berry_structure:scaffolding_wood", {
    description = S("Wooden Scaffolding"),
	drawtype = "mesh",
	mesh = "berry_scaffolding_wood.obj",
	tiles = {"berry_scaffolding_wood.png"},
    paramtype = "light",
    paramtype2 = "facedir",
    use_texture_alpha = "clip",
    is_ground_content = false,
    groups = {
        wood = 1,
        snappy = 2,
        choppy = 2,
        oddly_breakable_by_hand = 1,
        scaffold = 1,
        craftable_scaffolding = 1
    },
    sounds = default.node_sound_wood_defaults(),
    on_place = minetest.rotate_node
})

minetest.register_node("berry_structure:scaffolding_bamboo", {
    description = S("Bamboo Scaffolding"),
	drawtype = "mesh",
	mesh = "berry_scaffolding_bamboo.obj",
	tiles = {"berry_scaffolding_bamboo.png"},
    paramtype = "light",
    paramtype2 = "facedir",
    use_texture_alpha = "clip",
    is_ground_content = false,
    groups = {
        wood = 1,
        snappy = 2,
        oddly_breakable_by_hand = 1,
        scaffold = 1,
        craftable_scaffolding = 1
    },
    sounds = default.node_sound_wood_defaults(),
    on_place = minetest.rotate_node
})

minetest.register_node("berry_structure:scaffolding_metal", {
    description = S("Metal Scaffolding"),
	drawtype = "mesh",
	mesh = "berry_scaffolding_metal.obj",
	tiles = {"berry_scaffolding_metal.png"},
    paramtype = "light",
    paramtype2 = "facedir",
    use_texture_alpha = "clip",
    is_ground_content = false,
    groups = {
        cracky = 2,
        scaffold = 1,
        craftable_scaffolding = 1
    },
    sounds = default.node_sound_metal_defaults(),
    on_place = minetest.rotate_node
})

minetest.register_craft({
    output = "berry_structure:scaffolding_wood 4",
    recipe = {
        {"default:wood", "default:wood", "default:wood"},
        {"default:wood", "", "default:wood"},
        {"default:wood", "", "default:wood"}
    }
})

minetest.register_craft({
    output = "berry_structure:scaffolding_bamboo 4",
    recipe = {
        {"default:bamboo", "default:bamboo", "default:bamboo"},
        {"default:bamboo", "", "default:bamboo"},
        {"default:bamboo", "", "default:bamboo"}
    }
})

minetest.register_node("berry_structure:bridge_segment_damaged", {
    description = S("Damaged Bridge Segment"),
    tiles = {"default_wood.png^[colorize:#6B3A2A:100"},
    groups = {cracky = 3, oddly_breakable_by_hand = 2, bridge_segment = 1},
    sounds = default.node_sound_wood_defaults(),
    drop = "berry_structure:bridge_segment_damaged",
})

minetest.register_node("berry_structure:bridge_segment_repaired", {
    description = S("Repaired Bridge Segment"),
    tiles = {"default_wood.png"},
    groups = {cracky = 3, bridge_segment = 1},
    sounds = default.node_sound_wood_defaults(),
})

-- Crate node for tutorial move/interact quests
local crate_fs = "berry_structure:crate"

minetest.register_node("berry_structure:crate", {
	description = S("Wooden Crate"),
	tiles = {"default_wood.png^[colorize:#8B5E3C:150"},
	groups = {
		choppy = 2,
		oddly_breakable_by_hand = 1,
		furniture = 1,
		crate = 1,
	},
	sounds = default.node_sound_wood_defaults(),
	on_rightclick = function(pos, node, player, itemstack, pointed_thing)
		if player and player:is_player() then
			if berry_quest then
				berry_quest.progress_objective(player, "interact_with_object", 1, "crate")
			end
			if berry_daily then
				berry_daily.fire_objective(player, "interact_with_object", 1)
			end
			minetest.chat_send_player(player:get_player_name(),
				"Kamu membuka crate. Isinya beberapa kayu dan batu.")
			if math.random() < 0.5 then
				local inv = player:get_inventory()
				if inv and inv:room_for_item("main", "default:wood 2") then
					inv:add_item("main", "default:wood 2")
				end
			end
		end
	end,
})

-- Town Notice Board for tutorial deliver/claim quests
local notify_board_fs = "berry_structure:notify_board"

minetest.register_node("berry_structure:town_notice_board", {
	description = S("Town Notice Board"),
	tiles = {"default_wood.png"},
	groups = {choppy = 2, oddly_breakable_by_hand = 1},
	sounds = default.node_sound_wood_defaults(),
	on_construct = function(pos)
		local meta = minetest.get_meta(pos)
		meta:set_string("infotext", "Town Notice Board")
		meta:set_string("formspec", "size[8,6]" ..
			"bgcolor[#160E20E8;true]" ..
			"label[0.5,0.5;Town Notice Board]" ..
			"label[0.5,1.5;Letakkan kayu di slot untuk delivery:]" ..
			"list[context;delivery;2.5,1.5;1,1;]" ..
			"button[2.5,3.0;3,0.8;submit;Kirim Delivery]" ..
			"button_exit[6,5;1.5,0.8;close;Tutup]")
		local inv = meta:get_inventory()
		inv:set_size("delivery", 1)
	end,
	allow_metadata_inventory_put = function(pos, listname, index, stack, player)
		if listname == "delivery" then
			return stack:get_count()
		end
		return 0
	end,
	on_metadata_inventory_put = function(pos, listname, index, stack, player)
		if listname == "delivery" then
			-- auto-fire deliver_item progress for wood
			if stack:get_name() == "default:wood" and berry_quest then
				berry_quest.progress_objective(player, "deliver_item", stack:get_count(), "default:wood")
			end
		end
	end,
	on_receive_fields = function(pos, formname, fields, player)
		if not player or not player:is_player() then return end
		if fields.submit then
			local meta = minetest.get_meta(pos)
			local inv = meta:get_inventory()
			local stack = inv:get_stack("delivery", 1)
			if not stack or stack:is_empty() then
				minetest.chat_send_player(player:get_player_name(), "Tidak ada barang untuk dikirim.")
				return
			end
			local name = stack:get_name()
			local count = stack:get_count()
			if name == "default:wood" and berry_quest then
				berry_quest.progress_objective(player, "deliver_item", count, "default:wood")
			end
			inv:remove_item("delivery", stack)
			minetest.chat_send_player(player:get_player_name(),
				"Delivery dikirim! Terima kasih.")
		end
	end,
	on_rightclick = function(pos, node, player, itemstack, pointed_thing)
		if not player or not player:is_player() then return end
		if berry_quest then
			berry_quest.progress_objective(player, "interact_with_object", 1, "town_notice_board")
		end
		local meta = minetest.get_meta(pos)
		minetest.show_formspec(player:get_player_name(), notify_board_fs,
			meta:get_string("formspec"))
	end,
})

minetest.register_chatcommand("berry_crate", {
	description = S("Spawn a tutorial crate"),
	privs = {server = true},
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, S("Player not found") end
		local pos = vector.add(player:get_pos(), {x = 0, y = 0, z = 3})
		minetest.set_node(pos, {name = "berry_structure:crate"})
		return true, S("Crate placed")
	end,
})

minetest.register_chatcommand("berry_notice_board", {
	description = S("Spawn a town notice board"),
	privs = {server = true},
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, S("Player not found") end
		local pos = vector.add(player:get_pos(), {x = 0, y = 0, z = 3})
		minetest.set_node(pos, {name = "berry_structure:town_notice_board"})
		return true, S("Notice board placed")
	end,
})

if minetest.get_modpath("berry_daily") then
    minetest.register_on_placenode(function(pos, newnode, placer, itemstack, pointed_thing)
        if not placer or not placer:is_player() then return end
        local scaffold_group = minetest.get_item_group(newnode.name, "scaffold")
        if scaffold_group == 0 then return end

        local offsets = {
            {x=1,y=0,z=0}, {x=-1,y=0,z=0},
            {x=0,y=1,z=0}, {x=0,y=-1,z=0},
            {x=0,y=0,z=1}, {x=0,y=0,z=-1}
        }
        for _, off in ipairs(offsets) do
            local check = vector.add(pos, off)
            local node = minetest.get_node(check)
            if node.name == "berry_structure:bridge_segment_damaged" then
                minetest.set_node(check, {name = "berry_structure:bridge_segment_repaired"})
                berry_daily.fire_objective(placer, "repair_object", 1, "bridge_segment")
                minetest.chat_send_player(placer:get_player_name(),
                    "Bridge segment repaired!")
            end
        end
    end)
end