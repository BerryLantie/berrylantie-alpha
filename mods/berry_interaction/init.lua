berry_interaction = {}

local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

local player_rbm_state = {}

function berry_interaction.init_rbm_state(name)
    if not player_rbm_state[name] then
        player_rbm_state[name] = {
            pressed = false,
            press_time = nil,
            press_pos = nil
        }
    end
end

function berry_interaction.rbm_pressed(player, pointed_thing)
    local name = player:get_player_name()
    berry_interaction.init_rbm_state(name)

    player_rbm_state[name].pressed = true
    player_rbm_state[name].press_time = minetest.get_gametime()

    if pointed_thing and pointed_thing.type == "node" then
        local p = pointed_thing.above or pointed_thing.under
        if p then
            player_rbm_state[name].press_pos = p
        end
    end
end

function berry_interaction.rbm_released(player, pointed_thing)
    local name = player:get_player_name()
    if not player_rbm_state[name] then
        return
    end

    local elapsed = minetest.get_gametime() - (player_rbm_state[name].hold_start or 0)

    if elapsed < (berry_input.HOLD_THRESHOLD or 0.45) then
        berry_interaction.handle_rbm_tap(player, pointed_thing)
    else
        berry_interaction.handle_rbm_hold_release(player, pointed_thing)
    end

    berry_input.cancel_hold(name)
end

function berry_interaction.handle_rbm_tap(player, pointed_thing)
    -- Engine already handles RMB tap (place/interact) automatically.
    -- This hook exists for tap-vs-hold disambiguation; no additional action needed.
end

function berry_interaction.handle_rbm_hold_release(player, pointed_thing)
    if not pointed_thing or pointed_thing.type == "nothing" then
        return
    end

    if pointed_thing.type == "node" then
        berry_arrange.start_drag(player, pointed_thing)
    end
end

minetest.register_on_joinplayer(function(player)
    berry_interaction.init_rbm_state(player:get_player_name())
end)

minetest.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    player_rbm_state[name] = nil
    berry_input.cancel_hold(name)
end)

local rbm_pressed_time = {}

local function get_pointed_thing(player)
    local dir = player:get_look_dir()
    local pos = player:get_pos()
    if not pos or not dir then
        return nil
    end
    pos.y = pos.y + 1.5 -- eye level
    local ray = minetest.raycast(pos, vector.add(pos, vector.multiply(dir, 10)), false, false)
    if ray then
        return ray:next()
    end
    return nil
end

minetest.register_globalstep(function(dtime)
    for _, player in ipairs(minetest.get_connected_players()) do
        local name = player:get_player_name()
        local controls = player:get_player_control()

        if controls.place then
            if not rbm_pressed_time[name] then
                rbm_pressed_time[name] = minetest.get_gametime()
            end
        else
            if rbm_pressed_time[name] then
                local elapsed = minetest.get_gametime() - rbm_pressed_time[name]
                if elapsed < (berry_input.HOLD_THRESHOLD or 0.45) then
                    berry_interaction.handle_rbm_tap(player, nil)
                else
                    local pointed = get_pointed_thing(player)
                    berry_interaction.handle_rbm_hold_release(player, pointed or {type="nothing"})
                end
                rbm_pressed_time[name] = nil
            end
        end
    end
end)