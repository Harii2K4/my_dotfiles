-- persists the current mode ("normal" or "zen") across reloads, restarts and reboots
local M = {}

local dir = (os.getenv("XDG_STATE_HOME") or os.getenv("HOME") .. "/.local/state") .. "/hypr"
local path = dir .. "/mode"

function M.get()
    local f = io.open(path, "r")
    if not f then return "normal" end
    local mode = f:read("*l")
    f:close()
    return mode == "zen" and "zen" or "normal"
end

function M.set(mode)
    os.execute("mkdir -p '" .. dir .. "'")
    local f = io.open(path, "w")
    if not f then return end
    f:write(mode)
    f:close()
end

return M
