berry_daily = {}

local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

local function get_todays_key()
	local _, h = os.date("*t").hour, os.date("*t").hour
	if h < 6 then
		return os.date("%Y-%m-%d", os.time() - 86400)
	end
	return os.date("%Y-%m-%d")
end

local daily_pool = {
	---- LOGGING / MINING ----
	{
		objective = {type = "collect_item", target = "default:wood", count = 12},
		title = S("Kumpulkan 12 Kayu"),
		weight = 10
	},
	{
		objective = {type = "collect_item", target = "any_wood", count = 20},
		title = S("Kumpulkan 20 Kayu Apapun"),
		weight = 8
	},
	{
		objective = {type = "collect_item", target = "default:stone", count = 15},
		title = S("Kumpulkan 15 Batu"),
		weight = 10
	},
	{
		objective = {type = "collect_item", target = "default:coal_lump", count = 8},
		title = S("Kumpulkan 8 Batubara"),
		weight = 8
	},
	{
		objective = {type = "collect_item", target = "default:iron_lump", count = 6},
		title = S("Kumpulkan 6 Bijih Besi"),
		weight = 6
	},
	{
		objective = {type = "collect_item", target = "default:copper_lump", count = 8},
		title = S("Kumpulkan 8 Bijih Tembaga"),
		weight = 6
	},
	{
		objective = {type = "collect_item", target = "default:tin_lump", count = 8},
		title = S("Kumpulkan 8 Bijih Timah"),
		weight = 5
	},
	{
		objective = {type = "collect_item", target = "default:gold_lump", count = 3},
		title = S("Kumpulkan 3 Emas"),
		weight = 3
	},
	{
		objective = {type = "collect_item", target = "default:diamond", count = 1},
		title = S("Temukan 1 Berlian!"),
		weight = 2
	},
	{
		objective = {type = "collect_item", target = "default:mese_crystal", count = 3},
		title = S("Kumpulkan 3 Kristal Mese"),
		weight = 3
	},

	---- TERRAIN / BLOCKS ----
	{
		objective = {type = "collect_item", target = "default:sand", count = 20},
		title = S("Kumpulkan 20 Pasir"),
		weight = 8
	},
	{
		objective = {type = "collect_item", target = "default:gravel", count = 15},
		title = S("Kumpulkan 15 Kerikil"),
		weight = 8
	},
	{
		objective = {type = "collect_item", target = "default:clay", count = 12},
		title = S("Kumpulkan 12 Tanah Liat"),
		weight = 7
	},
	{
		objective = {type = "collect_item", target = "default:snowblock", count = 10},
		title = S("Kumpulkan 10 Salju"),
		weight = 5
	},
	{
		objective = {type = "collect_item", target = "default:ice", count = 6},
		title = S("Kumpulkan 6 Es"),
		weight = 5
	},
	{
		objective = {type = "collect_item", target = "default:cactus", count = 5},
		title = S("Kumpulkan 5 Kaktus"),
		weight = 5
	},

	---- CRAFTING ----
	{
		objective = {type = "craft_item", target = "berry_structure:scaffolding_wood", count = 6},
		title = S("Craft 6 Scaffolding Kayu"),
		weight = 8
	},
	{
		objective = {type = "craft_item", target = "berry_structure:scaffolding_bamboo", count = 4},
		title = S("Craft 4 Scaffolding Bambu"),
		weight = 7
	},
	{
		objective = {type = "craft_item", target = "default:torch", count = 16},
		title = S("Craft 16 Obor"),
		weight = 9
	},
	{
		objective = {type = "craft_item", target = "default:glass", count = 8},
		title = S("Craft 8 Kaca"),
		weight = 7
	},
	{
		objective = {type = "craft_item", target = "default:chest", count = 2},
		title = S("Craft 2 Peti"),
		weight = 6
	},
	{
		objective = {type = "craft_item", target = "default:furnace", count = 1},
		title = S("Craft 1 Tungku"),
		weight = 7
	},
	{
		objective = {type = "craft_item", target = "default:clay_brick", count = 12},
		title = S("Craft 12 Bata Tanah Liat"),
		weight = 7
	},
	{
		objective = {type = "craft_item", target = "default:steel_ingot", count = 4},
		title = S("Craft 4 Besi Batangan"),
		weight = 6
	},
	{
		objective = {type = "craft_item", target = "default:ladder", count = 8},
		title = S("Craft 8 Tangga"),
		weight = 6
	},
	{
		objective = {type = "craft_item", target = "default:paper", count = 6},
		title = S("Craft 6 Kertas"),
		weight = 6
	},
	{
		objective = {type = "craft_item", target = "stairs:stair", count = 8},
		title = S("Craft 8 Tangga (Stair)"),
		weight = 7
	},
	{
		objective = {type = "craft_item", target = "stairs:slab", count = 12},
		title = S("Craft 12 Lempengan (Slab)"),
		weight = 7
	},
	{
		objective = {type = "craft_item", target = "block", count = 6},
		title = S("Craft 6 Blok Hiasan"),
		weight = 7
	},

	---- FARMING / PLANTS ----
	{
		objective = {type = "collect_item", target = "default:apple", count = 8},
		title = S("Kumpulkan 8 Apel"),
		weight = 7
	},
	{
		objective = {type = "collect_item", target = "default:bush_stem", count = 10},
		title = S("Kumpulkan 10 Semak"),
		weight = 7
	},
	{
		objective = {type = "use_item", target = "farming:soil", count = 4},
		title = S("Siram 4 Tanah Kosong"),
		weight = 7
	},
	{
		objective = {type = "use_item", target = "crop", count = 6},
		title = S("Siram 6 Tanaman"),
		weight = 7
	},
	{
		objective = {type = "collect_item", target = "water_source", count = 4},
		title = S("Isi Penyiram 4x dari Sungai"),
		weight = 6
	},
	{
		objective = {type = "collect_item", target = "default:blueberry", count = 6},
		title = S("Kumpulkan 6 Blueberry"),
		weight = 6
	},

	---- PLACING / BUILDING ----
	{
		objective = {type = "place_node", group = "scaffold", count = 8},
		title = S("Pasang 8 Block di Parcel"),
		weight = 8
	},
	{
		objective = {type = "place_node", target = "default:torch", count = 8},
		title = S("Pasang 8 Obor"),
		weight = 7
	},
	{
		objective = {type = "place_node", target = "sapling", count = 5},
		title = S("Tanam 5 Bibit Pohon"),
		weight = 7
	},
	{
		objective = {type = "place_node", target = "flower", count = 6},
		title = S("Tanam 6 Bunga"),
		weight = 6
	},

	---- STRUCTURE / REPAIR ----
	{
		objective = {type = "repair_object", target = "bridge_segment", count = 4},
		title = S("Repair 4 Segmen Jembatan"),
		weight = 5
	},
	{
		objective = {type = "move_object", target = "furniture", count = 4},
		title = S("Pindahkan 4 Furniture"),
		weight = 6
	},

	---- EXPLORATION ----
	{
		objective = {type = "collect_item", target = "default:obsidian", count = 3},
		title = S("Kumpulkan 3 Obsidian"),
		weight = 4
	},
	{
		objective = {type = "visit_position", target = "landmark"},
		title = S("Kunjungi Tempat Markah"),
		weight = 8
	},

	---- CREATURE / MOBS ----
	{
		objective = {type = "interact_with_object", target = "bee", count = 1},
		title = S("Nekat Pukul 1 Lebah"),
		weight = 4
	},
	{
		objective = {type = "interact_with_object", target = "bee", count = 3},
		title = S("Kalahkan 3 Lebah"),
		weight = 5
	},
	{
		objective = {type = "collect_item", target = "catchable", count = 3},
		title = S("Tangkap 3 Kupu-Kupu"),
		weight = 5
	},
	{
		objective = {type = "collect_item", target = "catchable_net", count = 3},
		title = S("Tangkap 3 Serangga dengan Jaring"),
		weight = 4
	},
	{
		objective = {type = "collect_item", target = "x_farming:honeycomb", count = 5},
		title = S("Kumpulkan 5 Honeycomb"),
		weight = 6
	},
	{
		objective = {type = "interact_with_object", target = "slime", count = 2},
		title = S("Lawan 2 Slime"),
		weight = 4
	},
	{
		objective = {type = "collect_item", target = "ethereal:slime_mold", count = 5},
		title = S("Kumpulkan 5 Slime Mold"),
		weight = 5
	},

	---- FURNITURE ----
	{
		objective = {type = "move_object", target = "bed", count = 1},
		title = S("Pindahkan 1 Tempat Tidur"),
		weight = 5
	},

	---- FURNITURE PLACEMENT ----
	{
		objective = {type = "place_furniture", count = 4},
		title = S("Tempatkan 4 Furniture Baru"),
		weight = 7
	},
	{
		objective = {type = "place_furniture", target = "furnace", count = 1},
		title = S("Tempatkan 1 Tungku"),
		weight = 5
	},
	{
		objective = {type = "place_furniture", target = "chest", count = 2},
		title = S("Tempatkan 2 Peti"),
		weight = 6
	},
	{
		objective = {type = "place_furniture", target = "ladder", count = 4},
		title = S("Tempatkan 4 Tangga"),
		weight = 5
	},
	{
		objective = {type = "place_furniture", target = "fence", count = 8},
		title = S("Tempatkan 8 Pagar"),
		weight = 6
	},
	{
		objective = {type = "place_furniture", target = "bookshelf", count = 1},
		title = S("Tempatkan 1 Rak Buku"),
		weight = 5
	},
	{
		objective = {type = "place_furniture", target = "armor_stand", count = 1},
		title = S("Tempatkan 1 Armor Stand"),
		weight = 4
	},
	{
		objective = {type = "place_furniture", target = "bed", count = 1},
		title = S("Tempatkan 1 Tempat Tidur"),
		weight = 5
	},
	{
		objective = {type = "place_furniture", target = "lantern", count = 3},
		title = S("Tempatkan 3 Lentera"),
		weight = 5
	},
	{
		objective = {type = "place_furniture", target = "pot", count = 2},
		title = S("Tempatkan 2 Pot Keramik"),
		weight = 5
	},
	{
		objective = {type = "place_furniture", target = "chair", count = 2},
		title = S("Tempatkan 2 Kursi"),
		weight = 5
	},
	{
		objective = {type = "place_furniture", target = "crate", count = 2},
		title = S("Tempatkan 2 Crate"),
		weight = 5
	},

	---- MAGIC / STAR ----
	{
		objective = {type = "collect_item", target = "default:meselamp", count = 3},
		title = S("Kumpulkan 3 Star Fragment"),
		weight = 3
	},

	---- FISHING ----
	{
		objective = {type = "collect_item", target = "ethereal:fish", count = 3},
		title = S("Dapatkan 3 Ikan"),
		weight = 6
	},
	{
		objective = {type = "collect_item", target = "ethereal:fish_sea", count = 2},
		title = S("Mancing di Laut"),
		weight = 5
	},
	{
		objective = {type = "collect_item", target = "ethereal:fish_river", count = 2},
		title = S("Mancing di Sungai"),
		weight = 5
	},
	{
		objective = {type = "collect_item", target = "ethereal:fish_swamp", count = 2},
		title = S("Mancing di Rawa"),
		weight = 3
	},
	{
		objective = {type = "collect_item", target = "ethereal:fish_desert", count = 1},
		title = S("Mancing di Gurun"),
		weight = 3
	},
	{
		objective = {type = "collect_item", target = "ethereal:fish_rainforest", count = 2},
		title = S("Mancing di Hutan Hujan"),
		weight = 4
	},
	{
		objective = {type = "collect_item", target = "ethereal:fish_mineral", count = 1},
		title = S("Mancing di Air Mineral"),
		weight = 2
	},
}

