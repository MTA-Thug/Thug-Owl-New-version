---------------------- SCRIPT SETUP ----------------------
loadstring(exports.dgs:dgsImportFunction())() --Import functions before

local nametags = {}
local font =  "default-bold"

function startRes()
	for key, value in ipairs(getElementsByType("player")) do
		setPlayerNametagShowing(value, false)
	end
end
addEventHandler("onClientResourceStart", resourceRoot, startRes)

function setNametagOnJoin()
	setPlayerNametagShowing(source, false)
end
addEventHandler("onClientPlayerJoin", resourceRoot, setNametagOnJoin)

function isPlayerMoving(player)
	return (not isPedInVehicle(player) and (getPedControlState(player, "forwards") or getPedControlState(player, "backwards") or getPedControlState(player, "left") or getPedControlState(player, "right") or getPedControlState(player, "accelerate") or getPedControlState(player, "brake_reverse") or getPedControlState(player, "enter_exit") or getPedControlState(player, "enter_passenger")))
end

function aimsSniper()
	return getPedControlState(localPlayer, "aim_weapon") and (getPedWeapon(localPlayer) == 34 or getPedWeapon(localPlayer) == 43)
end

function aimsAt(player)
	return getPedTarget(localPlayer) == player and aimsSniper()
end

local badges = {}
local masks = {}

local function fetchBadgeData()
	for key, value in pairs(exports['item-system']:getBadges()) do
		badges[value[1]] = { value[4][1], value[4][2], value[4][3], value[5], value.bandana or false }
	end

	masks = exports['item-system']:getMasks()
end

function initStuff(res)
	if getResourceName(res) == "item-system" then
		fetchBadgeData()
	elseif (res == getThisResource() and getResourceFromName("item-system")) then 
		setTimer(fetchBadgeData, 2500, 1)
	end
end
addEventHandler("onClientResourceStart", root, initStuff)

function getBadgeColor(player)
	for k, v in pairs(badges) do
		if getElementData(player, k) then
			return unpack(badges[k])
		end
	end
end
---------------------- SCRIPT SETUP ----------------------

---------------------- EVENTS ----------------------
-- players on resource start
addEventHandler( "onClientResourceStart", resourceRoot, 
    function ()
		reloadNametags()
    end
)

function reloadNametags()
	for k, v in pairs(getElementsByType("player")) do
		if isElementStreamedIn(v) then
			createElementNametag(v)
		end
	end
	
	for k, v in pairs(getElementsByType("ped")) do
		if isElementStreamedIn(v) then
			createElementNametag(v)
		end
	end
end

function destroyNametags()
	for k, v in pairs(nametags) do
		destroyElementNametag(k)
	end
end

local showNametagsVariable = true

function showNametags()
	showNametagsVariable = true
	
	reloadNametags()
end

function hideNametags()
	showNametagsVariable = false
	
	destroyNametags()
end

-- player on stream in
addEventHandler( "onClientElementStreamIn", root, 
    function ()
        if getElementType(source) == "player" or getElementType(source) == "ped" then
			createElementNametag(source)
        end
    end
)

-- player on stream out
addEventHandler( "onClientElementStreamOut", root, 
    function ()
        if getElementType(source) == "player" or getElementType(source) == "ped" then
			destroyElementNametag(source)
        end
    end
)

-- player enter veh
addEventHandler("onClientVehicleEnter", root,
    function(thePlayer, seat)
        createElementNametag(thePlayer)
    end
)

-- player exit veh
addEventHandler("onClientVehicleExit", root,
    function(thePlayer, seat)
        createElementNametag(thePlayer)
    end
)

-- ed tracking
function elementDataTracker(theKey, oldValue, newValue)
	if (getElementType(source) == "vehicle") then
		if not isElementStreamedIn(source) then return end -- not streamed, so fuck it
		
		if theKey == "vehicle:windowstat" then -- window state change
			for seat, player in pairs(getVehicleOccupants(source)) do
				createElementNametag(player)
			end
		end
	elseif getElementType(source) == "player" then
		if source == localPlayer then
			if theKey == "graphic_nametags" then
				if newValue == "0" then
					destroyNametags()
				else
					reloadNametags()
				end
			elseif theKey == "graphic_my_nametag" then
				if newValue == "0" then
					destroyElementNametag(localPlayer)
				else
					createElementNametag(localPlayer)
				end
			elseif theKey == "seatbelt" then
				createElementNametag(source)
			end
		else
			--screenshot:cam
			if theKey == "seatbelt" then
				createElementNametag(source)
			end
		end
	end
