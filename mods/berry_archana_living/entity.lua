local A = berry_archana
local ENTITY = "berry_archana_living:hearth_guide"
local LEGACY_ENTITY = "berry_tutor:hearth_guide"
local WIELD = "berry_archana_living:wield_item"

minetest.register_entity(WIELD, {
	initial_properties = {
		visual = "wielditem",
		wield_item = "",
		physical = false,
		collide_with_objects = false,
		pointable = false,
		visual_size = {x = 0.35, y = 0.35, z = 0.35},
	},
	on_activate = function(self, staticdata)
		self.object:set_armor_groups({immortal = 1})
		if staticdata ~= "" then self.object:set_properties({wield_item = staticdata}) end
	end,
})

local function valid(self)
	return self and self.object and self.object:is_valid()
end

function A.update_hands(self)
	if not valid(self) or not self.owner_name then return end
	local profile = A.get_profile(self.owner_name)
	local active_slot = A.clamp(math.floor(profile.active_bag_slot or 1), 1, profile.archana_bag.size or 32)
	local right_item = A.bag_get_stack(profile, active_slot):get_name()

	local function set_hand(key, item_name, bone)
		local ent_key = "_" .. key .. "_ent"
		if self[ent_key] and self[ent_key]:is_valid() then self[ent_key]:remove() end
		self[ent_key] = nil
		if item_name ~= "" then
			local obj = minetest.add_entity(self.object:get_pos(), WIELD, item_name)
			if obj then
				obj:set_attach(self.object, bone, {x = 0, y = -1.5, z = 0.8}, {x = 0, y = 0, z = 0})
				self[ent_key] = obj
			end
		end
	end

	if self._last_right ~= right_item then
		set_hand("right", right_item, "right_hand")
		self._last_right = right_item
	end
end

function A.adapt_equipment(self, target_node_name)
	if not self.owner_name or not target_node_name then return end
	local profile = A.get_profile(self.owner_name)
	local index = A.bag_find_best_tool(profile, target_node_name)
	if index and profile.active_bag_slot ~= index then
		profile.active_bag_slot = index
		profile.active_equip_mode = "auto"
		A.mark_dirty()
		A.update_hands(self)
	end
end

function A.raise_hand(self)
	if A.rotate_bone_preserve_position then
		A.rotate_bone_preserve_position(self, "right_arm", {x = -35, y = 0, z = -30}, 0.08)
		A.rotate_bone_preserve_position(self, "right_forearm", {x = -25, y = 0, z = -10}, 0.08)
	end
	self._interact_pose_until = minetest.get_gametime() + 0.55
end

function A.perform_dig(self, pos, node_name, explicit)
	if not valid(self) or not self.owner_name or not minetest.get_player_by_name(self.owner_name) then return false end
	if not pos or not node_name then return false end
	A.adapt_equipment(self, node_name)
	A.raise_hand(self)
	A.set_animation(self, "idle")
	minetest.after(0.22, function()
		if valid(self) then
			A.nav_clear_block(self, vector.round(pos), explicit == true)
			A.clear_pose(self, true)
		end
	end)
	return true
end

function A.collect_nearby_items(self, explicit)
	if not valid(self) or not self.owner_name then return false end
	local owner = minetest.get_player_by_name(self.owner_name)
	if not owner then return false end
	local profile = A.get_profile(self.owner_name)
	if not explicit and not profile.preferences.auto_collect then return false end
	local collected = 0
	for _, obj in ipairs(minetest.get_objects_inside_radius(self.object:get_pos(), 2.5)) do
		if obj and obj:is_valid() then
			local luaent = obj:get_luaentity()
			if luaent and luaent.name == "__builtin:item" and luaent.itemstring then
				local permitted = explicit or luaent.dropped_by == self.owner_name or luaent._berry_archana_owner == self.owner_name
				if permitted then
					local original = ItemStack(luaent.itemstring)
					local leftover = A.bag_add(profile, original)
					local accepted = original:get_count() - leftover:get_count()
					if accepted > 0 then
						collected = collected + accepted
						if leftover:is_empty() then obj:remove()
						else luaent.itemstring = leftover:to_string(); obj:set_properties({wield_item = leftover:get_name()}) end
					end
				end
			end
		end
	end
	return collected > 0, collected
