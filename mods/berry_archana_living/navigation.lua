local A = berry_archana

local function key(pos)
	return math.floor(pos.x + 0.5) .. ":" .. math.floor(pos.y + 0.5) .. ":" .. math.floor(pos.z + 0.5)
end

local function profile_for(self)
	return self.owner_name and A.get_profile(self.owner_name) or nil
end

local function node_def_at(pos)
	local node = minetest.get_node_or_nil(pos)
	if not node then return nil, nil end
	return node, minetest.registered_nodes[node.name]
end

function A.nav_is_clear(pos)
	local foot = {x = pos.x, y = pos.y + 0.10, z = pos.z}
	local head = {x = pos.x, y = pos.y + 1.05, z = pos.z}
	local below = {x = pos.x, y = pos.y - 0.20, z = pos.z}
	return not A.is_walkable(foot) and not A.is_walkable(head)
		and A.is_walkable(below) and not A.is_liquid(foot)
end

function A.nav_find_safe_near(pos, radius)
	if A.nav_is_clear(pos) then return A.copy_pos(pos) end
	for r = 1, radius or 4 do
		for _, off in ipairs({
			{x = r, z = 0}, {x = -r, z = 0}, {x = 0, z = r}, {x = 0, z = -r},
			{x = r, z = r}, {x = r, z = -r}, {x = -r, z = r}, {x = -r, z = -r},
		}) do
			for dy = 2, -2, -1 do
				local q = {x = pos.x + off.x, y = pos.y + dy, z = pos.z + off.z}
				if A.nav_is_clear(q) then return q end
			end
		end
	end
	return nil
end

local function append_path(dst, src, skip_first)
	for i = skip_first and 2 or 1, #src do dst[#dst + 1] = src[i] end
end

