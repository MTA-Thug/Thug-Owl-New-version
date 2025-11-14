local shutdownCommand = "stopserver"

function outputMsg(msg)
	outputServerLog(">>> Server Startup >>> "..msg)
end

-- Main database resource required to start before everything else
local dbMainResourceName = "mysql"

-- Resources to startup, order is important
local resources = {
	"rightclick",
	"hud",
	"logs",

	"account",

	"admin-system",
	"donators",
	"superman",
	"report",
	"saveplayer-system",
	"chat-system",
	"grid",
	"mods",
	"realtime-system",
	"TMOwl_Logs",
	"apps",
	"map_load",
	"map_manager",
	"colorblender",
	"animation-system",
	"camera-system",
	"computers-system",
	"driveby",
	"elevator-system",
	"duty",
	"factions",
	"freecam",
	"freecam-tv",
	"gps",
	"help",
	"heligrab",
	"id-system",
	"object-system",

	"tm_speedo",
	"tm_fair_startup",
	"tm_hud",
	"tm_cursor",
	"tm_crosshair",
	"tm_controls",
	"tm_furniture",
	"tm_jetwash",
	"tm_customwheels",
	"tm_phone",
	"tm_zoomcam",
	"tm_tints",
	"tm_winch",
	"tm_bikelife",
	"tm_veh_maintenance",
	"tm_veh_realism",
	"tm_marijuana",
	"tm_illegal_trader",
	"tm_lowriders",
	"tm_drone",
	"tm_escooter",
	"tm_motorsports",
	"tm_blackjack",
	"tm_vending",
	"tm_scoreboard",
	"tm_ramps",
	"tm_restraints",
	"tm_footsfx",

	"interior_system",
	"interior_load",
	"language-system",
	"bank",
	"item-system",
	"artifacts",
	"item-world",
	"item-texture",
	"item-move",
	"gatekeepers-system",
	"job-system",
	"job-system-trucker",
	"license-system",
	"es-system",
	"pd-system",
	"mdc",
	"parachute",
	"paynspray-system",

	"realism",
	"social",
	"npc",
	"spike-system",
	"tag-system",
	"tow-system",
	"insurance",
	"gate-manager",
	"carshop-system",
	"carradio",
	"weaponcap",
	"weather-system",
	"roadblock-system",
	"glue-system",
	"dancer-system",
	"payday",
	"sittablechairs",
	"selfck-system",
	"lottery-system",
	"chance-system",
	"lsia",
	"description",
	"anti-cmdspam",
	"model-system",
	"interior-manager",
	"business-system",
	"official-interiors",
	"advertisements",
	"object-interaction",
	"texture-system",
	"announcement",
	"weapon",

	"shader_water",
	--"toll",
	"achievement",
	"clothes",
	"LSFD",
	"death",
	"interior_keypad",
	"prison-system",
	"cockpit",
	"ped-system",
	"sapt-system",
	"health-addon",
	"shader_radar",
	"customblips",
	"cargo",
	"event-system",
	"san",
	"cards",
	"clubtec",
	"fakevideo",
	"activities",
	"dynamic_lighting",
	"dynamic_lighting_flash",
	"dynamic_lighting_vehicles",
	
	"road_fixes",
	"traffic_lights",
	"servertimesync",
	"airplane",
	--"snow",
	--"shader_snow_ground",
	--"xmas",
	
	"GlenPark",
	"GlenParkGarage",
	"DMVMap",
	"JeffersonMotel",
	"road_fixes",
	"tm_ammunation",
	"Seville",
	"LSIA-Map",
	"skatepark_model",
	"Blueberry_Garage",
	"Blueberry_Bait_Shop",
	"PaloCreek-Map",
	"Montgomery-Map",
	"World-Mods",
	"metro-towing-map",
	"billboards",
	"Aztecas",
	"Aztecas-2",
	"billboards",
	"Chinatown",
	"Fishmonger",
	"Gobierno-LS",
	"GROVE-1",
	"JustPizzas",
	"MAP-ENTORNOID1",
	"MAP-FRENTEIDLEPIZZA",
	"MAP-HOSPI",
	"mapbus-taxi",
	"MapHospi",
	"objetosmeca",
	"Pizzeria",
	"tallerowl",
	
	"tm_wheelclamp",
	"tm_rope",
	"tm_lcdsigns",
	"tm_scuba",
	"tm_bmx",
	
	"tm_discord_presence",
	"tm_gym",
	
	"tm_import_dealer",
	"tm_hunger_thirst",
	"tm_fishing",
	"Fishmonger",
	"tm_action_cache",
	"tm_atmrobbery",
	"JustPizzas",
	
	"tm_gold",
	"tm_allvehiclestow",
	"tm_customparts",
}

