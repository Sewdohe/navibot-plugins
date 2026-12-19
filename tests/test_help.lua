dofile("harness.lua")
local function check(c, m) if not c then error("FAIL: "..m) end print("ok  "..m) end
CUR="economy"; navi.create_slash("pay","Send money",{},function() end); navi.create_slash("balance","Check balance",{},function() end)
CUR="leveling"; navi.create_slash("rank","Your rank",{},function() end)
load_plugin(PLUGIN, "help")
local out
local function run(args) out=nil; navi.slash_commands.help.callback({ args = args,
  reply = function(m) out = { text = m } end, reply_embed = function(e, eph) out = { e = e, eph = eph } end }) end
run({})
local all = {}; for _, f in ipairs(out.e.fields) do all[#all+1] = f.name .. ":" .. f.value end
local s = table.concat(all, "|")
check(s:find("/economy pay", 1, true) and s:find("/economy balance", 1, true), "multi-command plugin shown as subcommands")
check(s:find("`/rank`", 1, true) and not s:find("/leveling rank", 1, true), "single-command plugin shown top-level")
check(out.eph == true, "help reply is ephemeral")
run({ plugin = "Leveling" }); check(#out.e.fields == 1 and out.e.fields[1].name == "Leveling", "plugin filter (case-insensitive)")
run({ plugin = "nope" }); check(out.text and out.text:find("nope"), "unknown plugin gets a clear message")
