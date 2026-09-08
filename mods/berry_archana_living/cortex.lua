local A = berry_archana

A.cortex = A.cortex or {player_events = {}, bridge_tracks = {}}
local C = A.cortex

local function valid(self)
	return self and self.object and self.object:is_valid()
end

local function event(name, kind, pos, node_name)
	C.player_events[name] = {
		kind = kind,
		pos = A.copy_pos(pos),
		node = node_name,
		time = minetest.get_gametime(),
	}
	local profile = A.get_profile(name)
	local key = kind .. ":" .. (node_name or "unknown")
	profile.semantic_memory.actions[key] = (profile.semantic_memory.actions[key] or 0) + 1
	A.prune_weight_map(profile.semantic_memory.actions, 256)
	profile.semantic_memory.last_focus = {kind = kind, pos = A.copy_pos(pos), node = node_name, time = os.time()}
	A.mark_dirty()
end

local function detect_bridge_learning(name, pos, node_name)
	local below = {x = pos.x, y = pos.y - 1, z = pos.z}
	local below_node = minetest.get_node_or_nil(below)
	if not below_node then return end
	local below_def = minetest.registered_nodes[below_node.name]
	local unsupported = below_node.name == "air" or (below_def and below_def.liquidtype and below_def.liquidtype ~= "none")
	if not unsupported then return end

	local now = minetest.get_gametime()
	local track = C.bridge_tracks[name]
	local adjacent = track and now - track.time <= 4
		and math.abs(pos.y - track.pos.y) <= 1
		and A.flat_distance(pos, track.pos) <= 1.6
	C.bridge_tracks[name] = {pos = A.copy_pos(pos), time = now, count = adjacent and (track.count + 1) or 1}
	local profile = A.get_profile(name)
	local concept = profile.semantic_memory.concepts.bridge
	concept.observations = (concept.observations or 0) + 1
	concept.last_seen = os.time()
	if adjacent then
		concept.confidence = A.clamp((concept.confidence or 0) + 0.24, 0, 1)
		concept.last_material = node_name
		concept.last_direction = {x = pos.x - track.pos.x, y = pos.y - track.pos.y, z = pos.z - track.pos.z}
	else
		concept.confidence = A.clamp((concept.confidence or 0) + 0.04, 0, 1)
	end
	A.mark_dirty()
end

minetest.register_on_dignode(function(pos, oldnode, digger)
	if digger and digger:is_player() then event(digger:get_player_name(), "dig", pos, oldnode.name) end
end)

minetest.register_on_placenode(function(pos, newnode, placer)
	if placer and placer:is_player() then
		local name = placer:get_player_name()
		event(name, "place", pos, newnode.name)
		detect_bridge_learning(name, pos, newnode.name)
	end
end)

local function classify_node(node_name)
	local def = minetest.registered_nodes[node_name]
	if not def then return {name = node_name, kind = "unknown", shape = "unknown"} end
	local g = def.groups or {}
	local kind = (g.tree or 0) > 0 and "tree"
		or ((g.leaves or 0) > 0 and "leaves")
		or ((g.flora or 0) > 0 and "plant")
		or (((g.stone or 0) > 0 or (g.cracky or 0) > 0) and "stone")
		or ((def.liquidtype and def.liquidtype ~= "none") and "liquid")
		or "object"
	local shape = def.drawtype == "plantlike" and "thin"
		or (def.drawtype == "liquid" and "fluid")
		or (def.drawtype == "nodebox" and "formed")
		or "block"
	return {name = node_name, kind = kind, shape = shape}
end