-- Resources to shutdown only after all the rest
local shutdownLast = {
	"dgs",
	"data",
	"pool",
	"anticheat",
	"global",
	
	"vehicleplate",
	"vehicle-interiors",
	"tm_veh_fuel",
	"vehicle",
	"vehicle_manager",
	"vehicle_load",
	
	"resources",
	"datetime",
	"integration",
	"cache",
	"newmodels",
	"pAttach",
	"object_preview",
	"bans",
	dbMainResourceName,
}

local startupFirst = {
	"dgs",
	"data",
	"pool",
	"anticheat",
	"global",
	
	"vehicleplate",
	"vehicle-interiors",
	"tm_veh_fuel",
	"vehicle",
	"vehicle_manager",
	"vehicle_load",
	
	"resources",
	"datetime",
	"integration",
	"cache",
	"newmodels",
	"pAttach",
	"object_preview",
	"bans",
}

function stopEverything(executor, cmd)

	local acc = getPlayerAccount(executor)
	if not (acc and getAccountName(acc) == "Console") then
		if getElementType(executor)=="player" then
			outputServerLog(getPlayerName(executor).." (SERIAL: "..getPlayerSerial(executor).." | IP: "..getPlayerIP(executor)..") tried to use command /"..cmd)
			outputChatBox("Forbidden command! This incident was reported.", executor, 255,0,0)
		end
		return
	end

	-- save vehicles and players before shutting down
	outputMsg("STOPPING RESOURCES...")

    -- Alert online players
    for k, player in pairs(getElementsByType("player")) do
    	toggleAllControls(player, false)
    	fadeCamera(player, false, 0)
    	setElementFrozen(player, true)
    	showChat(player, false)
    	triggerClientEvent(player, "shutdown:byemsg", resourceRoot)
    end

	for k, v in ipairs(resources) do

		local foundInShutdownLast = false
		for kk,vv in ipairs(shutdownLast) do
			if v == vv then
				foundInShutdownLast = true
				break
			end
		end

		if not foundInShutdownLast then
	        local res = getResourceFromName(v)
	        if res then
	            if getResourceState(res) == "running" then
	            	if not stopResource(res) then
	            		outputMsg("'"..v.."' failed to stop")
	            	end
	            end
	        else
	        	outputMsg("'"..v.."' resource does not exist")
	        end
	    end
    end
    for k, v in ipairs(shutdownLast) do
        local res = getResourceFromName(v)
        if res then
            if getResourceState(res) == "running" then
            	if not stopResource(res) then
            		outputMsg("'"..v.."' failed to stop")
            	end
            end
        else
        	outputMsg("'"..v.."' resource does not exist")
        end
    end

    outputMsg("Server stopping finished successfully. You can now do /shutdown")
end

function resourcesStartup()
	local dbResource = getResourceFromName(dbMainResourceName)
	if not dbResource then
		return outputMsg("'"..dbMainResourceName.."' resource does not exist (FATAL)")
	end

	if not startResource(dbResource, true) then
		return outputMsg("DB CONNECTION IS NOT WORKING (FATAL)")
	end
	
	local mainStarted = false
	for k, v in ipairs(startupFirst) do
		local res = getResourceFromName(v)
		
		if res then	
			if startResource(res, true) then
				if res then
					
				else
					outputMsg("'"..v.."' resource does not exist")
				end
				
				if k == #startupFirst then
					mainStarted = true
				end
			else
				outputMsg("'"..v.."' failed to start")
			end
		else
			outputMsg("'"..v.."' resource does not exist")
		end
    end
	
	if mainStarted then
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

    setTimer(function() outputMsg("[IMPORTANT] To safely shutdown use command '"..shutdownCommand.."' in console") end, 30000, 1)

	addCommandHandler(shutdownCommand, stopEverything)
end
addEventHandler("onResourceStart", resourceRoot, resourcesStartup)