end
addEventHandler("onClientElementDataChange", root, elementDataTracker)

function trackDestroyElement()
	destroyElementNametag(source)
end
addEventHandler("onClientElementDestroy", root, trackDestroyElement)

function trackPlayerQuit()
	destroyElementNametag(source)
end
addEventHandler("onClientPlayerQuit", root, trackPlayerQuit)

function nickChangeHandler(oldNick, newNick)
	createElementNametag(source)
end
-- add an event handler
addEventHandler("onPlayerChangeNick", root, nickChangeHandler)

---------------------- EVENTS ----------------------

function rgbToHex(r, g, b)
    r = math.floor(r)
    g = math.floor(g)
    b = math.floor(b)
    
    if r < 0 then r = 0 elseif r > 255 then r = 255 end
    if g < 0 then g = 0 elseif g > 255 then g = 255 end
    if b < 0 then b = 0 elseif b > 255 then b = 255 end
    
    return string.format("#%02X%02X%02X", r, g, b)
end

function isPlayerNameHidden(thePlayer)
	local masked = false
	
	for key, value in pairs(masks) do
		if getElementData(thePlayer, value[1]) then
			if value[4] then
				masked = true
			end
		end
	end
	
	if masked then
		return true 
	else 
		return false 
	end
end

---------------------- FUNCTIONS ----------------------
function createElementNametag(theElement)
	if not isElementStreamedIn(theElement) then return end -- so it doesn't create it for no reason
	
	destroyElementNametag(theElement) -- do this at the top to make sure we don't have any loose stragglers
	
	if not showNametagsVariable then return end
	if getElementData(localPlayer, "loggedin") ~= 1 then return end
	if getElementData(localPlayer, "graphic_nametags") == "0" then return end
	if theElement and theElement == localPlayer then
		if getElementData(localPlayer, "graphic_my_nametag") == "0" then return end
	end
	
	if getElementType(theElement) == "player" then -- hey, maybe these will work so well that we can use them to add tags to objects? So I've added this for future support.	
		local playerName, ID = exports["global"]:getPlayerName(theElement)
		local playerName = playerName.." #888888("..ID..")"
		local tinted = false
		local windowsDown = false
				
		local zOffset = 0
		
		local r, g, b = getBadgeColor(theElement)
		if not r or (tinted and not windowsDown) then
			r, g, b = getPlayerNametagColor(theElement)
		else
			for k, v in pairs(badges) do
				local title = getElementData(theElement, k)
				if title then
					playerName = title.. "\n"..playerName
					zOffset = zOffset + 0.1
					
					break
				end
			end
		end

		local admin_duty = getElementData(theElement, "duty_admin")
		if isPlayerNameHidden(theElement) and admin_duty ~= 1 then
			local gender = tonumber(getElementData(theElement, "gender"))
			if gender == 1 then
				playerName = "Mujer desconocida"
			else
				playerName = "Hombre desconocido"
			end
			playerName = playerName.." #"..getElementData(theElement, "dbid").." #888888("..ID..")"
		end
		
		--[[ tint check ]]
		local theVehicle = getPedOccupiedVehicle(theElement)
		if theVehicle then
			if getElementData(theVehicle, "tinted") and getVehicleType(theVehicle) ~= "Bike" and getVehicleType(theVehicle) ~= "Quadbike" and getVehicleType(theVehicle) ~= "BMX" and admin_duty ~= 1 then
				tinted = true
				windowsDown = getElementData(theVehicle, "vehicle:windowstat") == 1
				
				if tinted and not windowsDown then
					if not adminOnDuty then
						playerName = "Persona desconocida (tintado)"
					end
				end
			end
			
			if getElementData(theElement, "seatbelt") then
				if not adminOnDuty then
					playerName = playerName.."\n#00FF00(Cinturón)"
					zOffset = zOffset + 0.1
				end
			end
		end
		--[[ tint check ]]
		
		local fontSize = 0.35
		if getPedOccupiedVehicle(theElement) then
			fontSize = 0.38
			zOffset = zOffset + 0.3
		end
	
		nametags[theElement] = dgsCreate3DText(0, 0, 4, playerName, tocolor(r, g, b), font, fontSize, fontSize, 25, true)
		dgsSetProperty(nametags[theElement], "canBeBlocked", {true, false, false, true, false, false, false})
		if theElement == localPlayer then
			dgsSetLayer(nametags[theElement], "bottom") --Now it is always on top
		else
			dgsSetLayer(nametags[theElement], "top")
		end
		
		dgsSetProperty(nametags[theElement], "fadeDistance", 20)
		dgsSetProperty(nametags[theElement], "shadow", {0.07, 0.07, tocolor(0, 0, 0, 100), true})

		dgs3DTextAttachToElement(nametags[theElement], theElement, 0, 0, 1 + zOffset)
		
		setElementData(theElement, "nametag:offset", zOffset, true)
	elseif getElementType(theElement) == "ped" then
		local pedName = getElementData(theElement, "ped:name") and tostring(getElementData(theElement, "ped:name")):gsub("_", " ") or getElementData(theElement, "name") and tostring(getElementData(theElement, "name")):gsub("_", " ") or ""
		local zOffset = 0
		
		if pedName and pedName ~= "" then
			local fontSize = 0.35
			if getPedOccupiedVehicle(theElement) then
				fontSize = 0.38
				zOffset = zOffset + 0.3
			end
			
			nametags[theElement] = dgsCreate3DText(0, 0, 4, ""..pedName.." #FF0000(NPC)", tocolor(255, 255, 255), font, fontSize, fontSize, 25, true)
			dgsSetProperty(nametags[theElement], "canBeBlocked", {true, false, false, true, false, false, false})
			dgsSetProperty(nametags[theElement], "fadeDistance", 20)
			dgsSetProperty(nametags[theElement], "shadow", {0.07, 0.07, tocolor(0, 0, 0, 100), true})

			dgs3DTextAttachToElement(nametags[theElement], theElement, 0, 0, 1 + zOffset)
		end
	end
