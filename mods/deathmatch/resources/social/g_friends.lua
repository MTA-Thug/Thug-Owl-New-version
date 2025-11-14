function formatTimeString(time, unit)
    if time == 0 then
        return ""
    end
    return time .. " " .. unit .. (time ~= 1 and "s" or "")
end

function formatTimeInterval(seconds)
    if type(seconds) ~= "number" then
        return seconds
    end
    
    seconds = now() - seconds
    if seconds < 0 then
        return seconds
    end
    
    if seconds < 60 then
        return formatTimeString(seconds, "segundo")
    end
    
    local minutes = math.floor(seconds / 60)
    if minutes < 60 then
        return formatTimeString(minutes, "minuto") .. " " .. formatTimeString(seconds - minutes * 60, "segundo")
    end
    
    local hours = math.floor(minutes / 60)
    if hours < 48 then
        return formatTimeString(hours, "hora") .. " " .. formatTimeString(minutes - hours * 60, "minuto")
    end
    
    local days = math.floor(hours / 24)
    return formatTimeString(days, "día")
end

--[[ Debug Overkill
function toJSONx(t)
    for k, v in ipairs(t) do
        if isElement(v) then
            t[k] = tostring(v)
        end
    end
    return toJSON(t)
end

local aeh = addEventHandler
function addEventHandler(a, b, c, ...)
    return aeh(a, b, function(...)
        if a ~= "onClientRender" then
            outputChatBox(a .. ":" .. toJSONx({...}), localPlayer and 255, localPlayer and 0, localPlayer and 0)
        end
        c(...)
    end, ...)
end
]]
-- sea lo que sea, hombre. ¡Las cadenas de texto no son geniales! ¡Aún menos decir, cadenas vacías!
local ged = getElementData
function getElementData(a, b, ...)
    if isElement(a) then
        local v = ged(a, b, ...)
        if b == "account:id" then
            if v == "" then
                return false
            else
                return tonumber(v)
            end
        end
        return v
    end
end
