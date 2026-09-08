local modname = minetest.get_current_modname()
local MAX_USES = tonumber(minetest.settings:get("berry_wateringcan_max_uses")) or 16
local WATER_RADIUS = tonumber(minetest.settings:get("berry_wateringcan_radius")) or 1
local WET_DURATION = tonumber(minetest.settings:get("berry_wateringcan_wet_duration")) or 21600 -- 6 jam realtime (seconds)

local storage = minetest.get_mod_storage()

local WATER_NODES = {
	["default:water_source"] = true,
	["default:river_water_source"] = true,
	["mcl_core:water_source"] = true,
	["mclx_core:river_water_source"] = true,
	["mcl_core:river_water_source"] = true,
	["mcl_core:water_flowing"] = true,
	["mcl_core:river_water_flowing"] = true,
}

local function is_water(node_name)
	if WATER_NODES[node_name] then return true end
	local def = minetest.registered_nodes[node_name]
	return def and def.liquidtype and def.liquidtype ~= "none"
end

local function sound(name, user, gain)
	if not user then return end
	if minetest.registered_sounds and minetest.registered_sounds[name] then
		minetest.sound_play(name, {to_player = user:get_player_name(), gain = gain or 0.4}, true)
	else
		pcall(minetest.sound_play, "default_water_footstep", {to_player = user:get_player_name(), gain = gain or 0.4}, true)
	end
end

local function get_pointed_or_ray(user, pointed_thing)
	if pointed_thing and pointed_thing.type == "node" then
		return pointed_thing
	end
	if not user then return pointed_thing end
	local eye = vector.add(user:get_pos(), {x = 0, y = 1.55, z = 0})
	local far = vector.add(eye, vector.multiply(user:get_look_dir(), 6))
	local ray = minetest.raycast(eye, far, false, false)
	for pointed in ray do
		if pointed and pointed.type == "node" then
			return pointed
		end
	end
	return pointed_thing
end

local function pointed_water_pos(user, pointed_thing)
	pointed_thing = get_pointed_or_ray(user, pointed_thing)
	if pointed_thing and pointed_thing.type == "node" then
		for _, p in ipairs({pointed_thing.under, pointed_thing.above}) do
			local node = p and minetest.get_node_or_nil(p)
			if node and is_water(node.name) then
				return p
			end
		end
	end
	if user then
		local base = user:get_pos()
		for y = -1, 1 do
			for x = -2, 2 do
				for z = -2, 2 do
					local p = vector.round({x = base.x + x, y = base.y + y, z = base.z + z})
					local node = minetest.get_node_or_nil(p)
					if node and is_water(node.name) then
						return p
					end
				end
			end
		end
	end
	return nil
end

local TILLABLE = {
	["farming:soil"] = true,
	["farming:dry_soil"] = true,
}

local function is_wettable(pos)
	local node = minetest.get_node_or_nil(pos)
	if not node then return false end
	local def = minetest.registered_nodes[node.name]
	local groups = def and def.groups or {}
	if (groups.soil or 0) > 0 then return true end
	if (groups.flora or 0) > 0 then return true end
	if (groups.plant or 0) > 0 then return true end
	if (groups.sapling or 0) > 0 then return true end
	if node.name:find("crop", 1, true) then return true end
	if node.name:find("seed", 1, true) then return true end
	if TILLABLE[node.name] then return true end
	return false
end

local function spawn_water_particles(pos)
	minetest.add_particlespawner({
		amount = 16,
		time = 0.20,
		minpos = vector.add(pos, {x=-0.42, y=0.25, z=-0.42}),
		maxpos = vector.add(pos, {x= 0.42, y=0.85, z= 0.42}),
		minvel = {x=-0.25, y=0.15, z=-0.25},
		maxvel = {x= 0.25, y=0.58, z= 0.25},
		minacc = {x=0, y=-1.8, z=0},
		maxacc = {x=0, y=-2.6, z=0},
		minexptime = 0.35,
		maxexptime = 0.75,
		minsize = 0.8,
		maxsize = 1.6,
		texture = "bubble.png",
		glow = 2,
	})
end

local function copy_meta_uses(old_stack, new_name, uses)
	local out = ItemStack(new_name)
	out:set_count(old_stack:get_count())
	local meta = out:get_meta()
	meta:set_int("berry_water_uses", uses or 0)
	if uses and uses > 0 then
		meta:set_string("description", minetest.registered_items[new_name].description .. " (" .. uses .. "/" .. MAX_USES .. ")")
	end
	return out
end

	local function fire_quest(player, type_, amount, target)
	if not player then return end
	amount = amount or 1
	if berry_daily then
		pcall(function() berry_daily.fire_objective(player, type_, amount, target) end)
	elseif berry_quest then
		pcall(function() berry_quest.progress_objective(player, type_, amount, target) end)
	end