end

local entity_def = {
	initial_properties = {
		physical = true,
		collide_with_objects = false,
		collisionbox = {-0.22, 0.0, -0.22, 0.22, 1.22, 0.22},
		selectionbox = {-0.30, 0.0, -0.30, 0.30, 1.28, 0.30, rotate = false},
		visual = "mesh",
		mesh = "berry_archana_animated.gltf",
		textures = {"archanaberry.png"},
		visual_size = {x = 1, y = 1, z = 1},
		use_texture_alpha = true,
		static_save = true,
		pointable = true,
		nametag = "Archana Berry",
		nametag_color = "#E7C9FF",
		nametag_bgcolor = "#2A1738AA",
		automatic_rotate = 0,
		automatic_face_movement_dir = false,
		stepheight = 0.55,
		step_up_mode = "floaty",
		backface_culling = false,
		makes_footstep_sound = true,
		hp_max = 20,
	},

	on_activate = function(self, staticdata)
		local saved = minetest.deserialize(staticdata or "", true)
		if type(saved) == "table" then self.owner_name = saved.owner_name end
		self.object:set_armor_groups({immortal = 1})
		self.object:set_acceleration({x = 0, y = -9.81, z = 0})
		self._guid = self.object.get_guid and self.object:get_guid() or tostring(self.object)
		A.instances[self._guid] = self
		self._path_timer = 99
		self._anim_name = nil
		self._hand_timer = 0
		self._clear_episode = 0
		self._bridge_episode = 0
		A.set_animation(self, "idle")
	end,

	on_deactivate = function(self)
		for _, k in ipairs({"_right_ent", "_left_ent"}) do
			if self[k] and self[k]:is_valid() then self[k]:remove() end
		end
		if self._guid then A.instances[self._guid] = nil end
	end,

	get_staticdata = function(self)
		return minetest.serialize({owner_name = self.owner_name})
	end,

	on_step = function(self, dtime, moveresult)
		A.update_movement(self, dtime, moveresult)
		A.update_cortex(self, dtime)
		local now = minetest.get_gametime()
		if self._interact_pose_until and now > self._interact_pose_until then
			self._interact_pose_until = nil
			A.clear_pose(self, true)
		end
		self._hand_timer = (self._hand_timer or 0) + dtime
		if self._hand_timer >= 0.35 then self._hand_timer = 0; A.update_hands(self) end
		-- No periodic auto-dig. World edits only happen for explicit requests or navigation escape.
	end,

	on_rightclick = function(self, player)
		if not player or not player:is_player() then return end
		self.owner_name = player:get_player_name()
		local profile = A.get_profile(self.owner_name)
		profile.interactions = (profile.interactions or 0) + 1
		if berry_quest then
			berry_quest.progress_objective(player, "talk_to_npc", 1, ENTITY)
			berry_quest.progress_objective(player, "talk_to_npc", 1, "hearth_guide")
		end
		self._wave_until = minetest.get_gametime() + 1.4
		A.show_dialogue(player, self)
	end,

	on_punch = function(self, puncher)
		if puncher and puncher:is_player() then minetest.chat_send_player(puncher:get_player_name(), "Archana Berry tidak menerima damage.") end
		return true
	end,
}

minetest.register_entity(ENTITY, entity_def)
if not minetest.registered_entities[LEGACY_ENTITY] then
	minetest.register_entity(":" .. LEGACY_ENTITY, table.copy(entity_def))
end

local function owned_archana(name)
	local nearest, nearest_dist
	local player = minetest.get_player_by_name(name)
	local p = player and player:get_pos()
	for _, self in pairs(A.instances) do
		if valid(self) then
			if self.owner_name == name then return self end
			if p then
				local d = vector.distance(p, self.object:get_pos())
				if not nearest_dist or d < nearest_dist then nearest, nearest_dist = self, d end
			end
		end
	end
	return nearest
end

