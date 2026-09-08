berry_arrange = {}

local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

berry_arrange.DRAG_TIMEOUT = 10
berry_arrange.active_sessions = {}

function berry_arrange.init_session(player, pointed_thing)
    local name = player:get_player_name()
    local pos = pointed_thing.under or pointed_thing.above

    if not pos then
        return nil, "no_position"
    end

    local node_name = minetest.get_node(pos).name

    if not berry_arrange.is_movable(node_name) then
        return nil, "not_movable"
    end

    if not berry_arrange.check_permission(player, pos) then
        return nil, "no_permission"
    end

    local session_id = minetest.sha256(name .. os.time() .. math.random(1, 10000))

    berry_arrange.active_sessions[session_id] = {
        player_name = name,
        original_pos = vector.new(pos),
        preview_pos = vector.new(pos),
        node_name = node_name,
        start_time = minetest.get_gametime(),
        last_update = minetest.get_gametime()
    }

    return session_id
end

function berry_arrange.is_movable(node_name)
    local movable_groups = {
        furniture = true,
        decoration = true,
        scaffold = true,
        craftable_scaffolding = true
    }

    for group, _ in pairs(movable_groups) do
        if minetest.get_item_group(node_name, group) > 0 then
            return true
        end
    end

    if node_name:find("berry_structure:scaffolding") then
        return true
    end

    if node_name:find("berry_furniture") then
        return true
    end

    if node_name:find("berry_structure") and node_name:find("scaffold") then
        return true
    end

    return false
end

function berry_arrange.check_permission(player, pos)
    local parcel = berry_property.get_parcel_at(pos)
    if not parcel then
        return true
    end

    local name = player:get_player_name()
    if parcel.owner == name then
        return true
    end

    local perms = berry_property.get_permissions(parcel.id, name)
    if perms and perms.move_furniture then
        return true
    end

    return false
end

function berry_arrange.start_drag(player, pointed_thing)
    local session_id, err = berry_arrange.init_session(player, pointed_thing)

    if not session_id then
        return false, err
    end

    minetest.get_player_by_name(player:get_player_name()):get_meta():set_string(
        "berry_arrange:session", session_id
    )

    return true, session_id
end

function berry_arrange.update_drag(player, new_pos)
    local name = player:get_player_name()
    local meta = player:get_meta()
    local session_id = meta:get_string("berry_arrange:session")

    if not session_id or not berry_arrange.active_sessions[session_id] then
        return false, "no_session"
    end

    if berry_arrange.active_sessions[session_id].player_name ~= name then
        return false, "wrong_player"
    end

    berry_arrange.active_sessions[session_id].preview_pos = vector.new(new_pos)
    berry_arrange.active_sessions[session_id].last_update = minetest.get_gametime()

    return true
end

function berry_arrange.commit_drag(player)
    local name = player:get_player_name()
    local meta = player:get_meta()
    local session_id = meta:get_string("berry_arrange:session")

    if not session_id or not berry_arrange.active_sessions[session_id] then
        return false, "no_session"
    end

    local session = berry_arrange.active_sessions[session_id]

    if not berry_arrange.validate_placement(session.node_name, session.preview_pos) then
        return false, "invalid_placement"
    end

    local old_pos = session.original_pos
    local new_pos = session.preview_pos

    if old_pos.x ~= new_pos.x or old_pos.y ~= new_pos.y or old_pos.z ~= new_pos.z then
        minetest.set_node(new_pos, {name = session.node_name})
        minetest.remove_node(old_pos)

        local player_obj = minetest.get_player_by_name(name)
        if player_obj then
            local furniture_type = "furniture"
            if session.node_name:find("crate") then
                furniture_type = "crate"
            elseif session.node_name:find("chair") then
                furniture_type = "chair"
            elseif session.node_name:find("table") then
                furniture_type = "table"
            elseif session.node_name:find("bed") then
                furniture_type = "bed"
            end
            if berry_daily and berry_daily.fire_objective then
                berry_daily.fire_objective(player_obj, "move_object", 1, furniture_type)
            end
            if berry_quest and berry_quest.progress_objective then
                berry_quest.progress_objective(player_obj, "move_object", 1, furniture_type)
            end
        end
    end

    berry_arrange.active_sessions[session_id] = nil
    meta:set_string("berry_arrange:session", "")

    return true
end

function berry_arrange.cancel_drag(player)
    local name = player:get_player_name()
    local meta = player:get_meta()
    local session_id = meta:get_string("berry_arrange:session")

    if session_id and berry_arrange.active_sessions[session_id] then
        berry_arrange.active_sessions[session_id] = nil
    end

    meta:set_string("berry_arrange:session", "")
end

function berry_arrange.validate_placement(node_name, pos)
    local node = minetest.get_node_or_nil(pos)
    if not node then
        return false
    end

    if node.name ~= "air" then
        return false
    end

    return true
end

minetest.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    local meta = player:get_meta()
    local session_id = meta:get_string("berry_arrange:session")

    if session_id and berry_arrange.active_sessions[session_id] then
        local session = berry_arrange.active_sessions[session_id]
        session.original_pos = nil
        session.preview_pos = nil
        berry_arrange.active_sessions[session_id] = nil
    end
end)

minetest.register_globalstep(function(dtime)
    local now = minetest.get_gametime()

    for session_id, session in pairs(berry_arrange.active_sessions) do
        if now - session.last_update > berry_arrange.DRAG_TIMEOUT then
            berry_arrange.active_sessions[session_id] = nil

            local player = minetest.get_player_by_name(session.player_name)
            if player then
                player:get_meta():set_string("berry_arrange:session", "")
            end
        end
    end
end)