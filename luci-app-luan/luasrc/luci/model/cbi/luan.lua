-- LuCI CBI model for Luan multi-tenant site hosting platform
local sys = require "luci.sys"

m = Map("luan", translate("Luan"),
    translate("Luan is a lightweight multi-tenant site hosting platform with AI-powered code assistants, running on the LuaFan v2 runtime."))

-- Status display via template (not UCI-bound, rendered before CBI form)
local running = sys.call("pgrep -f '/usr/bin/fan.*core.lua' >/dev/null 2>&1") == 0
m:chain("luan")

-- Main configuration section
s = m:section(NamedSection, "main", "luan", translate("General Settings"))
s.anonymous = true

-- Host
o = s:option(Value, "host", translate("Listen Host"),
    translate("IP address to bind the HTTP server to. Use 0.0.0.0 for all interfaces."))
o.default = "0.0.0.0"
o.datatype = "ipaddr"
o.rmempty = false

-- Port
o = s:option(Value, "port", translate("Listen Port"),
    translate("TCP port for the Luan HTTP server (default: 8080)."))
o.default = "8080"
o.datatype = "port"
o.rmempty = false


-- Web root
o = s:option(Value, "webroot", translate("Web Root"),
    translate("Path relative to the Luan work directory for web assets."))
o.default = "web"
o.rmempty = false

-- Work directory
o = s:option(Value, "workdir", translate("Luan Work Directory"),
    translate("Absolute path for Luan files, workspaces, temporary files, and SQLite data."))
o.default = "/usr/local/share/luan"
o.rmempty = false

-- SQLite journal mode. Disabled by default for flash filesystems such as JFFS2.
o = s:option(Flag, "sqlite_wal", translate("SQLite WAL Mode"),
    translate("Enable SQLite WAL mode for better concurrent read/write performance. Recommended only for local filesystems with reliable shared mmap and locking, such as ext4, f2fs, btrfs, UBIFS, or tmpfs. Keep disabled on JFFS2, NFS, CIFS/SMB, and other network filesystems; Luan defaults to DELETE mode there and upstream can fall back automatically on WAL I/O errors."))
o.default = "0"
o.rmempty = false

-- Activation key
o = s:option(Value, "activation_key", translate("Activation Key"),
    translate("Required for the first user registration. A random key is generated on first start if empty."))
o.template = "luan/key"
o.password = true
o.rmempty = true

-- JWT secret
o = s:option(Value, "jwt_secret", translate("JWT Secret"),
    translate("Persistent secret for signing login sessions. A random value is generated on first start if empty."))
o.template = "luan/key"
o.password = true
o.rmempty = true

-- Enable/Disable
o = s:option(Flag, "enabled", translate("Enable"),
    translate("Start Luan service on boot."))
o.default = "1"
o.rmempty = false

-- Service status and actions
status = m:section(SimpleSection)
status.template = "luan/status"

return m