end
addEvent("createElementNametagEvent", true)
addEventHandler("createElementNametagEvent", root, createElementNametag)

function destroyElementNametag(theElement)
	if nametags[theElement] then
		local playerName = exports["global"]:getPlayerName(theElement) or "Element"
		--outputDebugString("Destroyed nametag for "..playerName.."")
		if isElement(nametags[theElement]) then
			destroyElement(nametags[theElement])
		end
		
		nametags[theElement] = nil
	end
	
	--[[if admIcons[theElement] then
		if isElement(admIcons[theElement]) then
			destroyElement(admIcons[theElement])
		end
		
		admIcons[theElement] = nil
	end]]
end
---------------------- FUNCTIONS ----------------------

local nametagColorTimers = {}
function damageNametagColor(attacker, weapon, bodypart, loss)
	if loss and loss > 1 then
		if nametags[source] and isElement(nametags[source]) then
			dgsSetProperty(nametags[source], "color", tocolor(255, 0, 0))
			
			if nametagColorTimers[source] and isTimer(nametagColorTimers[source]) then
				killTimer(nametagColorTimers[source]) 
				nametagColorTimers[source] = nil
			end
			
			local thePlayer = source
			nametagColorTimers[source] = setTimer(function(thePlayer)
				if nametags[thePlayer] and isElement(nametags[thePlayer]) then
					local r, g, b = getBadgeColor(thePlayer)
					if not r then
						r, g, b = getPlayerNametagColor(thePlayer)
					end
					
					dgsSetProperty(nametags[thePlayer], "color", tocolor(r, g, b))
				end
			end, 300, 1, thePlayer)
		end
	end
end
addEvent("onClientPlayerBleed", true)
addEventHandler("onClientPlayerBleed", root, damageNametagColor)
addEventHandler("onClientPlayerDamage", root, damageNametagColor)