--[[
    Everness bamboo — overhauled growth system
    Rhizome expansion, regrow after cut, asymmetric growth,
    cutting item, domino break upward, plantable on any soil.
--]]

local function is_soil(name)
	if core.get_item_group(name, "soil") > 0 then return true end
	if core.get_item_group(name, "sand") > 0 then return true end
	if core.get_item_group(name, "everness_sand") > 0 then return true end
	if core.get_item_group(name, "dirt") > 0 then return true end
	if name == "everness:dirt_1" or name == "everness:dirt_2" then return true end
	return false
end

local function is_bamboo(name)
	return core.get_item_group(name, "bamboo") > 0
end

function Everness.tick_bamboo(self, pos)
	core.get_node_timer(pos):start(math.random(60, 120))
end

function Everness.tick_bamboo_again(self, pos)
	core.get_node_timer(pos):start(math.random(30, 70))
end

function Everness.place_bamboo(self, pos, placer, itemstack, pointed_thing)
	local under = core.get_node(vector.new(pos.x, pos.y - 1, pos.z))
	local above = core.get_node(vector.new(pos.x, pos.y + 1, pos.z))
	local placed = core.get_node(pos)
	if is_bamboo(under.name) then
		core.swap_node(pos, { name = placed.name, param2 = under.param2 })
		return
	elseif is_bamboo(above.name) then
		core.swap_node(pos, { name = placed.name, param2 = above.param2 })
		return
	end
	-- Keep the face chosen by the item placement callback. Previously this
	-- randomised param2 after placement, so side-mounted bamboo lost its
	-- alignment with the supporting block.
	core.swap_node(pos, { name = placed.name, param2 = placed.param2 })
end

--- Get the root energy stored in the bottom-most bamboo node
local function get_clump_energy(bottom_pos)
	local meta = core.get_meta(bottom_pos)
	return meta:get_int("energy") or 0
end

local function set_clump_energy(bottom_pos, val)
	core.get_meta(bottom_pos):set_int("energy", val)
end

local function add_clump_energy(bottom_pos, delta)
	local cur = get_clump_energy(bottom_pos)
	set_clump_energy(bottom_pos, math.max(0, cur + delta))
end

--- Find the bottom-most bamboo node and count total height
local function get_clump_info(pos)
	local bottom = { x = pos.x, y = pos.y, z = pos.z }
	local height = 1
	while true do
		local below = { x = bottom.x, y = bottom.y - 1, z = bottom.z }
		local node_below = core.get_node(below)
		if is_bamboo(node_below.name) then
			bottom = below
			height = height + 1
		else
			break
		end
	end
	local top = { x = pos.x, y = bottom.y + height - 1, z = pos.z }
	return bottom, top, height
end

--- Count leaves in the clump (bamboo_4, bamboo_5, etc.)
local function count_leaves_in_clump(bottom, height)
	local count = 0
	for y = 0, height - 1 do
		local p = { x = bottom.x, y = bottom.y + y, z = bottom.z }
		local name = core.get_node(p).name
		if name == "everness:bamboo_4" or name == "everness:bamboo_5" then
			count = count + 1
		end
	end
	return count
end

--- Find a position for rhizome emergence: search around bottom pos for air with soil below and light
local function find_emerge_pos(bottom_pos)
	local dirs = {
		{x=1,y=0,z=0},{x=-1,y=0,z=0},
		{x=0,y=0,z=1},{x=0,y=0,z=-1},
		{x=1,y=0,z=1},{x=-1,y=0,z=1},
		{x=1,y=0,z=-1},{x=-1,y=0,z=-1},
	}
	for _, d in ipairs(dirs) do
		local p = { x = bottom_pos.x + d.x, y = bottom_pos.y, z = bottom_pos.z + d.z }
		local node = core.get_node(p)
		local below = core.get_node({ x = p.x, y = p.y - 1, z = p.z })
		if node.name == "air" and is_soil(below.name) then
			local light = core.get_node_light(p)
			if light and light >= 8 then
				return p
			end
		end
	end
	return nil
end

