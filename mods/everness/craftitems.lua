--[[
    Everness. Never ending discovery in Everness mapgen.
    Copyright (C) 2025 SaKeL

    This library is free software; you can redistribute it and/or
    modify it under the terms of the GNU Lesser General Public
    License as published by the Free Software Foundation; either
    version 2.1 of the License, or (at your option) any later version.

    This library is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
    Lesser General Public License for more details.

--]]

local S = core.get_translator(core.get_current_modname())
local tms = core.get_modpath("too_many_stones")

local function is_creative(name)
    if core.is_creative_enabled then
        return core.is_creative_enabled(name)
    end
    local _, err = core.check_player_privs(name, {creative = true})
    return err == nil
end

local function bamboo_on_place(itemstack, placer, pointed_thing)
    if not pointed_thing or pointed_thing.type ~= "node" then
        return itemstack
    end
    
    local pos = pointed_thing.above
    local node_under = core.get_node(pointed_thing.under)
    local def_under = core.registered_nodes[node_under.name]
    
    if def_under and def_under.buildable_to then
        pos = pointed_thing.under
    end

    local current_node = core.get_node(pos)
    local def_current = core.registered_nodes[current_node.name]
    if not def_current or not def_current.buildable_to then
        return itemstack -- Cannot place here
    end

    local support_pos = pointed_thing.under
    local support_node = core.get_node(support_pos)
    local under_pos = {x = pos.x, y = pos.y - 1, z = pos.z}
    local under_node = core.get_node(under_pos)
    local face = {
        x = pointed_thing.above.x - pointed_thing.under.x,
        y = pointed_thing.above.y - pointed_thing.under.y,
        z = pointed_thing.above.z - pointed_thing.under.z,
    }
    
    local name = placer and placer:get_player_name() or ""

    local support_is_soil = core.get_item_group(support_node.name, "soil") > 0
        or core.get_item_group(support_node.name, "sand") > 0
        or core.get_item_group(support_node.name, "everness_sand") > 0
        or core.get_item_group(support_node.name, "dirt") > 0
        or core.get_item_group(support_node.name, "gravel") > 0
        or support_node.name == "everness:dirt_1"
        or support_node.name == "everness:dirt_2"
    local is_top_face = face.y > 0
    local g_soil = is_top_face and support_is_soil

    local is_under_bamboo = under_node.name:find("everness:bamboo_") ~= nil
    local is_under_centered = under_node.name:find("_centered", 1, true) ~= nil

    local item_name = itemstack:get_name()
    local place_node = "everness:bamboo_1"
    if item_name == "everness:bamboo_small_leafy" then place_node = "everness:bamboo_2"
    elseif item_name == "everness:bamboo_large" then place_node = "everness:bamboo_3"
    elseif item_name == "everness:bamboo_large_small_leafy" then place_node = "everness:bamboo_4"
    elseif item_name == "everness:bamboo_leafy" then place_node = "everness:bamboo_5"
    end

    local param2 = 0
    if is_under_bamboo then
        -- A vertical bamboo stack keeps the orientation and centered form of
        -- its lower node.
        if is_under_centered then
            place_node = place_node .. "_centered"
        end
        param2 = under_node.param2
    else
        -- Soil, sand, and gravel use the normal nodebox bamboo. Other solid
        -- blocks use the centered mesh so the stalk is attached through the
        -- middle of the supporting block instead of using the planted offset.
        local support_def = core.registered_nodes[support_node.name]
        local support_is_solid = support_def and not support_def.buildable_to
            and (support_def.walkable or core.get_item_group(support_node.name, "solid") > 0)
        if not support_is_solid then
            return itemstack
        end

        if not g_soil then
            place_node = place_node .. "_centered"
        end

        -- Align the stalk with the face that was clicked. Horizontal faces
        -- choose the matching facedir; top/bottom faces retain player facing.
        if face.y == 0 then
            param2 = core.dir_to_facedir(face)
        elseif placer then
            param2 = core.dir_to_facedir(placer:get_look_dir())
        end
    end

    core.set_node(pos, { name = place_node, param2 = param2 })

    if g_soil then
        local meta = core.get_meta(pos)
        if place_node == "everness:bamboo_1" or place_node == "everness:bamboo_2" then
            meta:set_int("size_class", 1)
            meta:set_int("max_height", math.random(6, 14))
        else
            meta:set_int("size_class", 2)
            meta:set_int("max_height", math.random(8, 18))
        end
        meta:set_int("energy", 0)
        core.get_node_timer(pos):start(math.random(60, 120))
    end

    if not is_creative(name) then
        itemstack:take_item()
    end
    
    return itemstack
