-- M0 experiment only. Pair a small test value with an exact native snapshot.
-- Keep these private copies outside Git. This module never writes a .sav file.
local M = {}

local function read(path)
    local f = io.open(path, "rb")
    if not f then return nil end
    local bytes = f:read("a")
    f:close()
    return bytes
end

function M.capture(path, hull, value)
    local bytes = assert(read(path), "missing save")
    assert(#bytes > 0 and hull:match("^%x+$") and value:match("^%w+$"))
    return "SY1\n" .. hull .. "\n" .. value .. "\n" .. bytes
end

function M.restore(path, hull, record)
    if not record then return nil, "unpaired" end
    if record:sub(1, 4) ~= "SY1\n" then return nil, "unknown schema" end
    local id, value, start = record:match("^SY1\n(%x+)\n(%w+)\n()")
    if not start or start > #record then return nil, "incomplete" end
    if id ~= hull then return nil, "different hull" end
    if read(path) ~= record:sub(start) then return nil, "different snapshot" end
    return value
end

-- Write only a new named checkpoint in a private lab. Keep the previous pair.
function M.store(target, record)
    assert(target:match("%.syprobe$") and not read(target), "choose a new checkpoint")
    local f = assert(io.open(target .. ".part", "wb"))
    assert(f:write(record))
    assert(f:close())
    assert(os.rename(target .. ".part", target))
end

function M.load(target)
    return read(target)
end

return M
