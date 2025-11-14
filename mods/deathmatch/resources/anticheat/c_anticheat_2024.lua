-- credits for a bunch of this go to the xoop team, big up to those guys for bringing open source cheat protection to us all

function sendServerKickBanFromClient(ban, reason)
	triggerServerEvent("anticheat:receiveBanOrKickFromClient", localPlayer, ban, reason)
end

addDebugHook("preFunction", function(sourceResource, functionName, isAllowedByACL, luaFilename, luaLineNumber, ... )
	if sourceResource == getThisResource()  then return end
 
	return "skip"
end, {"addDebugHook"})

addEventHandler("onClientResourceStop", resourceRoot, function(_ARG_0_)
	if string.lower(getResourceName(_ARG_0_)) == string.lower(getThisResource().name) then
		sendServerKickBanFromClient(true, "STOP ANTICHEAT")
	end
end)

function clientCheatScan()
	if isWorldSpecialPropertyEnabled("aircars") then
		sendServerKickBanFromClient(true, "AIRCARS")
	end
	
	if isWorldSpecialPropertyEnabled("hovercars") then
		sendServerKickBanFromClient(true, "HOVERCARS")
	end
	
	if isWorldSpecialPropertyEnabled("extrabunny") then
		sendServerKickBanFromClient(true, "EXTRA BUNNY")
	end
	
	if isWorldSpecialPropertyEnabled("extrajump") then
		sendServerKickBanFromClient(true, "EXTRA JUMP")
	end
	
	if getGameSpeed() > 1 then 
		sendServerKickBanFromClient(true, "GAMESPEED CHEAT")
	end
	
	if (doesPedHaveJetPack(localPlayer)) then
		sendServerKickBanFromClient(true, "JETPACK CHEAT")
	end
	
	local vehicle = getPedOccupiedVehicle(localPlayer)
	if vehicle then
		if (Vector3(getElementVelocity(vehicle)) * 180).length > 500 then
			sendServerKickBanFromClient(true, "CAR SPEED MORE THEN 500")
		end
	--[[else
		if getPedMoveState(localPlayer) ~= "fall" and (Vector3(getElementVelocity(localPlayer)) * 50).length > 15 and not getElementData(localPlayer, "superman:flying") then
			sendServerKickBanFromClient(true, "SPEED CHEAT")
		end]]
	end
end
setTimer(clientCheatScan, 1000, 0)

-- don't edit here
function CheckLuaFile(FileName)
	if type(FileName:find(".lua")) == "nil" and FileName ~= "[string \"...\"]" and FileName ~= "[string \"?\"]" then
		--sendServerKickBanFromClient(true, "LUA EXECUTE")
		return true
	end
	
	return false
end
DebugHook = addDebugHook("preFunction", function(_ARG_0_,_ARG_1_, _ARG_2_, _ARG_3_, _ARG_4_, ...)
  if CheckLuaFile(_ARG_3_) then
    return "skip"
  end
end,{"addDebugHook","removeDebugHook","triggerServerEvent"})
if not DebugHook then
  sendServerKickBanFromClient(false, "DEBUGHOOK SKIP")
end

-- list of blocked functions
local blockedFunctions = {
  'outputChatBox',
  'getAllElementData',
  'function',
  'triggerEvent',
  'triggerClientEvent',
  'triggerServerEvent',
  'setElementData',
  'addEvent',
  'addEventHandler',
  'addDebugHook',
  'createExplosion',
  'createProjectile',
  'setElementPosition',
  'createVehicle',
  'setElementHealth',
  'setPedArmor',
}

-- anti loadstring
addDebugHook("preFunction", function(sourceResource, functionName, isAllowedByACL, luaFilename, luaLineNumber, ...)
  if isAllowedByACL or CheckLuaFile(luaFilename) then return end
  
  -- i may add something to save it like the original guys Xoop used
  
  sendServerKickBanFromClient(true, "LUA INJECTOR")
  
  return "skip"
end, {"loadstring", "pcall", "load"})

loadstring(exports.dgs:dgsImportFunction())()

addEventHandler("onDgsTextChange", root, function()
	local text = dgsGetText(source)
	local injecting = false
	for _, v in ipairs(blockedFunctions) do
		if (string.find(text,v)) then 
			injecting = true
		end
	end
	
	if (injecting == true) then
		sendServerKickBanFromClient(true, "LUA INJECTOR DGS")

		cancelEvent()
	end
end)

addEventHandler("onClientGUIChanged", root, function(element) 
	local text = guiGetText(element)
	local injecting = false
	for _, v in ipairs(blockedFunctions) do
		if (string.find(text,v)) then 
			injecting = true
		end
	end
	
	if (injecting == true) then
		sendServerKickBanFromClient(true, "LUA INJECTOR GUI")

		cancelEvent()
	end
end)

addEventHandler("onClientPaste", root, function(text)
	for index , MethodBlock in ipairs(blockedFunctions) do
		if text:find(MethodBlock) then
			sendServerKickBanFromClient(false, "PASTED LUA")
		end
	end
end)

addEventHandler("onClientVehicleExplode", getRootElement(), cancelEvent)