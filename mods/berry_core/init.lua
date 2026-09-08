berry = {}

local MOD_NAME = minetest.get_current_modname()
local S = minetest.get_translator(MOD_NAME)

function berry.log(level, msg)
    minetest.log(level, "[Berry] " .. msg)
end

function berry.register_global_listener(event_name, callback)
    if not berry._listeners then
        berry._listeners = {}
    end

    if not berry._listeners[event_name] then
        berry._listeners[event_name] = {}
    end

    table.insert(berry._listeners[event_name], callback)
end

function berry.emit_event(event_name, ...)
    if not berry._listeners or not berry._listeners[event_name] then
        return
    end

    for _, callback in ipairs(berry._listeners[event_name]) do
        callback(...)
    end
end

berry.log("action", "Berry Core initialized")