-- Reward table: weighted random items from Luanti world
local reward_table = {
	{item = "default:torch", count = 12, weight = 15},
	{item = "default:coal_lump", count = 8, weight = 14},
	{item = "default:iron_lump", count = 4, weight = 10},
	{item = "default:copper_lump", count = 5, weight = 10},
	{item = "default:tin_lump", count = 5, weight = 10},
	{item = "default:gold_lump", count = 2, weight = 5},
	{item = "default:diamond", count = 1, weight = 2},
	{item = "default:meselamp", count = 1, weight = 5},
	{item = "default:glass", count = 8, weight = 12},
	{item = "default:clay_brick", count = 10, weight = 11},
	{item = "default:steel_ingot", count = 3, weight = 9},
	{item = "default:bronze_ingot", count = 2, weight = 6},
	{item = "default:mese_crystal", count = 1, weight = 5},
	{item = "farming:seed_wheat", count = 8, weight = 12},
	{item = "default:paper", count = 4, weight = 9},
	{item = "default:book", count = 1, weight = 6},
	{item = "default:ladder", count = 6, weight = 8},
	{item = "default:fence_wood", count = 8, weight = 10},
	{item = "default:sand", count = 20, weight = 13},
	{item = "default:gravel", count = 15, weight = 11},
	{item = "default:cactus", count = 4, weight = 6},
	{item = "default:snowblock", count = 8, weight = 5},
	{item = "default:ice", count = 4, weight = 5},
	{item = "default:apple", count = 5, weight = 7},
	{item = "default:blueberry", count = 5, weight = 7},
	{item = "default:chest", count = 1, weight = 3},
	{item = "default:sign_wall_wood", count = 3, weight = 4},
	{item = "default:obsidian", count = 2, weight = 3},
}

