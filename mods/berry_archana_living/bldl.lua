local A = berry_archana
local storage = minetest.get_mod_storage()
local data_dir = minetest.get_worldpath() .. "/berry_data/archana"
local data_path = data_dir .. "/archana_world.bldl"

local function default_profile()
	return {
		interactions = 0,
		phase = 1,
		lexicon = {},
		bigrams = {},
		trigrams = {},
		intents = {},
		poses = {},
		demonstrations = {last = {}},
		semantic_memory = {
			objects = {},
			actions = {},
			last_focus = nil,
			concepts = {
				bridge = {confidence = 0.0, observations = 0, last_seen = 0},
			},
		},
		archana_bag = {
			size = 32,
			slots = {},
		},
		active_bag_slot = 1,
		active_equip_mode = "auto",
		preferences = {
			follow_distance = 2.4,
			side_bias = 0.55,
			auto_dig = false,
			auto_collect = false,
			allow_bridge = true,
			allow_soft_clear = true,
			allow_emergency_wood = true,
		},
		movement = {
			samples = 0,
			speed_mean = 2.0,
			speed_variance = 0.0,
			accel_mean = 4.5,
			idle_ratio = 0.35,
			jump_rate = 0.02,
			last_symbol = "idle",
			transitions = {},
		},
		navigation = {
			skill = 0.10,
			successes = 0,
			failures = 0,
			stuck_episodes = 0,
			bridges_built = 0,
			blocks_cleared = 0,
			exploration_radius = 8,
			obstacles = {},
			dead_ends = {},
			preferred_detours = {},
		},
	}
end

local function default_model()
	return {
		format = "BLDL",
		schema = 2,
		revision = 0,
		created_at = os.time(),
		updated_at = os.time(),
		players = {},
	}
end

local function deep_fill(dst, defaults)
	for k, v in pairs(defaults) do
		if dst[k] == nil then
			if type(v) == "table" then
				dst[k] = table.copy(v)
			else
				dst[k] = v
			end
			A.model_dirty = true
		elseif type(v) == "table" and type(dst[k]) == "table" then
			deep_fill(dst[k], v)
		end
	end
end

local function prune_weight_map(map, max_entries)
	local n = A.count_keys(map)
	if n <= max_entries then return end
	local entries = {}
	for key, value in pairs(map) do
		entries[#entries + 1] = {key = key, value = tonumber(value) or 0}
	end
	table.sort(entries, function(a, b) return a.value > b.value end)
	local keep = {}
	for i = 1, math.min(max_entries, #entries) do
		keep[entries[i].key] = entries[i].value
	end
	for key in pairs(map) do map[key] = nil end
	for key, value in pairs(keep) do map[key] = value end
end

A.prune_weight_map = prune_weight_map

local function encode(model)
	local raw = minetest.serialize(model)
	local method = minetest.features and minetest.features.compress_zstd and "zstd" or "deflate"
	local compressed = minetest.compress(raw, method, method == "zstd" and 5 or 7)
	local checksum = minetest.sha256(raw)
	return table.concat({"BLDL2", method, checksum, minetest.encode_base64(compressed)}, "\n")
end

local function decode(blob)
	if type(blob) ~= "string" or blob == "" then return nil end
	local magic, method, checksum, payload = blob:match("^([^\n]+)\n([^\n]+)\n([^\n]+)\n(.+)$")
	if (magic ~= "BLDL1" and magic ~= "BLDL2") or not payload then return nil end
	local compressed = minetest.decode_base64(payload)
	if not compressed then return nil end
	local ok, raw = pcall(minetest.decompress, compressed, method)
	if not ok or not raw or minetest.sha256(raw) ~= checksum then return nil end
	local model = minetest.deserialize(raw, true)
	if type(model) ~= "table" then return nil end
	return model
end

local function read_export()
	local ok, file = pcall(io.open, data_path, "rb")
	if not ok or not file then return nil end
	local blob = file:read("*a")
	file:close()
	return decode(blob)
end

A.model = decode(storage:get_string("archana_world_bldl")) or read_export() or default_model()
A.model.schema = math.max(tonumber(A.model.schema) or 1, 2)
A.model.players = A.model.players or {}
A.model_dirty = false
A.last_blob_size = 0

function A.get_profile(player_name)
	local profile = A.model.players[player_name]
	if not profile then
		profile = default_profile()
		A.model.players[player_name] = profile
		A.model_dirty = true
	else
		deep_fill(profile, default_profile())
	end
	return profile
end

function A.mark_dirty()
	A.model_dirty = true
end

function A.observe_transition(profile, from_symbol, to_symbol)
	if not from_symbol or from_symbol == "" then return end
	local key = from_symbol .. ">" .. to_symbol
	profile.movement.transitions[key] = (profile.movement.transitions[key] or 0) + 1
	prune_weight_map(profile.movement.transitions, 128)
	A.model_dirty = true
end

function A.observe_word(profile, word)
	profile.lexicon[word] = (profile.lexicon[word] or 0) + 1
	prune_weight_map(profile.lexicon, 256)
	A.model_dirty = true
end

function A.observe_nym(profile, prev, word)
	local pair = prev .. " " .. word
	profile.bigrams[pair] = (profile.bigrams[pair] or 0) + 1
	prune_weight_map(profile.bigrams, 512)
	A.model_dirty = true
end

function A.save_model(force)
	if not force and not A.model_dirty then return false end
	A.model.revision = (A.model.revision or 0) + 1
	A.model.updated_at = os.time()
	local blob = encode(A.model)
	storage:set_string("archana_world_bldl", blob)
	minetest.mkdir(data_dir)
	local ok = minetest.safe_file_write(data_path, blob)
	A.last_blob_size = #blob
	A.model_dirty = false
	if not ok then
		minetest.log("warning", "[berry_archana] BLDL tersimpan di mod storage, tetapi ekspor file gagal: " .. data_path)
	end
	return true
end

local save_timer = 0
minetest.register_globalstep(function(dtime)
	save_timer = save_timer + dtime
	if save_timer >= 30 then
		save_timer = 0
		A.save_model(false)
	end
end)

minetest.register_on_shutdown(function()
	A.save_model(true)
end)
