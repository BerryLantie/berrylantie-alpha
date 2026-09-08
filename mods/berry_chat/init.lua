local MODNAME = minetest.get_current_modname()
local storage = minetest.get_mod_storage()

berry_bubble_chat = rawget(_G, "berry_bubble_chat") or {}
local B = berry_bubble_chat
local A = rawget(_G, "berry_archana")

B.listeners = B.listeners or {}
B.groups = B.groups or {}
B.history = B.history or {}
B.history_dirty = B.history_dirty or {}
B.installed = B.installed or false

local FORMNAME = MODNAME .. ":history"
local LAYER_ENTITY = MODNAME .. ":bubble_layer"

local MAX_STACK = 5
local HISTORY_RADIUS = tonumber(minetest.settings:get("berry_bubble_history_radius")) or 100
local BUBBLE_RADIUS = tonumber(minetest.settings:get("berry_bubble_visible_radius")) or 48
local HISTORY_LIMIT = tonumber(minetest.settings:get("berry_bubble_history_limit")) or 120
local HIDE_BUILTIN_CHAT = minetest.settings:get_bool("berry_bubble_hide_builtin_chat")
if HIDE_BUILTIN_CHAT == nil then HIDE_BUILTIN_CHAT = false end

local FADE_IN = 0.18
local FADE_OUT = 0.48
local STACK_GAP = 0.46
local UPDATE_INTERVAL = 0.05
local OBSERVER_INTERVAL = 0.45

local function clamp(v, lo, hi)
	if v < lo then return lo end
	if v > hi then return hi end
	return v
end

local function valid_object(obj)
	return obj and obj.is_valid and obj:is_valid()
end

local function sanitize(text)
	text = tostring(text or "")
	text = text:gsub("[%z\1-\8\11\12\14-\31\127]", "")
	text = text:gsub("\27%([^)]*%)", "")
	text = text:gsub("^%s+", ""):gsub("%s+$", "")
	if #text > 512 then text = text:sub(1, 512) end
	return text
end

