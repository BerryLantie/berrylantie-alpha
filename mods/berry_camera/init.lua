berry_camera = {}

local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

berry_camera.CAMERA_THIRD = "third"
berry_camera.CAMERA_FIRST = "first"
berry_camera.CAMERA_THIRD_FRONT = "third_front"

berry_camera.default_perspective = "third"

local pending_camera_switch = {}

function berry_camera.set_third_person(player)
    if minetest.global_exists("set_camera") then
        set_camera({name = player:get_player_name()}, "third")
    end
end

function berry_camera.set_first_person(player)
    if minetest.global_exists("set_camera") then
        set_camera({name = player:get_player_name()}, "first")
    end
end

function berry_camera.apply_camera_preference(player)
    local profile = berry_profile.get_profile(player)
    local mode = profile.camera_preference or berry_camera.default_perspective

    if mode == berry_camera.CAMERA_THIRD then
        berry_camera.set_third_person(player)
    elseif mode == berry_camera.CAMERA_FIRST then
        berry_camera.set_first_person(player)
    end
end

function berry_camera.toggle_perspective(player)
    local profile = berry_profile.get_profile(player)

    if profile.camera_preference == berry_camera.CAMERA_THIRD then
        profile.camera_preference = berry_camera.CAMERA_FIRST
    else
        profile.camera_preference = berry_camera.CAMERA_THIRD
    end

    berry_profile.save_profile(player, profile)
    berry_camera.apply_camera_preference(player)

    return profile.camera_preference
end

minetest.register_on_joinplayer(function(player)
    minetest.after(0.5, function()
        if player and player:is_player() then
            berry_camera.apply_camera_preference(player)
        end
    end)
end)

minetest.register_on_mods_loaded(function()
    if minetest.global_exists("set_camera") then
        minetest.register_globalstep(function(dtime)
            for _, player in ipairs(minetest.get_connected_players()) do
                local controls = player:get_player_control()
                local name = player:get_player_name()

                if pending_camera_switch[name] then
                    pending_camera_switch[name] = nil
                    berry_camera.toggle_perspective(player)
                end
            end
        end)
    end
end)

minetest.register_chatcommand("berry_camera", {
    description = S("Camera control for BerryLantie"),
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, S("Player not found")
        end

        if param == "toggle" or param == "" then
            local mode = berry_camera.toggle_perspective(player)
            return true, S("Camera set to: @1", mode)
        end

        return false, S("Usage: /berry_camera [toggle]")
    end
})