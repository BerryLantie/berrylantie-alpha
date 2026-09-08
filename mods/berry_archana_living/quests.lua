local S = minetest.get_translator("berry_archana_living")
if not berry_quest then return end

local ENTITY = "berry_archana_living:hearth_guide"

berry_quest.register_quest({
	id = "tutorial_meet_guide",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Temui Hearth Guide"),
	description = S("Temui NPC Hearth Guide untuk memulai."),
	prerequisites = {},
	objectives = {
		{type = "talk_to_npc", target = ENTITY}
	},
	rewards = {hearth_xp = 10, town_trust = 0}
})

berry_quest.register_quest({
	id = "tutorial_gather_wood",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Kumpulkan 6 Kayu"),
	description = S("Gunakan beli untuk mengumpulkan kayu."),
	prerequisites = {"tutorial_meet_guide"},
	objectives = {
		{type = "collect_item", target = "default:wood", count = 6}
	},
	rewards = {hearth_xp = 20, town_trust = 2}
})

berry_quest.register_quest({
	id = "tutorial_craft_workbench",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Craft Workbench"),
	description = S("Craft crafting workbench untuk crafting."),
	prerequisites = {"tutorial_gather_wood"},
	objectives = {
		{type = "craft_item", target = "default:crafting_table", count = 1}
	},
	rewards = {hearth_xp = 15, town_trust = 1}
})

berry_quest.register_quest({
	id = "tutorial_craft_scaffolding",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Craft Scaffolding"),
	description = S("Craft scaffolding untuk perbaikan jembatan."),
	prerequisites = {"tutorial_craft_workbench"},
	objectives = {
		{type = "craft_item", target = "berry_structure:scaffolding_wood", count = 4}
	},
	rewards = {hearth_xp = 25, town_trust = 3}
})

berry_quest.register_quest({
	id = "tutorial_place_scaffolding",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Pasang Scaffolding"),
	description = S("Pasang scaffolding di bawah jembatan."),
	prerequisites = {"tutorial_craft_scaffolding"},
	objectives = {
		{type = "place_node", group = "berry_scaffolding", count = 2}
	},
	rewards = {hearth_xp = 30, town_trust = 5}
})

berry_quest.register_quest({
	id = "tutorial_repair_bridge",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Perbaiki Jembatan"),
	description = S("Repair 3 bridge segment dengan scaffolding."),
	prerequisites = {"tutorial_place_scaffolding"},
	objectives = {
		{type = "repair_object", target = "bridge_segment", count = 3}
	},
	rewards = {hearth_xp = 30, town_trust = 5}
})

berry_quest.register_quest({
	id = "tutorial_move_crate",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Pindahkan Crate"),
	description = S("Gunakan RMB hold untuk memindahkan crate."),
	prerequisites = {"tutorial_repair_bridge"},
	objectives = {
		{type = "move_object", target = "crate", count = 1}
	},
	rewards = {hearth_xp = 20, town_trust = 3}
})

berry_quest.register_quest({
	id = "tutorial_interact_crate",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Interaksi Crate"),
	description = S("Gunakan RMB tap untuk membuka crate."),
	prerequisites = {"tutorial_move_crate"},
	objectives = {
		{type = "interact_with_object", target = "crate"}
	},
	rewards = {hearth_xp = 15, town_trust = 2}
})

berry_quest.register_quest({
	id = "tutorial_deliver_notice",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Antar ke Town Notice Board"),
	description = S("Deliver materials ke Town Notice Board."),
	prerequisites = {"tutorial_interact_crate"},
	objectives = {
		{type = "deliver_item", target = "default:wood", count = 4}
	},
	rewards = {hearth_xp = 25, town_trust = 5}
})

berry_quest.register_quest({
	id = "tutorial_first_reward",
	kind = berry_quest.QuestKinds.TUTORIAL,
	title = S("Klaim Reward Pertama"),
	description = S("Klaim reward pertama Anda."),
	prerequisites = {"tutorial_deliver_notice"},
	objectives = {
		{type = "interact_with_object", target = "town_notice_board"}
	},
	rewards = {hearth_xp = 50, town_trust = 10}
})
