local A = berry_archana

A.ANIM = {
	idle = {range = {x = 0.0, y = 1.0}, speed = 1.0, loop = true},
	walk = {range = {x = 1.0, y = 2.0}, speed = 1.0, loop = true},
	run = {range = {x = 2.0, y = 3.0}, speed = 1.0, loop = true},
	wave = {range = {x = 3.0, y = 4.0}, speed = 1.0, loop = false},
}

function A.set_animation(self, name)
	if self._anim_name == name then return end
	local anim = A.ANIM[name] or A.ANIM.idle
	self.object:set_animation(anim.range, anim.speed, 0.14, anim.loop)
	self._anim_name = name
end

function A.get_mode(name)
	local value = A.commands[name]
	if type(value) == "table" then return value.mode, value end
	if type(value) == "string" then return value, {mode = value} end
	return "follow", {mode = "follow"}
end

function A.set_mode(name, mode, source)
	local old = A.commands[name]
	local serial = type(old) == "table" and (old.serial or 0) + 1 or 1
	A.commands[name] = {
		mode = mode,
		source = source or "command",
		serial = serial,
		changed_at = minetest.get_gametime(),
	}
	for _, self in pairs(A.instances) do
		if self.owner_name == name and self.object and self.object:is_valid() then
			self._mode_serial = serial
			self._wander_target = nil
			self._explore_target = nil
			self._call_active = source == "berry_call_archana"
			self._call_started = self._call_active and minetest.get_gametime() or nil
			self._clear_episode = 0
			self._bridge_episode = 0
			if mode == "wander" then
				local player = minetest.get_player_by_name(name)
				self._explore_anchor = player and A.copy_pos(player:get_pos()) or A.copy_pos(self.object:get_pos())
			end
			A.nav_reset(self, "mode:" .. mode)
		end
	end
	return A.commands[name]
end

local function nearest_player(pos, limit)
	local best, best_dist
	for _, player in ipairs(minetest.get_connected_players()) do
		local p = player:get_pos()
		if p then
			local d = vector.distance(pos, p)
			if d <= limit and (not best_dist or d < best_dist) then best, best_dist = player, d end
		end
	end
	return best, best_dist
end

local function get_owner(self, pos)
	if self.owner_name then
		local p = minetest.get_player_by_name(self.owner_name)
		if p then return p end
		return nil
	end
	local p = nearest_player(pos, 24)
	if p then self.owner_name = p:get_player_name() end
	return p
end

local function symbol_for_player(velocity)
	local speed = math.sqrt((velocity.x or 0)^2 + (velocity.z or 0)^2)
	if math.abs(velocity.y or 0) > 1.0 then return "jump", speed end
	if speed < 0.12 then return "idle", speed end
	if speed < 3.2 then return "walk", speed end
	return "run", speed
end

local function sample_player(self, player, dtime)
	self._learn_timer = (self._learn_timer or 0) + dtime
	if self._learn_timer < 0.25 then return end
	local dt = self._learn_timer
	self._learn_timer = 0
	local profile = A.get_profile(player:get_player_name())
	local m = profile.movement
	local velocity = player:get_velocity() or {x = 0, y = 0, z = 0}
	local symbol, speed = symbol_for_player(velocity)
	m.samples = (m.samples or 0) + 1
	local alpha = math.min(0.08, 2 / (m.samples + 2))
	if speed > 0.15 then
		local old_mean = m.speed_mean or speed
		m.speed_mean = A.ewma(old_mean, speed, alpha)
		m.speed_variance = A.ewma(m.speed_variance or 0, (speed - old_mean)^2, alpha)
	end
	m.idle_ratio = A.ewma(m.idle_ratio or 0.3, symbol == "idle" and 1 or 0, 0.02)
	m.jump_rate = A.ewma(m.jump_rate or 0.02, symbol == "jump" and 1 or 0, 0.015)
	if self._last_player_velocity then
		local dvx = velocity.x - self._last_player_velocity.x
		local dvz = velocity.z - self._last_player_velocity.z
		local accel = math.sqrt(dvx * dvx + dvz * dvz) / math.max(dt, 0.05)
		m.accel_mean = A.ewma(m.accel_mean or 4.5, A.clamp(accel, 0, 12), 0.025)
	end
	if m.last_symbol ~= symbol then A.observe_transition(profile, m.last_symbol, symbol); m.last_symbol = symbol end
	self._last_player_velocity = {x = velocity.x, y = velocity.y, z = velocity.z}
	A.mark_dirty()
end

