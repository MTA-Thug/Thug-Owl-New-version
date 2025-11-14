function setHoldingBball(player)	
	setElementBoneRotation(player, 21, 64.858123779297, -123.92811584473, 82.103370666504)
	setElementBoneRotation(player, 22, -2.8814418315887, -34.277278900146, -76.424827575684)
	setElementBoneRotation(player, 23, -5.6212894605778e-07, -67.04566192627, 9.9999990463257)
	setElementBoneRotation(player, 24, 136.05712890625, 6.4960160255432, 19.948587417603)
	setElementBoneRotation(player, 25, 0.42805814743042, 69.017868041992, -2.0940234661102)
	setElementBoneRotation(player, 26, 0, 89.109565734863, -0)
	setElementBoneRotation(player, 31, -60.900897979736, -128.61506652832, -74.504234313965)
	setElementBoneRotation(player, 32, 29.129758834839, -1.7157807350159, 70.245803833008)
	setElementBoneRotation(player, 33, -40, -74.698501586914, -10.000001907349)
	setElementBoneRotation(player, 34, -87.124046325684, -8.828462600708, 2.5043661594391)
	setElementBoneRotation(player, 35, -4.9371123313904, 37.068176269531, 0.94729298353195)
	setElementBoneRotation(player, 36, 0, 16.141500473022, -0)
	
    return true
end

function updateCustomAnimPlayers()
	local checkElements = {}
	local modifiedPlayers = {}
	
	for _,p in pairs(getElementsWithinRange(Vector3(getElementPosition(localPlayer)), 75, "player")) do
        checkElements[p] = p
    end
	
	for _, p in pairs(checkElements) do		
		if getElementData(p, ("bball:holding")) then
			if setHoldingBball(p) then
				modifiedPlayers[p] = p
			end
        end
    end
	
	for k, v in pairs(modifiedPlayers) do
		updateElementRpHAnim(v)
	end
end
addEventHandler("onClientPreRender", root, updateCustomAnimPlayers)