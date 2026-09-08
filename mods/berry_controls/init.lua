local MOD_NAME = minetest.get_current_modname()

local TOUCH_MODE = {
	pointed_nothing = "long_dig_short_place",
	pointed_node = "long_dig_short_place",
	pointed_object = "long_dig_short_place",
}

local function is_berry(name)
	return name:find("^berry_") ~= nil
end

minetest.register_on_mods_loaded(function()
	if minetest.registered_items[""] then
		minetest.override_item("", {
			touch_interaction = TOUCH_MODE,
		})
	end
	for name, def in pairs(minetest.registered_items) do
		if is_berry(name) then
			local is_node = minetest.registered_nodes[name] ~= nil
			local is_tool = def.tool_capabilities ~= nil
			if is_node or is_tool then
				minetest.override_item(name, {
					touch_interaction = TOUCH_MODE,
				})
			end
		end
	end
	minetest.log("action", "[berry_controls] Applied long_dig_short_place to Berry items")
end)