-- Jackpot items: rare, high-value surprise rewards
local jackpot_table = {
	{item = "default:diamond", count = 1, weight = 3},
	{item = "default:meselamp", count = 1, weight = 3},
	{item = "default:mese_crystal", count = 2, weight = 4},
	{item = "default:gold_lump", count = 3, weight = 5},
	{item = "default:steel_ingot", count = 5, weight = 6},
	{item = "default:bronze_ingot", count = 3, weight = 5},
	{item = "default:obsidian", count = 3, weight = 4},
	{item = "default:book", count = 2, weight = 4},
	{item = "default:chest", count = 1, weight = 3},
	{item = "default:copper_lump", count = 5, weight = 6},
	{item = "default:tin_lump", count = 5, weight = 6},
}

-- Diligence system: quest count scales with yesterday's performance
local DEFAULT_QUESTS = 5
local MAX_TOTAL_QUESTS = 10

local function get_yesterdays_key()
	local h = os.date("*t").hour
	if h < 6 then
		return os.date("%Y-%m-%d", os.time() - 2 * 86400)
	end
	return os.date("%Y-%m-%d", os.time() - 86400)
end

local function get_quest_stats(player)
	local name = player:get_player_name()
	local meta = player:get_meta()
	local json = meta:get_string("berry_daily:diligence")
	if json == "" then return {} end
	return minetest.parse_json(json) or {}