local function follow_target(self, player, profile, distance_to_owner)
	local p = player:get_pos()
	if self._call_active and distance_to_owner > 6 then return A.copy_pos(p) end
	local look = player:get_look_dir()
	local len = math.sqrt(look.x * look.x + look.z * look.z)
	if len < 0.001 then len = 1 end
	look = {x = look.x / len, y = 0, z = look.z / len}
	local right = {x = -look.z, y = 0, z = look.x}
	local distance = A.clamp(profile.preferences.follow_distance or 2.4, 1.6, 4.5)
	local side = A.clamp(profile.preferences.side_bias or 0.55, -1.2, 1.2)
	local candidates = {
		{x = p.x - look.x * distance + right.x * side, y = p.y, z = p.z - look.z * distance + right.z * side},
		{x = p.x - look.x * distance - right.x * side, y = p.y, z = p.z - look.z * distance - right.z * side},
		{x = p.x - look.x * (distance + 0.7), y = p.y, z = p.z - look.z * (distance + 0.7)},
	}
	for _, target in ipairs(candidates) do
		local safe = A.nav_find_safe_near(target, 1)
		if safe then return safe end
	end
	return A.copy_pos(p)
end

local function grounded(pos, moveresult)
	if moveresult and moveresult.touching_ground ~= nil then return moveresult.touching_ground end
	return A.is_walkable({x = pos.x, y = pos.y - 0.08, z = pos.z})
end

local function accelerate(self, dir, speed, dtime)
	local vel = self.object:get_velocity() or {x = 0, y = 0, z = 0}
	local profile = self.owner_name and A.get_profile(self.owner_name)
	local accel = profile and A.clamp((profile.movement.accel_mean or 4.5) * 0.75, 3.0, 8.0) or 4.5
	local max_delta = accel * dtime
	local vx = A.move_towards(vel.x, dir.x * speed, max_delta)
	local vz = A.move_towards(vel.z, dir.z * speed, max_delta)
	self.object:set_velocity({x = vx, y = vel.y, z = vz})
	local planar = math.sqrt(vx * vx + vz * vz)
	if planar > 0.08 then A.smooth_yaw(self.object, A.yaw_from_dir({x = vx, z = vz}), dtime, 8) end
	return planar
end

local function stop_smooth(self, dtime)
	local vel = self.object:get_velocity() or {x = 0, y = 0, z = 0}
	local decel = 8 * dtime
	self.object:set_velocity({
		x = A.move_towards(vel.x, 0, decel),
		y = vel.y,
		z = A.move_towards(vel.z, 0, decel),
	})
end

local function obstacle_ahead(pos, dir)
	local foot = {x = pos.x + dir.x * 0.55, y = pos.y + 0.25, z = pos.z + dir.z * 0.55}
	local head = {x = pos.x + dir.x * 0.55, y = pos.y + 1.05, z = pos.z + dir.z * 0.55}
	return A.is_walkable(foot) or A.is_walkable(head)
end

local function try_jump(self, pos, dir, moveresult, dtime)
	self._jump_cooldown = math.max(0, (self._jump_cooldown or 0) - dtime)
	if self._jump_cooldown > 0 or not grounded(pos, moveresult) or not obstacle_ahead(pos, dir) then return false end
	local knee = {x = pos.x + dir.x * 0.55, y = pos.y + 0.35, z = pos.z + dir.z * 0.55}
	local head = {x = knee.x, y = pos.y + 1.25, z = knee.z}
	if A.is_walkable(knee) and not A.is_walkable(head) then
		local vel = self.object:get_velocity() or {x = 0, y = 0, z = 0}
		self.object:set_velocity({x = vel.x, y = 4.8, z = vel.z})
		self._jump_cooldown = 0.85
		return true
	end
	return false
end

local function update_stuck(self, pos, wants_move, moveresult, dtime, dir, mode)
	if self._last_pos then
		local moved = A.flat_distance(self._last_pos, pos)
		if wants_move and moved < 0.025 then self._stuck_timer = (self._stuck_timer or 0) + dtime else self._stuck_timer = 0 end
	end
	self._last_pos = A.copy_pos(pos)
	if not wants_move then return end
	local stuck = self._stuck_timer or 0
	if stuck > 0.35 then try_jump(self, pos, dir, moveresult, dtime) end
	if stuck > 0.9 and (self._stuck_stage or 0) < 1 then
		self._stuck_stage = 1
		self._path = nil
		self._path_index = 2
		self._path_timer = 99
		self._last_target = nil
	end
	if stuck > 1.4 and (self._stuck_stage or 0) < 2 then
		self._stuck_stage = 2
		-- A deterministic side step, not random wandering.
		local side = ((self._guid or ""):byte(2) or 1) % 2 == 0 and 1 or -1
		local right = {x = -dir.z * side, y = 0, z = dir.x * side}
		self._detour_target = {x = pos.x + right.x * 1.6, y = pos.y, z = pos.z + right.z * 1.6}
	end
	if stuck > 2.0 and (self._stuck_stage or 0) < 3 then
		self._stuck_stage = 3
		if A.nav_escape(self, pos, dir, stuck, mode) then self._stuck_timer = 0 end
	end
	if stuck > 4.0 and (self._stuck_stage or 0) < 4 then
		self._stuck_stage = 4
		if A.nav_escape(self, pos, dir, stuck, mode) then self._stuck_timer = 0 end
	end