end

--
-- Craftitem registry
--

--  Quartz Crystal
if tms then
    core.register_alias("everness:quartz_crystal","too_many_stones:quartz")
else
    Everness:register_craftitem('everness:quartz_crystal', {
        description = S('Quartz Crystal'),
        inventory_image = 'everness_quartz.png',
    })
end

Everness:register_craftitem('everness:bamboo_item', {
    description = S('Small Bamboo'),
    inventory_image = 'everness_bamboo_item.png',
    groups = { flammable = 2, small_1 = 1 },
    on_place = bamboo_on_place,
})

Everness:register_craftitem('everness:bamboo_small_leafy', {
    description = S('Small Leafy Bamboo'),
    inventory_image = 'everness_bamboo_small_2.png',
    groups = { flammable = 2, small_2 = 1 },
    on_place = bamboo_on_place,
})

Everness:register_craftitem('everness:bamboo_large', {
    description = S('Large Bamboo'),
    inventory_image = 'everness_bamboo_large_1.png',
    groups = { flammable = 2, large_1 = 1 },
    on_place = bamboo_on_place,
})

Everness:register_craftitem('everness:bamboo_large_small_leafy', {
    description = S('Small Leafy Large Bamboo'),
    inventory_image = 'everness_bamboo_large_2.png',
    groups = { flammable = 2, large_2 = 1 },
    on_place = bamboo_on_place,
})

Everness:register_craftitem('everness:bamboo_leafy', {
    description = S('Leafy Large Bamboo'),
    inventory_image = 'everness_bamboo_large_3.png',
    groups = { flammable = 2, large_3 = 1 },
    on_place = bamboo_on_place,
})

Everness:register_craftitem('everness:baobab_fruit_roasted', {
    description = S('Baobab Roasted Fruit') .. '\n'.. core.colorize(Everness.colors.brown, S('Hunger') .. ': 4'),
    inventory_image = 'everness_baobab_tree_fruit_roasted.png',
    on_use = core.item_eat(4),
})

Everness:register_craftitem('everness:pyrite_ingot', {
    description = S('Pyrite Ingot'),
    inventory_image = 'everness_pyrite_ingot.png'
})

if tms then
    core.register_alias("everness:pyrite_lump","too_many_stones:pyrite")
else
    Everness:register_craftitem('everness:pyrite_lump', {
        description = S('Pyrite Lump'),
        inventory_image = 'everness_pyrite_lump.png'
    })
end

Everness:register_craftitem('everness:coconut_fruit', {
    description = S('Coconut') .. '\n'.. core.colorize(Everness.colors.brown, S('Hunger') .. ': 4'),
    inventory_image = 'everness_coconut_item.png',
    wield_scale = { x = 2, y = 2, z = 1 },
    on_use = core.item_eat(4),
})

--
-- Crafting recipes
--

core.register_craft({
    output = 'everness:pyrite_ingot 9',
    recipe = {
        { 'everness:pyriteblock' },
    }
})

--
-- Cooking recipes
--

core.register_craft({
    type = 'cooking',
    output = 'everness:pyrite_ingot',
    recipe = 'everness:pyrite_lump',
})

