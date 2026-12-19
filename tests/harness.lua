-- Usage: lua5.4 tests/test_<plugin>.lua <path-to-NaviBot>/core/events.lua plugins/<plugin>.lua
-- Minimal mock of the navi API for running catalog plugins outside Discord.
CORE, PLUGIN = arg[1], arg[2]
sent, replies, db = {}, {}, {}
navi = { log = { info=function() end, warn=function(m) print("WARN "..m) end, error=print },
  slash_commands = {}, listeners = {} }
function navi.register_config(p, schema) for _,f in ipairs(schema) do if f.default ~= nil then db["config:"..p..":"..f.key]=tostring(f.default) end end end
navi.db = { get=function(k) return db[k] end, set=function(k,v) db[k]=tostring(v) end,
  get_list=function(k) return LISTS and LISTS[k] or {} end }
function navi.send_message(ch, e) table.insert(sent, {ch=ch, e=e}) end
function navi.create_slash(n, d, o, f) navi.slash_commands[n] = {description=d, callback=f, _plugin=CUR, options=o} end
function navi.register(f) table.insert(navi.listeners, f) end
dofile(CORE)
function load_plugin(path, name) CUR=name; dofile(path) end
