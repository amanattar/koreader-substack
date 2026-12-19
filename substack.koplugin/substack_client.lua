-- Network transport for the unofficial Substack API. Never log headers, URLs
-- or response bodies. Limit each response before buffering it on an e-reader.
local http = require("socket.http")
local https = require("ssl.https")
local JSON = require("json")
local Client = {}
Client.__index = Client

function Client:new(value)
    local sid = type(value) == "string" and value:gsub("^substack%.sid=", "") or ""
    if sid == "" or #sid > 8192 or sid:find('[%c%s;,"\\]') or sid:find("=[^=]") then
        sid = nil
    end
    return setmetatable({ sid = sid }, self)
end

-- LuaSec verifies the trust chain with KOReader's CA bundle. Also verify the
-- requested DNS name before LuaSocket can send the HTTP request and headers.
local function matches(cert, host)
    local san = cert and cert:extensions()["2.5.29.17"]
    local suffix = host:match("^[^.]+%.([^.]+%..+)$")
    for _, dns in ipairs(san and san.dNSName or {}) do
        dns = dns:lower()
        if dns == host or (suffix and dns == "*." .. suffix) then
            return true
        end
    end
    return false
end

local function tls(expected)
    return function()
        local c = https.tcp({
            verify = "peer",
            cafile = "data/ca-bundle.crt",
            options = { "all", "no_sslv2", "no_sslv3", "no_tlsv1", "no_tlsv1_1" },
        })()
        local handshake = c.connect
        function c:connect(host, port)
            if host ~= expected or tonumber(port) ~= 443 then
                return nil, "Unexpected destination"
            end
            local ok, err = handshake(self, host, port)
            if not ok then
                return nil, err
            end
            if not matches(self.sock:getpeercertificate(), expected) then
                return nil, "Certificate mismatch"
            end
            return 1
        end
        return c
    end
end

local function parse(url, api)
    if type(url) ~= "string" or #url > 8192 or url:find("[%c%s\\]") then
        return
    end
    local host, path = url:match("^https://([a-z0-9.%-]+)(/.*)$")
    if not host then
        return
    end
    local substack = host == "substack.com" or host:match("^[a-z0-9%-]+%.substack%.com$")
    if api then
        if substack and path:match("^/api/v1/") then
            return host
        end
    elseif
        substack
        or host == "substackcdn.com"
        or host:match("^[a-z0-9%-]+%.substackcdn%.com$")
        or host == "substack-post-media.s3.amazonaws.com"
    then
        return host
    end
end

local function get(url, host, headers, limit)
    local chunks, length = {}, 0
    local function sink(chunk)
        if chunk then
            length = length + #chunk
            if length > limit then
                return nil, "Response too large"
            end
            chunks[#chunks + 1] = chunk
        end
        return 1
    end
    local old = https.TIMEOUT
    https.TIMEOUT = 10
    local ok, res, code, response = pcall(http.request, {
        url = url,
        headers = headers,
        redirect = false,
        method = "GET",
        create = tls(host),
        sink = sink,
    })
    https.TIMEOUT = old
    if length > limit then
        return nil, "size"
    end
    if not ok or not res then
        return nil, "connection"
    end
    if code == 200 then
        return table.concat(chunks)
    end
    return nil, code, response and response.location
end

function Client:fetch(url, api)
    if http.PROXY then
        return nil, "proxy"
    end
    local headers = { ["User-Agent"] = "KOReader/SubstackNative", ["Accept-Encoding"] = "identity" }
    if api then
        if not self.sid then
            return nil, "session"
        end
        headers.Cookie = "substack.sid=" .. self.sid
        headers.Accept = "application/json"
    end
    -- Authenticated requests never follow redirects. Artwork has its own
    -- allowlist, gets a fresh header table and never receives the session.
    for _ = 1, 4 do
        local host = parse(url, api)
        if not host then
            return nil, "destination"
        end
        local body, err, location = get(url, host, headers, api and 6 * 1024 * 1024 or 2 * 1024 * 1024)
        if body then
            return body
        end
        if
            api
            or not location
            or not ({ [301] = true, [302] = true, [303] = true, [307] = true, [308] = true })[err]
        then
            return nil, err
        end
        if location:match("^/[^/]") then
            location = "https://" .. host .. location
        end
        url = location
    end
    return nil, "redirect"
end

function Client:request(path)
    if path:sub(1, 1) == "/" then
        path = "https://substack.com/api/v1" .. path
    end
    local data, err = self:fetch(path, true)
    if not data then
        return nil, err
    end
    local ok, parsed = pcall(JSON.decode, data)
    if ok and type(parsed) == "table" and not parsed.error then
        return parsed
    end
    return nil, "format"
end

return Client
