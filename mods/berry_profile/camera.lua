local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

local CAMERA_BIND = {
    name = "berry_profile:camera_toggle",
    description = S("Toggle camera perspective")
}

function berry_profile.set_camera_default(player)
    local profile = berry_profile.get_profile(player)
    local camera_mode = profile.camera_preference or berry_profile.CAMERA_THIRD

    if camera_mode == berry_profile.CAMERA_THIRD then
        if minetest.global_exists("set_camera") then
            set_camera(player, "third")
        end
    else
        if minetest.global_exists("set_camera") then
            set_camera(player, "first")
        end
    end

    return camera_mode
end

function berry_profile.toggle_camera(player)
    local profile = berry_profile.get_profile(player)

    if profile.camera_preference == berry_profile.CAMERA_THIRD then
        profile.camera_preference = berry_profile.CAMERA_FIRST
    else
        profile.camera_preference = berry_profile.CAMERA_THIRD
    end

    berry_profile.save_profile(player, profile)

    berry_profile.set_camera_default(player)

    return profile.camera_preference
end

function berry_profile.bind_camera_key(player)
    local controls = player:get_player_control()

    minetest.register_on_mods_loaded(function()
        if not minetest.global_exists("set_camera") then
            return
        end

        minetest.register_globalstep(function(dtime)
            local player_name = player:get_player_name()
            local pl = minetest.get_player_by_name(player_name)
            if not pl then return end

            if pl:get_player_control().keys["c"] then
                berry_profile.toggle_camera(pl)
            end
        end)
    end)
end

minetest.register_on_joinplayer(function(player)
    berry_profile.set_camera_default(player)
end)

if minetest.global_exists("set_camera") then
    minetest.register_key_spec(CAMERA_BIND, function(player)
        if player then
            berry_profile.toggle_camera(player)
        end
    end)
end