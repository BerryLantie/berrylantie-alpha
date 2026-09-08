berry_quest = {}

local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

berry_quest.QuestKinds = {
    TUTORIAL = "tutorial",
    STORY = "story",
    DAILY = "daily",
    MEMO = "memo",
    COMMISSION = "commission"
}

local quest_registry = {}
local player_progress = {}

function berry_quest.register_quest(quest_def)
    if not quest_def.id then
        minetest.log("error", "[berry_quest] Quest missing id")
        return false
    end

    quest_registry[quest_def.id] = quest_def

    minetest.log("action", "[berry_quest] Registered quest: " .. quest_def.id)
    return true
end

function berry_quest.get_quest(id)
    return quest_registry[id]
end

function berry_quest.get_player_progress(player)
    local name = player:get_player_name()

    if not player_progress[name] then
        player_progress[name] = {
            active_quests = {},
            completed_quests = {},
            daily_quests = {}
        }
    end

    return player_progress[name]
end

function berry_quest.start_quest(player, quest_id)
    local progress = berry_quest.get_player_progress(player)
    local quest = berry_quest.get_quest(quest_id)

    if not quest then
        return false, "quest_not_found"
    end

    if quest.repeatable == false and progress.completed_quests[quest_id] then
        return false, "already_completed"
    end

    progress.active_quests[quest_id] = {
        quest_id = quest_id,
        start_time = minetest.get_gametime(),
        objectives = {}
    }

    if quest.kind == berry_quest.QuestKinds.MEMO then
        progress.active_quests[quest_id].objectives = {memo = true}
    else
        for _, obj in ipairs(quest.objectives or {}) do
            progress.active_quests[quest_id].objectives[obj.id or obj.type] = {
                type = obj.type,
                target = obj.target,
                count = obj.count or 1,
                current = 0
            }
        end
    end

    return true
end

function berry_quest.complete_quest(player, quest_id)
    local progress = berry_quest.get_player_progress(player)
    local quest = berry_quest.get_quest(quest_id)

    if not quest then
        return false
    end

    local active = progress.active_quests[quest_id]
    if not active then
        return false
    end

    for obj_id, obj in pairs(active.objectives) do
        if obj.current < (obj.count or 1) then
            return false, "objectives_incomplete"
        end
    end

    progress.active_quests[quest_id] = nil
    progress.completed_quests[quest_id] = {
        completed_at = minetest.get_gametime()
    }

    local name = player:get_player_name()
    local reward_msg = {}

    if quest.rewards then
        if quest.rewards.hearth_xp then
            berry_profile.update_profile_field(player, "hearth_xp",
                (berry_profile.get_profile(player).hearth_xp or 0) + quest.rewards.hearth_xp)
            table.insert(reward_msg, "❤️ XP +" .. quest.rewards.hearth_xp)
        end
        if quest.rewards.town_trust then
            berry_profile.update_profile_field(player, "town_trust",
                (berry_profile.get_profile(player).town_trust or 0) + quest.rewards.town_trust)
            table.insert(reward_msg, "🏘️ Trust +" .. quest.rewards.town_trust)
        end
        if quest.rewards.items then
            local inv = player:get_inventory()
            for _, item in ipairs(quest.rewards.items) do
                local leftover = inv:add_item("main", item.item .. " " .. item.count)
                if leftover:is_empty() then
                    table.insert(reward_msg, item.count .. "x " .. item.item)
                else
                    local given = item.count - leftover:get_count()
                    if given > 0 then
                        table.insert(reward_msg, given .. "x " .. item.item)
                    end
                end
            end
        end
    end

    if #reward_msg > 0 then
        minetest.chat_send_player(name, "🏆 Reward: " .. table.concat(reward_msg, ", "))
    end

    -- Notify daily quest system for diligence tracking
    if berry_daily and berry_daily.on_quest_complete then
        pcall(berry_daily.on_quest_complete, player, quest_id)
    end

    return true, "completed"
end

function berry_quest.progress_objective(player, objective_type, amount, target)
    local progress = berry_quest.get_player_progress(player)
    local name = player:get_player_name()

    for quest_id, active in pairs(progress.active_quests) do
        for obj_id, obj in pairs(active.objectives) do
            if obj.type == objective_type then
                if target and obj.target and target ~= obj.target then
                    -- objective with specific target
                else
                    minetest.debug("[berry_quest] progress " .. quest_id .. " type=" .. objective_type .. " target=" .. (target or "nil") .. " obj.target=" .. (obj.target or "nil"))
                    obj.current = math.min(obj.current + (amount or 1), obj.count or 999)
                    if berry_quest_ui then
                        pcall(function() berry_quest_ui.refresh(player) end)
                    end

                    if obj.current >= obj.count then
                        berry_quest.check_quest_completion(player, quest_id)
                    end
                end
            end
        end
    end
