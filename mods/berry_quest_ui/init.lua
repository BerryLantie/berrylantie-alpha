local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

berry_quest_ui = {}

local huds = {}
local FORMNAME = "berry_quest_ui:journal"
local SELECTED_META = "berry:selected_quest"
local MAX_DAILY = 10
local completed_at = {}  -- player_name → {quest_id = os.time()}
local refresh_acc = 0

local HUD_LEFT = tonumber(minetest.settings:get("berry_quest_hud_x")) or 30
local HUD_TOP = tonumber(minetest.settings:get("berry_quest_hud_y")) or 105
local BUTTON_W = 58
local BUTTON_H = 58
local PANEL_GAP = 14
local PANEL_X = HUD_LEFT + BUTTON_W + PANEL_GAP
local PANEL_W = 440
local PANEL_H = 96
local BORDER = 2

local C_PANEL = "#21162FC4"
local C_PANEL_INNER = "#39264B70"
local C_BORDER = "#C28CFFE8"
local C_ACCENT = "#9259CFFF"
local C_BUTTON = "#301E42E8"
local C_BTN_BORDER = "#D5AAFFFF"
local C_BADGE = "#D94B84F2"
local C_BADGE_BORDER = "#FFD8EAFF"
local C_HEADER = 0xE9D6FF
local C_TITLE = 0xFFFFFF
local C_PROGRESS = 0xD4C5E0

local function esc(v)
	return minetest.formspec_escape(tostring(v or ""))
end

local function shorten(t, max)
	local s = tostring(t or "")
	if #s <= max then return s end
	return s:sub(1, max - 3) .. "..."
end

local function add_fill(pl, x, y, w, h, color, z)
	return pl:hud_add({
		type = "image",
		position = {x = 0, y = 0},
		alignment = {x = 1, y = 1},
		offset = {x = x, y = y},
		text = string.format("[fill:%dx%d:%s", w, h, color),
		scale = {x = 1, y = 1},
		z_index = z,
	})
end

local function add_text(pl, x, y, t, color, size, z, center)
	return pl:hud_add({
		type = "text",
		position = {x = 0, y = 0},
		alignment = {x = center and 0 or 1, y = 1},
		offset = {x = x, y = y},
		text = t or "",
		number = color or 0xFFFFFF,
		size = {x = size or 1},
		z_index = z,
	})
end

local function remove_hud(pl)
	if not pl or not pl:is_player() then return end
	local name = pl:get_player_name()
	local ids = huds[name]
	if not ids then return end
	for _, id in pairs(ids) do
		if type(id) == "number" then pl:hud_remove(id) end
	end
	huds[name] = nil
end

