local JSON = require("json")

local SubstackUtils = {}

function SubstackUtils.readJSON(path)
    local f = io.open(path, "r")
    if not f then
        return nil
    end
    local content = f:read("*all")
    f:close()
    local ok, decoded = pcall(JSON.decode, content)
    return ok and decoded or nil
end

-- A full disk should leave the last good list intact.
function SubstackUtils.saveJSON(path, data)
    local encoded, bytes = pcall(JSON.encode, data)
    if not encoded or type(bytes) ~= "string" then
        return false
    end
    local temp = path .. ".part"
    local f = io.open(temp, "wb")
    if not f then
        return false
    end
    local written = f:write(bytes)
    local closed = f:close()
    if written and closed and os.rename(temp, path) then
        return true
    end
    os.remove(temp)
    return false
end

function SubstackUtils.read_txt(path)
    local f = io.open(path, "r")
    if not f then
        return nil
    end
    local content = f:read("*all")
    f:close()
    return (content:gsub("^%s+", ""):gsub("%s+$", ""))
end

function SubstackUtils.get_ordinal(n)
    local last_digit = n % 10
    if n >= 11 and n <= 13 then
        return "th"
    end
    if last_digit == 1 then
        return "st"
    end
    if last_digit == 2 then
        return "nd"
    end
    if last_digit == 3 then
        return "rd"
    end
    return "th"
end

local months = {
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
}

function SubstackUtils.format_date(iso_date)
    if not iso_date or iso_date == "" then
        return nil
    end
    local y, m, d = string.match(iso_date, "^(%d+)-(%d+)-(%d+)")
    if not y or not m or not d then
        return nil
    end
    y, m, d = tonumber(y), tonumber(m), tonumber(d)
    if not months[m] or d < 1 or d > 31 then
        return nil
    end
    return string.format("%d%s %s %d", d, SubstackUtils.get_ordinal(d), months[m], y)
end

function SubstackUtils.get_pub_name(post)
    local p = post.post or post
    local url = p.canonical_url or p.url or post.canonical_url or post.url
    if type(url) ~= "string" then
        return "Substack"
    end
    return url:gsub("^https?://", ""):gsub("^www%.", ""):match("^([^/]+)") or "Substack"
end
return SubstackUtils
