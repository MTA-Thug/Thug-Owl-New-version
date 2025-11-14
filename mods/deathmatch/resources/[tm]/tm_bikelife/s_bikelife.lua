local mysql = exports["mysql"]

function setMyBLAccessOnSpawn()
	-- we gonna delay it for 1 sec to make sure everything gets set like dbid etc
	local thePlayer = source
	
	setTimer(function(thePlayer)
		local dbid = getElementData(thePlayer, "dbid")
		local loggedin = getElementData(thePlayer, "loggedin")
		
		if dbid and loggedin and loggedin == 1 then
			local setAccess = false
			
			local accessCheck = mysql:query("SELECT blaccess FROM `characters` WHERE `id`='" .. dbid .. "' LIMIT 1")
			if (mysql:num_rows(accessCheck) > 0) then
				local i = 1
				while true do
					local row = mysql:fetch_assoc(accessCheck)
					if not row then break end
					
					exports['anticheat']:changeProtectedElementDataEx(thePlayer, "bikelife:access", tonumber(row.blaccess), true)
					setAccess = true
				end
			end
			
			if not setAccess then
				exports['anticheat']:changeProtectedElementDataEx(thePlayer, "bikelife:access", 0, true)
			end
		end
	end, 1000, 1, thePlayer)
end
addEventHandler("onPlayerSpawn", root, setMyBLAccessOnSpawn)

function doWheelieAnimationServer(thePlayer, animType)
	if thePlayer and animType then
		local x, y, z = getElementPosition(thePlayer)
		
		local switchCol = createColSphere(x, y, z, 100)
		local playersShowAnim = getElementsWithinColShape(switchCol, "player")
		
		if playersShowAnim then
			for _, players in ipairs (playersShowAnim) do -- use a generic for loop to step through each player
				triggerClientEvent(players, "setPlayerWheelieAnimation", players, thePlayer, animType, animType, 1000, false, false, false, true)
			end
		end
		
		destroyElement(switchCol)
	end
end
addEvent("doWheelieAnimationServer", true)
addEventHandler("doWheelieAnimationServer", root, doWheelieAnimationServer)

function cancelWheelieTrick(thePlayer)
	if thePlayer then
		for k, v in pairs(getElementsByType("player")) do
			triggerClientEvent(v, "sendBackTrickCancellation", v, thePlayer)
		end
	end
end
addEvent("cancelWheelieTrick", true)
addEventHandler("cancelWheelieTrick", root, cancelWheelieTrick)

if bikeLifeRequireAccess then
	function ensureBLAccessColumnExists()
		local db = exports.mysql:getConn('mta_owl')
		
		local query = dbQuery(db, "DESCRIBE characters")
		local result = dbPoll(query, -1)

		local hasBlaccess = false

		for _, row in ipairs(result) do
			if row.Field == "blaccess" then
				hasBlaccess = true
			end
		end

		if not hasBlaccess then
			dbExec(db, "ALTER TABLE characters ADD COLUMN blaccess INT(1) DEFAULT 0")
			
			outputDebugString("[TM_BIKELIFE] Created 'blaccess' column in 'characters' MySQL Table.")
		end
	end
	addEventHandler("onResourceStart", resourceRoot, ensureBLAccessColumnExists)
	
	
function setPlayerBikeLifeAccess(thePlayer, commandName, targetPlayerName, state)
	if exports["integration"]:isPlayerLeadAdmin(thePlayer) then
		if not targetPlayerName or not state then
			outputChatBox("SINTAXIS: /" .. commandName .. " [Apodo Parcial del Jugador] [Estado 0-1 (0=No, 1=Sí)]", thePlayer, 255, 194, 14)
			return
		else
			local targetPlayer, targetPlayerName = exports.global:findPlayerByPartialNick(thePlayer, targetPlayerName)
			local username = tostring(getElementData(thePlayer, "account:username"))
			
			if targetPlayer then
				local logged = getElementData(targetPlayer, "loggedin")
				local name = getPlayerName(targetPlayer):gsub("_", " ")
				
				if (logged==0) then
					outputChatBox("El jugador no ha iniciado sesión.", thePlayer, 255, 0, 0)
				elseif (logged==1) then
					local state = tonumber(state)
					if state == 1 then
						exports['anticheat']:changeProtectedElementDataEx(targetPlayer, "bikelife:access", 1, true)
						mysql:query_free("UPDATE characters SET blaccess='1' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")
						
						outputChatBox("Se te ha concedido acceso a Bike Life.", targetPlayer, 0, 255, 0)
						outputChatBox("Has concedido acceso a Bike Life a "..targetPlayerName..".", thePlayer, 255, 194, 14)
					elseif state == 0 then
						exports['anticheat']:changeProtectedElementDataEx(targetPlayer, "bikelife:access", 0, true)
						mysql:query_free("UPDATE characters SET blaccess='0' WHERE id = "..mysql:escape_string(getElementData(targetPlayer, "dbid")).." LIMIT 1")
						
						outputChatBox("Se te ha revocado el acceso a Bike Life.", targetPlayer, 0, 255, 0)
						outputChatBox("Has revocado el acceso a Bike Life a "..targetPlayerName..".", thePlayer, 255, 194, 14)
					else
						outputChatBox("SINTAXIS: /" .. commandName .. " [Apodo Parcial del Jugador] [Estado 0-1(0=No, 1=Sí)]", thePlayer, 255, 194, 14)
						return
					end
				end
			end
		end
	end
end
addCommandHandler("setblaccess", setPlayerBikeLifeAccess)
addCommandHandler("setbikelifeaccess", setPlayerBikeLifeAccess)
end