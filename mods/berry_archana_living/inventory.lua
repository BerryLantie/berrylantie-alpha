local A = berry_archana

local function normalize(profile)
	profile.archana_bag = profile.archana_bag or {size = 32, slots = {}}
	profile.archana_bag.size = math.max(8, math.floor(profile.archana_bag.size or 32))
	profile.archana_bag.slots = profile.archana_bag.slots or {}
	for i = 1, profile.archana_bag.size do
		if type(profile.archana_bag.slots[i]) ~= "string" then
			profile.archana_bag.slots[i] = ""
		end
	end
	return profile.archana_bag
end

function A.bag_get_stack(profile, index)
	local bag = normalize(profile)
	return ItemStack(bag.slots[index] or "")
end

function A.bag_set_stack(profile, index, stack)
	local bag = normalize(profile)
	if index < 1 or index > bag.size then return false end
	bag.slots[index] = ItemStack(stack):to_string()
	A.mark_dirty()
	return true
end

function A.bag_add(profile, stack)
	local bag = normalize(profile)
	local remaining = ItemStack(stack)
	if remaining:is_empty() then return ItemStack("") end

	-- Merge first, then consume empty slots.
	for i = 1, bag.size do
		local slot = ItemStack(bag.slots[i])
		if not slot:is_empty() and slot:get_name() == remaining:get_name()
				and slot:get_wear() == remaining:get_wear() then
			local leftover = slot:add_item(remaining)
			bag.slots[i] = slot:to_string()
			remaining = leftover
			if remaining:is_empty() then A.mark_dirty(); return remaining end
		end
	end
	for i = 1, bag.size do
		local slot = ItemStack(bag.slots[i])
		if slot:is_empty() then
			local capacity = ItemStack(remaining)
			capacity:set_count(math.min(remaining:get_count(), remaining:get_stack_max()))
			bag.slots[i] = capacity:to_string()
			remaining:set_count(remaining:get_count() - capacity:get_count())
			if remaining:get_count() <= 0 then remaining = ItemStack("") end
			if remaining:is_empty() then A.mark_dirty(); return remaining end
		end
	end
	A.mark_dirty()
	return remaining
end

function A.bag_remove_one(profile, index)
	local stack = A.bag_get_stack(profile, index)
	if stack:is_empty() then return ItemStack("") end
	local one = stack:take_item(1)
	A.bag_set_stack(profile, index, stack)
	return one
end

function A.bag_count(profile, itemname)
	local bag = normalize(profile)
	local count = 0
	for i = 1, bag.size do
		local stack = ItemStack(bag.slots[i])
		if stack:get_name() == itemname then count = count + stack:get_count() end
	end
	return count
end

local function is_valuable_node(name, def)
	local g = def.groups or {}
	local low = name:lower()
	if (g.ore or 0) > 0 or (g.metal or 0) > 0 or (g.gem or 0) > 0 then return true end
	if low:find("diamond", 1, true) or low:find("mese", 1, true)
		or low:find("gold", 1, true) or low:find("silver", 1, true)
		or low:find("chest", 1, true) or low:find("machine", 1, true)
		or low:find("furniture", 1, true) or low:find("door", 1, true) then
		return true
	end
	return false
end

function A.support_material_score(itemname, allow_wood)
	local def = minetest.registered_nodes[itemname]
	if not def or not def.walkable then return nil end
	if is_valuable_node(itemname, def) then return nil end
	local g = def.groups or {}
	local low = itemname:lower()
	if (g.falling_node or 0) > 0 then return nil end
	if (g.soil or 0) > 0 or low:find("dirt", 1, true) or low:find("earth", 1, true) then return 100 end
	if (g.stone or 0) > 0 or low:find("cobble", 1, true) or low:find("stone", 1, true) then return 80 end
	if (g.crumbly or 0) > 0 and (g.sand or 0) == 0 then return 65 end
	if allow_wood and ((g.wood or 0) > 0 or low:find("wood", 1, true) or low:find("plank", 1, true)) then return 25 end
	return nil
end

function A.bag_take_support(profile, allow_wood)
	local bag = normalize(profile)
	local best_index, best_score
	for i = 1, bag.size do
		local stack = ItemStack(bag.slots[i])
		if not stack:is_empty() then
			local score = A.support_material_score(stack:get_name(), allow_wood)
			if score and (not best_score or score > best_score) then
				best_index, best_score = i, score
			end
		end
	end
	if not best_index then return nil end
	return A.bag_remove_one(profile, best_index), best_index, best_score
end

function A.bag_find_best_tool(profile, target_node_name)
	local bag = normalize(profile)
	local node_def = minetest.registered_nodes[target_node_name]
	if not node_def then return nil end
	local groups = node_def.groups or {}
	local best_index, best_score = nil, -1
	for i = 1, bag.size do
		local stack = ItemStack(bag.slots[i])
		if not stack:is_empty() then
			local def = stack:get_definition()
			local score = 0
			for group, caps in pairs((def.tool_capabilities and def.tool_capabilities.groupcaps) or {}) do
				local level = groups[group] or 0
				if level > 0 and (caps.maxlevel or 0) >= level then score = score + level * 10 end
			end
			if score > best_score then best_index, best_score = i, score end
		end
	end
	return best_index, best_score
end

function A.bag_summary(profile)
	local bag = normalize(profile)
	local counts = {}
	for i = 1, bag.size do
		local stack = ItemStack(bag.slots[i])
		if not stack:is_empty() then
			counts[stack:get_name()] = (counts[stack:get_name()] or 0) + stack:get_count()
		end
	end
	local entries = {}
	for name, count in pairs(counts) do entries[#entries + 1] = {name = name, count = count} end
	table.sort(entries, function(a, b)
		if a.count == b.count then return a.name < b.name end
		return a.count > b.count
	end)
	local parts = {}
	for i = 1, math.min(12, #entries) do
		parts[#parts + 1] = entries[i].name .. " x" .. entries[i].count
	end
	if #parts == 0 then return "Tas Archana kosong." end
	if #entries > 12 then parts[#parts + 1] = "+" .. (#entries - 12) .. " jenis lain" end
	return table.concat(parts, ", ")
end

function A.drop_bag_leftover(self, leftover)
	if leftover and not leftover:is_empty() and self and self.object and self.object:is_valid() then
		minetest.add_item(vector.add(self.object:get_pos(), {x = 0, y = 0.7, z = 0}), leftover)
	end
end

minetest.register_chatcommand("berry_archana_bag", {
	description = "Lihat isi tas pribadi Archana",
	func = function(name)
		return true, A.bag_summary(A.get_profile(name))
	end,
})

minetest.register_chatcommand("berry_give_archana", {
	params = "[jumlah]",
	description = "Berikan item yang sedang dipegang ke tas Archana",
	func = function(name, param)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player tidak ditemukan." end
		local count = math.max(1, math.floor(tonumber(param) or 1))
		local wield = player:get_wielded_item()
		if wield:is_empty() then return false, "Pegang item yang ingin diberikan." end
		count = math.min(count, wield:get_count())
		local given = ItemStack(wield)
		given:set_count(count)
		local leftover = A.bag_add(A.get_profile(name), given)
		local accepted = count - leftover:get_count()
		if accepted <= 0 then return false, "Tas Archana penuh." end
		wield:take_item(accepted)
		player:set_wielded_item(wield)
		A.save_model(true)
		return true, "Diberikan ke Archana: " .. given:get_name() .. " x" .. accepted
	end,
})
