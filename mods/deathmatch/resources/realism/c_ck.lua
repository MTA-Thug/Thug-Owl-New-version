loadstring(exports.dgs:dgsImportFunction())() --Import functions before

local wCK, gCK, bClose

addEvent( "showCKList", true )
addEventHandler( "showCKList", localPlayer,
	function( names, data )
		if wCK then
			destroyElement( wCK )
			wCK = nil
			
			showCursor( false )
		else
			local sx, sy = dgsGetScreenSize()
			local windowname = data == 2 and "In Remembrance of ..." or "Missing People"
			wCK = dgsCreateWindow( sx / 2 - 125, sy / 2 - 250, 250, 500, "(( " .. windowname .. " ))", false )
			dgsWindowSetCloseButtonEnabled(wCK, false)
			gCK = dgsCreateGridList( 0.03, 0.04, 0.94, 0.81, true, wCK )
			local colName = dgsGridListAddColumn( gCK, "Name", 0.93 )
			for key, name in pairs( names ) do
				local row = dgsGridListAddRow( gCK )
				dgsGridListSetItemText( gCK, row, colName, name:gsub("_", " "), false, false, false )
			end
			
			bClose = dgsCreateButton( 0.03, 0.88, 0.94, 0.07, "Close", true, wCK )
			addEventHandler( "onDgsMouseClickDown", bClose,
				function()
					destroyElement( wCK )
					wCK = nil
					
					showCursor( false )
				end, false
			)
			
			showCursor( true )
		end
	end
)

local ckGUIState = nil
local ax, ay = nil
function clickCKBody(button, state, absX, absY, wx, wy, wz, element)
	if getElementData(localPlayer, "exclusiveGUI") then
		return
	end
	if (button=="right") and (state=="down") then
		for k, v in pairs(getElementsByType("ped", getResourceRootElement())) do
			if isElementStreamedIn(v) and getElementHealth(v) == 0 then
				local x, y, z = getElementPosition(v)
				local distance = getDistanceBetweenPoints3D(wx, wy, wz, x, y, z)
				if (distance<=1.4) then
					ax, ay = absX, absY
					local rightclick = exports.rightclick

					local row = {}
					local rcMenu = rightclick:create("Dead Body")
					 
					row.viewinfo = rightclick:addRow("View Info")
					addEventHandler("onClientGUIClick", row.viewinfo, function()
						triggerServerEvent("ck:info", v)
					end, false)
					
					row.burycorpse = rightclick:addRow("Bury Corpse")
					addEventHandler("onClientGUIClick", row.burycorpse, function()
						local currentWeapon = getPedWeapon(localPlayer)
						
						if currentWeapon ~= 6 then
							exports.hud:sendBottomNotification(localPlayer, "Corpse Burial", "You're gonna need a shovel to bury the body with!")
							return
						end
						
						local surface = getSurfacePlayerIsOn(localPlayer)
						print(surface)
						if not burialMaterials[surface] then
							exports.hud:sendBottomNotification(localPlayer, "Corpse Burial", "You cannot bury a body on this ground!")
						else
							triggerServerEvent("ck:buryCKBody", localPlayer, localPlayer, v)
						end
					end, false)
				end
			end
		end
	end
end
addEventHandler("onClientClick", root, clickCKBody)

function showCKInfo(text, name)
	hideCKInfo()
	
	ckInfoWindow = dgsCreateWindow(ax, ay, 350, 200, name and ( "A corpse (( " .. name .. " )) " ) or "A corpse of a dead body.", false)
	dgsWindowSetCloseButtonEnabled(ckInfoWindow, false)
	
	local txt1 = dgsCreateMemo(0.05, 0.02, 0.89, 0.7, tostring(text), true, ckInfoWindow)
	dgsSetFont(txt1, "default-bold")
	dgsMemoSetReadOnly (txt1, true)
	dgsMemoSetWordWrapState(txt1, 2)

	local cbutton = dgsCreateButton(0.05, 0.78, 0.87, 0.1, "Close Menu", true, ckInfoWindow)
	addEventHandler("onDgsMouseClickDown", cbutton, hideCKInfo, false)
	
	ckGUIState = 1
end
addEvent("ck:show", true)
addEventHandler("ck:show", root, showCKInfo)

function hideCKInfo()
	if ckGUIState == 1 then
		showCursor(false)
		destroyElement(ckInfoWindow)
		ckGUIState = 0
	end
end

burialMaterials = {
	[21] = true,
	[22] = true,
	[24] = true,
	[25] = true,
	[26] = true,
	[62] = true,
	[83] = true,
	[88] = true,
	[100] = true,
	[110] = true,
	[124] = true,
	[126] = true,
	[130] = true,
	[155] = true,
}

function getSurfacePlayerIsOn(player)
    if isElement(player) and (isPedOnGround(player) or isElementInWater(player)) then -- Is an element and is touching any surface?
        local x, y, z = getElementPosition(player) -- Get the position of the vehicle
        local gz = getGroundPosition(x, y, z) -- Get the Z position of the ground the vehicle is on (-0.001 because of processLineOfSight)
        local hit, _, _, _, _, _, _, _, surface = processLineOfSight(x, y, z, x, y, gz -1) -- This will get the material of the thing the car is standing on
        if hit then
            return surface -- If everything is correct, stop executing this function and return the surface type
        end
    end
    return false -- If something isn't correct, return false
end