local function create_hud(pl)
	if not pl or not pl:is_player() then return end
	local name = pl:get_player_name()
	remove_hud(pl)

	local ids = {}

	-- button bg
	ids.btn_bg = add_fill(pl, HUD_LEFT, HUD_TOP, BUTTON_W, BUTTON_H, C_BUTTON, 100)
	-- button borders
	ids.btn_bt = add_fill(pl, HUD_LEFT, HUD_TOP, BUTTON_W, BORDER, C_BTN_BORDER, 101)
	ids.btn_bb = add_fill(pl, HUD_LEFT, HUD_TOP + BUTTON_H - BORDER, BUTTON_W, BORDER, C_BTN_BORDER, 101)
	ids.btn_bl = add_fill(pl, HUD_LEFT, HUD_TOP, BORDER, BUTTON_H, C_BTN_BORDER, 101)
	ids.btn_br = add_fill(pl, HUD_LEFT + BUTTON_W - BORDER, HUD_TOP, BORDER, BUTTON_H, C_BTN_BORDER, 101)
	ids.btn_label = add_text(pl, HUD_LEFT + BUTTON_W / 2, HUD_TOP + 17, "Q", 0xFFFFFF, 1.6, 103, true)

	-- badge
	local bs = 24
	ids.badge_bg = add_fill(pl, HUD_LEFT + BUTTON_W - 13, HUD_TOP - 9, bs, bs, C_BADGE, 104)
	ids.badge_bt = add_fill(pl, HUD_LEFT + BUTTON_W - 13, HUD_TOP - 9, bs, 2, C_BADGE_BORDER, 105)
	ids.badge_bb = add_fill(pl, HUD_LEFT + BUTTON_W - 13, HUD_TOP - 9 + bs - 2, bs, 2, C_BADGE_BORDER, 105)
	ids.badge_bl = add_fill(pl, HUD_LEFT + BUTTON_W - 13, HUD_TOP - 9, 2, bs, C_BADGE_BORDER, 105)
	ids.badge_br = add_fill(pl, HUD_LEFT + BUTTON_W - 13 + bs - 2, HUD_TOP - 9, 2, bs, C_BADGE_BORDER, 105)
	ids.badge_text = add_text(pl, HUD_LEFT + BUTTON_W - 1, HUD_TOP - 5, "0", 0xFFFFFF, 0.9, 106, true)

	-- panel bg
	ids.panel_bg = add_fill(pl, PANEL_X, HUD_TOP, PANEL_W, PANEL_H, C_PANEL, 100)
	ids.panel_inner = add_fill(pl, PANEL_X + 6, HUD_TOP + 6, PANEL_W - 12, PANEL_H - 12, C_PANEL_INNER, 101)
	ids.panel_bt = add_fill(pl, PANEL_X, HUD_TOP, PANEL_W, BORDER, C_BORDER, 102)
	ids.panel_bb = add_fill(pl, PANEL_X, HUD_TOP + PANEL_H - BORDER, PANEL_W, BORDER, C_BORDER, 102)
	ids.panel_bl = add_fill(pl, PANEL_X, HUD_TOP, BORDER, PANEL_H, C_BORDER, 102)
	ids.panel_br = add_fill(pl, PANEL_X + PANEL_W - BORDER, HUD_TOP, BORDER, PANEL_H, C_BORDER, 102)
	ids.panel_accent = add_fill(pl, PANEL_X + 7, HUD_TOP + 12, 5, PANEL_H - 24, C_ACCENT, 103)

	-- text
	local tx = PANEL_X + 23
	ids.header = add_text(pl, tx, HUD_TOP + 10, "", C_HEADER, 1.0, 104, false)
	ids.title = add_text(pl, tx, HUD_TOP + 37, "", C_TITLE, 1.05, 104, false)
	ids.progress = add_text(pl, tx, HUD_TOP + 66, "", C_PROGRESS, 0.9, 104, false)
	ids.notif = add_text(pl, PANEL_X + PANEL_W - 10, HUD_TOP + 10, "", 0x4ADE80, 0.8, 105, true)
	ids.submit = add_text(pl, PANEL_X + PANEL_W - 10, HUD_TOP + 72, "", 0xFFD700, 0.7, 105, true)

	huds[name] = ids
end

