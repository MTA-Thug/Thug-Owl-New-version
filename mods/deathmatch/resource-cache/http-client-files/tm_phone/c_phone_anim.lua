--function outputDebugString() return end

attachedPhones = {}

function setUsingPhone(player)	
	setElementBoneRotation(player, 23, -7.3021475088808e-08, -77.045669555664, 20)
	setElementBoneRotation(player, 24, 156.05712890625, 6.4960169792175, -10.051412582397)
	setElementBoneRotation(player, 25, 0.42805814743042, 69.017868041992, -2.0940234661102)

    return true
end

function setCallingPhone(player)	
	setElementBoneRotation(player, 21, 26.456909179688, 111.29893493652, 78.521766662598)
	setElementBoneRotation(player, 22, 11.221781730652, -33.32625579834, -61.457588195801)
	setElementBoneRotation(player, 23, -9.9999971389771, -145.67315673828, 3)
	setElementBoneRotation(player, 24, 120, 25, 30)
	setElementBoneRotation(player, 25, 0.42805814743042, 69.017868041992, -2.0940234661102)
	setElementBoneRotation(player, 26, 0, 46.970352172852, -0)
    
    return true
end

function updateCustomAnimPlayers()
	if not useCustomAnim then removeEventHandler("onClientPreRender", root, updateCustomAnimPlayers) return end
	
	local checkElements = {}
	local modifiedPlayers = {}
	
	for _,p in pairs(getElementsWithinRange(Vector3(getElementPosition(localPlayer)), 75, "player")) do
        checkElements[p] = p
    end
	
	for _, p in pairs(checkElements) do		
		if getElementData(p, ("using:phone")) then			
			if getElementData(p, "phonecalling") == true then
				if setCallingPhone(p) then
					modifiedPlayers[p] = p
				end
			else
				if setUsingPhone(p) then
					modifiedPlayers[p] = p
				end
			end
		elseif not getElementData(p, ("using:phone")) and attachedPhones[p] then
			destroyElement(attachedPhones[p])
			attachedPhones[p] = nil
        end
    end
	
	for k, v in pairs(modifiedPlayers) do
		updateElementRpHAnim(v)
		
		if getElementData(v, ("using:phone")) then
			if not attachedPhones[v] then
				attachedPhones[v] = createObject(330, 0, 0, 0)
				exports.pAttach:attach(attachedPhones[v], v, "weapon", 0.02, -0.02, 0.05, 0, 50, 30)
			end
			
			if getElementData(v, "phonecalling") == true then
				setCallingPhone(v)
			else
				setUsingPhone(v)
			end
		end
		
		if getElementData(v, "mdc") then
			if not attachedLaptops[v] then
				attachedLaptops[v] = createObject(330, 0, 0, 0)
				setElementData(attachedLaptops[v], "objectID", 19893)
				exports.pAttach:attach(attachedLaptops[v], v, "backpack", -0.05, 0.38, 0, 0, 90, 0)
			end
		end
	end
end
addEventHandler("onClientPreRender", root, updateCustomAnimPlayers)