end

local function set_quest_stats(player, stats)
	player:get_meta():set_string("berry_daily:diligence", minetest.write_json(stats))
end

function berry_daily.calculate_bonus_quests(player, date_key)
	date_key = date_key or get_yesterdays_key()
	local stats = get_quest_stats(player)
	local day = stats[date_key]
	if not day then return 0 end
	local completed = day.completed or 0
	-- For every 2 quests completed (after first 2), +1 bonus quest
	-- 0-2 → +0, 3-4 → +1, 5-6 → +2, 7-8 → +3, 9+ → +5
	local bonus = math.max(0, math.floor((completed - 2) / 2))
	return math.min(bonus, MAX_TOTAL_QUESTS - DEFAULT_QUESTS)
end

function berry_daily.on_quest_complete(player, quest_id)
	if not quest_id:find("^daily_") then return end
	local _, _, qdate = quest_id:find("^daily_(%d+-%d+-%d+)")
	if not qdate then return end
	local stats = get_quest_stats(player)
	stats[qdate] = stats[qdate] or {completed = 0, total = 0}
	stats[qdate].completed = (stats[qdate].completed or 0) + 1
	set_quest_stats(player, stats)
end

-- Weighted random from any table with {item, count, weight} format
local function weighted_pick(table)
	local total = 0
	for _, r in ipairs(table) do total = total + r.weight end
	local roll = math.random(1, total)
	local accum = 0
	for _, r in ipairs(table) do
		accum = accum + r.weight
		if roll <= accum then return {item = r.item, count = r.count} end
	end
	return {item = table[#table].item, count = table[#table].count}
end

function berry_daily.pick_random_reward()
	local r = weighted_pick(reward_table)
	if math.random() < 0.35 then
		r.count = math.floor(r.count * 1.5)
	end
	return r
end

function berry_daily.pick_jackpot()
	local r = weighted_pick(jackpot_table)
	if math.random() < 0.5 then
		r.count = math.floor(r.count * 1.5)
	end
	return r
end

function berry_daily.make_rewards(num_items)
	num_items = num_items or 1
	local items = {}
	for _ = 1, num_items do
		table.insert(items, berry_daily.pick_random_reward())
	end
	-- 30% chance: bonus unexpected item (sometimes jackpot)
	if math.random() < 0.30 then
		if math.random() < 0.15 then
			table.insert(items, berry_daily.pick_jackpot())
		else
			table.insert(items, berry_daily.pick_random_reward())
		end
	end
	-- 15% chance: second bonus item (stack the surprises)
	if math.random() < 0.15 then
		table.insert(items, berry_daily.pick_random_reward())
	end
	return {items = items}
end

local bonus_pool = {
	{
		objective = {type = "interact_with_player", target = "friend"},
		title = S("Visit Friend's Hearth"),
		social = true,
		rewards_fn = function() return berry_daily.make_rewards(2) end
	},
	{
		objective = {type = "interact_with_player", target = "play_instrument"},
		title = S("Play Instrument with Player"),
		social = true,
		rewards_fn = function() return berry_daily.make_rewards(2) end
	}
}

function berry_daily.get_daily_quests(player, date_key)
	date_key = date_key or get_todays_key()

	if not berry_daily.last_generated_date then
		berry_daily.last_generated_date = date_key
		berry_daily.current_quests = {}
	end

	if berry_daily.last_generated_date ~= date_key then
		berry_daily.last_generated_date = date_key
		berry_daily.current_quests = {}
	end

	if #berry_daily.current_quests > 0 then
		return berry_daily.current_quests
	end

	local selected = {}
	local weights = {}

	for _, quest in ipairs(daily_pool) do
		table.insert(selected, quest)
		table.insert(weights, quest.weight)
	end

	while #berry_daily.current_quests < MAX_TOTAL_QUESTS do
		local idx = berry_daily.weighted_random(weights)
		if idx then
			local quest = selected[idx]
			local quest_id = "daily_" .. date_key .. "_" .. (#berry_daily.current_quests + 1)
			local rewards = quest.rewards_fn and quest.rewards_fn() or berry_daily.make_rewards(1)
			local quest_obj = {
				id = quest_id,
				kind = berry_quest.QuestKinds.DAILY,
				title = quest.title,
				objectives = {quest.objective},
				rewards = rewards,
			}
			berry_quest.register_quest(quest_obj)
			table.insert(berry_daily.current_quests, quest_obj)
		else
			break
		end
	end

	local bonus = bonus_pool[math.random(1, #bonus_pool)]
	local bonus_id = "daily_bonus_" .. date_key
	local bonus_rewards = bonus.rewards_fn and bonus.rewards_fn() or berry_daily.make_rewards(2)
	local bonus_obj = {
		id = bonus_id,
		kind = berry_quest.QuestKinds.DAILY,
		title = bonus.title,
		objectives = {bonus.objective},
		rewards = bonus_rewards,
		optional = true,
		social = true
	}
	berry_quest.register_quest(bonus_obj)
	table.insert(berry_daily.current_quests, bonus_obj)

	return berry_daily.current_quests
end

function berry_daily.weighted_random(weights)
	local total = 0
	for _, w in ipairs(weights) do
		total = total + w
	end

	local roll = math.random(1, total)
	local accum = 0

	for i, w in ipairs(weights) do
		accum = accum + w
		if roll <= accum then
			return i
		end
	end

	return 1
end

function berry_daily.start_daily_quests(player)
	local progress = berry_quest.get_player_progress(player)
	local quests = berry_daily.get_daily_quests(player)

	-- Calculate how many quests this player gets (diligence-based)
	local today_key = get_todays_key()
	local yesterday_key = get_yesterdays_key()
	local bonus = berry_daily.calculate_bonus_quests(player, yesterday_key)
	local max_auto = DEFAULT_QUESTS + bonus

	-- Save today's assigned count for next-day bonus calculation
	local stats = get_quest_stats(player)
	stats[today_key] = stats[today_key] or {completed = 0, total = 0}
	stats[today_key].total = max_auto
	set_quest_stats(player, stats)

	local started = 0
	for _, quest in ipairs(quests) do
		if quest.social then
			-- Always auto-start bonus social quest
			if not progress.completed_quests[quest.id] and not progress.active_quests[quest.id] then
				berry_quest.start_quest(player, quest.id)
			end
		elseif started < max_auto then
			if not progress.completed_quests[quest.id] and not progress.active_quests[quest.id] then
				berry_quest.start_quest(player, quest.id)
				started = started + 1
			end
		end
	end
end

function berry_daily.pick_replacement(player, exclude_id)
	local progress = berry_quest.get_player_progress(player)
	local quests = berry_daily.get_daily_quests(player)
	local today_key = get_todays_key()

	for _, q in ipairs(quests) do
		if q.id ~= exclude_id and not progress.active_quests[q.id] and not progress.completed_quests[q.id] and not q.social then
			return q
		end
	end

	local selected = {}
	local weights = {}
	for _, entry in ipairs(daily_pool) do
		table.insert(selected, entry)
		table.insert(weights, entry.weight)
	end

	local idx = berry_daily.weighted_random(weights)
	if idx then
		local entry = selected[idx]
		local new_id = "daily_" .. today_key .. "_r" .. os.time()
		local rewards = entry.rewards_fn and entry.rewards_fn() or berry_daily.make_rewards(1)
		local quest_obj = {
			id = new_id,
			kind = berry_quest.QuestKinds.DAILY,
			title = entry.title,
			objectives = {entry.objective},
			rewards = rewards,
		}
		berry_quest.register_quest(quest_obj)
		table.insert(berry_daily.current_quests, quest_obj)
		return quest_obj
	end

	return nil
end

minetest.register_on_joinplayer(function(player)
	berry_daily.start_daily_quests(player)
end)

local OBJECTIVE_HANDLERS = {}

function berry_daily.register_objective_handler(objective_type, handler)
	OBJECTIVE_HANDLERS[objective_type] = OBJECTIVE_HANDLERS[objective_type] or {}
	table.insert(OBJECTIVE_HANDLERS[objective_type], handler)
end

function berry_daily.fire_objective(player, objective_type, amount, target, metadata)
	amount = amount or 1
	if OBJECTIVE_HANDLERS[objective_type] then
		for _, handler in ipairs(OBJECTIVE_HANDLERS[objective_type]) do
			handler(player, amount, target, metadata)
		end
	end
	berry_quest.progress_objective(player, objective_type, amount, target)
end

	minetest.register_on_dignode(function(pos, oldnode, digger)
	if not digger or not digger:is_player() then return end
	local name = oldnode.name
	minetest.debug("[berry_daily] dignode " .. tostring(name))

	local collect_targets = {
		-- Woods
		["default:wood"] = "default:wood",
		["default:tree"] = "default:wood",
		["default:jungletree"] = "any_wood",
		["default:junglewood"] = "any_wood",
		["default:pine_tree"] = "any_wood",
		["default:pine_wood"] = "any_wood",
		["default:acacia_tree"] = "any_wood",
		["default:acacia_wood"] = "any_wood",
		["default:aspen_tree"] = "any_wood",
		["default:aspen_wood"] = "any_wood",
		-- Stone
		["default:stone"] = "default:stone",
		["default:cobble"] = "default:stone",
		["default:desert_stone"] = "default:stone",
		["default:desert_cobble"] = "default:stone",
		["default:sandstone"] = "default:stone",
		["default:obsidian"] = "default:obsidian",
		-- Ores (dignode gives the ore lump as drop)
		["default:stone_with_coal"] = "default:coal_lump",
		["default:stone_with_iron"] = "default:iron_lump",
		["default:stone_with_copper"] = "default:copper_lump",
		["default:stone_with_tin"] = "default:tin_lump",
		["default:stone_with_gold"] = "default:gold_lump",
		["default:stone_with_mese"] = "default:mese_crystal",
		["default:stone_with_diamond"] = "default:diamond",
		-- Everness ore variants
		["everness:coral_desert_stone_with_coal"] = "default:coal_lump",
		["everness:crystal_stone_with_coal"] = "default:coal_lump",
		["everness:mineral_stone_with_coal"] = "default:coal_lump",
		-- Terrain
		["default:clay"] = "default:clay",
		["default:sand"] = "default:sand",
		["default:desert_sand"] = "default:sand",
		["default:gravel"] = "default:gravel",
		["default:silver_sand"] = "default:sand",
		["default:snowblock"] = "default:snowblock",
		["default:snow"] = "default:snowblock",
		["default:ice"] = "default:ice",
		["default:cactus"] = "default:cactus",
		-- Plants (item drops from leaves/bushes)
		["default:bush_stem"] = "default:bush_stem",
		["default:dry_shrub"] = "default:bush_stem",
		["default:marram_grass"] = "default:bush_stem",
		-- Scaffolding
		["berry_structure:scaffolding_wood"] = "berry_structure:scaffolding_wood",
		["berry_structure:scaffolding_bamboo"] = "berry_structure:scaffolding_bamboo",
		["berry_structure:scaffolding_metal"] = "berry_structure:scaffolding_metal",
		-- Slime-related nodes
		["ethereal:slime_mold"] = "ethereal:slime_mold",
		["ethereal:slime_block"] = "ethereal:slime_block",
	}

	if collect_targets[name] then
		local target = collect_targets[name]
		berry_daily.fire_objective(digger, "collect_item", 1, target)
		if berry_quest and berry_quest.record_drop then
			berry_quest.record_drop(digger, target)
		end
	end

	-- Bee hive dug = bees released = count as bee encounter
	local bee_hive_group = minetest.get_item_group(name, "bee_hive")
	if bee_hive_group > 0 then
		berry_daily.fire_objective(digger, "interact_with_object", 1, "bee")
	end
end)

minetest.register_on_craft(function(itemstack, player, old_craft_grid, craft_inv)
	if not player or not player:is_player() then return end
	local name = itemstack:get_name()
	minetest.debug("[berry_daily] craft " .. name .. " x" .. itemstack:get_count())

	local craft_targets = {
		["berry_structure:scaffolding_wood"] = "berry_structure:scaffolding_wood",
		["berry_structure:scaffolding_bamboo"] = "berry_structure:scaffolding_bamboo",
		["berry_structure:scaffolding_metal"] = "berry_structure:scaffolding_metal",
		["default:crafting_table"] = "default:crafting_table",
		["default:torch"] = "default:torch",
		["default:glass"] = "default:glass",
		["default:chest"] = "default:chest",
		["default:furnace"] = "default:furnace",
		["default:clay_brick"] = "default:clay_brick",
		["default:steel_ingot"] = "default:steel_ingot",
		["default:ladder"] = "default:ladder",
		["default:paper"] = "default:paper",
		["default:wood"] = "default:wood",
		["default:stick"] = "default:stick",
		["default:sign_wall_wood"] = "default:sign_wall_wood",
		["default:door_wood"] = "default:door_wood",
		["default:trapdoor"] = "default:trapdoor",
		["default:fence_wood"] = "default:fence_wood",
		["default:fence_gate_wood"] = "default:fence_gate_wood",
		["default:bed"] = "default:bed",
		["default:bookshelf"] = "default:bookshelf",
		["default:coal_lump"] = "default:coal_lump",
		["default:iron_lump"] = "default:iron_lump",
		["default:copper_lump"] = "default:copper_lump",
		["default:tin_lump"] = "default:tin_lump",
		["default:gold_lump"] = "default:gold_lump",
		["default:diamond"] = "default:diamond",
		["default:mese_crystal"] = "default:mese_crystal",
		["default:meselamp"] = "default:meselamp",
		["default:obsidian"] = "default:obsidian",
		["x_farming:honeycomb"] = "x_farming:honeycomb",
		["fireflies:firefly_bottle"] = "fireflies:firefly_bottle",
	}

	if craft_targets[name] then
		minetest.debug("[berry_daily] craft matched " .. craft_targets[name])
		berry_daily.fire_objective(player, "craft_item", itemstack:get_count(), craft_targets[name])
		return
	end

	-- Pattern-based craft tracking: stairs, slabs, blocks
	if name:find(":stair_") then
		berry_daily.fire_objective(player, "craft_item", itemstack:get_count(), "stairs:stair")
	elseif name:find(":slab_") then
		berry_daily.fire_objective(player, "craft_item", itemstack:get_count(), "stairs:slab")
	elseif name:find("_block") and not name:find("stair") and not name:find("slab") then
		berry_daily.fire_objective(player, "craft_item", itemstack:get_count(), "block")
	end
end)

minetest.register_on_placenode(function(pos, newnode, placer, oldnode, itemstack, pointed_thing)
	if not placer or not placer:is_player() then return end
	local name = newnode.name

	-- Scaffold group
	local scaffold_group = minetest.get_item_group(name, "scaffold")
	if scaffold_group and scaffold_group > 0 then
		berry_daily.fire_objective(placer, "place_node", 1, nil, {group = "berry_scaffolding", node = name})
	end

	-- Torch
	if name == "default:torch" or name == "default:wall_torch" then
		berry_daily.fire_objective(placer, "place_node", 1, "default:torch")
	end

	-- Saplings (tree seedlings)
	local sapling_group = minetest.get_item_group(name, "sapling")
	if sapling_group and sapling_group > 0 then
		berry_daily.fire_objective(placer, "place_node", 1, "sapling")
	end

	-- Flowers
	local flower_group = minetest.get_item_group(name, "flower")
	if flower_group and flower_group > 0 then
		berry_daily.fire_objective(placer, "place_node", 1, "flower")
	end

	-- Furniture placement (new items, not moved)
	local function get_furniture_type(n)
		if n:find("cactus") then return nil end
		local g = minetest.get_item_group
		if g(n, "door") > 0 then return "door" end
		if g(n, "trapdoor") > 0 then return "trapdoor" end
		if g(n, "bed") > 0 then return "bed" end
		-- Match by name keywords
		if n:find("furnace") then return "furnace" end
		if n:find("chest") then return "chest" end
		if n:find("ladder") then return "ladder" end
		if n:find("fence") then return "fence" end
		if n:find("gate") then return "gate" end
		if n:find("bookshelf") then return "bookshelf" end
		if n:find("meselamp") then return "lamp" end
		if n:find("lantern") then return "lantern" end
		if n:find("lamp") then return "lamp" end
		if n:find("armor_stand") then return "armor_stand" end
		if n:find("sign_wall") then return "sign" end
		if n:find("chair") then return "chair" end
		if n:find("crate") then return "crate" end
		if n:find("barrel") then return "barrel" end
		if n:find("basket") then return "basket" end
		if n:find("urn") then return "urn" end
		if n:find("vase") then return "vase" end
		if n:find("flowerpot:") or n:find("_pot_") or n:find("ceramic_pot") then return "pot" end
		if n:find("painting") or n:find("picture") then return "painting" end
		if n:find("workbench") or n:find("table") then return "table" end
		if n:find("shelf") then return "shelf" end
		if n:find("cabinet") or n:find("drawer") or n:find("wardrobe") then return "cabinet" end
		if n:find("candle") then return "candle" end
		if n:find("chandelier") or n:find("candelabra") then return "chandelier" end
		if n:find("desk") or n:find("research_table") or n:find("lectern") then return "desk" end
		if n:find("altar") or n:find("pedestal") then return "altar" end
		if n:find("pillar") or n:find("column") then return "pillar" end
		if n:find("planter") then return "planter" end
		if n:find("atlas") or n:find("map") or n:find("canvas") or n:find("easel") then return "art" end
		return nil
	end

	local ftype = get_furniture_type(name)
	if ftype then
		minetest.debug("[berry_daily] place_furniture " .. name .. " → " .. ftype)
		berry_daily.fire_objective(placer, "place_furniture", 1, ftype)
	end
end)

minetest.register_on_punchnode(function(pos, node, puncher, pointed_thing)
	if not puncher or not puncher:is_player() then return end

	-- Containers & crates
	local container_group = minetest.get_item_group(node.name, "container")
	local crate_group = minetest.get_item_group(node.name, "crate")
	if container_group > 0 or crate_group > 0 then
		berry_daily.fire_objective(puncher, "interact_with_object", 1, node.name)
	end

	-- Catchable (butterflies, fireflies) — tangkap kupu-kupu
	local catchable_group = minetest.get_item_group(node.name, "catchable")
	if catchable_group > 0 then
		berry_daily.fire_objective(puncher, "collect_item", 1, "catchable")
		-- If using bug net, also fire net-specific objective
		local wielded = puncher:get_wielded_item()
		if wielded and wielded:get_name() == "fireflies:bug_net" then
			berry_daily.fire_objective(puncher, "collect_item", 1, "catchable_net")
		end
	end

	-- Bee nodes (x_farming:bee) — lawan lebah & kumpulin honeycomb
	local bee_group = minetest.get_item_group(node.name, "bee")
	if bee_group > 0 then
		berry_daily.fire_objective(puncher, "interact_with_object", 1, "bee")
		berry_daily.fire_objective(puncher, "collect_item", 1, "x_farming:honeycomb")
	end

end)

-- Hook into Creatura mob death to track slime kills
minetest.register_on_mods_loaded(function()
	if not creatura or not creatura.register_mob then return end

	-- Wrap basic_punch_func to remember the puncher
	local orig_punch = creatura.basic_punch_func
	creatura.basic_punch_func = function(self, puncher, ...)
		if puncher and puncher:is_player() then
			self._berry_puncher = puncher:get_player_name()
		end
		return orig_punch(self, puncher, ...)
	end

	-- Wrap register_mob to inject death tracking for slimes
	local orig_register = creatura.register_mob
	creatura.register_mob = function(name, def)
		if name:find("slime") then
			local orig_death = def.death_func
			def.death_func = function(self)
				if orig_death then orig_death(self) end
				local puncher_name = self._berry_puncher
				if puncher_name then
					local player = minetest.get_player_by_name(puncher_name)
					if player then
						berry_daily.fire_objective(player, "interact_with_object", 1, "slime")
					end
				end
			end
		end
		orig_register(name, def)
	end
end)

minetest.register_globalstep(function(dtime)
	for _, player in ipairs(minetest.get_connected_players()) do
		local progress = berry_quest.get_player_progress(player)
		for quest_id, active in pairs(progress.active_quests) do
			for obj_id, obj in pairs(active.objectives) do
				if obj.type == "visit_position" then
					local pos = player:get_pos()
					if pos then
						local landmark_pos = player:get_meta():get_string("berry:landmark_pos")
						if landmark_pos ~= "" then
							local lp = minetest.parse_json(landmark_pos)
							if lp and vector.distance(pos, lp) < 5 then
								berry_quest.check_quest_completion(player, quest_id)
							end
						end
					end
				end
			end
		end
	end
end)

-- Fishing quest tracking: wrap ethereal fishing rod to detect catches
minetest.register_on_mods_loaded(function()
	if not minetest.registered_items["ethereal:fishing_rod"] then return end

	local function get_player_bob(player)
		local objs = minetest.get_objects_inside_radius(player:get_pos(), 15)
		local name = player:get_player_name()
		for _, obj in ipairs(objs) do
			local ent = obj:get_luaentity()
			if ent and ent.name == "ethereal:bob_entity" and ent.fisher == name then
				return {obj = obj, pos = obj:get_pos(), bobbing = ent.bob}
			end
		end
		return nil
	end

	local orig_on_use = minetest.registered_items["ethereal:fishing_rod"].on_use
	if not orig_on_use then return end

	minetest.override_item("ethereal:fishing_rod", {
		on_use = function(itemstack, player, pointed_thing)
			local bob_before = get_player_bob(player)
			local catch_pos = bob_before and bob_before.pos or nil
			local result = orig_on_use(itemstack, player, pointed_thing)
			local bob_after = get_player_bob(player)

			-- Bob existed before but gone after = catch happened
			if bob_before and not bob_after then
				-- Always fire generic fish objective
				berry_daily.fire_objective(player, "collect_item", 1, "ethereal:fish")

				-- Detect water type at catch position
				if catch_pos then
					local water_pos = {x = catch_pos.x, y = catch_pos.y - 1, z = catch_pos.z}
					local water_node = minetest.get_node(water_pos).name

					-- Sea water (default:water_source / default:water)
					if water_node == "default:water_source" or water_node == "default:water" then
						berry_daily.fire_objective(player, "collect_item", 1, "ethereal:fish_sea")
					-- River water (default:river_water_source / default:river_water)
					elseif water_node == "default:river_water_source" or water_node == "default:river_water" then
						berry_daily.fire_objective(player, "collect_item", 1, "ethereal:fish_river")
					-- Mineral water (everness:mineral_water_source / everness:mineral_water)
					elseif water_node == "everness:mineral_water_source" or water_node == "everness:mineral_water" then
						berry_daily.fire_objective(player, "collect_item", 1, "ethereal:fish_mineral")
					end

					-- Also detect biome for backward compatibility
					local data = minetest.get_biome_data(catch_pos)
					local biome = data and minetest.get_biome_name(data.biome) or ""
					if biome:find("ocean") then
						berry_daily.fire_objective(player, "collect_item", 1, "ethereal:fish_ocean")
					elseif biome:find("river") then
						berry_daily.fire_objective(player, "collect_item", 1, "ethereal:fish_river")
					elseif biome:find("swamp") then
						berry_daily.fire_objective(player, "collect_item", 1, "ethereal:fish_swamp")
					elseif biome:find("desert") then
						berry_daily.fire_objective(player, "collect_item", 1, "ethereal:fish_desert")
					elseif biome:find("rainforest") then
						berry_daily.fire_objective(player, "collect_item", 1, "ethereal:fish_rainforest")
					end
				end
			end

			return result
		end
	})
end)
