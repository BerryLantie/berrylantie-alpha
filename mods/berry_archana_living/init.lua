local modname = minetest.get_current_modname()
local modpath = minetest.get_modpath(modname)

berry_archana = rawget(_G, "berry_archana") or {}
berry_archana.modname = modname
berry_archana.modpath = modpath
berry_archana.instances = berry_archana.instances or {}
berry_archana.commands = berry_archana.commands or {}

for _, filename in ipairs({
	"util.lua",
	"bldl.lua",
	"inventory.lua",
	"brain.lua",
	"navigation.lua",
	"movement.lua",
	"dialogue.lua",
	"pose.lua",
	"quests.lua",
	"cortex.lua",
	"entity.lua",
}) do
	dofile(modpath .. "/" .. filename)
end

minetest.log("action", "[berry_archana_living] complete v0.4 loaded")
