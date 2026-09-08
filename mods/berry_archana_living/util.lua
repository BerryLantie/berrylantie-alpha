local A = berry_archana

function A.clamp(v, lo, hi)
	if v < lo then return lo end
	if v > hi then return hi end
	return v
end

function A.lerp(a, b, t)
	return a + (b - a) * t
end

function A.ewma(old, value, alpha)
	if old == nil then return value end
	return old + (value - old) * alpha
end

function A.flat_distance(a, b)
	local dx = b.x - a.x
	local dz = b.z - a.z
	return math.sqrt(dx * dx + dz * dz)
end

function A.flat_dir(a, b)
	local dx = b.x - a.x
	local dz = b.z - a.z
	local d = math.sqrt(dx * dx + dz * dz)
	if d < 0.0001 then return {x = 0, y = 0, z = 0}, 0 end
	return {x = dx / d, y = 0, z = dz / d}, d
end

function A.yaw_from_dir(dir)
	return math.atan2(dir.x, -dir.z)
end

function A.smooth_yaw(object, target, dtime, rate)
	local current = object:get_yaw() or 0
	local diff = (target - current + math.pi) % (2 * math.pi) - math.pi
	local t = 1 - math.exp(-dtime * (rate or 7))
	object:set_yaw(current + diff * t)
end

function A.move_towards(current, target, max_delta)
	local d = target - current
	if math.abs(d) <= max_delta then return target end
	if d > 0 then return current + max_delta end
	return current - max_delta
end

function A.is_walkable(pos)
	local node = minetest.get_node_or_nil(pos)
	if not node then return true end
	local def = minetest.registered_nodes[node.name]
	return def and def.walkable or false
end

function A.is_liquid(pos)
	local node = minetest.get_node_or_nil(pos)
	if not node then return false end
	local def = minetest.registered_nodes[node.name]
	return def and def.liquidtype and def.liquidtype ~= "none" or false
end

function A.round_pos(pos)
	return {
		x = math.floor(pos.x + 0.5),
		y = math.floor(pos.y + 0.5),
		z = math.floor(pos.z + 0.5),
	}
end

function A.copy_pos(pos)
	return {x = pos.x, y = pos.y, z = pos.z}
end

function A.count_keys(t)
	local n = 0
	for _ in pairs(t or {}) do n = n + 1 end
	return n
end
