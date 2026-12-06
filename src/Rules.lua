-- Pure decision rules. Inputs must come from a verified, authoritative adapter.
-- No game operations are performed by this module.
local Rules = {}

local function finite(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end
local function member(list, value)
    for _, candidate in ipairs(list) do if candidate == value then return true end end
    return false
end
local function normalized(value)
    return string.lower(value):gsub("%s+", " "):match("^%s*(.-)%s*$")
end
local function memberNormalized(list, value)
    local wanted = normalized(value)
    for _, candidate in ipairs(list) do
        if type(candidate) == "string" and normalized(candidate) == wanted then return true end
    end
    return false
end

function Rules.matches(fish, target)
    if type(fish) ~= "table" or type(target) ~= "table" then return false end
    if type(target.name) ~= "string" or target.name == "" then return false end
    if fish.name ~= target.name then return false end
    if type(target.mutations) ~= "table" then return false end
    if #target.mutations > 0 and (type(fish.mutation) ~= "string" or not member(target.mutations, fish.mutation)) then return false end
    if target.shiny ~= nil and (type(target.shiny) ~= "boolean" or fish.shiny ~= target.shiny) then return false end
    if target.sparkling ~= nil and (type(target.sparkling) ~= "boolean" or fish.sparkling ~= target.sparkling) then return false end
    if target.minWeight ~= nil and (not finite(target.minWeight) or target.minWeight < 0 or not finite(fish.weight) or fish.weight < target.minWeight) then return false end
    return true
end

function Rules.canSell(fish, policy)
    if type(fish) ~= "table" or type(policy) ~= "table" then return false, "Invalid data" end
    -- Unknown fields deny selling, including an unknown favorite state or mutation.
    if type(fish.favorite) ~= "boolean" or type(fish.rarity) ~= "string" or normalized(fish.rarity) == "" or type(fish.mutation) ~= "string" or normalized(fish.mutation) == "" then return false, "Missing protection data" end
    if fish.favorite then return false, "Favorite" end
    local rarity = normalized(fish.rarity)
    if rarity == "secret" or rarity == "divine secret" then return false, "Protected rarity" end
    if type(policy.allowedRarities) ~= "table" or type(policy.protectedMutations) ~= "table" then return false, "Missing policy" end
    if memberNormalized(policy.protectedMutations, fish.mutation) then return false, "Protected mutation" end
    if not memberNormalized(policy.allowedRarities, fish.rarity) then return false, "Rarity not selected" end
    return true, "Eligible for server validation"
end

function Rules.canAppraise(spent, nextCost, limit, targetReached)
    if type(targetReached) ~= "boolean" then return false, "Unknown target state" end
    if targetReached then return false, "Target reached" end
    if not finite(spent) or not finite(nextCost) or not finite(limit) or spent < 0 or nextCost < 0 or limit < 0 then return false, "Invalid budget" end
    if spent > limit or nextCost > limit - spent then return false, "Budget exceeded" end
    return true, "Eligible for server validation"
end
return Rules
