berry_profile = {}

local MOD_NAME = minetest.get_current_modname()
local MOD_PATH = minetest.get_modpath(MOD_NAME)

local S = minetest.get_translator(MOD_NAME)

berry_profile.CAMERA_THIRD = "third"
berry_profile.CAMERA_FIRST = "first"

function berry_profile.get_profile_schema_version()
    return 1
end

function berry_profile.create_default_profile(player_name, display_name)
    local profile_id = minetest.sha256(os.time() .. player_name .. math.random(1, 10000))
    local now = minetest.get_gametime()

    return {
        schema_version = 1,
        profile_id = profile_id,
        player_name = player_name,
        display_name = display_name,
        created_at = now,
        updated_at = now,
        hearth_level = 1,
        hearth_xp = 0,
        town_trust = 0,
        town_tokens = 0,
        onboarding_step = "profile",
        tutorial_state = "not_started",
        selected_home_template = nil,
        selected_foundation_style = nil,
        camera_preference = berry_profile.CAMERA_THIRD,
        cursor_preference = "free"
    }
end

function berry_profile.load_profile(player)
    if not player then
        return nil
    end

    local meta = player:get_meta()
    local profile_json = meta:get_string("berry_profile:data")

    if profile_json == "" then
        return nil
    end

    local profile = minetest.deserialize(profile_json)
    if not profile then
        minetest.log("error", "[berry_profile] Failed to deserialize profile for " .. player:get_player_name())
        return nil
    end

    return profile
end

function berry_profile.save_profile(player, profile)
    if not player or not profile then
        return false
    end

    profile.updated_at = minetest.get_gametime()
    local meta = player:get_meta()
    meta:set_string("berry_profile:data", minetest.serialize(profile))

    return true
end

function berry_profile.get_profile(player)
    local profile = berry_profile.load_profile(player)

    if not profile then
        local player_name = player:get_player_name()
        profile = berry_profile.create_default_profile(player_name, player_name)
        berry_profile.save_profile(player, profile)
    end

    return profile
end

function berry_profile.update_profile_field(player, key, value)
    local profile = berry_profile.get_profile(player)
    profile[key] = value
    return berry_profile.save_profile(player, profile)
end

function berry_profile.export_bacc(player, filepath)
    local profile = berry_profile.load_profile(player)
    if not profile then
        return false, "No profile to export"
    end

    local export_data = {
        format = "BACC",
        schema_version = profile.schema_version,
        profile_id = profile.profile_id,
        display_name = profile.display_name,
        hearth_level = profile.hearth_level,
        hearth_xp = profile.hearth_xp,
        cosmetic_preferences = profile.cosmetic_preferences,
        exported_at = minetest.get_gametime(),
        server_id = minetest.get_worldid()
    }

    if profile.camera_preference then
        export_data.camera_preference = profile.camera_preference
    end
    if profile.cursor_preference then
        export_data.cursor_preference = profile.cursor_preference
    end

    local export_json = minetest.write_json(export_data)
    if not export_json then
        return false, "Failed to serialize export data"
    end

    local full_path = minetest.get_worldpath() .. "/bacc_exports/" .. filepath

    local write_result = minetest.safe_file_write(full_path, export_json)
    if not write_result then
        return false, "Failed to write .bacc file"
    end

    return true, full_path
end

minetest.register_on_joinplayer(function(player)
    berry_profile.get_profile(player)
    minetest.after(1.5, function()
        if player and player:is_player() then
            berry_profile.run_onboarding(player)
        end
    end)
end)

local function get_profile_for_name(name)
    local player = minetest.get_player_by_name(name)
    if player then
        return berry_profile.get_profile(player)
    end
    return nil
end

minetest.register_chatcommand("berry_profile", {
    description = S("View or manage your Berry Profile"),
    func = function(name, param)
        local player = minetest.get_player_by_name(name)
        if not player then
            return false, S("Player not found")
        end

        local profile = berry_profile.get_profile(player)

        if param == "" then
            return true, minetest.write_json(profile, {unicode = true})
        elseif param == "export" then
            local safe_name = name:gsub("[^%w_-]", "_")
            local success, result = berry_profile.export_bacc(player, safe_name .. ".bacc")
            if success then
                return true, S("Profile exported to @1", result)
            else
                return false, S("@1", result)
            end
        end

        return false, S("Usage: /berry_profile [export]")
    end
})

dofile(MOD_PATH .. "/camera.lua")
dofile(MOD_PATH .. "/onboarding.lua")