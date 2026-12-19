dofile("harness.lua")
load_plugin(PLUGIN, "modlog")
db["config:modlog:log_channel"] = "999"
local function check(c, m) if not c then error("FAIL: "..m) end print("ok  "..m) end
on_message({ message_id = 11, author_id = 42, content = "hello there", channel_id = 7 })
on_message_edit({ message_id = "11", channel_id = "7", new_content = "hello edited" })
check(#sent == 1 and sent[1].e.fields[1].value == "hello there" and sent[1].e.fields[2].value == "hello edited", "edit shows before and after")
on_message_edit({ message_id = "11", channel_id = "7", new_content = "hello edited" })
check(#sent == 1, "unchanged edit (embed unfurl) is not logged")
on_message_delete({ message_id = "11", channel_id = "7" })
check(#sent == 2 and sent[2].e.fields[1].value == "hello edited" and sent[2].e.description:find("<@42>"), "delete shows last content and author")
on_message_delete({ message_id = "55", channel_id = "7" })
check(sent[3].e.fields[1].value == "*(not in cache)*", "uncached delete still logged")
on_member_join(1, "newbie", "g"); on_member_leave({ user_id = "1", username = "newbie" })
check(sent[4].e.title:find("Joined") and sent[5].e.title:find("Left"), "join and leave logged")
db["config:modlog:log_deletes"] = "false"; on_message_delete({ message_id = "56", channel_id = "7" })
check(#sent == 5, "disabled deletes are not logged")
LISTS = { ["config:modlog:ignored_channels"] = { { channel_id = "8" } } }
db["config:modlog:log_edits"] = "true"; on_message({ message_id = 12, author_id = 42, content = "a", channel_id = 8 })
on_message_edit({ message_id = "12", channel_id = "8", new_content = "b" })
check(#sent == 5, "ignored channel is not logged")
db["config:modlog:log_channel"] = ""; on_member_join(2, "x", "g")
check(#sent == 5, "no log channel means nothing posted")
for i = 1, 1100 do on_message({ message_id = 1000 + i, author_id = 1, content = "m", channel_id = 7 }) end
db["config:modlog:log_channel"] = "999"; db["config:modlog:log_deletes"] = "true"
on_message_delete({ message_id = "1001", channel_id = "7" })
check(sent[6].e.fields[1].value == "*(not in cache)*", "cache is bounded (oldest evicted)")