--- Dig a bamboo node and chain upward (domino break).
--- Each node triggers after_dig_node recursively up the stalk.
--- If the bottom node breaks and soil is below, immediately place a leafy bamboo node
--- instead of healing stump, so it keeps growing with small leaves.
function Everness.dig_up_bamboo(self, pos, oldnode, oldmetadata, digger)
	if digger == nil then return false end

	-- Recursive chain: dig the node above if it's bamboo
	local above = { x = pos.x, y = pos.y + 1, z = pos.z }
	local node_above = core.get_node(above)
	if is_bamboo(node_above.name) then
		core.node_dig(above, node_above, digger)
	end

	-- If the node below this one is soil, this was the bottom stalk.
	-- We do not immediately replace it, allowing the player to fully destroy it.

	return true
end

--- Grow bamboo: the core growth algorithm
function Everness.grow_bamboo(self, pos, elapsed)
	local node_here = core.get_node(pos)
	if not is_bamboo(node_here.name) then return end

	local bottom, top, height = get_clump_info(pos)
	local bottom_below = { x = bottom.x, y = bottom.y - 1, z = bottom.z }
	local node_bottom_below = core.get_node(bottom_below)

	if not is_soil(node_bottom_below.name) and not is_bamboo(node_bottom_below.name) then
		Everness:tick_bamboo_again(pos)
		return
	end

	-- Process only the top node; non-top timers silently expire
	if pos.y ~= top.y then
		return
	end

    local light = core.get_node_light(pos)
    if not light or light < 8 then
        Everness:tick_bamboo_again(pos)
        return
    end

    if not bottom or bottom.name == "ignore" then
        Everness:tick_bamboo_again(pos)
        return
    end

    local g_soil = core.get_item_group(bottom.name, "soil") > 0
        or core.get_item_group(bottom.name, "sand") > 0
        or core.get_item_group(bottom.name, "everness_sand") > 0
        or core.get_item_group(bottom.name, "dirt") > 0
        or core.get_item_group(bottom.name, "gravel") > 0
        or bottom.name == "everness:dirt_1"
        or bottom.name == "everness:dirt_2"

    if not g_soil then
        return -- Dead on non-soil
    end

	-- ALL bamboo starts thin regardless of quality; quality only affects max height
	local sprout_stage = core.get_meta(pos):get_int("sprout_stage")
	if sprout_stage >= 1 and sprout_stage <= 3 then
		local meta = core.get_meta(pos)
		local quality = meta:get_int("quality")
		if quality == 0 then
			quality = math.random(1, 10)
			meta:set_int("quality", quality)
		end

		local above_pos = { x = pos.x, y = pos.y + 1, z = pos.z }
		local above = core.get_node(above_pos)

		if sprout_stage < 3 and above.name == "air" and math.random(1, 100) <= 35 then
			-- Advance to next sprout stage
			local next_stage = sprout_stage + 1
			local next_name = "everness:bamboo_sprout_" .. next_stage
			core.set_node(pos, { name = next_name, param2 = math.random(0, 3) })
			local new_meta = core.get_meta(pos)
			new_meta:set_int("quality", quality)
			new_meta:set_int("sprout_stage", next_stage)
			Everness:tick_bamboo_again(pos)
			return
		end

		if sprout_stage == 3 and above.name == "air" then
			-- Final sprout stage: become small_2 or large_2 bamboo directly
			local max_height = quality >= 7 and math.random(10, 18) or math.random(6, 12)
			local size_class = quality >= 7 and 2 or 1
			local stalk_name = size_class == 2 and "everness:bamboo_4" or "everness:bamboo_2"

			core.set_node(pos, {
				name = stalk_name,
				param2 = math.random(0, 3)
			})
			local new_meta = core.get_meta(pos)
			new_meta:set_int("quality", quality)
			new_meta:set_int("max_height", max_height)
			new_meta:set_int("stuck", 0)
			new_meta:set_int("size_class", size_class)
			Everness:tick_bamboo(pos)
			return
		end

		Everness:tick_bamboo_again(pos)
		return
	end

	-- Accumulate energy based on leaves count and light
	local leaf_count = count_leaves_in_clump(bottom, height)
	local energy_gain = math.max(1, leaf_count * 2) + math.random(0, 3)
	add_clump_energy(bottom, energy_gain)
	local energy = get_clump_energy(bottom)

	-- Max height for this clump: random between 6 and 18
	local max_height = core.get_meta(bottom):get_int("max_height")
	if max_height == 0 then
		max_height = math.random(8, 18)
		core.get_meta(bottom):set_int("max_height", max_height)
	end

	-- Stuck counter: if growth keeps failing, bias toward rhizome
	local stuck = core.get_meta(bottom):get_int("stuck") or 0

	-- Size class: 1 = small bamboo clump, 2 = large bamboo clump
	local size_class = core.get_meta(bottom):get_int("size_class")
	if size_class == 0 then
		-- Infer from node type if metadata is missing (e.g. mapgen or placed before update)
		if node_here.name == "everness:bamboo_3" or node_here.name == "everness:bamboo_4" or node_here.name == "everness:bamboo_5" then
			size_class = 2
		else
			size_class = 1
		end
		core.get_meta(bottom):set_int("size_class", size_class)
	end

	if height < max_height and height < 20 then
		local roll = math.random(1, 100)

		-- Low energy: bias toward accumulating
		if energy < 5 and roll < 40 then
			Everness:tick_bamboo(pos)
			return
		end

		if roll <= 50 then
			-- Grow taller — bias toward spreading when young
			local above_pos = { x = pos.x, y = pos.y + 1, z = pos.z }
			local above = core.get_node(above_pos)
			if above.name == "air" then
				if height >= 7 and height <= 11 and math.random(1, 100) > 40 then
					-- Mature clump (7-11 segments): favor rhizome/side shoot
					if math.random(1, 2) == 1 and energy >= 6 then
						local emerge_pos = find_emerge_pos(bottom)
						if emerge_pos then
							core.set_node(emerge_pos, { name = "everness:bamboo_sprout" })
							core.get_node_timer(emerge_pos):start(math.random(40, 80))
							add_clump_energy(bottom, -4)
							core.get_meta(bottom):set_int("stuck", 0)
							Everness:tick_bamboo(pos)
							return
						end
					elseif energy >= 5 then
						local planted = Everness:spawn_rhizome(bottom, nil)
						if planted then
							add_clump_energy(bottom, -5)
							core.get_meta(bottom):set_int("stuck", 0)
							Everness:tick_bamboo(pos)
							return
						end
					end
				end

				if size_class == 1 then
					local leaf_limit = math.floor(max_height * 0.7)
					if leaf_limit < 3 then leaf_limit = 3 end
					if leaf_limit > 11 then leaf_limit = 11 end

					core.set_node(above_pos, {
						name = "everness:bamboo_2",
						param2 = node_here.param2 or math.random(0, 3)
					})
					
					local depth = 1
					local current_y = pos.y
					while current_y >= bottom.y do
						local p = {x = pos.x, y = current_y, z = pos.z}
						local n = core.get_node(p)
						if is_bamboo(n.name) then
							depth = depth + 1
							if depth > leaf_limit then
								if n.name == "everness:bamboo_2" then
									core.set_node(p, {
										name = "everness:bamboo_1",
										param2 = n.param2
									})
								end
							end
						else
							break
						end
						current_y = current_y - 1
					end

					core.get_meta(bottom):set_int("stuck", 0)
					add_clump_energy(bottom, -3)
					Everness:tick_bamboo(above_pos)
				else
					local leaf_limit = math.floor(max_height * 0.5)
					if leaf_limit < 3 then leaf_limit = 3 end
					if leaf_limit > 15 then leaf_limit = 15 end

					core.set_node(above_pos, {
						name = "everness:bamboo_4",
						param2 = node_here.param2 or math.random(0, 3)
					})
					
					if node_here.name == "everness:bamboo_4" then
						core.set_node(pos, {
							name = "everness:bamboo_5",
							param2 = node_here.param2 or math.random(0, 3)
						})
					end
					
					local depth = 1
					local current_y = pos.y
					while current_y >= bottom.y do
						local p = {x = pos.x, y = current_y, z = pos.z}
						local n = core.get_node(p)
						if is_bamboo(n.name) then
							depth = depth + 1
							if depth > leaf_limit then
								if n.name == "everness:bamboo_4" or n.name == "everness:bamboo_5" then
									core.set_node(p, {
										name = "everness:bamboo_3",
										param2 = n.param2
									})
								end
							end
						else
							break
						end
						current_y = current_y - 1
					end

					core.get_meta(bottom):set_int("stuck", 0)
					add_clump_energy(bottom, -3)
					Everness:tick_bamboo(above_pos)
				end
			else
				Everness:tick_bamboo_again(pos)
			end
		elseif roll <= 75 then
			-- Expand rhizome
			if energy >= 5 then
				local planted = Everness:spawn_rhizome(bottom, nil)
				if planted then
					add_clump_energy(bottom, -5)
					core.get_meta(bottom):set_int("stuck", 0)
				else
					core.get_meta(bottom):set_int("stuck", stuck + 1)
				end
				Everness:tick_bamboo(pos)
			else
				Everness:tick_bamboo_again(pos)
			end
		elseif roll <= 90 then
			-- Produce side shoot adjacent (only if height 7-11)
			if energy >= 4 and height >= 7 and height <= 11 then
				local emerge_pos = find_emerge_pos(bottom)
				if emerge_pos then
					core.set_node(emerge_pos, { name = "everness:bamboo_sprout" })
					core.get_node_timer(emerge_pos):start(math.random(40, 80))
					add_clump_energy(bottom, -4)
				end
				Everness:tick_bamboo(pos)
			else
				Everness:tick_bamboo_again(pos)
			end
		else
			Everness:tick_bamboo(pos)
		end
	else
		-- At max height: rhizome expansion and side shoots
		if energy >= 6 then
			if math.random(1, 2) == 1 then
				Everness:spawn_rhizome(bottom, nil)
				add_clump_energy(bottom, -6)
			else
				if height >= 7 and height <= 11 then
					local emerge_pos = find_emerge_pos(bottom)
					if emerge_pos then
						core.set_node(emerge_pos, { name = "everness:bamboo_sprout" })
						core.get_node_timer(emerge_pos):start(math.random(40, 80))
						add_clump_energy(bottom, -4)
					end
				end
			end
		end
		Everness:tick_bamboo(pos)
	end
