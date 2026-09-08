local A = berry_archana

local function find_near_archana(player, radius)
	local p = player:get_pos()
	if not p then return nil end
	local best, best_dist
	for _, self in pairs(A.instances) do
		if self.object and self.object:is_valid() then
			local d = vector.distance(p, self.object:get_pos())
			if d <= radius and (not best_dist or d < best_dist) then
				best, best_dist = self, d
			end
		end
	end
	return best
end

A.find_nearest_archana = find_near_archana

local function tokenize(message)
	local words = {}
	for word in message:lower():gmatch("[%w_]+") do
		words[#words + 1] = word
	end
	return words
end

function A.learn_chat(profile, message)
	local words = tokenize(message)
	local previous
	for _, word in ipairs(words) do
		A.observe_word(profile, word)
		if previous then A.observe_nym(profile, previous, word) end
		previous = word
	end
	profile.interactions = (profile.interactions or 0) + 1
	if profile.interactions < 10 then profile.phase = 1
	elseif profile.interactions < 50 then profile.phase = 2
	elseif profile.interactions < 200 then profile.phase = 3
	else profile.phase = 4 end
	A.mark_dirty()
	return words
end

local function weighted_pick(map)
	if A.count_keys(map) == 0 then return nil end
	local total = 0
	local entries = {}
	for key, weight in pairs(map) do
		total = total + weight
		entries[#entries + 1] = {key = key, weight = weight}
	end
	local r = math.random() * total
	local acc = 0
	for _, e in ipairs(entries) do
		acc = acc + e.weight
		if r <= acc then return e.key end
	end
	local last = entries[#entries]
	return last and last.key or nil
end

local function top_words(lexicon, n)
	local entries = {}
	for word, weight in pairs(lexicon) do
		entries[#entries + 1] = {word = word, weight = weight}
	end
	table.sort(entries, function(a, b) return a.weight > b.weight end)
	local top = {}
	for i = 1, math.min(n, #entries) do
		top[#top + 1] = entries[i].word
	end
	return top
end

local function generate_grounded(words)
	if #words == 0 then return "Aku mendengarkan." end
	for i, word in ipairs(words) do
		if word == "suka" and words[i + 1] then return "Aku akan mengingat bahwa kamu suka " .. words[i + 1] .. "." end
		if word == "apa" or word == "kenapa" or word == "bagaimana" then
			return "Aku belum yakin. Aku akan menghubungkan pertanyaan itu dengan benda dan tindakan yang kulihat."
		end
	end
	return "Aku memperhatikan konteksnya, bukan sekadar mengulang kata-katamu."
end

local function generate_random(lexicon)
	if A.count_keys(lexicon) == 0 then return "..." end
	local top = top_words(lexicon, 10)
	local n = 1 + math.random(2)
	local parts = {}
	for i = 1, n do
		parts[#parts + 1] = top[math.random(#top)]
	end
	return table.concat(parts, " ")
end

local function generate_bigram(lexicon, bigrams)
	if A.count_keys(lexicon) == 0 then return "..." end
	if A.count_keys(bigrams) == 0 then return generate_random(lexicon) end
	local start = weighted_pick(lexicon)
	if not start then return "..." end
	local parts = {start}
	local prev = start
	local max_len = 3 + math.random(3)
	for i = 2, max_len do
		local candidates = {}
		for pair, weight in pairs(bigrams) do
			local a, b = pair:match("^(%S+) (%S+)$")
			if a == prev then
				candidates[b] = weight
			end
		end
		if A.count_keys(candidates) == 0 then
			local next_word = weighted_pick(lexicon)
			if next_word then parts[#parts + 1] = next_word end
			break
		end
		local next_w = weighted_pick(candidates)
		parts[#parts + 1] = next_w
		prev = next_w
	end
	return table.concat(parts, " ")
end

local function generate_trigram(lexicon, trigrams)
	if A.count_keys(lexicon) == 0 then return "..." end
	if A.count_keys(trigrams) == 0 then return generate_bigram(lexicon, {}) end
	local start = weighted_pick(lexicon)
	if not start then return "..." end
	local prev = start
	local parts = {start}
	local max_len = 4 + math.random(4)
	for i = 2, max_len do
		local candidates = {}
		for trio, weight in pairs(trigrams) do
			local a, b, c = trio:match("^(%S+) (%S+) (%S+)$")
			if a == prev then
				local pair_key = a .. " " .. b
				if not candidates[b] then candidates[b] = 0 end
				candidates[b] = candidates[b] + weight
			end
		end
		if A.count_keys(candidates) == 0 then
			parts[#parts + 1] = weighted_pick(lexicon)
			break
		end
		local next_w = weighted_pick(candidates)
		parts[#parts + 1] = next_w
		prev = next_w
	end
	return table.concat(parts, " ")
end

function A.reply_to(profile, player_words)
	local phase = profile.phase or 1
	local lexicon = profile.lexicon or {}
	local bigrams = profile.bigrams or {}
	local trigrams = profile.trigrams or {}
	if phase == 1 then
		local reply = generate_grounded(player_words)
		return reply, phase
	elseif phase == 2 then
		local reply = generate_random(lexicon)
		return reply, phase
	elseif phase == 3 then
		local reply = generate_bigram(lexicon, bigrams)
		return reply, phase
	else
		local reply = generate_trigram(lexicon, trigrams)
		if math.random() < 0.25 then
			reply = reply .. "."
		elseif math.random() < 0.15 then
			reply = reply .. "?"
		end
		return reply, phase
	end
end

local function try_teach_pose(profile, words, name)
	for i, word in ipairs(words) do
		if word == "pose" and i + 4 <= #words then
			local pose_name = words[i + 1]
			local bone = words[i + 2]
			local x = tonumber(words[i + 3])
			local y = tonumber(words[i + 4])
			local z = tonumber(words[i + 5])
			if x and y and z then
				local rot = {x = x, y = y, z = z}
				A.learn_pose(profile, pose_name, bone, rot)
				return "pose " .. pose_name .. " bone " .. bone .. " selesai"
			end
		end
		local known = {halo=true, hai=true, hai=true, dadah=true, angguk=true, geleng=true, duduk=true, berdiri=true}
		local action = {tangan=true, kaki=true, kepala=true, badan=true}
		if action[word] and i + 3 <= #words then
			local bone = word == "tangan" and "right_arm" or word == "kaki" and "right_leg" or word == "kepala" and "head" or word == "badan" and "body"
			local x = tonumber(words[i + 1])
			local y = tonumber(words[i + 2])
			local z = tonumber(words[i + 3])
			if x and y and z then
				local pose_name = "gesture_" .. bone
				local rot = {x = x, y = y, z = z}
				A.learn_pose(profile, pose_name, bone, rot)
				return bone .. " " .. string.format("%.2f %.2f %.2f", x, y, z) .. " dipelajari sebagai gesture"
			end
		end
	end
	return nil
end

minetest.register_on_chat_message(function(name, message)
	local player = minetest.get_player_by_name(name)
	if not player then return false end
	local direct = message:lower():find("archana", 1, true) ~= nil
	local self = find_near_archana(player, direct and 16 or 6)
	if not self then return false end
	local raw_words = tokenize(message)
	local control_words = {
		fokus=true, lihat=true, pelajari=true, tiru=true, rekam=true, selesai=true, stop=true,
		demonstrasikan=true, ulangi=true, contohkan=true, joki=true, bantu=true, assist=true,
		mandiri=true, ambil=true, hancurkan=true, gali=true, tambang=true, auto=true,
		ikuti=true, kemari=true, tunggu=true, diam=true, jalan=true, eksplor=true,
	}
	if direct then
		for _, word in ipairs(raw_words) do
			if control_words[word] then return false end
		end
	end
	local profile = A.get_profile(name)
	local words = A.learn_chat(profile, message)
	local pose_result = try_teach_pose(profile, words, name)
	if pose_result then
		A.save_model(true)
		minetest.chat_send_player(name, "Archana Berry: " .. pose_result)
		return false
	end
	if direct then
		local reply, phase = A.reply_to(profile, words)
		local tag = phase == 1 and " [memahami awal]" or phase == 2 and " [asosiasi]" or phase == 3 and " [frasa]" or " [generatif]"
		minetest.chat_send_player(name, "Archana Berry: " .. reply .. tag)
		self._wave_until = minetest.get_gametime() + 1.8
	end
	return false
end)

local function classify_node(node_name)
	local def = minetest.registered_nodes[node_name]
	if not def then return end
	local g = def.groups or {}
	if (g.flora or 0) > 0 or (g.sapling or 0) > 0 or (g.soil or 0) > 0 or (g.leaves or 0) > 0 then
		A.get_profile("_world").lexicon["tanaman"] = (A.get_profile("_world").lexicon["tanaman"] or 0) + 1
	end
	if (g.stone or 0) > 0 or (g.ore or 0) > 0 or (g.cracky or 0) > 0 then
		A.get_profile("_world").lexicon["batu"] = (A.get_profile("_world").lexicon["batu"] or 0) + 1
	end
	if (g.wood or 0) > 0 or (g.tree or 0) > 0 then
		A.get_profile("_world").lexicon["kayu"] = (A.get_profile("_world").lexicon["kayu"] or 0) + 1
	end
end

minetest.register_on_dignode(function(pos, oldnode, digger)
	if not digger or not digger:is_player() then return end
	classify_node(oldnode.name)
end)

minetest.register_on_placenode(function(pos, newnode, placer)
	if not placer or not placer:is_player() then return end
	classify_node(newnode.name)
end)