end

function berry_quest.check_quest_completion(player, quest_id)
    local progress = berry_quest.get_player_progress(player)
    local active = progress.active_quests[quest_id]

    if not active then return end

    local all_done = true
    for obj_id, obj in pairs(active.objectives) do
        if obj.current < obj.count then
            all_done = false
            break
        end
    end

    if all_done then
        berry_quest.complete_quest(player, quest_id)
    end
end

function berry_quest.reject_quest(player, quest_id)
    local progress = berry_quest.get_player_progress(player)
    if not progress.active_quests[quest_id] then
        return false, "not_active"
    end
    progress.active_quests[quest_id] = nil
    minetest.chat_send_player(player:get_player_name(),
        "Misi " .. tostring(quest_id) .. " ditolak.")
    return true
end

-- Drop tracking: items obtained from digging (legitimate drops)
local player_drops = {}

function berry_quest.record_drop(player, item_name)
    local name = player:get_player_name()
    if not player_drops[name] then player_drops[name] = {} end
    player_drops[name][item_name] = (player_drops[name][item_name] or 0) + 1
end

function berry_quest.get_drop_count(player, item_name)
    local name = player:get_player_name()
    if not player_drops[name] then return 0 end
    return player_drops[name][item_name] or 0
end

function berry_quest.get_submittable_quests(player)
    local progress = berry_quest.get_player_progress(player)
    local inventory = player:get_inventory()
    local main = inventory and inventory:get_list("main")
    if not main then return {} end

    local inv_counts = {}
    for _, stack in ipairs(main) do
        if not stack:is_empty() then
            local iname = stack:get_name()
            inv_counts[iname] = (inv_counts[iname] or 0) + stack:get_count()
        end
    end

    local result = {}
    for quest_id, active in pairs(progress.active_quests) do
        local quest = quest_registry[quest_id]
        if quest and quest.kind ~= "memo" then
            local can_submit = true
            for obj_id, obj in pairs(active.objectives) do
                if obj.type == "collect_item" or obj.type == "deliver_item" then
                    local needed = obj.count - obj.current
                    if needed > 0 then
                        local have = inv_counts[obj.target] or 0
                        if have < needed then
                            can_submit = false
                            break
                        end
                    end
                end
            end
            if can_submit then
                result[#result + 1] = {
                    quest_id = quest_id,
                    quest = quest,
                    active = active,
                }
            end
        end
    end
    return result
end

function berry_quest.submit_collect_quest(player, quest_id)
    local progress = berry_quest.get_player_progress(player)
    local active = progress.active_quests[quest_id]
    if not active then return false, "not_active" end

    local inventory = player:get_inventory()
    local main = inventory and inventory:get_list("main")
    if not main then return false, "no_inventory" end

    -- Check & consume items for each collect_item/deliver_item objective
    for obj_id, obj in pairs(active.objectives) do
        if obj.type == "collect_item" or obj.type == "deliver_item" then
            local needed = obj.count - obj.current
            if needed > 0 and obj.target then
                local removed = inventory:remove_item("main", obj.target .. " " .. needed)
                local removed_count = removed:get_count()
                if removed_count > 0 then
                    obj.current = math.min(obj.current + removed_count, obj.count)
                end
            end
        end
    end

    -- Check completion
    local all_done = true
    for obj_id, obj in pairs(active.objectives) do
        if obj.current < obj.count then all_done = false; break end
    end

    if all_done then
        berry_quest.complete_quest(player, quest_id)
        return true, "submitted_and_completed"
    else
        local needs = {}
        for obj_id, obj in pairs(active.objectives) do
            if obj.current < obj.count and obj.target then
                needs[#needs + 1] = obj.target .. " " .. (obj.count - obj.current)
            end
        end
        if #needs > 0 then
            minetest.chat_send_player(player:get_player_name(),
                "Submitted items. Still need: " .. table.concat(needs, ", "))
        end
        return true, "partial_submit"
    end
end

minetest.register_on_joinplayer(function(player)
    berry_quest.get_player_progress(player)
end)