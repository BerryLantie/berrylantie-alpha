berry_property = {}

local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

local parcels = {}
local permissions = {}
local parcel_markers = {}

local storage = minetest.get_mod_storage()

do
	local ok = pcall(minetest.encode_png, {width=1, height=1, data={0}})
	if ok then
		local rgba = {0x4C, 0xFF, 0xE7, 0xC9}
		local png = minetest.encode_png({width=1, height=1, data=rgba})
		local path = minetest.get_modpath(MOD_NAME) .. "/textures/berry_parcel_marker.png"
		minetest.safe_file_write(path, png)
	end
end

function berry_property.claim_parcel(pos, name)
    local parcel_id = "parcel_" .. math.floor(pos.x/16) .. "_" .. math.floor(pos.y/16) .. "_" .. math.floor(pos.z/16)

    if parcels[parcel_id] then
        return nil, "already_claimed"
    end

    parcels[parcel_id] = {
        id = parcel_id,
        owner = name,
        pos1 = vector.new(pos.x - 7, pos.y - 7, pos.z - 7),
        pos2 = vector.new(pos.x + 8, pos.y + 8, pos.z + 8),
        flags = {
            public_visit = false,
            public_edit = false
        }
    }

    return parcel_id
end

function berry_property.get_parcel_at(pos)
    for parcel_id, parcel in pairs(parcels) do
        if berry_property.is_in_parcel(pos, parcel) then
            return parcel
        end
    end
    return nil
end

function berry_property.is_in_parcel(pos, parcel)
    return pos.x >= parcel.pos1.x and pos.x <= parcel.pos2.x and
           pos.y >= parcel.pos1.y and pos.y <= parcel.pos2.y and
           pos.z >= parcel.pos1.z and pos.z <= parcel.pos2.z
end

function berry_property.get_permissions(parcel_id, name)
    local parcel = parcels[parcel_id]
    if not parcel then
        return nil
    end

    if parcel.owner == name then
        return {
            move_furniture = true,
            place_blocks = true,
            break_blocks = true,
            remove_anchors = true
        }
    end

    local perms = permissions[parcel_id .. "_" .. name]
    if perms then
        return perms
    end

    return nil
end

function berry_property.set_permissions(parcel_id, name, perms)
    permissions[parcel_id .. "_" .. name] = perms
end

function berry_property.add_trusted_builder(parcel_id, name)
    berry_property.set_permissions(parcel_id, name, {
        move_furniture = true,
        place_blocks = true,
        break_blocks = false,
        remove_anchors = false
    })
end

minetest.register_entity(MOD_NAME .. ":parcel_marker", {
    initial_properties = {
        physical = false,
        collide_with_objects = false,
        pointable = false,
        visual = "cube",
        textures = {"berry_parcel_marker.png"},
        visual_size = {x = 0.25, y = 0.25, z = 0.25},
        static_save = false,
        glow = 3,
        use_texture_alpha = true,
    },
})

function berry_property.show_parcel(player_name, parcel_id)
    local parcel = parcels[parcel_id]
    if not parcel then return false, "Parcel not found" end

    if parcel_markers[player_name] then
        berry_property.clear_parcel_markers(player_name)
    end

    local markers = {}
    local p1, p2 = parcel.pos1, parcel.pos2
    local corners = {
        {x=p1.x, y=p1.y, z=p1.z}, {x=p2.x, y=p1.y, z=p1.z},
        {x=p1.x, y=p2.y, z=p1.z}, {x=p2.x, y=p2.y, z=p1.z},
        {x=p1.x, y=p1.y, z=p2.z}, {x=p2.x, y=p1.y, z=p2.z},
        {x=p1.x, y=p2.y, z=p2.z}, {x=p2.x, y=p2.y, z=p2.z},
    }
    for _, pos in ipairs(corners) do
        local obj = minetest.add_entity(pos, MOD_NAME .. ":parcel_marker")
        if obj then
            obj:set_armor_groups({immortal = 1})
            markers[#markers + 1] = obj
        end
    end
    -- Marker at parcel center (slightly larger)
    local center = vector.divide(vector.add(p1, p2), 2)
    local obj = minetest.add_entity(center, MOD_NAME .. ":parcel_marker")
    if obj then
        obj:set_armor_groups({immortal = 1})
        obj:set_properties({visual_size = {x = 0.4, y = 0.4, z = 0.4}})
        markers[#markers + 1] = obj
    end

    parcel_markers[player_name] = markers
    minetest.chat_send_player(player_name, "Parcel: " .. parcel_id)
    minetest.chat_send_player(player_name, "From: " .. minetest.pos_to_string(p1))
    minetest.chat_send_player(player_name, "To:   " .. minetest.pos_to_string(p2))
    return true
end

function berry_property.clear_parcel_markers(player_name)
    local markers = parcel_markers[player_name]
    if not markers then return end
    for _, obj in ipairs(markers) do
        if obj and obj:is_valid() then obj:remove() end
    end
    parcel_markers[player_name] = nil
end

minetest.register_on_leaveplayer(function(player)
    berry_property.clear_parcel_markers(player:get_player_name())
end)

minetest.register_chatcommand("berry_parcel", {
    description = S("Show/hide parcel boundaries"),
    params = "",
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then return false end
        local pos = player:get_pos()
        local parcel = berry_property.get_parcel_at(pos)
        if not parcel then
            return false, "You are not inside any parcel"
        end
        if parcel.owner ~= name and param ~= "force" then
            return false, "Only the parcel owner can view boundaries"
        end
        if parcel_markers[name] then
            berry_property.clear_parcel_markers(name)
            return true, "Parcel markers hidden"
        end
        return berry_property.show_parcel(name, parcel.id)
    end,
})

minetest.register_on_mods_loaded(function()
    local saved_parcels = storage:get_string("parcels")
    if saved_parcels and saved_parcels ~= "" then
        parcels = minetest.deserialize(saved_parcels) or {}
    end
end)

minetest.register_on_shutdown(function()
    storage:set_string("parcels", minetest.serialize(parcels))
end)

minetest.register_chatcommand("berry_claim", {
    description = S("Claim a parcel at your position"),
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, S("Player not found")
        end

        local pos = player:get_pos()
        local parcel_id, err = berry_property.claim_parcel(pos, name)

        if not parcel_id then
            return false, S("@1", err)
        end

        return true, S("Parcel claimed: @1", parcel_id)
    end
})