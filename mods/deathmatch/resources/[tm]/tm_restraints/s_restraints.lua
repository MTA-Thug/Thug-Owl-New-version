currentBlindfolds = {}
currentHandcuffs = {}

-- make it startup onResourceStart too

function processPlayerRestraints(thePlayer)
	local restraintID = getElementData(thePlayer, "restrainedObj")
	local blindfold = getElementData(thePlayer, "blindfold")
	
	if restraintID and tonumber(restraintID) == handcuffItemID then
		local obj = createObject(1337, 0, 0, 0)
		currentHandcuffs[thePlayer] = obj
		setElementData(obj, "objectID", handcuffModelID, true)
		setObjectScale(obj, 1.5)
		exports.pAttach:attach(obj, thePlayer, "right-wrist", -0.03, 0.05, 0, 0, 90, 0)
	elseif restraintID and tonumber(restraintID) == ropeItemID then
		local obj  = createObject(1337, 0, 0, 0)
		currentHandcuffs[thePlayer] = obj
		setElementData(obj, "objectID", ropeModelID, true)
		setObjectScale(obj, 1.5)
		exports.pAttach:attach(obj, thePlayer, "right-wrist", -0.03, 0.05, 0, 0, 90, 0)
	elseif currentHandcuffs[thePlayer] then
		-- destroy it bro
		destroyElement(currentHandcuffs[thePlayer])
		currentHandcuffs[thePlayer] = nil
		
		triggerClientEvent(thePlayer, "reenableHandcuffControlsEvent", thePlayer)
	end
	-- add zipties restraint tbh
	
	if blindfold and blindfold == 1 then
		local obj = createObject(1337, 0, 0, 0)
		currentBlindfolds[thePlayer] = obj
		setElementData(obj, "objectID", blindfoldModelID, true)
		setObjectScale(obj, 1.075)
		exports.pAttach:attach(obj, thePlayer, "head3", -0, 0.025, 0.018, 0, 0, 7)
	elseif currentBlindfolds[thePlayer] then
		-- destroy it
		destroyElement(currentBlindfolds[thePlayer])
		currentBlindfolds[thePlayer] = nil
	end
end

function playerCuffData(theKey, oldValue, newValue)
    if (getElementType(source) == "player") then
        if theKey == "restrain" or theKey == "blindfold" then
			processPlayerRestraints(source)
		end
    end
end
addEventHandler("onElementDataChange", root, playerCuffData)

local mysql = exports["mysql"]

function cuffme(thePlayer)
	local username = getPlayerName(thePlayer)
	local targetPlayerName = getPlayerName(thePlayer)
	local dbid = getElementData( thePlayer, "dbid" )
	local restrainedObj = 45
	
	exports.anticheat:changeProtectedElementDataEx(thePlayer, "restrain", 1, true)
	exports.anticheat:changeProtectedElementDataEx(thePlayer, "restrainedObj", restrainedObj, true)
	exports.anticheat:changeProtectedElementDataEx(thePlayer, "restrainedBy", getElementData(thePlayer, "dbid"), true)
	mysql:query_free("UPDATE characters SET cuffed = 1, restrainedby = " .. mysql:escape_string(getElementData(thePlayer, "dbid")) .. ", restrainedobj = " .. mysql:escape_string(restrainedObj) .. " WHERE id = " .. mysql:escape_string(dbid) )
end
addCommandHandler("cuffme", cuffme)

function startupRestraints()
	setTimer(function()
		for k, v in pairs(getElementsByType("player")) do
			if v and isElement(v) then
				processPlayerRestraints(v)
			end
		end
	end, 1000, 1)
end
addEventHandler("onResourceStart", resourceRoot, startupRestraints)

function destroyOnDisconnectEtc()
	if currentBlindfolds[source] then destroyElement(currentBlindfolds[source]) end
	if currentHandcuffs[source] then destroyElement(currentHandcuffs[source]) end
end
addEventHandler("onPlayerQuit", root, destroyOnDisconnectEtc)