end

local function fill_can(itemstack, user, full_name)
	sound("default_water_footstep", user, 0.35)
	fire_quest(user, "collect_item", 1, "water_source")
	return copy_meta_uses(itemstack, full_name, MAX_USES)
end

local SOIL_WET = {
	["farming:soil"] = "farming:soil_wet",
	["farming:dry_soil"] = "farming:dry_soil_wet",
}

local function pos_hash(pos)
	return pos.x .. "," .. pos.y .. "," .. pos.z
end

local function transform_soil(pos)
	local node = minetest.get_node_or_nil(pos)
	if not node then return false end
	local wet = SOIL_WET[node.name]
	if wet and node.name ~= wet then
		minetest.set_node(pos, {name = wet})
		storage:set_int("wet_" .. pos_hash(pos), os.time())
		return true
	end
	return false
end

local function water_target(itemstack, user, pointed_thing, empty_name)
	pointed_thing = get_pointed_or_ray(user, pointed_thing)
	if not pointed_thing or pointed_thing.type ~= "node" then
		return itemstack
	end

	local center = pointed_thing.under
	if minetest.is_protected(center, user and user:get_player_name() or "") then
		return itemstack
	end

	local meta = itemstack:get_meta()
	local uses = meta:get_int("berry_water_uses")
	if uses <= 0 then uses = MAX_USES end

	local function has_crop_above(pos)
		local above = {x = pos.x, y = pos.y + 1, z = pos.z}
		local n = minetest.get_node_or_nil(above)
		return n and (minetest.get_item_group(n.name, "plant") > 0
			or minetest.get_item_group(n.name, "growing") > 0
			or n.name:find("crop") ~= nil)
	end

	local watered = false
	for dx = -WATER_RADIUS, WATER_RADIUS do
		for dz = -WATER_RADIUS, WATER_RADIUS do
			local p = {x = center.x + dx, y = center.y, z = center.z + dz}
		if is_wettable(p) then
				watered = true
				local node_name = minetest.get_node(p).name
				spawn_water_particles(p)
				transform_soil(p)
				if has_crop_above(p) then
					fire_quest(user, "use_item", 1, "crop")
				elseif TILLABLE[node_name] then
					fire_quest(user, "use_item", 1, "farming:soil")
				else
					fire_quest(user, "use_item", 1, "crop")
				end
			end
		end
	end

	if not watered then
		local above = pointed_thing.above
		if above and is_wettable(above) then
			watered = true
			local node_name = minetest.get_node(above).name
			spawn_water_particles(above)
			transform_soil(above)
			if has_crop_above(above) then
				fire_quest(user, "use_item", 1, "crop")
			elseif TILLABLE[node_name] then
				fire_quest(user, "use_item", 1, "farming:soil")
			else
				fire_quest(user, "use_item", 1, "crop")
			end
		end
	end
	if watered then
		uses = uses - 1
		sound("default_water_footstep", user, 0.45)
	end

	if uses <= 0 then
		return copy_meta_uses(itemstack, empty_name, 0)
	end

	meta:set_int("berry_water_uses", uses)
	meta:set_string("description", minetest.registered_items[itemstack:get_name()].description .. " (" .. uses .. "/" .. MAX_USES .. ")")
	return itemstack
end

local variants = {
	{
		key = "default",
		empty = "empty",
		full = "full",
		desc = "Berry Watering Can",
		tex_empty = "berry_wateringcan_empty.png",
		tex_full = "berry_wateringcan_full.png",
	},
	{
		key = "copper",
		empty = "copper_empty",
		full = "copper_full",
		desc = "Copper Berry Watering Can",
		tex_empty = "berry_wateringcan_copper_empty.png",
		tex_full = "berry_wateringcan_copper_full.png",
	},
	{
		key = "gold",
		empty = "gold_empty",
		full = "gold_full",
		desc = "Gold Berry Watering Can",
		tex_empty = "berry_wateringcan_gold_empty.png",
		tex_full = "berry_wateringcan_gold_full.png",
	},
	{
		key = "diamond",
		empty = "diamond_empty",
		full = "diamond_full",
		desc = "Diamond Berry Watering Can",
		tex_empty = "berry_wateringcan_diamond_empty.png",
		tex_full = "berry_wateringcan_diamond_full.png",
	},
	{
		key = "netherite",
		empty = "netherite_empty",
		full = "netherite_full",
		desc = "Netherite Berry Watering Can",
		tex_empty = "berry_wateringcan_netherite_empty.png",
		tex_full = "berry_wateringcan_netherite_full.png",
	},
}