end

--- Spawn a rhizome node at the soil surface (invisible, does not replace soil)
function Everness.spawn_rhizome(self, bottom_pos, visited)
	if not visited then visited = {} end

	local key = bottom_pos.x .. "," .. bottom_pos.y .. "," .. bottom_pos.z
	if visited[key] then return false end
	visited[key] = true

	local dirs = {
		{x=1,y=0,z=0},{x=-1,y=0,z=0},
		{x=0,y=0,z=1},{x=0,y=0,z=-1},
	}

	local candidates = {}
	for _, d in ipairs(dirs) do
		local p = { x = bottom_pos.x + d.x, y = bottom_pos.y, z = bottom_pos.z + d.z }
		local node = core.get_node(p)
		if node.name == "everness:bamboo_rhizome" then
			-- already has rhizome, skip
		elseif node.name == "air" then
			local below = core.get_node({ x = p.x, y = p.y - 1, z = p.z })
			if is_soil(below.name) then
				table.insert(candidates, { pos = p })
			end
		end
	end

	if #candidates == 0 then return false end

	local pick = candidates[math.random(1, #candidates)]
	core.set_node(pick.pos, { name = "everness:bamboo_rhizome" })
	core.get_meta(pick.pos):set_int("src_x", bottom_pos.x)
	core.get_meta(pick.pos):set_int("src_y", bottom_pos.y)
	core.get_meta(pick.pos):set_int("src_z", bottom_pos.z)
	Everness:tick_rhizome(pick.pos)
	return true
end

--- Rhizome timer: spread or emerge
function Everness.tick_rhizome(self, pos)
	core.get_node_timer(pos):start(math.random(60, 150))
end

--- Process a rhizome node
local function process_rhizome(pos)
	local node = core.get_node(pos)
	if node.name ~= "everness:bamboo_rhizome" then return end

	-- Try to emerge: place sprout at this position (directly on soil surface)
	local light = core.get_node_light(pos)
	if light and light >= 8 then
		core.set_node(pos, { name = "everness:bamboo_sprout" })
		core.get_node_timer(pos):start(math.random(40, 80))
		return true
	end

	-- Spread to adjacent air positions with soil below (does not replace soil)
	local dirs = {
		{x=1,y=0,z=0},{x=-1,y=0,z=0},
		{x=0,y=0,z=1},{x=0,y=0,z=-1},
	}
	local candidates = {}
	for _, d in ipairs(dirs) do
		local p = { x = pos.x + d.x, y = pos.y, z = pos.z + d.z }
		local p_node = core.get_node(p)
		if p_node.name == "air" then
			local below = core.get_node({ x = p.x, y = p.y - 1, z = p.z })
			if is_soil(below.name) then
				table.insert(candidates, p)
			end
		end
	end

	if #candidates == 0 then
		Everness:tick_rhizome(pos)
		return false
	end

	local target = candidates[math.random(1, #candidates)]
	core.set_node(target, { name = "everness:bamboo_rhizome" })
	local meta = core.get_meta(pos)
	core.get_meta(target):set_int("src_x", meta:get_int("src_x"))
	core.get_meta(target):set_int("src_y", meta:get_int("src_y"))
	core.get_meta(target):set_int("src_z", meta:get_int("src_z"))
	Everness:tick_rhizome(target)
	return true
end

--- Handle healing/stump regrowth
local function process_healing(pos)
	local node = core.get_node(pos)
	if node.name ~= "everness:bamboo_healing" then
		return
	end

	local light = core.get_node_light(pos)
	if not light or light < 8 then
		Everness:tick_bamboo_again(pos)
		return
	end

	local energy = core.get_meta(pos):get_int("energy")

	if energy < 3 then
		-- Not enough energy, accumulate
		core.get_meta(pos):set_int("energy", energy + math.random(1, 3))
		Everness:tick_bamboo_again(pos)
		return
	end

	-- Grow a small leaf first
	local above_pos = { x = pos.x, y = pos.y + 1, z = pos.z }
	local above = core.get_node(above_pos)
	if above.name == "air" then
		core.set_node(above_pos, {
			name = "everness:bamboo_4",
			param2 = node.param2 or 0
		})
		core.get_meta(pos):set_int("energy", energy - 2)
		Everness:tick_bamboo_again(pos)
		return
	end

	-- If first regrowth leaf is already there, try to grow stalk
	if is_bamboo(above.name) then
		-- Convert the stump to a regular bamboo stalk
		core.set_node(pos, {
			name = "everness:bamboo_1",
			param2 = node.param2 or 0
		})
		core.get_meta(pos):set_int("energy", energy - 1)
		core.get_meta(pos):set_int("max_height", math.random(6, 14))
		Everness:tick_bamboo(pos)
		return
	end

	Everness:tick_bamboo_again(pos)
end

--- Process a rhizome node (called from node timer)
function Everness.process_rhizome(self, pos)
	return process_rhizome(pos)
end

--- Process a healing node (called from node timer)
function Everness.process_healing(self, pos)
	process_healing(pos)
end

-- Override the original bamboo_sprout + stalk nodes to use our growth logic.
-- Runs after all nodes are registered.
core.after(0, function()
	core.override_item("everness:bamboo_sprout", {
		on_timer = function(pos)
			Everness:grow_bamboo(pos)
		end,
		drop = "everness:bamboo_item",
		groups = {
			seed = 1, snappy = 3, flammable = 2,
			bamboo = 1, bamboo_grass = 1, plant = 1,
			attached_node = 1, dig_immediate = 3,
		},
	})

	core.override_item("everness:bamboo_sprout_2", {
		on_timer = function(pos)
			Everness:grow_bamboo(pos)
		end,
		drop = "everness:bamboo_item",
		groups = {
			seed = 1, snappy = 3, flammable = 2,
			bamboo = 1, bamboo_grass = 1, plant = 1,
			attached_node = 1, dig_immediate = 3,
		},
	})

	core.override_item("everness:bamboo_sprout_3", {
		on_timer = function(pos)
			Everness:grow_bamboo(pos)
		end,
		drop = "everness:bamboo_item",
		groups = {
			seed = 1, snappy = 3, flammable = 2,
			bamboo = 1, bamboo_grass = 1, plant = 1,
			attached_node = 1, dig_immediate = 3,
		},
	})

	core.override_item("everness:bamboo_1", {
		on_timer = function(pos)
			Everness:grow_bamboo(pos)
		end,
		drop = "everness:bamboo_item",
	})

	core.override_item("everness:bamboo_2", {
		on_timer = function(pos)
			Everness:grow_bamboo(pos)
		end,
		drop = "everness:bamboo_small_leafy",
	})

	for _, name in ipairs({
		"everness:bamboo_3"
	}) do
		core.override_item(name, {
			on_timer = function(pos)
				Everness:grow_bamboo(pos)
			end,
			drop = "everness:bamboo_large",
		})
	end

	core.override_item("everness:bamboo_4", {
		on_timer = function(pos)
			Everness:grow_bamboo(pos)
		end,
		drop = "everness:bamboo_large_small_leafy",
	})

	core.override_item("everness:bamboo_5", {
		on_timer = function(pos)
			Everness:grow_bamboo(pos)
		end,
		drop = "everness:bamboo_leafy",
	})
end)