local function spawn_for(name)
	local player = minetest.get_player_by_name(name)
	if not player then return nil end
	local p = player:get_pos()
	local look = player:get_look_dir()
	local candidate = {x = p.x - look.z * 1.8, y = p.y + 0.1, z = p.z + look.x * 1.8}
	local safe = A.nav_find_safe_near(candidate, 3) or candidate
	return minetest.add_entity(safe, ENTITY, minetest.serialize({owner_name = name}))
end

minetest.register_chatcommand("berry_spawn_tutor", {
	description = "Spawn Archana Berry living companion",
	privs = {server = true},
	func = function(name)
		local obj = spawn_for(name)
		if not obj then return false, "Gagal spawn Archana." end
		A.set_mode(name, "follow", "spawn")
		return true, "Archana Berry muncul."
	end,
})

minetest.register_chatcommand("berry_call_archana", {
	description = "Panggil Archana dan paksa statusnya menjadi follow dengan navigasi ke pemain",
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player tidak ditemukan." end
		local self = owned_archana(name)
		if not self then
			local obj = spawn_for(name)
			if not obj then return false, "Archana tidak ditemukan dan gagal dimunculkan." end
			A.set_mode(name, "follow", "berry_call_archana")
			return true, "Archana muncul dan mulai mengikuti."
		end
		self.owner_name = name
		self._explore_target = nil
		self._wander_target = nil
		self._detour_target = nil
		A.set_mode(name, "follow", "berry_call_archana")
		local distance = vector.distance(player:get_pos(), self.object:get_pos())
		return true, string.format("Archana dipanggil. Mode follow aktif; jarak %.1f node.", distance)
	end,
})

for command, mode in pairs({archana_follow = "follow", archana_wait = "wait", archana_wander = "wander"}) do
	minetest.register_chatcommand(command, {
		description = "Set mode Archana: " .. mode,
		func = function(name)
			A.set_mode(name, mode, command)
			return true, "Mode Archana: " .. mode
		end,
	})
end

minetest.register_chatcommand("berry_archana_pickup", {
	description = "Minta Archana mengambil item jatuh di dekatnya ke tas sendiri",
	func = function(name)
		local self = owned_archana(name)
		if not self then return false, "Archana tidak ditemukan." end
		self.owner_name = name
		local ok, count = A.collect_nearby_items(self, true)
		return ok, ok and ("Archana mengambil " .. count .. " item.") or "Tidak ada item yang dapat diambil."
	end,
})

local function bool_command(command, preference, label)
	minetest.register_chatcommand(command, {
		params = "<on|off>",
		description = "Aktif/nonaktif " .. label,
		func = function(name, param)
			param = (param or ""):lower()
			if param ~= "on" and param ~= "off" then return false, "Gunakan /" .. command .. " on atau off" end
			local p = A.get_profile(name)
			p.preferences[preference] = param == "on"
			A.mark_dirty(); A.save_model(true)
			return true, label .. ": " .. param
		end,
	})
end
bool_command("archana_autodig", "allow_soft_clear", "pembersihan terrain saat navigasi")
bool_command("archana_autocollect", "auto_collect", "auto ambil item milik owner")
bool_command("archana_bridge", "allow_bridge", "pembuatan jembatan")
bool_command("archana_softclear", "allow_soft_clear", "pembersihan terrain saat tersangkut")

minetest.register_chatcommand("archana_kill", {
	description = "Hapus Archana terdekat/milik pemain",
	func = function(name)
		local self = owned_archana(name)
		if not self or not valid(self) then return false, "Archana tidak ditemukan." end
		self.object:remove()
		return true, "Archana dihapus; model BLDL dan tas tetap tersimpan."
	end,
})

minetest.register_chatcommand("archana_model", {
	description = "Status model, navigasi, konsep jembatan, dan tas Archana",
	func = function(name)
		A.save_model(true)
		local p = A.get_profile(name)
		local bridge = p.semantic_memory.concepts.bridge
		return true, string.format(
			"rev=%d nav=%.2f sukses=%d gagal=%d bridge=%.2f bag=%s",
			A.model.revision or 0, p.navigation.skill or 0,
			p.navigation.successes or 0, p.navigation.failures or 0,
			bridge.confidence or 0, A.bag_summary(p))
	end,
})
