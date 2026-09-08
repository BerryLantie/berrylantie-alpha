local A = berry_archana
local FORMNAME = "berry_archana_living:dialogue"

local function generative_greeting(profile)
	local phase = profile.phase or 1
	local parts = {}
	if phase == 1 then
		parts[#parts + 1] = "Fase meniru"
	elseif phase == 2 then
		parts[#parts + 1] = "Fase acak"
	elseif phase == 3 then
		parts[#parts + 1] = "Fase frasa"
	else
		parts[#parts + 1] = "Fase generatif"
	end
	parts[#parts + 1] = string.format("| interaksi %d", profile.interactions or 0)
	parts[#parts + 1] = string.format("| kata %d", A.count_keys(profile.lexicon or {}))
	return table.concat(parts, " ")
end

local function format_poses(profile)
	local poses = profile.poses or {}
	local names = {}
	for name, _ in pairs(poses) do
		names[#names + 1] = name
	end
	if #names == 0 then return "belum ada pose" end
	return table.concat(names, ", ")
end

function A.show_dialogue(player, self)
	local name = player:get_player_name()
	local profile = A.get_profile(name)
	local gtext = generative_greeting(profile)
	local plist = format_poses(profile)
	local buttons = {
		"button[0.65,2.8;2.4,0.8;follow;Ikuti Saya]",
		"button[3.2,2.8;2.4,0.8;wait;Tunggu]",
		"button[5.75,2.8;2.4,0.8;wander;Jalan Duluan]",
		"button[0.65,3.8;2.4,0.8;wave;Dadah]",
		"button[3.2,3.8;2.4,0.8;learn_here;Jarak]",
		"button[5.75,3.8;2.4,0.8;model;Status]",
		"button[0.65,4.8;2.4,0.8;start_tutorial;Mulai Tutorial]",
		"button[3.2,4.8;2.4,0.8;open_daily;Misi Harian]",
		"button[5.75,4.8;2.4,0.8;open_inventory;Inventory]",
		"button[0.65,5.8;3.2,0.8;submit_quests;Serahkan Misi]",
		"button[4.0,5.8;3.2,0.8;submit_wood10;10x Kayu Cepat]",
		"button_exit[7.35,5.75;2.2,0.8;close;Tutup]",
	}
	local info = {
		"textarea[0.65,1.0;8.7,1.7;info;;",
		gtext,
		" | pose: ",
		plist,
		"]",
	}
	local fs = "formspec_version[6]size[10,7]bgcolor[#160E20E8;true]box[0.25,0.25;9.5,6.5;#291A38EE]label[0.65,0.55;Archana Berry]"
		.. table.concat(info)
		.. table.concat(buttons)
	A.forms = A.forms or {}
	A.forms[name] = self
	minetest.show_formspec(name, FORMNAME, fs)
end

local function model_status(name)
	local p = A.get_profile(name)
	local phase_names = {"meniru", "acak", "frasa", "generatif"}
	return string.format(
		"rev %d interaksi %d fase %s kata %d file %.1f KiB",
		A.model.revision or 0,
		p.interactions or 0,
		phase_names[p.phase or 1],
		A.count_keys(p.lexicon or {}),
		(A.last_blob_size or 0) / 1024
	)
end

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= FORMNAME then return false end
	local name = player:get_player_name()
	local self = A.forms and A.forms[name]
	local profile = A.get_profile(name)
	if fields.follow then A.set_mode(name, "follow", "dialogue") end
	if fields.wait then A.set_mode(name, "wait", "dialogue") end
	if fields.wander then A.set_mode(name, "wander", "dialogue") end
	if fields.wave then
		if self then self._wave_until = minetest.get_gametime() + 1.8 end
		local l_arm = profile.poses and profile.poses["wave"] and profile.poses["wave"]["left_arm"]
		local r_arm = profile.poses and profile.poses["wave"] and profile.poses["wave"]["right_arm"]
		if not (l_arm or r_arm) then
			A.learn_pose(profile, "wave", "right_arm", {x = 0, y = 0, z = 45})
			A.save_model(true)
		end
		if self and profile.poses["wave"] then A.play_pose(self, profile, "wave") end
	end
	if fields.learn_here and self and self.object and self.object:is_valid() then
		local dist = vector.distance(player:get_pos(), self.object:get_pos())
		if not profile.preferences then profile.preferences = {} end
		profile.preferences.follow_distance = A.clamp(A.ewma(profile.preferences.follow_distance or 2.4, dist, 0.35), 1.6, 4.5)
		A.mark_dirty()
		minetest.chat_send_player(name,
			"Archana: jarak " .. string.format("%.1f", profile.preferences.follow_distance) .. " node.")
	end
	if fields.model then
		A.save_model(true)
		minetest.chat_send_player(name, model_status(name))
	end
	if fields.open_inventory then
		minetest.chat_send_player(name, A.bag_summary(profile))
	end
	if fields.start_tutorial and berry_quest then
		berry_quest.start_quest(player, "tutorial_meet_guide")
		berry_quest.progress_objective(player, "talk_to_npc", 1, "berry_archana_living:hearth_guide")
	end
	if fields.open_daily and berry_quest_ui then berry_quest_ui.open(player) end

	if fields.submit_quests and berry_quest then
		local submittable = berry_quest.get_submittable_quests(player)
		if #submittable == 0 then
			minetest.chat_send_player(name, "Tidak ada misi yang bisa diserahkan saat ini.")
		else
			local count = 0
			for _, entry in ipairs(submittable) do
				local ok, msg = berry_quest.submit_collect_quest(player, entry.quest_id)
				if ok then count = count + 1 end
			end
			minetest.chat_send_player(name, tostring(count) .. " misi diserahkan ke Archana Berry!")
		end
	end

	if fields.submit_wood10 then
		local inv = player:get_inventory()
		if not inv then return true end
		local wood_stack = inv:remove_item("main", "default:wood 10")
		local got = wood_stack:get_count()
		if got >= 10 then
			if berry_quest then
				berry_quest.progress_objective(player, "collect_item", 10, "default:wood")
				berry_quest.progress_objective(player, "collect_item", 10, "any_wood")
			end
			minetest.chat_send_player(name, "10 kayu diserahkan ke Archana Berry!")
		elseif got > 0 then
			-- Put back what was removed
			inv:add_item("main", wood_stack)
			minetest.chat_send_player(name, "Kamu hanya punya " .. tostring(got) .. " kayu. Butuh 10 untuk diserahkan.")
		else
			minetest.chat_send_player(name, "Kamu tidak punya cukup kayu. Butuh 10.")
		end
	end

	return true
end)