local function prune_oldest(map, max_entries)
	local entries = {}
	for k, v in pairs(map or {}) do
		entries[#entries + 1] = {key = k, time = type(v) == "table" and (v.last_seen or 0) or 0}
	end
	if #entries <= max_entries then return end
	table.sort(entries, function(a, b) return a.time > b.time end)
	local keep = {}
	for i = 1, max_entries do keep[entries[i].key] = true end
	for k in pairs(map) do if not keep[k] then map[k] = nil end end
end

local function obstacle_penalty(profile, pos)
	local entry = profile.navigation.obstacles[key(pos)]
	if not entry then return 0 end
	return tonumber(type(entry) == "table" and entry.weight or entry) or 0
end

local function record_obstacle(profile, pos, reason)
	local k = key(pos)
	local old = profile.navigation.obstacles[k]
	if type(old) ~= "table" then old = {weight = tonumber(old) or 0} end
	old.weight = math.min(20, (old.weight or 0) + 1)
	old.reason = reason or old.reason
	old.last_seen = os.time()
	profile.navigation.obstacles[k] = old
	prune_oldest(profile.navigation.obstacles, 128)
	A.mark_dirty()
end

function A.nav_record_failure(self, pos, reason)
	local p = profile_for(self)
	if not p then return end
	p.navigation.failures = (p.navigation.failures or 0) + 1
	p.navigation.skill = A.clamp((p.navigation.skill or 0.1) - 0.004, 0, 1)
	if pos then record_obstacle(p, pos, reason) end
	A.mark_dirty()
end

function A.nav_record_success(self)
	local p = profile_for(self)
	if not p then return end
	p.navigation.successes = (p.navigation.successes or 0) + 1
	p.navigation.skill = A.clamp((p.navigation.skill or 0.1) + 0.0025, 0, 1)
	if (p.navigation.successes % 8) == 0 then
		p.navigation.exploration_radius = math.min(28, (p.navigation.exploration_radius or 8) + 1)
	end
	A.mark_dirty()
end

local function raw_path(start, goal, search, algorithm)
	return minetest.find_path(A.round_pos(start), A.round_pos(goal), math.max(1, math.floor(search)), 1, 3, algorithm or "A*_noprefetch")
end

function A.nav_plan(self, start, goal, urgent)
	local profile = profile_for(self)
	if not profile then return nil end
	local _, dist = A.flat_dir(start, goal)
	local skill = profile.navigation.skill or 0.1
	local search = A.clamp(math.ceil(dist + 5 + skill * 14), 7, urgent and 42 or 32)
	local path = raw_path(start, goal, search, "A*_noprefetch")
	if path and #path > 1 then A.nav_record_success(self); return path end

	-- Deliberate detours around remembered or newly discovered dead ends.
	local dir = A.flat_dir(start, goal)
	local right = {x = -dir.z, y = 0, z = dir.x}
	local candidates = {}
	for _, forward in ipairs({2.5, 4.5, 7.0}) do
		for _, side in ipairs({2.0, -2.0, 4.0, -4.0, 6.0, -6.0}) do
			local q = {
				x = start.x + dir.x * forward + right.x * side,
				y = start.y,
				z = start.z + dir.z * forward + right.z * side,
			}
			local safe = A.nav_find_safe_near(q, 2)
			if safe then
				candidates[#candidates + 1] = {
					pos = safe,
					penalty = obstacle_penalty(profile, safe) + math.abs(side) * 0.03,
				}
			end
		end
	end
	table.sort(candidates, function(a, b) return a.penalty < b.penalty end)
	for i = 1, math.min(#candidates, 12) do
		local detour = candidates[i].pos
		local p1 = raw_path(start, detour, math.min(search, 24), "A*_noprefetch")
		if p1 then
			local p2 = raw_path(detour, goal, search, skill > 0.55 and "A*" or "A*_noprefetch")
			if p2 then
				local joined = {}
				append_path(joined, p1, false)
				append_path(joined, p2, true)
				profile.navigation.preferred_detours[key(A.round_pos(start)) .. ">" .. key(A.round_pos(goal))] = {
					pos = key(detour), last_seen = os.time(),
				}
				prune_oldest(profile.navigation.preferred_detours, 64)
				A.nav_record_success(self)
				return joined
			end
		end
	end

	local visible, blocker = minetest.line_of_sight(vector.add(start, {x = 0, y = 0.7, z = 0}), vector.add(goal, {x = 0, y = 0.7, z = 0}), 0.5)
	A.nav_record_failure(self, visible and A.round_pos(start) or blocker, "path_failed")
	return nil
end

function A.nav_current_waypoint(self, goal, pos)
	if not self._path then return goal end
	local p = self._path[self._path_index or 2]
	if not p then self._path = nil; return goal end
	local waypoint = {x = p.x, y = p.y + 0.05, z = p.z}
	if A.flat_distance(pos, waypoint) < 0.42 then
		self._path_index = (self._path_index or 2) + 1
		return A.nav_current_waypoint(self, goal, pos)
	end
	return waypoint
end

function A.nav_reset(self, reason)
	self._path = nil
	self._path_index = 2
	self._path_timer = 99
	self._last_target = nil
	self._stuck_timer = 0
	self._stuck_stage = 0
	self._nav_reset_reason = reason
end

local function terrain_class(name, def)
	local g = def.groups or {}
	local low = name:lower()
	if (g.tree or 0) > 0 or (g.wood or 0) > 0 then return "wood" end
	if (g.leaves or 0) > 0 then return "leaves" end
	if (g.soil or 0) > 0 or low:find("dirt", 1, true) then return "soil" end
	if (g.sand or 0) > 0 or low:find("sand", 1, true) then return "sand" end
	if (g.stone or 0) > 0 or low:find("stone", 1, true) or low:find("cobble", 1, true) then return "stone" end
	return "other"
end

local function protected_or_sensitive(pos, node, def)
	local g = def.groups or {}
	local low = node.name:lower()
	if (g.ore or 0) > 0 or (g.metal or 0) > 0 or (g.gem or 0) > 0 then return true end
	if low:find("chest", 1, true) or low:find("door", 1, true)
		or low:find("machine", 1, true) or low:find("furniture", 1, true)
		or low:find("bed", 1, true) or low:find("sign", 1, true) then return true end
	if def.on_rightclick or def.allow_metadata_inventory_put or def.allow_metadata_inventory_take then return true end
	return false
end

function A.nav_can_clear(self, pos, explicit)
	local node, def = node_def_at(pos)
	if not node or not def or node.name == "air" or node.name == "ignore" then return false end
	if minetest.is_protected(pos, self.owner_name or "") or protected_or_sensitive(pos, node, def) then return false end
	local class = terrain_class(node.name, def)
	if class == "wood" then return false end -- Never auto-fell trees or wooden builds.
	if explicit == "hard" then
		local low = node.name:lower()
		return class == "soil" or class == "sand" or class == "leaves"
			or (class == "stone" and not low:find("cobble", 1, true)
				and not low:find("brick", 1, true) and not low:find("block", 1, true))
	end
	if explicit then return class == "soil" or class == "sand" or class == "stone" or class == "leaves" end
	return class == "soil" or class == "sand" or class == "leaves"
end

local function edit_budget_ok(self)
	local now = minetest.get_gametime()
	self._edit_times = self._edit_times or {}
	local keep = {}
	for _, t in ipairs(self._edit_times) do if now - t < 60 then keep[#keep + 1] = t end end
	self._edit_times = keep
	return #keep < 8
end

function A.nav_clear_block(self, pos, explicit)
	local owner = self.owner_name and minetest.get_player_by_name(self.owner_name)
	if not owner or not edit_budget_ok(self) then return false end
	if not A.nav_can_clear(self, pos, explicit) then return false end
	self._clear_episode = self._clear_episode or 0
	if not explicit and self._clear_episode >= 3 then return false end
	local node = minetest.get_node_or_nil(pos)
	local def = node and minetest.registered_nodes[node.name]
	if not node or not def then return false end
	local profile = A.get_profile(self.owner_name)
	local tool_index = A.bag_find_best_tool(profile, node.name)
	local tool = tool_index and A.bag_get_stack(profile, tool_index) or ItemStack("")
	local drops = minetest.get_node_drops(node, tool:get_name(), tool, owner, pos)
	local oldmeta = minetest.get_meta(pos):to_table()
	minetest.remove_node(pos)
	if def.after_dig_node then pcall(def.after_dig_node, pos, node, oldmeta, owner) end
	for _, item in ipairs(drops or {}) do
		local leftover = A.bag_add(profile, ItemStack(item))
		A.drop_bag_leftover(self, leftover)
	end
	minetest.check_for_falling(pos)
	self._clear_episode = self._clear_episode + 1
	self._edit_times[#self._edit_times + 1] = minetest.get_gametime()
	profile.navigation.blocks_cleared = (profile.navigation.blocks_cleared or 0) + 1
	A.mark_dirty()
	A.nav_reset(self, "cleared_obstacle")
	return true
end

local function bridge_place_pos(pos, dir)
	return vector.round({x = pos.x + dir.x * 0.85, y = pos.y - 0.35, z = pos.z + dir.z * 0.85})
end

function A.nav_gap_ahead(pos, dir)
	local place = bridge_place_pos(pos, dir)
	local node = minetest.get_node_or_nil(place)
	if not node or node.name == "ignore" then return false end
	local def = minetest.registered_nodes[node.name]
	return node.name == "air" or (def and def.liquidtype and def.liquidtype ~= "none"), place
end

function A.nav_try_bridge(self, pos, dir, force)
	local owner = self.owner_name and minetest.get_player_by_name(self.owner_name)
	if not owner then return false end
	local profile = A.get_profile(self.owner_name)
	if not profile.preferences.allow_bridge then return false end
	local concept = profile.semantic_memory.concepts.bridge
	local confidence = concept and concept.confidence or 0
	if not force and confidence < 0.22 then return false end
	local gap, place = A.nav_gap_ahead(pos, dir)
	if not gap or minetest.is_protected(place, self.owner_name) then return false end
	self._bridge_cooldown = self._bridge_cooldown or 0
	if minetest.get_gametime() < self._bridge_cooldown then return false end
	self._bridge_episode = self._bridge_episode or 0
	if self._bridge_episode >= 12 then return false end
	local stack = A.bag_take_support(profile, profile.preferences.allow_emergency_wood)
	if not stack or stack:is_empty() then return false end
	local node_name = stack:get_name()
	if not minetest.registered_nodes[node_name] then
		A.bag_add(profile, stack)
		return false
	end
	minetest.set_node(place, {name = node_name})
	self._bridge_episode = self._bridge_episode + 1
	self._bridge_cooldown = minetest.get_gametime() + 0.45
	profile.navigation.bridges_built = (profile.navigation.bridges_built or 0) + 1
	concept.confidence = A.clamp(confidence + 0.01, 0, 1)
	A.mark_dirty()
	return true
end

function A.nav_obstacle_positions(pos, dir)
	local foot = vector.round({x = pos.x + dir.x * 0.70, y = pos.y + 0.20, z = pos.z + dir.z * 0.70})
	local head = vector.round({x = pos.x + dir.x * 0.70, y = pos.y + 1.00, z = pos.z + dir.z * 0.70})
	return foot, head
end

function A.nav_escape(self, pos, dir, stuck_time, mode)
	local owner = self.owner_name and minetest.get_player_by_name(self.owner_name)
	if not owner then return false end -- No world edits while the owner is offline.
	local profile = A.get_profile(self.owner_name)
	profile.navigation.stuck_episodes = (profile.navigation.stuck_episodes or 0) + (stuck_time > 2.0 and 1 or 0)

	-- First bridge a real gap, then try clearing only one local terrain block.
	if stuck_time > 0.8 and A.nav_try_bridge(self, pos, dir, false) then return true end
	if stuck_time < 2.0 or not profile.preferences.allow_soft_clear then return false end
	local foot, head = A.nav_obstacle_positions(pos, dir)
	local clear_mode = stuck_time >= 4.0 and "hard" or false
	if A.nav_clear_block(self, foot, clear_mode) then return true end
	if A.nav_clear_block(self, head, clear_mode) then return true end
	return false
end

function A.nav_choose_exploration_target(self, anchor)
	local profile = profile_for(self)
	if not profile then return nil end
	local radius = A.clamp(profile.navigation.exploration_radius or 8, 6, 28)
	for _ = 1, 18 do
		local angle = math.random() * math.pi * 2
		local distance = radius * (0.55 + math.random() * 0.45)
		local q = {x = anchor.x + math.cos(angle) * distance, y = anchor.y, z = anchor.z + math.sin(angle) * distance}
		local safe = A.nav_find_safe_near(q, 4)
		if safe and obstacle_penalty(profile, safe) < 4 then return safe end
	end
	return nil
end
