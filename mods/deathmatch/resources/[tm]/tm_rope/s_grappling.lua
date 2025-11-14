grapplingPlayers = {}
grapplingDummies = {}
grapplingHooks = {}
grapplingHooksHand = {}
grappleTimers = {}

function triggerGrapplingHookHand(theKey, oldValue, newValue)
	if getElementType(source) == "player" and getElementType(source) == "player" then
		if theKey == "equipped" and newValue == "grapplinghook" then
			if not grapplingHooksHand[source] then
				grapplingHooksHand[source] = createObject(grapplinghookModelID, 0, 0, 0)
				exports.pAttach:attach(grapplingHooksHand[source], source, "weapon", 0.04, 0.03, 0.05, 0, 40, 0)
			end
		elseif theKey == "equipped" and newValue ~= "grapplinghook" then
			if grapplingHooksHand[source] and isElement(grapplingHooksHand[source]) then
				destroyElement(grapplingHooksHand[source])
				grapplingHooksHand[source] = nil
			end
		end
	end
end
addEventHandler("onElementDataChange", root, triggerGrapplingHookHand)

function startGrapplingHook(thePlayer, grapplePos)
	if thePlayer and not grapplingHooks[thePlayer] then
		triggerEvent("sendAme", source, "lanza un gancho de agarre.")
		
		grapplingPlayers[thePlayer] = thePlayer
		local x, y, z = getElementPosition(thePlayer) 
		
		local r = getPedRotation(thePlayer) 

		x2 = x - math.sin ( math.rad ( r ) ) * 2
		y2 = y + math.cos ( math.rad ( r ) ) * 2

		grapplingHooks[thePlayer] = createObject(grapplinghookModelID, grapplePos[1], grapplePos[2], grapplePos[3], grapplePos[4], grapplePos[5], grapplePos[6])
		
		grapplingDummies[thePlayer] = createObject(1271, x, y, z, 0, 0, r)
		setElementAlpha(grapplingDummies[thePlayer], 0)
		setElementCollisionsEnabled(grapplingDummies[thePlayer], false)
		attachElements(thePlayer, grapplingDummies[thePlayer], 0, 0, 0)
		setElementData(thePlayer, "current:wep:slot", getPedWeaponSlot(thePlayer))
		
		setElementData(thePlayer, "grappling", true, true)
		setElementData(thePlayer, "grappling:hook", grapplingHooks[thePlayer], true)
		
		if grapplingHooksHand[source] and isElement(grapplingHooksHand[source]) then
			destroyElement(grapplingHooksHand[source])
			grapplingHooksHand[source] = nil
		end
		
		setPedAnimation(thePlayer, "ped", "abseil", -1, false, true, false, true) -- set players animation
		
		moveGrappleDummy(thePlayer)
	end
end
addEvent("startGrapplingHook", true)
addEventHandler("startGrapplingHook", root, startGrapplingHook)

function moveGrappleDummy(thePlayer)
	if thePlayer then
		local grapplingHook = grapplingHooks[thePlayer]
		local grapplingDummy = grapplingDummies[thePlayer]
		if grapplingDummy then
			local x, y, z = getElementPosition(thePlayer)
			local ox, oy, oz = getElementPosition(grapplingHook)
			
			local totalLength = oz - z
			
			local moveDummy = moveObject(grapplingDummy, totalLength * 1000, x, y, oz+0.6, 0, 0, 0, "OutInQuad")
			
			if moveDummy then
				grappleTimers[thePlayer] = nil
				grappleTimers[thePlayer] = setTimer(function()					
					setPedAnimation(thePlayer, "ped", "car_crawloutrhs", -1, false, true, false, false)
					
					setElementRotation(thePlayer, 0, 0, getPedRotation(thePlayer)+90)
					
					local moveDummy = moveObject(grapplingDummy, 2000, ox, oy, oz+0.6, 0, 0, 0, "OutInQuad")
					
					grappleTimers[thePlayer] = setTimer(function()
						grapplingPlayers[thePlayer] = nil
						destroyElement(grapplingDummy)
						destroyElement(grapplingHook)
						grapplingHooks[thePlayer] = nil
						setPedAnimation(thePlayer)
						local oldSlot = getElementData(thePlayer, "current:wep:slot") or 0
						setElementRotation(thePlayer, 0, 0, getPedRotation(thePlayer)-90)
						
						setPedWeaponSlot(thePlayer, tonumber(oldSlot))
						
						setElementData(thePlayer, "grappling", false, true)
						setElementData(thePlayer, "equipped", nil, true)
					end, 2000, 1)
				end, totalLength * 1000, 1)
			end
		end
	end
end

function destroyGrapplingHook(thePlayer)
	local thePlayer = source or thePlayer
	
	local grapplingHook = grapplingHooks[thePlayer]
	local grapplingDummy = grapplingDummies[thePlayer]
	grapplingPlayers[thePlayer] = nil
	
	if grapplingDummy and isElement(grapplingDummy) then
		destroyElement(grapplingDummy)
	end
	grapplingDummies[thePlayer] = nil
	
	if grapplingHook then
		destroyElement(grapplingHook)
	end
	grapplingHooks[thePlayer] = nil
	
	setPedAnimation(thePlayer)
	local oldSlot = getElementData(thePlayer, "current:wep:slot") or 0
	
	setPedWeaponSlot(thePlayer, tonumber(oldSlot))
	
	setElementData(thePlayer, "grappling", false, true)
	setElementData(thePlayer, "equipped", nil, true)
end
addEvent("destroyGrapplingHookEvent", true)
addEventHandler("destroyGrapplingHookEvent", root, destroyGrapplingHook)