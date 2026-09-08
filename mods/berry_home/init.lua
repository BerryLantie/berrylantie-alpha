berry_home = {}

local S = minetest.get_translator(minetest.get_current_modname())

local templates = {
	cottage = {
		name = "Berry Cottage",
		description = "A cozy wooden cottage with garden space.",
		wall = "default:wood",
		floor = "default:wood",
		roof = "default:wood",
		door = "doors:door_wood_a",
		furniture = {
			{node = "beds:bed", pos = {x=1, y=0, z=1}},
			{node = "default:chest", pos = {x=-1, y=0, z=1}},
			{node = "default:crafting_table", pos = {x=1, y=0, z=-1}},
			{node = "default:torch", pos = {x=0, y=1, z=0}},
		}
	},
	cabin = {
		name = "Forest Cabin",
		description = "A rustic log cabin surrounded by nature.",
		wall = "default:junglewood",
		floor = "default:wood",
		roof = "default:wood",
		door = "doors:door_wood_a",
		furniture = {
			{node = "beds:bed", pos = {x=1, y=0, z=1}},
			{node = "default:chest", pos = {x=-1, y=0, z=1}},
			{node = "default:crafting_table", pos = {x=1, y=0, z=-1}},
			{node = "default:torch", pos = {x=0, y=1, z=0}},
		}
	}
}

local foundations = {
	ground = "Ground Foundation",
	pillar = "Pillar Foundation",
	raft = "Raft Foundation"
}

function berry_home.get_templates()
	local list = {}
	for id, t in pairs(templates) do
		table.insert(list, {id = id, name = t.name, desc = t.description})
	end
	return list
end

function berry_home.get_foundation_styles()
	local list = {}
	for id, name in pairs(foundations) do
		table.insert(list, {id = id, name = name})
	end
	return list
end

function berry_home.is_valid_template(id)
	return templates[id] ~= nil
end

function berry_home.is_valid_foundation(id)
	return foundations[id] ~= nil
end

function berry_home.place_structure(player, template_id, foundation_id)
	local tpl = templates[template_id]
	if not tpl then
		return false, "Invalid template"
	end

	local pos = player:get_pos()
	if not pos then
		return false, "Cannot determine position"
	end

	local dir = player:get_look_dir()
	local front_dir = vector.normalize({x=dir.x, y=0, z=dir.z})
	if front_dir.x == 0 and front_dir.z == 0 then
		front_dir = {x=0, y=0, z=1}
	end

	local perp = {x = -front_dir.z, y = 0, z = front_dir.x}

	local origin = vector.round(vector.add(pos, {x=0, y=-1, z=0}))

	local function set(p, node_name)
		local abs_p = vector.add(origin, p)
		minetest.set_node(abs_p, {name = node_name})
	end

	local function get(p)
		return vector.add(origin, p)
	end

	-- Flatten area
	local size = 5
	local half = math.floor(size / 2)
	for dx = -half, half do
		for dz = -half, half do
			local ground_p = {x=origin.x + dx, y=origin.y - 1, z=origin.z + dz}
			local ground_node = minetest.get_node_or_nil(ground_p)
			if ground_node then
				minetest.set_node(ground_p, {name = "default:dirt"})
			end
		end
	end

	-- Floor
	for dx = -half, half do
		for dz = -half, half do
			set({x=dx, y=0, z=dz}, tpl.floor)
		end
	end

	-- Walls (leave door at front center)
	for dy = 1, 3 do
		for dx = -half, half do
			-- Back wall
			set({x=dx, y=dy, z=-half}, tpl.wall)
			-- Front wall with door
			if math.abs(dx) > 1 then
				set({x=dx, y=dy, z=half}, tpl.wall)
			end
		end
		for dz = -half + 1, half - 1 do
			-- Left wall
			set({x=-half, y=dy, z=dz}, tpl.wall)
			-- Right wall
			set({x=half, y=dy, z=dz}, tpl.wall)
		end
	end

	-- Roof
	for dx = -half, half do
		for dz = -half, half do
			set({x=dx, y=4, z=dz}, tpl.roof)
		end
	end

	-- Door
	set({x=0, y=1, z=half}, tpl.door)

	-- Place furniture
	for _, item in ipairs(tpl.furniture) do
		local fpos = vector.add(origin, item.pos)
		fpos.z = fpos.z + half - 1
		minetest.set_node(fpos, {name = item.node})
	end

	-- Claim parcel at hearth
	local parcel_id = berry_property.claim_parcel(origin, player:get_player_name())
	if parcel_id then
		berry_property.show_parcel(player:get_player_name(), parcel_id)
	end

	return true, origin
end

function berry_home.set_home_spawn(player, hearth_pos)
	player:set_pos(vector.add(hearth_pos, {x=0, y=2, z=0}))
	player:set_properties({physics = {gravity = 1}})
end
