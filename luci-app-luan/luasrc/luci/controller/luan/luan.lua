-- LuCI controller for Luan multi-tenant site hosting platform
module("luci.controller.luan.luan", package.seeall)

function index()
    entry({"admin", "services", "luan"}, cbi("luan"), _("Luan"), 60).dependent = true
    entry({"admin", "services", "luan", "logs"}, template("luan/logs"), _("Logs"), 61).dependent = true
    entry({"admin", "services", "luan", "action"}, call("luan_action"), nil).leaf = true
end

function luan_action()
    local action = luci.http.formvalue("action")
    local sys = require "luci.sys"
    local http = require "luci.http"

    if action == "start" then
        sys.call("/etc/init.d/luan start")
        http.prepare_content("application/json")
        http.write_json({ result = "started" })
    elseif action == "stop" then
        sys.call("/etc/init.d/luan stop")
        http.prepare_content("application/json")
        http.write_json({ result = "stopped" })
    elseif action == "restart" then
        sys.call("/etc/init.d/luan restart")
        http.prepare_content("application/json")
        http.write_json({ result = "restarted" })
    elseif action == "status" then
        local running = sys.call("pgrep -f '/usr/bin/fan.*core.lua' >/dev/null 2>&1") == 0
        http.prepare_content("application/json")
        http.write_json({ running = running })
    else
        http.status(400, "Bad Request")
        http.prepare_content("application/json")
        http.write_json({ error = "invalid action" })
    end
end