local function wrap_text(text, width, max_lines)
	width = width or 31
	max_lines = max_lines or 4
	local lines, line = {}, ""
	for word in text:gmatch("%S+") do
		if line == "" then
			line = word
		elseif #line + #word + 1 <= width then
			line = line .. " " .. word
		else
			lines[#lines + 1] = line
			line = word
			if #lines >= max_lines then break end
		end
	end
	if #lines < max_lines and line ~= "" then
		lines[#lines + 1] = line
	end
	if #lines == max_lines then
		local joined = table.concat(lines, " ")
		if #joined + 3 < #text then
			lines[#lines] = lines[#lines]:sub(1, math.max(1, width - 3)) .. "..."
		end
	end
	return table.concat(lines, "\n")
end

local function color_with_alpha(rgb, alpha)
	alpha = clamp(math.floor(alpha + 0.5), 0, 255)
	return string.format("#%s%02X", rgb, alpha)
end

local function encode_history(list)
	local raw = minetest.serialize(list or {})
	local ok, compressed = pcall(minetest.compress, raw, "deflate", 6)
	if not ok or not compressed then return raw end
	return "BCH1\n" .. minetest.encode_base64(compressed)
end

local function decode_history(blob)
	if not blob or blob == "" then return {} end
	if blob:sub(1, 5) == "BCH1\n" then
		local packed = minetest.decode_base64(blob:sub(6))
		if packed then
			local ok, raw = pcall(minetest.decompress, packed, "deflate")
			if ok and raw then
				local data = minetest.deserialize(raw, true)
				if type(data) == "table" then return data end
			end
		end
	end
	local data = minetest.deserialize(blob, true)
	return type(data) == "table" and data or {}
end

local function get_history(name)
	if not B.history[name] then
		B.history[name] = decode_history(storage:get_string("history:" .. name))
	end
	return B.history[name]
end

local function trim_history(list)
	while #list > HISTORY_LIMIT do
		table.remove(list, 1)
	end
end

function B.add_private_history(name, speaker, text, kind)
	text = sanitize(text)
	if text == "" then return end
	local list = get_history(name)
	list[#list + 1] = {
		time = os.time(),
		speaker = sanitize(speaker),
		text = text,
		kind = kind or "local",
	}
	trim_history(list)
	B.history_dirty[name] = true
end

local function in_history_square(center, pos, radius)
	return math.abs(pos.x - center.x) <= radius
		and math.abs(pos.z - center.z) <= radius
		and math.abs(pos.y - center.y) <= math.max(32, radius)
end

function B.log_near(pos, speaker, text, kind, radius, private_to)
	if private_to then
		B.add_private_history(private_to, speaker, text, kind)
		return
	end
	radius = radius or HISTORY_RADIUS
	for _, player in ipairs(minetest.get_connected_players()) do
		local p = player:get_pos()
		if p and in_history_square(pos, p, radius) then
			B.add_private_history(player:get_player_name(), speaker, text, kind)
		end
	end
end

local function observers_near(pos, radius, private_to)
	local out = {}
	if private_to then
		if minetest.get_player_by_name(private_to) then
			out[private_to] = true
		end
		return out
	end
	for _, player in ipairs(minetest.get_connected_players()) do
		local p = player:get_pos()
		if p and vector.distance(pos, p) <= radius then
			out[player:get_player_name()] = true
		end
	end
	return out
end

local function bubble_key(parent, explicit)
	if explicit then return explicit end
	if parent:is_player() then
		return "player:" .. parent:get_player_name()
	end
	if parent.get_guid then
		local ok, guid = pcall(parent.get_guid, parent)
		if ok and guid then return "object:" .. tostring(guid) end
	end
	return "object:" .. tostring(parent)
end

minetest.register_entity(LAYER_ENTITY, {
	initial_properties = {
		physical = false,
		collide_with_objects = false,
		pointable = false,
		visual = "sprite",
		textures = {"berry_chat_transparent.png"},
		visual_size = {x = 0.001, y = 0.001},
		collisionbox = {0, 0, 0, 0, 0, 0},
		selectionbox = {0, 0, 0, 0, 0, 0},
		static_save = false,
		shaded = false,
		glow = 0,
		nametag = "",
		nametag_color = "#00000000",
		nametag_bgcolor = "#00000000",
	},
	on_activate = function(self)
		self._berry_chat_layer = true
	end,
})

local function set_layer_observers(obj, observers)
	if valid_object(obj) and obj.set_observers then
		pcall(obj.set_observers, obj, observers)
	end
end

local function remove_layer(obj)
	if valid_object(obj) then
		obj:remove()
	end
end

local function padded_outer_text(text)
	local lines = {}
	for line in (text .. "\n"):gmatch("(.-)\n") do
		lines[#lines + 1] = "  " .. line .. "  "
	end
	return "\n" .. table.concat(lines, "\n") .. "\n"
end

local function create_layer(parent, is_outer, text, y, observers)
	if not valid_object(parent) then return nil end
	local pos = parent:get_pos()
	if not pos then return nil end
	local obj = minetest.add_entity(pos, LAYER_ENTITY)
	if not obj then return nil end

	local attached = false
	local ok = pcall(function()
		obj:set_attach(parent, "", {x = 0, y = y * 10, z = 0}, {x = 0, y = 0, z = 0}, true)
	end)
	if ok then attached = true end

	obj:set_properties({
		nametag = is_outer and padded_outer_text(text) or text,
		nametag_color = is_outer and "#00000000" or "#FFFFFFFF",
		nametag_bgcolor = is_outer and "#9256D9E8" or "#09070DB8",
	})
	set_layer_observers(obj, observers)
	return {
		object = obj,
		attached = attached,
		is_outer = is_outer,
	}
end

local function update_layer_position(layer, parent, y)
	if not layer or not valid_object(layer.object) or not valid_object(parent) then return end
	if layer.attached then
		pcall(layer.object.set_attach, layer.object, parent, "",
			{x = 0, y = y * 10, z = 0},
			{x = 0, y = 0, z = 0}, true)
	else
		local p = parent:get_pos()
		if p then
			layer.object:set_pos({x = p.x, y = p.y + y, z = p.z})
		end
	end
end

local function update_slot_visual(slot)
	if not slot then return end
	local a = clamp(slot.alpha or 0, 0, 1)
	if slot.outer and valid_object(slot.outer.object) then
		slot.outer.object:set_properties({
			nametag = padded_outer_text(slot.text),
			nametag_color = "#00000000",
			nametag_bgcolor = color_with_alpha("9256D9", 232 * a),
		})
	end
	if slot.inner and valid_object(slot.inner.object) then
		local text_rgb = slot.kind == "npc" and "FFE7C9" or "FFFFFF"
		slot.inner.object:set_properties({
			nametag = slot.text,
			nametag_color = color_with_alpha(text_rgb, 255 * a),
			nametag_bgcolor = color_with_alpha("09070D", 184 * a),
		})
	end
end

local function destroy_slot(slot)
	if not slot then return end
	if slot.outer then remove_layer(slot.outer.object) end
	if slot.inner then remove_layer(slot.inner.object) end
end

local function ensure_group(parent, key, opts)
	local group = B.groups[key]
	if not group then
		group = {
			parent = parent,
			slots = {},
			retiring = {},
			next_slot = 1,
			base_y = tonumber(opts.offset_y)
				or (parent:is_player() and 2.40 or 1.72),
			gap = tonumber(opts.stack_gap) or STACK_GAP,
			bubble_radius = tonumber(opts.bubble_radius) or BUBBLE_RADIUS,
			private_to = opts.private_to,
			observer_timer = 0,
		}
		B.groups[key] = group
	else
		group.parent = parent
		group.base_y = tonumber(opts.offset_y) or group.base_y
		group.gap = tonumber(opts.stack_gap) or group.gap
		group.bubble_radius = tonumber(opts.bubble_radius) or group.bubble_radius
		group.private_to = opts.private_to
	end
	return group
end

local function find_slot(group)
	for step = 0, MAX_STACK - 1 do
		local idx = ((group.next_slot - 1 + step) % MAX_STACK) + 1
		if not group.slots[idx] then
			group.next_slot = (idx % MAX_STACK) + 1
			return idx
		end
	end
	local idx = group.next_slot
	group.next_slot = (idx % MAX_STACK) + 1
	return idx
end

local function create_slot(group, slot_idx, text, kind, ttl, observers)
	local y = group.base_y
	local outer = create_layer(group.parent, true, text, y, observers)
	local inner = create_layer(group.parent, false, text, y + 0.003, observers)
	if not outer or not inner then
		if outer then remove_layer(outer.object) end
		if inner then remove_layer(inner.object) end
		return nil
	end
	local slot = {
		slot_idx = slot_idx,
		text = text,
		kind = kind,
		alpha = 0,
		state = "fade_in",
		hold_until = minetest.get_gametime() + ttl,
		current_y = y,
		target_y = y,
		outer = outer,
		inner = inner,
	}
	update_slot_visual(slot)
	return slot
end

local function start_retiring(group, slot)
	if not slot then return end
	slot.state = "fade_out"
	group.retiring[#group.retiring + 1] = slot
end

local function relayout(group)
	local rank = 0
	for i = 1, MAX_STACK do
		local slot = group.slots[i]
		if slot then
			rank = rank + 1
			slot.target_y = group.base_y + (rank - 1) * group.gap
		end
	end
end

local function show_bubble_now(parent, speaker, text, opts)
	if not valid_object(parent) then return false end
	text = sanitize(text)
	if text == "" then return false end
	opts = opts or {}
	local pos = parent:get_pos()
	if not pos then return false end

	local key = bubble_key(parent, opts.key)
	local group = ensure_group(parent, key, opts)
	local slot_idx = find_slot(group)
	local old = group.slots[slot_idx]
	if old then
		group.slots[slot_idx] = nil
		start_retiring(group, old)
	end

	local visible_text = wrap_text(text,
		tonumber(opts.wrap_width) or 31,
		tonumber(opts.max_lines) or 4)
	local ttl = tonumber(opts.ttl)
		or math.min(15.0, math.max(5.5, 5.5 + #text * 0.035))
	local observers = observers_near(pos, group.bubble_radius, group.private_to)
	local slot = create_slot(group, slot_idx, visible_text, opts.kind or "local", ttl, observers)
	if not slot then return false end
	group.slots[slot_idx] = slot
	relayout(group)

	B.log_near(pos, speaker, text, opts.kind or "local",
		tonumber(opts.history_radius) or HISTORY_RADIUS,
		opts.private_to)
	return true
end

function B.say_object(parent, speaker, text, opts)
	opts = opts or {}
	local delay = tonumber(opts.delay) or 0
	if delay > 0 then
		minetest.after(delay, function()
			if valid_object(parent) then
				show_bubble_now(parent, speaker, text, opts)
			end
		end)
		return true
	end
	return show_bubble_now(parent, speaker, text, opts)
end

function B.say_player(player_or_name, text, opts)
	local player = type(player_or_name) == "string"
		and minetest.get_player_by_name(player_or_name)
		or player_or_name
	if not player then return false end
	opts = opts or {}
	opts.kind = opts.kind or "player"
	return B.say_object(player, player:get_player_name(), text, opts)
end

function B.notice(name, text, speaker)
	B.add_private_history(name, speaker or "Sistem", text, "system")
end

function B.register_listener(callback)
	if type(callback) == "function" then
		B.listeners[#B.listeners + 1] = callback
	end
end

local function call_listeners(name, message)
	for _, callback in ipairs(B.listeners) do
		local ok, err = pcall(callback, name, message)
		if not ok then
			minetest.log("warning",
				"[berry_bubble_chat] listener error: " .. tostring(err))
		end
	end
end

function B.submit_player_message(name, message)
	local player = minetest.get_player_by_name(name)
	if not player then return true end
	message = sanitize(message)
	if message == "" then return true end

	if not minetest.check_player_privs(name, {shout = true}) then
		B.notice(name, "Kamu tidak memiliki izin chat (shout).")
		return true
	end

	B.say_player(player, message, {kind = "player"})
	call_listeners(name, message)
	return true
end

local function history_text(name)
	local list = get_history(name)
	local lines = {}
	local first = math.max(1, #list - 79)
	for i = first, #list do
		local e = list[i]
		local stamp = os.date("%H:%M", tonumber(e.time) or os.time())
		lines[#lines + 1] = string.format("[%s] %s: %s",
			stamp, e.speaker or "?", e.text or "")
	end
	if #lines == 0 then
		lines[1] = "Belum ada percakapan lokal yang terdengar."
	end
	return table.concat(lines, "\n")
end

function B.show_history(player)
	if not player or not player:is_player() then return end
	local name = player:get_player_name()
	local fs = table.concat({
		"formspec_version[6]",
		"size[13.0,8.6]",
		"position[0.5,0.5]",
		"anchor[0.5,0.5]",
		"bgcolor[#120B19F2;true]",
		"box[0.25,0.25;12.5,8.1;#24152FEE]",
		"label[0.55,0.48;Percakapan Lokal — riwayat radius ",
		tostring(HISTORY_RADIUS), " node]",
		"textarea[0.55,0.9;11.9,5.9;history;;",
		minetest.formspec_escape(history_text(name)), "]",
		"field[0.55,7.05;9.75,0.8;message;;]",
		"field_close_on_enter[message;false]",
		"button[10.45,6.75;1.95,0.8;send;Kirim]",
		"button[0.55,7.65;2.2,0.65;clear;Bersihkan]",
		"button_exit[10.45,7.65;1.95,0.65;close;Tutup]",
	})
	minetest.show_formspec(name, FORMNAME, fs)
end

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= FORMNAME then return false end
	local name = player:get_player_name()
	if fields.clear then
		B.history[name] = {}
		B.history_dirty[name] = true
		minetest.after(0, function()
			if player and player:is_player() then B.show_history(player) end
		end)
		return true
	end
	if fields.send or fields.key_enter_field == "message" then
		local message = sanitize(fields.message)
		if message ~= "" then B.submit_player_message(name, message) end
		minetest.after(0, function()
			if player and player:is_player() then B.show_history(player) end
		end)
		return true
	end
	return true
end)

minetest.register_chatcommand("chat", {
	description = "Buka riwayat dan input percakapan lokal BerryLantie",
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player tidak ditemukan." end
		B.show_history(player)
		return true, ""
	end,
})

minetest.register_chatcommand("history", {
	description = "Alias untuk /chat",
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player tidak ditemukan." end
		B.show_history(player)
		return true, ""
	end,
})

minetest.register_chatcommand("berry_chat_hud", {
	params = "on|off",
	description = "Tampilkan atau sembunyikan chat HUD bawaan",
	func = function(name, param)
		local player = minetest.get_player_by_name(name)
		if not player then return false, "Player tidak ditemukan." end
		local enabled = param:lower() == "on"
		player:hud_set_flags({chat = enabled})
		B.notice(name, enabled
			and "Chat HUD bawaan dinyalakan."
			or "Chat HUD bawaan disembunyikan.")
		return true, ""
	end,
})

local function save_history(name)
	if not B.history_dirty[name] then return end
	storage:set_string("history:" .. name, encode_history(get_history(name)))
	B.history_dirty[name] = nil
end

local function remove_group(key)
	local group = B.groups[key]
	if not group then return end
	for i = 1, MAX_STACK do
		destroy_slot(group.slots[i])
	end
	for _, slot in ipairs(group.retiring) do
		destroy_slot(slot)
	end
	B.groups[key] = nil
end

minetest.register_on_joinplayer(function(player)
	get_history(player:get_player_name())
	if HIDE_BUILTIN_CHAT then
		player:hud_set_flags({chat = false})
	end
end)

minetest.register_on_leaveplayer(function(player)
	local name = player:get_player_name()
	save_history(name)
	remove_group("player:" .. name)
end)

local accumulator = 0
local flush_timer = 0

minetest.register_globalstep(function(dtime)
	accumulator = accumulator + dtime
	flush_timer = flush_timer + dtime

	if accumulator >= UPDATE_INTERVAL then
		local dt = accumulator
		accumulator = 0
		local now = minetest.get_gametime()

		for key, group in pairs(B.groups) do
			if not valid_object(group.parent) then
				remove_group(key)
			else
				group.observer_timer = group.observer_timer + dt
				local refresh_observers = group.observer_timer >= OBSERVER_INTERVAL
				local observers
				if refresh_observers then
					group.observer_timer = 0
					local pos = group.parent:get_pos()
					observers = pos and observers_near(
						pos, group.bubble_radius, group.private_to) or {}
				end

				for i = 1, MAX_STACK do
					local slot = group.slots[i]
					if slot then
						if slot.state == "fade_in" then
							slot.alpha = clamp(slot.alpha + dt / FADE_IN, 0, 1)
							if slot.alpha >= 1 then slot.state = "hold" end
						elseif slot.state == "hold" and now >= slot.hold_until then
							slot.state = "fade_out"
						elseif slot.state == "fade_out" then
							slot.alpha = clamp(slot.alpha - dt / FADE_OUT, 0, 1)
							if slot.alpha <= 0 then
								destroy_slot(slot)
								group.slots[i] = nil
								relayout(group)
								slot = nil
							end
						end

						if slot then
							local t = 1 - math.exp(-dt * 11)
							slot.current_y = slot.current_y
								+ (slot.target_y - slot.current_y) * t
							update_layer_position(slot.outer, group.parent, slot.current_y)
							update_layer_position(slot.inner, group.parent, slot.current_y + 0.003)
							update_slot_visual(slot)
							if refresh_observers then
								set_layer_observers(slot.outer.object, observers)
								set_layer_observers(slot.inner.object, observers)
							end
						end
					end
				end

				for i = #group.retiring, 1, -1 do
					local slot = group.retiring[i]
					slot.alpha = clamp(slot.alpha - dt / FADE_OUT, 0, 1)
					update_slot_visual(slot)
					if refresh_observers then
						set_layer_observers(slot.outer.object, observers)
						set_layer_observers(slot.inner.object, observers)
					end
					if slot.alpha <= 0 then
						destroy_slot(slot)
						table.remove(group.retiring, i)
					end
				end

				local active = false
				for i = 1, MAX_STACK do
					if group.slots[i] then active = true break end
				end
				if not active and #group.retiring == 0 then
					B.groups[key] = nil
				end
			end
		end
	end

	if flush_timer >= 12 then
		flush_timer = 0
		for name in pairs(B.history_dirty) do
			save_history(name)
		end
	end
end)

minetest.register_on_shutdown(function()
	for name in pairs(B.history_dirty) do
		save_history(name)
	end
end)

function B.install_interceptor()
	if B.installed then return end
	B.installed = true
	minetest.register_on_chat_message(function(name, message)
		return B.submit_player_message(name, message)
	end)
	minetest.log("action",
		"[berry_bubble_chat] local bubble chat interceptor installed")
end

B.install_interceptor()

if A then
	function A.say_archana(self, text, opts)
		if not self or not valid_object(self.object) then return false end
		opts = opts or {}
		opts.kind = opts.kind or "npc"
		opts.offset_y = opts.offset_y or 1.72
		return B.say_object(self.object, "Archana Berry", text, opts)
	end

	function A.say_archana_near(name, text, opts)
		local player = minetest.get_player_by_name(name)
		local self = player and A.find_nearest_archana
			and A.find_nearest_archana(player, 24)
		if self then
			return A.say_archana(self, text, opts)
		end
		B.notice(name, text, "Archana Berry")
		return false
	end

	function A.notice(name, text, speaker)
		B.notice(name, text, speaker)
	end
end
