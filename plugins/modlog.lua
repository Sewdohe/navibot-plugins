-- Mod Log: posts message edits, deletes, joins and leaves to a staff channel.
-- Requires NaviBot v1.2.0+ (member_leave / message_edit / message_delete events).
navi.log.info("Loading Mod Log Plugin")

navi.register_config("modlog", {
    { key = "log_channel",  name = "Log Channel",     description = "Channel where mod log entries are posted",     type = "channel", default = "" },
    { key = "log_edits",    name = "Log Edits",       description = "Log edited messages (shows before and after)", type = "boolean", default = true },
    { key = "log_deletes",  name = "Log Deletes",     description = "Log deleted messages",                          type = "boolean", default = true },
    { key = "log_joins",    name = "Log Joins",       description = "Log members joining",                           type = "boolean", default = true },
    { key = "log_leaves",   name = "Log Leaves",      description = "Log members leaving",                           type = "boolean", default = true },
    { key = "ignored_channels", name = "Ignored Channels", description = "Channels whose edits and deletes are not logged", type = "list",
      item_schema = { { key = "channel_id", name = "Channel", type = "channel" } } },
})

local COLOR_EDIT, COLOR_DELETE, COLOR_JOIN, COLOR_LEAVE = 0xF1C40F, 0xE74C3C, 0x2ECC71, 0x95A5A6
local CACHE_MAX = 1000

-- Recent messages, kept in memory so deletes and edits can show the old text.
-- Cleared on reload; older messages are logged without their content.
local cache, order = {}, {}

local function enabled(key)
    local v = navi.db.get("config:modlog:" .. key)
    return v == nil or v == "true"
end

local function log_channel()
    local ch = navi.db.get("config:modlog:log_channel")
    if ch == nil or ch == "" then return nil end
    return ch
end

local function ignored(channel_id)
    for _, item in ipairs(navi.db.get_list("config:modlog:ignored_channels")) do
        if tostring(item.channel_id) == tostring(channel_id) then return true end
    end
    return false
end

-- Embed field values cap at 1024 characters.
local function clip(text)
    if text == nil or text == "" then return "*(no text)*" end
    if #text > 1000 then return text:sub(1, 1000) .. "…" end
    return text
end

local function post(embed)
    local ch = log_channel()
    if ch then navi.send_message(ch, embed) end
end

navi.on("message", function(msg)
    if msg.author_bot then return end
    local id = tostring(msg.message_id)
    if cache[id] == nil then
        table.insert(order, id)
        if #order > CACHE_MAX then cache[table.remove(order, 1)] = nil end
    end
    cache[id] = { author_id = tostring(msg.author_id), content = msg.content or "" }
end)

navi.on("message_edit", function(data)
    if not enabled("log_edits") or ignored(data.channel_id) or data.new_content == nil then return end
    local old = cache[tostring(data.message_id)]
    if old and old.content == data.new_content then return end -- embed unfurl, not a real edit
    post({
        title = "✏️ Message Edited",
        color = COLOR_EDIT,
        description = (old and ("By <@" .. old.author_id .. "> ") or "") .. "in <#" .. data.channel_id .. ">",
        fields = {
            { name = "Before", value = clip(old and old.content or "*(not in cache)*") },
            { name = "After",  value = clip(data.new_content) },
        },
    })
    if old then old.content = data.new_content end
end)

navi.on("message_delete", function(data)
    if not enabled("log_deletes") or ignored(data.channel_id) then return end
    local old = cache[tostring(data.message_id)]
    post({
        title = "🗑️ Message Deleted",
        color = COLOR_DELETE,
        description = (old and ("By <@" .. old.author_id .. "> ") or "") .. "in <#" .. data.channel_id .. ">",
        fields = { { name = "Content", value = clip(old and old.content or "*(not in cache)*") } },
    })
    cache[tostring(data.message_id)] = nil
end)

navi.on("member_join", function(data)
    if not enabled("log_joins") then return end
    post({ title = "📥 Member Joined", color = COLOR_JOIN,
           description = "<@" .. data.user_id .. "> (" .. tostring(data.username) .. ")" })
end)

navi.on("member_leave", function(data)
    if not enabled("log_leaves") then return end
    post({ title = "📤 Member Left", color = COLOR_LEAVE,
           description = "<@" .. data.user_id .. "> (" .. tostring(data.username) .. ")" })
end)