local function semantic_scan(self)
	local pos = self.object:get_pos()
	local yaw = self.object:get_yaw() or 0
	local best
	for _, offset in ipairs({0, -0.32, 0.32, -0.64, 0.64}) do
		local angle = yaw + offset
		local dir = {x = -math.sin(angle), y = 0, z = -math.cos(angle)}
		for distance = 1, 7 do
			local q = vector.round({x = pos.x + dir.x * distance, y = pos.y + 0.9, z = pos.z + dir.z * distance})
			local node = minetest.get_node_or_nil(q)
			if not node or node.name == "ignore" then break end
			if node.name ~= "air" then
				best = {type = "node", pos = q, distance = distance, feature = classify_node(node.name)}
				break
			end
		end
		if best then break end
	end
	self._semantic_focus = best
	if best and self.owner_name then
		local profile = A.get_profile(self.owner_name)
		local k = best.feature.kind .. ":" .. best.feature.name
		profile.semantic_memory.objects[k] = (profile.semantic_memory.objects[k] or 0) + 0.05
		A.prune_weight_map(profile.semantic_memory.objects, 256)
		A.mark_dirty()
	end
	return best
end

local function look_at(self, target, interpolation)
	if not valid(self) or not target then return end
	local pos = self.object:get_pos()
	local delta = vector.subtract(target, pos)
	local flat = math.sqrt(delta.x * delta.x + delta.z * delta.z)
	if flat < 0.01 then return end
	local target_yaw = math.atan2(delta.x, -delta.z)
	local body_yaw = self.object:get_yaw() or 0
	local yaw_diff = (target_yaw - body_yaw + math.pi) % (math.pi * 2) - math.pi
	local pitch = -math.atan2(delta.y - 1.1, flat)
	yaw_diff = A.clamp(yaw_diff, math.rad(-58), math.rad(58))
	pitch = A.clamp(pitch, math.rad(-28), math.rad(32))
	if self.object.set_bone_override then
		self.object:set_bone_override("head", {
			rotation = {
				vec = {x = pitch, y = yaw_diff, z = 0},
				interpolation = interpolation or 0.12,
				absolute = false,
			},
		})
	end
end

function A.update_cortex(self, dtime)
	if not valid(self) then return end
	self._cortex_timer = (self._cortex_timer or 0) + dtime
	if self._cortex_timer < 0.16 then return end
	local dt = self._cortex_timer
	self._cortex_timer = 0

	self._scan_timer = (self._scan_timer or 0) + dt
	if self._scan_timer >= 0.48 then self._scan_timer = 0; semantic_scan(self) end

	local focus
	local owner = self.owner_name and minetest.get_player_by_name(self.owner_name)
	if owner then
		local action = C.player_events[self.owner_name]
		if action and minetest.get_gametime() - action.time < 3.2 then focus = vector.add(action.pos, {x = 0, y = 0.35, z = 0})
		elseif vector.distance(self.object:get_pos(), owner:get_pos()) < 14 then focus = vector.add(owner:get_pos(), {x = 0, y = 1.25, z = 0}) end
	end
	if not focus and self._semantic_focus then focus = self._semantic_focus.pos end
	if focus then look_at(self, focus, 0.12) end
end

local function natural_command(name, message)
	local lower = message:lower()
	if not lower:find("archana", 1, true) and not lower:find("berry", 1, true) then return false end
	if lower:find("ikuti", 1, true) or lower:find("kemari", 1, true) or lower:find("ke sini", 1, true) then
		A.set_mode(name, "follow", "natural_language")
		minetest.chat_send_player(name, "Archana Berry: aku akan benar-benar mencari jalan ke lokasimu.")
		return true
	elseif lower:find("tunggu", 1, true) or lower:find("diam", 1, true) then
		A.set_mode(name, "wait", "natural_language")
		minetest.chat_send_player(name, "Archana Berry: baik, aku menunggu di sini.")
		return true
	elseif lower:find("jalan duluan", 1, true) or lower:find("eksplor", 1, true) then
		A.set_mode(name, "wander", "natural_language")
		minetest.chat_send_player(name, "Archana Berry: aku akan menjelajah frontier yang masih aman.")
		return true
	end
	return false
end

minetest.register_on_chat_message(function(name, message)
	natural_command(name, message)
	return false
end)

minetest.log("action", "[berry_cortex] safe semantic cortex loaded")