end

local function ensure_path(self, pos, target, target_dist, urgent, dtime)
	self._path_timer = (self._path_timer or 99) + dtime
	local moved_target = not self._last_target or A.flat_distance(self._last_target, target) > (urgent and 1.2 or 2.0)
	if self._path_timer < (urgent and 0.45 or 0.85) and not moved_target and self._path then return end
	self._path_timer = 0
	self._last_target = A.copy_pos(target)
	self._path = A.nav_plan(self, pos, target, urgent)
	self._path_index = 2
end

local function exploration_target(self, pos, owner)
	if not self._explore_anchor then self._explore_anchor = owner and A.copy_pos(owner:get_pos()) or A.copy_pos(pos) end
	if not self._explore_target or A.flat_distance(pos, self._explore_target) < 0.8 then
		self._explore_target = A.nav_choose_exploration_target(self, self._explore_anchor)
		A.nav_reset(self, "new_frontier")
	end
	return self._explore_target
end

function A.update_movement(self, dtime, moveresult)
	local pos = self.object:get_pos()
	if not pos then return end
	local now = minetest.get_gametime()
	local owner = get_owner(self, pos)
	local mode = self.owner_name and A.get_mode(self.owner_name) or "wander"

	if self._wave_until and now < self._wave_until then
		stop_smooth(self, dtime); A.set_animation(self, "wave"); return
	elseif self._wave_until then
		self._wave_until = nil; self._anim_name = nil
	end

	if owner then sample_player(self, owner, dtime) end
	if mode == "wait" then stop_smooth(self, dtime); A.set_animation(self, "idle"); return end

	local target, state, profile
	if owner then profile = A.get_profile(owner:get_player_name()) end
	if mode == "wander" then
		target = exploration_target(self, pos, owner)
		state = "wander"
	elseif owner then
		local owner_dist = A.flat_distance(pos, owner:get_pos())
		target = follow_target(self, owner, profile, owner_dist)
		state = "follow"
		if self._call_active and owner_dist <= 5.5 then self._call_active = false end
	else
		-- Personal Archana waits rather than altering an unattended world.
		stop_smooth(self, dtime); A.set_animation(self, "idle"); return
	end

	if self._detour_target then
		if A.flat_distance(pos, self._detour_target) < 0.45 then self._detour_target = nil else target = self._detour_target end
	end
	if not target then stop_smooth(self, dtime); A.set_animation(self, "idle"); return end

	local _, target_dist = A.flat_dir(pos, target)
	ensure_path(self, pos, target, target_dist, state == "follow", dtime)
	local waypoint = A.nav_current_waypoint(self, target, pos)
	local dir, dist = A.flat_dir(pos, waypoint)
	local stop_inner = state == "follow" and 0.55 or 0.48
	local stop_outer = state == "follow" and 1.25 or 0.90

	if dist <= stop_inner then
		stop_smooth(self, dtime); A.set_animation(self, "idle")
		self._stuck_timer = 0; self._stuck_stage = 0; self._clear_episode = 0; self._bridge_episode = 0
		return
	end

	-- If a real void/liquid gap is in the next step, use learned bridge behavior and Archana's own bag.
	local gap = A.nav_gap_ahead(pos, dir)
	local bridge_confidence = profile and profile.semantic_memory.concepts.bridge.confidence or 0
	local bridge_force = self._call_active and bridge_confidence >= 0.04
	if gap and owner and A.nav_try_bridge(self, pos, dir, bridge_force) then
		stop_smooth(self, dtime); A.set_animation(self, "idle"); return
	end

	local learned_speed = profile and profile.movement.speed_mean or 2.0
	local owner_vel = owner and owner:get_velocity() or {x = 0, z = 0}
	local owner_speed = math.sqrt((owner_vel.x or 0)^2 + (owner_vel.z or 0)^2)
	local speed = A.clamp(math.max(1.2, learned_speed * 0.90, owner_speed * 0.95), 1.2, 3.6)
	if target_dist > 9 or owner_speed > 3.3 then speed = A.clamp(speed * 1.25, 1.8, 4.2) end
	if dist < stop_outer then
		local t = (dist - stop_inner) / math.max(0.1, stop_outer - stop_inner)
		speed = speed * A.clamp(t, 0.18, 1.0)
	end

	local actual = accelerate(self, dir, speed, dtime)
	A.set_animation(self, actual > 3.0 and "run" or (actual > 0.08 and "walk" or "idle"))
	update_stuck(self, pos, true, moveresult, dtime, dir, state)
end
