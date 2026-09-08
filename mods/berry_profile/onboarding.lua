local S = minetest.get_translator(minetest.get_current_modname())

local onboarding_data = {}

local STEPS = {
	profile = {
		label = "Welcome",
		on_enter = function(player, profile)
			minetest.chat_send_player(player:get_player_name(),
				"Welcome to BerryLantie! Type /berry_template to choose your starter home.")
		end
	},
	choose_template = {
		label = "Choose Home",
		on_enter = function(player, profile)
			local templates = berry_home.get_templates()
			local lines = {"Available home templates:"}
			for _, t in ipairs(templates) do
				table.insert(lines, "  /berry_template " .. t.id .. " - " .. t.name)
			end
			minetest.chat_send_player(player:get_player_name(), table.concat(lines, "\n"))
		end
	},
	choose_foundation = {
		label = "Choose Foundation",
		on_enter = function(player, profile)
			local styles = berry_home.get_foundation_styles()
			local lines = {"Choose a foundation style:"}
			for _, s in ipairs(styles) do
				table.insert(lines, "  /berry_foundation " .. s.id .. " - " .. s.name)
			end
			minetest.chat_send_player(player:get_player_name(), table.concat(lines, "\n"))
		end
	},
	place_hearth = {
		label = "Place Hearth",
		on_enter = function(player, profile)
			minetest.chat_send_player(player:get_player_name(),
				"Type /berry_place_hearth to build your home at your current position.")
		end
	},
	tutorial = {
		label = "Tutorial",
		on_enter = function(player, profile)
			local name = player:get_player_name()
			local spawned = player:get_meta():get_string("berry:tutor_spawned")
			if spawned ~= "true" then
				local pos = player:get_pos()
				if pos then
					local spawn_pos = vector.add(pos, {x = 3, y = 0.5, z = 3})
					local obj = minetest.add_entity(spawn_pos, "berry_archana_living:hearth_guide")
					if obj then
						player:get_meta():set_string("berry:tutor_spawned", "true")
						minetest.chat_send_player(name,
							"The Hearth Guide has arrived nearby! Right-click them to begin.")
					else
						minetest.chat_send_player(name,
							"Your home is ready! Find the Hearth Guide NPC to start your tutorial.")
					end
				end
			end
			berry_quest.start_quest(player, "tutorial_meet_guide")
		end
	},
	complete = {
		label = "Complete",
		on_enter = function(player, profile) end
	}
}

function berry_profile.get_onboarding_step(player)
	local profile = berry_profile.get_profile(player)
	return profile.onboarding_step or "profile"
end

function berry_profile.advance_onboarding(player, next_step)
	next_step = next_step or "tutorial"
	local profile = berry_profile.get_profile(player)
	profile.onboarding_step = next_step
	berry_profile.save_profile(player, profile)

	local step_info = STEPS[next_step]
	if step_info and step_info.on_enter then
		step_info.on_enter(player, profile)
	end
end

minetest.register_chatcommand("berry_template", {
	description = S("Choose your starter home template"),
	func = function(name, param)
		if param == "" then
			local templates = berry_home.get_templates()
			local lines = {"Available templates:"}
			for _, t in ipairs(templates) do
				table.insert(lines, "  /berry_template " .. t.id .. " - " .. t.name)
			end
			return true, table.concat(lines, "\n")
		end

		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player not found" end

		if not berry_home.is_valid_template(param) then
			return false, "Invalid template. Use /berry_template to see options."
		end

		berry_profile.update_profile_field(player, "selected_home_template", param)
		berry_profile.update_profile_field(player, "onboarding_step", "choose_foundation")

		local step_info = STEPS.choose_foundation
		if step_info then
			local profile = berry_profile.get_profile(player)
			step_info.on_enter(player, profile)
		end

		return true, "Template '" .. param .. "' selected."
	end
})

minetest.register_chatcommand("berry_foundation", {
	description = S("Choose your foundation style"),
	func = function(name, param)
		if param == "" then
			local styles = berry_home.get_foundation_styles()
			local lines = {"Available foundation styles:"}
			for _, s in ipairs(styles) do
				table.insert(lines, "  /berry_foundation " .. s.id .. " - " .. s.name)
			end
			return true, table.concat(lines, "\n")
		end

		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player not found" end

		if not berry_home.is_valid_foundation(param) then
			return false, "Invalid foundation. Use /berry_foundation to see options."
		end

		berry_profile.update_profile_field(player, "selected_foundation_style", param)
		berry_profile.update_profile_field(player, "onboarding_step", "place_hearth")

		local step_info = STEPS.place_hearth
		if step_info then
			local profile = berry_profile.get_profile(player)
			step_info.on_enter(player, profile)
		end

		return true, "Foundation '" .. param .. "' selected."
	end
})

minetest.register_chatcommand("berry_place_hearth", {
	description = S("Build your starter Hearth at your position"),
	func = function(name, param)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player not found" end

		local profile = berry_profile.get_profile(player)

		if profile.onboarding_step ~= "place_hearth" then
			return false, "You are not ready to place your hearth yet. Follow the onboarding steps first."
		end

		if profile.selected_home_template == "hearth_granted" then
			return false, "You already have a Hearth."
		end

		local template = profile.selected_home_template or "cottage"
		local foundation = profile.selected_foundation_style or "ground"

		local success, result = berry_home.place_structure(player, template, foundation)
		if not success then
			return false, "Failed to place hearth: " .. tostring(result)
		end

		berry_profile.update_profile_field(player, "selected_home_template", "hearth_granted")
		berry_profile.update_profile_field(player, "onboarding_step", "tutorial")

		berry_home.set_home_spawn(player, result)

		local step_info = STEPS.tutorial
		if step_info then
			step_info.on_enter(player, profile)
		end

		return true, "Your Hearth has been built! Welcome home."
	end
})

function berry_profile.run_onboarding(player)
	local profile = berry_profile.get_profile(player)
	local step = profile.onboarding_step or "profile"

	if step == "complete" then
		return
	end

	if step == "profile" then
		profile.onboarding_step = "choose_template"
		berry_profile.save_profile(player, profile)
		step = "choose_template"
	end

	local step_info = STEPS[step]
	if step_info and step_info.on_enter then
		step_info.on_enter(player, profile)
	end
end
