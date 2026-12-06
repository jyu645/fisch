-- Validate persisted UI data without relying on executor or Roblox APIs.
local Profile = {}
local function finite(n)
    return type(n) == "number" and n == n and n ~= math.huge and n ~= -math.huge
end
function Profile.normalize(value)
    if type(value) ~= "table" or value.version ~= 1 then return nil, "Unsupported profile version" end
    if not finite(value.width) or not finite(value.height) or type(value.search) ~= "string" then return nil, "Invalid profile fields" end
    return {version = 1, width = math.clamp(value.width, 500, 1100), height = math.clamp(value.height, 330, 800), search = string.sub(value.search, 1, 100)}
end
function Profile.save(storage, encode, data)
    if type(storage) ~= "function" or type(encode) ~= "function" then return false, "Profile saving unavailable" end
    local clean, err = Profile.normalize(data)
    if not clean then return false, err end
    local ok, result = pcall(function() storage("WRATH_FISCH_profile.json", encode(clean)) end)
    if not ok then return false, tostring(result) end
    return true
end
function Profile.load(storage, decode)
    if type(storage) ~= "function" or type(decode) ~= "function" then return nil, "Profile loading unavailable" end
    local ok, result = pcall(function() return decode(storage("WRATH_FISCH_profile.json")) end)
    if not ok then return nil, "Profile could not be read or decoded" end
    return Profile.normalize(result)
end
return Profile
