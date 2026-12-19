-- Adapted from anserina's Substack Reader 1.0.3. These endpoints are
-- unofficial. Keep the feed and EPUB renderer independent of API changes.
local Client = require("substack_client")
local API = {}
API.__index = API

function API:new(value)
    return setmetatable({ client = Client:new(value) }, self)
end

function API:hasSession()
    return self.client.sid ~= nil
end

function API:downloadData(url)
    return self.client:fetch(url, false)
end

function API:getInbox(limit)
    return self.client:request("/reader/posts?limit=" .. limit .. "&sort=new")
end

function API:getSaved(limit)
    return self.client:request("/reader/posts?inboxType=saved&limit=" .. limit)
end

function API:getSubscriptions()
    for _, path in ipairs({ "/subscriptions", "/reader/followed_publications", "/reader/follows", "/profile" }) do
        local data, err = self.client:request(path)
        if data and (data.subscriptions or data.follows or data.publications or #data > 0) then
            return data
        end
        if err and err ~= 404 and err ~= 400 then
            return nil, err
        end
    end
    return nil, "format"
end

local function base(subdomain)
    if type(subdomain) == "string" and subdomain:match("^[a-z0-9%-]+$") then
        return "https://" .. subdomain .. ".substack.com/api/v1/posts"
    end
end

function API:getPublicationPosts(subdomain, limit)
    local root = base(subdomain)
    if not root then
        return nil, "destination"
    end
    return self.client:request(root .. "?limit=" .. limit .. "&sort=new")
end

function API:getPostByUrl(url, id, subdomain, slug)
    local candidates, seen = {}, {}
    local function add(root, value)
        value = tostring(value or "")
        if root and value:match("^[%w_%-]+$") and #value <= 300 then
            local path = root .. "/" .. value
            if not seen[path] then
                seen[path] = true
                candidates[#candidates + 1] = path
            end
        end
    end
    url = type(url) == "string" and url or ""
    local root = base(subdomain or url:match("^https://([%w%-]+)%.substack%.com/"))
    local from_url = url:match("/p/([%w_%-]+)") or url:match("/home/post/p%-(%d+)")
    add(root, slug)
    add(root, from_url)
    add("/posts", id)
    add("/reader/posts", id)
    add(root, id)
    add("/posts", slug)
    add("/posts", from_url)
    for _, path in ipairs(candidates) do
        local res, err = self.client:request(path)
        if res then
            local post = res.post or res
            if
                post.body_html
                and post.body_html ~= ""
                and (not id or not post.id or tostring(id) == tostring(post.id))
            then
                return res
            end
        elseif err ~= 404 and err ~= 400 and err ~= 422 then
            return nil, err
        end
    end
    return nil, "content"
end
return API
