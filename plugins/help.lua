-- Help: /help lists every slash command the installed plugins registered.
navi.log.info("Loading Help Plugin")

local HELP_COLOR = 0x5865F2

-- Mirrors how the engine registers commands: a plugin with one command gets
-- a top-level /name; a plugin with several gets /plugin <name> subcommands.
local function help_collect()
    local by_plugin, counts = {}, {}
    for name, data in pairs(navi.slash_commands or {}) do
        local plugin = data._plugin or "other"
        by_plugin[plugin] = by_plugin[plugin] or {}
        table.insert(by_plugin[plugin], { name = name, desc = data.description or "" })
        counts[plugin] = (counts[plugin] or 0) + 1
    end
    local plugins = {}
    for plugin, cmds in pairs(by_plugin) do
        table.sort(cmds, function(a, b) return a.name < b.name end)
        table.insert(plugins, plugin)
    end
    table.sort(plugins)
    return plugins, by_plugin, counts
end

local function help_title(s)
    return (s:gsub("_", " "):gsub("^%l", string.upper))
end

navi.create_slash("help", "List every command this bot has", {
    { name = "plugin", description = "Only show one plugin's commands", type = "string", required = false },
}, function(ctx)
    local filter = ctx.args.plugin and ctx.args.plugin:lower() or nil
    local plugins, by_plugin, counts = help_collect()
    local fields, total = {}, 0

    for _, plugin in ipairs(plugins) do
        if filter == nil or plugin:lower() == filter then
            local lines = {}
            for _, cmd in ipairs(by_plugin[plugin]) do
                local usage = counts[plugin] > 1 and ("/" .. plugin .. " " .. cmd.name) or ("/" .. cmd.name)
                table.insert(lines, "`" .. usage .. "` " .. cmd.desc)
                total = total + 1
            end
            local value = table.concat(lines, "\n")
            if #value > 1020 then value = value:sub(1, 1017) .. "…" end
            -- Discord allows at most 25 fields per embed.
            if #fields < 25 then table.insert(fields, { name = help_title(plugin), value = value }) end
        end
    end

    if total == 0 then
        ctx.reply(filter and ("No plugin named **" .. filter .. "** has commands.") or "No commands are registered.", true)
        return
    end

    ctx.reply_embed({
        title = "📖 Commands",
        description = total .. " commands across " .. #fields .. " plugins. Use `/help plugin:<name>` to narrow it down.",
        color = HELP_COLOR,
        fields = fields,
    }, true)
end)