local function common_node_def(desc, texture)
	return {
		description = desc,
		drawtype = "mesh",
		mesh = "berry_wateringcan.obj",
		tiles = {texture},
		use_texture_alpha = "clip",
		paramtype = "light",
		paramtype2 = "facedir",
		sunlight_propagates = true,
		walkable = false,
		pointable = true,
		buildable_to = false,
		stack_max = 1,
		groups = {snappy = 3, oddly_breakable_by_hand = 3, watering_can = 1, not_in_creative_inventory = 0},
		selection_box = {
			type = "fixed",
			fixed = {-0.24, -0.24, -0.24, 0.24, 0.24, 0.24},
		},
		collision_box = {
			type = "fixed",
			fixed = {0, 0, 0, 0, 0, 0},
		},
		wield_scale = {x = 0.42, y = 0.42, z = 0.42},
		backface_culling = false,
	}
end

for _, v in ipairs(variants) do
	local empty_name = modname .. ":" .. v.empty
	local full_name = modname .. ":" .. v.full

	local empty_def = common_node_def(v.desc .. " (Empty)", v.tex_empty)

	-- LMB = fill/water, RMB = place
	local function empty_on_use(itemstack, user, pointed_thing)
		if pointed_water_pos(user, pointed_thing) then
			return fill_can(itemstack, user, full_name)
		end
		return itemstack
	end

	empty_def.on_use = empty_on_use
	empty_def.on_place = function(itemstack, user, pointed_thing)
		return minetest.item_place_node(itemstack, user, pointed_thing)
	end
	empty_def.on_secondary_use = empty_on_use
	minetest.register_node(empty_name, empty_def)

	local full_def = common_node_def(v.desc .. " (Full)", v.tex_full)

	local function full_on_use(itemstack, user, pointed_thing)
		if pointed_water_pos(user, pointed_thing) then
			return fill_can(itemstack, user, full_name)
		end
		return water_target(itemstack, user, pointed_thing, empty_name)
	end

	full_def.on_use = full_on_use
	full_def.on_place = function(itemstack, user, pointed_thing)
		return minetest.item_place_node(itemstack, user, pointed_thing)
	end
	full_def.on_secondary_use = full_on_use
	minetest.register_node(full_name, full_def)
end

minetest.register_alias("berry_wateringcan:berry_wateringcan", modname .. ":empty")
minetest.register_alias("berry_wateringcan:wateringcan", modname .. ":empty")

minetest.register_entity(modname .. ":preview", {
	initial_properties = {
		physical = false,
		collide_with_objects = false,
		pointable = true,
		visual = "mesh",
		mesh = "berry_wateringcan.obj",
		textures = {"berry_wateringcan_full.png"},
		visual_size = {x = 0.55, y = 0.55, z = 0.55},
		backface_culling = false,
		static_save = false,
		use_texture_alpha = "clip",
		selectionbox = {-0.25, -0.25, -0.25, 0.25, 0.25, 0.25},
	},
})

minetest.register_chatcommand("berry_wateringcan_preview", {
	description = "Spawn preview entity for converted watering can OBJ",
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player tidak ditemukan." end
		local pos = vector.add(player:get_pos(), vector.multiply(player:get_look_dir(), 2))
		pos.y = pos.y + 1
		minetest.add_entity(pos, modname .. ":preview")
		return true, "Preview berry_wateringcan OBJ dibuat."
	end,
})

minetest.register_abm({
	label = "Watering can wet soil timer",
	nodenames = {"group:field"},
	interval = 15,
	chance = 1,
	action = function(pos, node)
		local hash = pos_hash(pos)
		local wet_time = storage:get_int("wet_" .. hash)
		if wet_time == 0 then return end

		local elapsed = os.time() - wet_time
		if elapsed >= WET_DURATION then
			storage:set_string("wet_" .. hash, "")
			return
		end

		-- Re-wet if farming mod dried it but timer not expired
		local wet = SOIL_WET[node.name]
		if wet then
			minetest.set_node(pos, {name = wet})
		end
	end,
})

minetest.register_chatcommand("berry_wateringcan_give", {
	params = "[default|copper|gold|diamond|netherite] [full]",
	description = "Give Berry Watering Can test item",
	privs = {give = true},
	func = function(name, param)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player tidak ditemukan." end
		local args = {}
		for a in (param or ""):gmatch("%S+") do args[#args+1] = a end
		local kind = args[1] or "default"
		local full = args[2] == "full"
		local item = "empty"
		if kind ~= "default" then
			item = kind .. "_empty"
		end
		if full then
			item = kind == "default" and "full" or (kind .. "_full")
		end
		local stack = ItemStack(modname .. ":" .. item)
		if full then stack:get_meta():set_int("berry_water_uses", MAX_USES) end
		player:get_inventory():add_item("main", stack)
		return true, "Diberikan: " .. stack:get_name()
	end,
})
