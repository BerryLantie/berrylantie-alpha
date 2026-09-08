berry_input = {}

local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

berry_input.HOLD_THRESHOLD = 0.45
berry_input.MOVE_THRESHOLD_PIXELS = 10

local player_hold_state = {}

function berry_input.reset_hold_state(name)
    if player_hold_state[name] then
        player_hold_state[name].holding = false
        player_hold_state[name].hold_start = nil
        player_hold_state[name].hold_pos = nil
    end
end

function berry_input.init_player(name)
    if not player_hold_state[name] then
        player_hold_state[name] = {
            holding = false,
            hold_start = nil,
            hold_pos = nil,
            last_interact = nil
        }
    end
end

function berry_input.start_hold(name, pos)
    berry_input.init_player(name)
    player_hold_state[name].holding = true
    player_hold_state[name].hold_start = minetest.get_gametime()
    player_hold_state[name].hold_pos = pos
end

function berry_input.update_hold(name, pos)
    if not player_hold_state[name] or not player_hold_state[name].holding then
        return false
    end

    player_hold_state[name].hold_pos = pos
    return true
end

function berry_input.check_hold(name, current_pos)
    if not player_hold_state[name] then
        return false, "not_holding"
    end

    if not player_hold_state[name].holding then
        return false, "not_holding"
    end

    local elapsed = minetest.get_gametime() - (player_hold_state[name].hold_start or 0)
    if elapsed < berry_input.HOLD_THRESHOLD then
        return false, "waiting"
    end

    if current_pos and player_hold_state[name].hold_pos then
        local dx = current_pos.x - player_hold_state[name].hold_pos.x
        local dy = current_pos.y - player_hold_state[name].hold_pos.y
        local dist_sq = dx * dx + dy * dy
        if dist_sq > berry_input.MOVE_THRESHOLD_PIXELS * berry_input.MOVE_THRESHOLD_PIXELS then
            return false, "moved"
        end
    end

    return true, "hold_complete"
end

function berry_input.get_hold_time(name)
    if not player_hold_state[name] or not player_hold_state[name].holding then
        return 0
    end
    return minetest.get_gametime() - (player_hold_state[name].hold_start or 0)
end

function berry_input.cancel_hold(name)
    berry_input.reset_hold_state(name)
end

minetest.register_on_joinplayer(function(player)
    berry_input.init_player(player:get_player_name())
end)

minetest.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    player_hold_state[name] = nil
end)