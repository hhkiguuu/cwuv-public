-- CWUV HUB | Public Loader
if _G.CWUV_LOADER then return end
_G.CWUV_LOADER = true

local HttpService = game:GetService("HttpService")
local Analytics = game:GetService("RbxAnalyticsService")

-- CONFIG
local PROXY = "https://cwuv-proxy-production.up.railway.app/load"
local KEY = "CWUV-KEY-1"
local HWID = Analytics:GetClientId()
local SECRET = "CWUV_SECRET_123"

local function decrypt(b64)
    local data = HttpService:Base64Decode(b64)
    local out = {}
    for i = 1, #data do
        out[i] = string.char(
            bit32.bxor(
                data:byte(i),
                SECRET:byte((i - 1) % #SECRET + 1)
            )
        )
    end
    return table.concat(out)
end

local res = HttpService:RequestAsync({
    Url = PROXY,
    Method = "POST",
    Headers = { ["Content-Type"] = "application/json" },
    Body = HttpService:JSONEncode({
        key = KEY,
        hwid = HWID
    })
})

if not res.Success then
    return warn("CWUV HUB: Proxy error")
end

-- Kill switch check
if res.Body == "KILL" then
    return warn("CWUV HUB: Disabled by developer")
end

loadstring(decrypt(res.Body))()
