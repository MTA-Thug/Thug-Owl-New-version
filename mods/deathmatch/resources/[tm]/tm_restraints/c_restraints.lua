local blockedTasks = {
	["TASK_SIMPLE_USE_GUN"] = true,
	["TASK_SIMPLE_IN_AIR"] = true,
	["TASK_SIMPLE_CLIMB"] = true,
}

function checkForBlindfold()
	-- blindfold display
	if getElementData(localPlayer, "blindfold") == 1 then
		local screenX, screenY = guiGetScreenSize()
		
		local screenY2 = (screenY/10)
		
		dxDrawRectangle(0, screenY2, screenX, screenY - screenY2 * 2, tocolor(0,0,0,blindfoldAlpha))
	end
	
	--handcuff controls
	if getElementData(localPlayer, "restrained") == handcuffItemID or getElementData(localPlayer, "restrained") == ropeItemID then
		if isControlEnabled("fire") then
			toggleControl("fire", false)
		end
		
		if isControlEnabled("enter_exit") then
			toggleControl("enter_exit", false)
		end
		
		if isControlEnabled("aim_weapon") then
			toggleControl("aim_weapon", false)
		end
		
		if isControlEnabled("sprint") then
			toggleControl("sprint", false)
		end
		
		if not getPedControlState("walk") then
			setPedControlState(localPlayer, "walk", true)
		end
	end
end
addEventHandler("onClientPreRender", root, checkForBlindfold)

function setCuffed(player)
    -- Left
    setElementBoneRotation(player, 32, 26.57374382019, 61.337575733622, 59.206573486328)
    setElementBoneRotation(player, 33, 27.843754291534, 15.3639249801636, 46.40625) -- y = 8.3639249801636
    setElementBoneRotation(player, 34, -81.018516340527, 342.87482380867, 326.11833715439)
    -- Right
    setElementBoneRotation(player, 22, 338.839179039, 53.49357098341, 298.45233917236)
    setElementBoneRotation(player, 23, 307.68748283386, 22.110015869141, 313.59375) -- y = 5.110015869141
    setElementBoneRotation(player, 24, 96.047592163086, 357.88313293457, 56.739406585693)
    
    updateElementRpHAnim(player)
end

function updateCustomAnimPlayers( )
    for _,p in pairs(getElementsByType'player') do
        if getElementData(p, ("restrainedObj")) == handcuffItemID or getElementData(p, ("restrainedObj")) == ropeItemID then
            setCuffed(p)
        end
    end
end
addEventHandler ("onClientPreRender", root, updateCustomAnimPlayers)

function reenableHandcuffControls()
	toggleControl("sprint", true)
	toggleControl("aim_weapon", true)
	toggleControl("enter_exit", true)
	toggleControl("fire", true)
	
	if getPedControlState("walk") then
		setPedControlState(localPlayer, "walk", false)
	end
end
addEvent("reenableHandcuffControlsEvent", true)
addEventHandler("reenableHandcuffControlsEvent", root, reenableHandcuffControls)