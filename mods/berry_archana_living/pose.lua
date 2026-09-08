local A = berry_archana

local KNOWN_BONES = {
	"head", "neck",
	"left_arm", "right_arm",
	"left_forearm", "right_forearm",
	"left_hand", "right_hand",
	"left_leg", "right_leg",
	"left_foot", "right_foot",
	"body", "root",
}

function A.known_bones() return KNOWN_BONES end

function A.learn_pose(profile, pose_name, bone_name, rot)
	profile.poses = profile.poses or {}
	profile.poses[pose_name] = profile.poses[pose_name] or {}
	profile.poses[pose_name][bone_name] = {x = rot.x, y = rot.y, z = rot.z}
	A.mark_dirty()
	return true
end

function A.forget_pose(profile, pose_name)
	if not profile.poses or not profile.poses[pose_name] then return false end
	profile.poses[pose_name] = nil
	A.mark_dirty()
	return true
end

local function deg_to_rad(v)
	return {x = math.rad(v.x or 0), y = math.rad(v.y or 0), z = math.rad(v.z or 0)}
end

function A.rotate_bone_preserve_position(self, bone, rot, interpolation)
	if not self or not self.object or not self.object:is_valid() then return false end
	if self.object.set_bone_override then
		self.object:set_bone_override(bone, {
			rotation = {
				vec = deg_to_rad(rot),
				interpolation = interpolation or 0.12,
				absolute = false,
			},
		})
		return true
	end
	-- Compatibility fallback for clients older than set_bone_override.
	self.object:set_bone_position(bone, {x = 0, y = 0, z = 0}, rot)
	return true
end

function A.play_pose(self, profile, pose_name)
	if not profile.poses or not profile.poses[pose_name] then return false end
	for bone, rot in pairs(profile.poses[pose_name]) do A.rotate_bone_preserve_position(self, bone, rot, 0.16) end
	return true
end

function A.clear_pose(self, preserve_head)
	if not self or not self.object or not self.object:is_valid() then return end
	for _, bone in ipairs(KNOWN_BONES) do
		if not (preserve_head and bone == "head") then
			if self.object.set_bone_override then self.object:set_bone_override(bone, nil)
			else self.object:set_bone_position(bone, {x = 0, y = 0, z = 0}, {x = 0, y = 0, z = 0}) end
		end
	end
end

function A.apply_pose_from_words(self, profile, words)
	local pose_name = words[1]
	if not pose_name then return false, "nama pose diperlukan" end
	if profile.poses and profile.poses[pose_name] then
		A.play_pose(self, profile, pose_name)
		return true, "pose " .. pose_name .. " dimainkan"
	end
	return false, "pose " .. pose_name .. " belum dipelajari"
end

local function nearest(name)
	local player = minetest.get_player_by_name(name)
	if not player then return nil end
	local form = A.forms and A.forms[name]
	if form and form.object and form.object:is_valid() then return form end
	return A.find_nearest_archana(player, 18)
end

minetest.register_chatcommand("archana_pose", {
	params = "<pose_name> [<bone> <x> <y> <z>]",
	description = "Ajarkan atau mainkan pose Archana",
	func = function(name, param)
		local self = nearest(name)
		if not self then return false, "Tidak ada Archana di dekatmu." end
		local args = {}
		for word in (param or ""):gmatch("%S+") do args[#args + 1] = word end
		if #args < 1 then return false, "Gunakan /archana_pose <nama> [bone x y z]" end
		local profile = A.get_profile(name)
		if #args == 1 then return A.apply_pose_from_words(self, profile, {args[1]}) end
		if #args < 5 then return false, "Gunakan /archana_pose <nama> <bone> <x> <y> <z>" end
		local x, y, z = tonumber(args[3]), tonumber(args[4]), tonumber(args[5])
		if not x or not y or not z then return false, "Rotasi harus angka." end
		A.learn_pose(profile, args[1], args[2], {x = x, y = y, z = z})
		A.save_model(true)
		return true, "pose " .. args[1] .. " bone " .. args[2] .. " dipelajari"
	end,
})

minetest.register_chatcommand("archana_playpose", {
	params = "<pose_name>",
	description = "Mainkan pose Archana",
	func = function(name, param)
		local self = nearest(name)
		if not self then return false, "Tidak ada Archana di dekatmu." end
		return A.apply_pose_from_words(self, A.get_profile(name), {param})
	end,
})

minetest.register_chatcommand("archana_forgetpose", {
	params = "<pose_name>",
	description = "Hapus pose Archana",
	func = function(name, param)
		if not param or param == "" then return false, "Nama pose diperlukan." end
		if A.forget_pose(A.get_profile(name), param) then A.save_model(true); return true, "Pose dihapus." end
		return false, "Pose tidak ditemukan."
	end,
})

minetest.register_chatcommand("archana_clear_pose", {
	description = "Bersihkan seluruh override pose Archana",
	func = function(name)
		local self = nearest(name)
		if not self then return false, "Tidak ada Archana di dekatmu." end
		A.clear_pose(self)
		return true, "Pose Archana kembali ke animasi dasar."
	end,
})