local function get_daily(player, include_all)
	local quests = berry_daily.get_daily_quests(player)
	local progress = berry_quest.get_player_progress(player)
	local active = progress.active_quests
	local completed = progress.completed_quests
	local result = {}
	for i = 1, math.min(#quests, MAX_DAILY) do
		local q = quests[i]
		local quest_active = active[q.id]
		local quest_completed = completed[q.id]
		local current = 0
		local target = (q.objectives and q.objectives[1] and q.objectives[1].count) or 1
		local status = "available"

		if quest_completed then
			status = "completed_claimed"
			current = target
		elseif quest_active then
			status = "in_progress"
			for _, obj in pairs(quest_active.objectives) do
				if obj.type == (q.objectives and q.objectives[1] and q.objectives[1].type) then
					current = obj.current
					target = obj.count or target
				end
				if obj.current >= (obj.count or 999) then
					current = obj.count
				end
			end
		end

		if include_all or status ~= "available" then
			table.insert(result, {
				id = q.id,
				title = q.title or ("Quest " .. i),
				current = current,
				target = target,
				status = status,
				social = q.social,
			})
		end
	end
	return result
end

local function get_selected(player, quests)
	local id = player:get_meta():get_string(SELECTED_META)
	for _, q in ipairs(quests) do
		if q.id == id then return q end
	end
	return quests[1]
end

local function set_selected(player, quest)
	player:get_meta():set_string(SELECTED_META, quest and quest.id or "")
	berry_quest_ui.refresh(player)
end

local function count_active(quests)
	local n = 0
	for _, q in ipairs(quests) do
		if q.status ~= "completed_claimed" then n = n + 1 end
	end
	return n
end

local function quest_progress_text(q)
	if q.status == "completed_claimed" then
		return S("Selesai!")
	end
	return q.current .. "/" .. q.target .. " - " .. (q.status == "available" and S("Tersedia") or S("Berjalan"))
end

function berry_quest_ui.refresh(player)
	if not player or not player:is_player() then return end
	local name = player:get_player_name()

	if not huds[name] then
		create_hud(player)
	end

	local ids = huds[name]
	if not ids then return end

	local quests = get_daily(player, true)
	local sel = get_selected(player, quests)
	local n = count_active(quests)

	local header = n == 1 and "1 " .. S("Misi Harian Aktif") or string.format("%d %s", n, S("Misi Harian Aktif"))

	player:hud_change(ids.header, "text", shorten(header, 40))
	player:hud_change(ids.badge_text, "text", n > 0 and tostring(n) or "")

	if sel then
		-- Check if just completed (show notification)
		local just_done = completed_at[name] and completed_at[name][sel.id]
		local elapsed = just_done and (os.time() - just_done) or 99

		if just_done and elapsed < 3 then
			player:hud_change(ids.title, "text", shorten(sel.title, 47))
			player:hud_change(ids.progress, "text", "✅ " .. S("Selesai!") .. "  (" .. (3 - elapsed) .. "s)")
			player:hud_change(ids.notif, "text", S("Selesai!"))
		else
			if just_done and elapsed >= 3 then
				completed_at[name][sel.id] = nil
				if not next(completed_at[name]) then completed_at[name] = nil end
			end
			player:hud_change(ids.title, "text", shorten(sel.title, 47))
			player:hud_change(ids.progress, "text", shorten(quest_progress_text(sel), 58))
			player:hud_change(ids.notif, "text", "")
		end

		-- Check submittable (inventory check)
		local submittable = berry_quest and berry_quest.get_submittable_quests(player) or {}
		local waiting = false
		for _, entry in ipairs(submittable) do
			if entry.quest_id == sel.id then waiting = true; break end
		end
		player:hud_change(ids.submit, "text", waiting and "📦 " .. S("Serahkan!") or "")
	else
		player:hud_change(ids.title, "text", S("Belum ada misi dipilih"))
		player:hud_change(ids.progress, "text", S("Buka jurnal untuk memilih misi"))
		player:hud_change(ids.notif, "text", "")
		player:hud_change(ids.submit, "text", "")
	end
end

function berry_quest_ui.open(player)
	local quests = get_daily(player, true)
	local sel = get_selected(player, quests)
	local n = count_active(quests)
	local total = #quests
	local progress = berry_quest.get_player_progress(player)
	local active = progress.active_quests
	local completed = progress.completed_quests

	local fs = {
		"formspec_version[6]",
		"size[12.2,12.5]",
		"position[0.04,0.10]",
		"anchor[0,0]",
		"no_prepend[]",
		"bgcolor[#130C1DCC;true]",
		"box[0.25,0.25;11.7,11.8;#241631EE]",
		"box[0.25,0.25;0.12,11.8;#9B5DD9FF]",
		"label[0.65,0.55;",
	}

	fs[#fs + 1] = esc(S("Misi Harian"))
	fs[#fs + 1] = "]"
	fs[#fs + 1] = "label[0.65,1.0;"
	fs[#fs + 1] = esc(n .. "/" .. total .. " " .. S("aktif"))
	fs[#fs + 1] = "]"

	local scroll_h = 9.5
	fs[#fs + 1] = "scroll_container[0.5,1.5;9.0," .. scroll_h .. ";vertical;0.1]"

	for i = 1, MAX_DAILY do
		local y = (i - 1) * 0.9
		local q = quests[i]
		if q then
			local marker = (sel and sel.id == q.id) and "▶ " or "  "
			local status_color = ""
			if q.status == "in_progress" then status_color = "#FFD700" -- gold
			elseif q.status == "completed_claimed" then status_color = "#4ADE80" -- green
			else status_color = "#8888CC" -- dim for available
			end
			fs[#fs + 1] = "button[0.15," .. y .. ";5.2,0.8;select_" .. i .. ";"
			fs[#fs + 1] = esc(marker .. q.title .. "  " .. q.current .. "/" .. q.target)
			fs[#fs + 1] = "]"
			if q.status == "in_progress" then
				fs[#fs + 1] = "button[5.5," .. y .. ";1.3,0.8;reject_" .. i .. ";"
				fs[#fs + 1] = esc(S("Tolak"))
				fs[#fs + 1] = "]"
			elseif q.status == "available" then
				fs[#fs + 1] = "button[5.5," .. y .. ";1.3,0.8;accept_" .. i .. ";"
				fs[#fs + 1] = esc(S("Ambil"))
				fs[#fs + 1] = "]"
			else
				fs[#fs + 1] = "button[5.5," .. y .. ";1.3,0.8;done_" .. i .. ";"
				fs[#fs + 1] = esc("✔")
				fs[#fs + 1] = "]"
			end
		else
			fs[#fs + 1] = "button[0.15," .. y .. ";6.8,0.8;empty_" .. i .. ";"
			fs[#fs + 1] = esc("-- " .. S("Kosong") .. " --")
			fs[#fs + 1] = "]"
		end
	end

	fs[#fs + 1] = "scroll_container_end[]"

	fs[#fs + 1] = "button[9.25,1.55;2.5,0.9;accept_all;"
	fs[#fs + 1] = esc(S("Ambil Semua"))
	fs[#fs + 1] = "]"
	fs[#fs + 1] = "button[9.25,2.7;2.5,0.9;smart_focus;"
	fs[#fs + 1] = esc(S("Fokus Cerdas"))
	fs[#fs + 1] = "]"
	fs[#fs + 1] = "button_exit[9.25,11.0;2.5,0.9;close;"
	fs[#fs + 1] = esc(S("Tutup"))
	fs[#fs + 1] = "]"

	minetest.show_formspec(player:get_player_name(), FORMNAME, table.concat(fs))
end

local function reject_and_replace(player, quest_id, quest_title, is_active)
	if is_active then
		local ok, err = berry_quest.reject_quest(player, quest_id)
		if not ok then
			minetest.chat_send_player(player:get_player_name(),
				S("Gagal menolak misi: @1", tostring(err)))
			berry_quest_ui.open(player)
			return
		end
	end

	local replacement = berry_daily.pick_replacement(player, quest_id)
	if replacement then
		berry_quest.start_quest(player, replacement.id)

		local name = player:get_player_name()
		local ids = huds[name]
		if ids then
			player:hud_change(ids.title, "text", shorten(quest_title .. " → " .. replacement.title, 47))
			player:hud_change(ids.progress, "text", "✨ " .. S("Misi baru tersedia!"))
			player:hud_change(ids.notif, "text", "")
		end

		minetest.chat_send_player(player:get_player_name(),
			"❌ " .. S("Misi ditolak: @1", quest_title) .. "  ✨ " ..
			S("Misi baru: @1", replacement.title))

		minetest.after(0.3, function()
			if player and player:is_player() then
				berry_quest_ui.open(player)
			end
		end)
	else
		berry_quest_ui.open(player)
	end
end

function berry_quest_ui.smart_focus(player)
	local quests = get_daily(player)
	local best, best_score = nil, -999999
	for _, q in ipairs(quests) do
		local score = 0
		if q.status == "ready_to_turn_in" then score = score + 10000
		elseif q.status == "ready_to_execute" then score = score + 8000
		elseif q.status == "in_progress" then score = score + 3000
		end
		if q.current > 0 then
			score = score + (q.current / q.target) * 500
		end
		if not best or score > best_score then
			best, best_score = q, score
		end
	end
	if best then
		set_selected(player, best)
		minetest.chat_send_player(player:get_player_name(), S("Fokus: @1", best.title))
		return true
	end
	return false
end

function berry_quest_ui.accept_all(player)
	local quests = get_daily(player, true)
	local count = 0
	for _, q in ipairs(quests) do
		if q.status == "available" then
			local ok, err = berry_quest.start_quest(player, q.id)
			if ok then count = count + 1 end
		end
	end
	berry_quest_ui.smart_focus(player)
	berry_quest_ui.refresh(player)
	return count
end

minetest.register_craftitem("berry_quest_ui:journal", {
	description = S("Berry Daily Journal"),
	inventory_image = "default_book.png",
	stack_max = 1,
	on_use = function(_, user)
		berry_quest_ui.open(user)
		return nil
	end,
	on_secondary_use = function(_, user)
		berry_quest_ui.open(user)
		return nil
	end,
})

minetest.register_on_joinplayer(function(player)
	minetest.after(0.5, function()
		if player and player:is_player() then
			create_hud(player)
			berry_quest_ui.refresh(player)
		end
	end)
end)

minetest.register_on_leaveplayer(function(player)
	huds[player:get_player_name()] = nil
end)

minetest.register_on_player_receive_fields(function(player, formname, fields)
	if formname ~= FORMNAME then return false end
	local quests = get_daily(player, true)
	for i = 1, MAX_DAILY do
		if fields["select_" .. i] and quests[i] then
			set_selected(player, quests[i])
			berry_quest_ui.open(player)
			return true
		end
		if fields["reject_" .. i] and quests[i] then
			local q = quests[i]
			minetest.close_formspec(player:get_player_name(), FORMNAME)
			reject_and_replace(player, q.id, q.title, true)
			return true
		end
		if fields["accept_" .. i] and quests[i] then
			local q = quests[i]
			berry_quest.start_quest(player, q.id)
			minetest.chat_send_player(player:get_player_name(),
				S("Misi diterima: @1", q.title))
			berry_quest_ui.open(player)
			return true
		end
		if fields["done_" .. i] then
			berry_quest_ui.open(player)
			return true
		end
	end
	if fields.accept_all then
		local n = berry_quest_ui.accept_all(player)
		minetest.chat_send_player(player:get_player_name(), S("@1 misi diterima.", n))
		berry_quest_ui.open(player)
		return true
	end
	if fields.smart_focus then
		berry_quest_ui.smart_focus(player)
		berry_quest_ui.open(player)
		return true
	end
	if fields.close then
		minetest.close_formspec(player:get_player_name(), FORMNAME)
		berry_quest_ui.refresh(player)
		return true
	end
	return true
end)

minetest.register_chatcommand("berry_quests", {
	description = S("Buka jurnal misi BerryLantie"),
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if player then berry_quest_ui.open(player) end
		return true
	end,
})

minetest.register_chatcommand("berry_hud_reload", {
	description = S("Muat ulang HUD misi"),
	func = function(name)
		local player = minetest.get_player_by_name(name)
		if not player then return false, S("Player tidak ditemukan.") end
		remove_hud(player)
		create_hud(player)
		berry_quest_ui.refresh(player)
		return true, S("HUD misi berhasil dimuat ulang.")
	end,
})

--- Live refresh & completion notification ---

minetest.register_globalstep(function(dtime)
	refresh_acc = refresh_acc + dtime
	if refresh_acc < 1.0 then return end
	refresh_acc = 0

	for _, player in ipairs(minetest.get_connected_players()) do
		local name = player:get_player_name()
		if not huds[name] then create_hud(player) end

		-- Check for newly completed quests
		local progress = berry_quest and berry_quest.get_player_progress(player)
		if progress then
			for qid, active in pairs(progress.active_quests) do
				local all_done = true
				for _, obj in pairs(active.objectives) do
					if obj.current < (obj.count or 1) then all_done = false; break end
				end
				if all_done then
					if not completed_at[name] then completed_at[name] = {} end
					if not completed_at[name][qid] then
						completed_at[name][qid] = os.time()
					end
				end
			end
		end

		-- Auto-switch after 3s
		if completed_at[name] then
			for qid, ts in pairs(completed_at[name]) do
				if os.time() - ts >= 3 then
					completed_at[name][qid] = nil
					berry_quest_ui.smart_focus(player)
				end
			end
			if not next(completed_at[name]) then completed_at[name] = nil end
		end

		berry_quest_ui.refresh(player)
	end
end)
