-- Thank you Nando for the base of this startup script :)

function outputMsg(msg)
	outputServerLog(">>> TMTMTL Motorsports Startup >>> "..msg)
end

local resources = {
	"tm_motorsports_drag",
	"tm_motorsports_drift",
	"tm_motorsports_map",
}

function stopEverything()
	for k, v in ipairs(resources) do
        local res = getResourceFromName(v)
        if res then
            if not stopResource(res, true) then -- stop persistent
            	outputMsg("'"..v.."' failed to stop")
            end
        else
        	outputMsg("'"..v.."' resource does not exist")
        end
    end
end
addEventHandler("onResourceStop", resourceRoot, stopEverything)

function resourcesStartup()
	for k, v in ipairs(resources) do
        local res = getResourceFromName(v)
        if res then
            if not startResource(res, true) then -- start persistent
            	outputMsg("'"..v.."' failed to start")
            end
        else
        	outputMsg("'"..v.."' resource does not exist")
        end
    end
end
addEventHandler("onResourceStart", resourceRoot, resourcesStartup)
