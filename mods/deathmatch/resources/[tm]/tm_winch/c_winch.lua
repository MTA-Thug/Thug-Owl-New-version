function addWinchToVeh(theVehicle)
	if theVehicle and isElement(theVehicle) then 
		triggerServerEvent("addWinchToVehicleEv", localPlayer, theVehicle)
	end
end

function onStreamIn()
	if getElementType(source) == "vehicle" and winchOffsets[getElementModel(source)] then
		addWinchToVeh(source)
	elseif getElementType(source) == "object" and getElementModel(source) == winchObjectID then
	--elseif getElementType(source) == "object" and getElementData(source, "objectID") and getElementData(source, "objectID") == winchObjectID then
		if getElementAttachedTo(source) then
			setElementCollidableWith(source, getElementAttachedTo(source), false)
		end
	end
end
addEventHandler("onClientElementStreamIn", root, onStreamIn)

function onResourceStart()
	for k,v in pairs(getElementsByType("vehicle")) do
		if isElementStreamedIn(v) and winchOffsets[getElementModel(v)] then
			addWinchToVeh(v)
		end
	end
end
addEventHandler("onClientResourceStart", root, onResourceStart)

--------------------------------------------------------------

local winchobj = false
function clickWinch(button, state, absX, absY, wx, wy, wz, element)
	if getElementData(localPlayer, "exclusiveGUI") then
		return
	end
	if (element) and isElement(element) and (getElementType(element)=="object") and (button=="right") and (state=="down") then
		local x, y, z = getElementPosition(localPlayer)
		if (getDistanceBetweenPoints3D(x, y, z, wx, wy, wz)<=3) and getElementData(element, "objectID") == winchNewmodelsID then
			ax = absX
			ay = absY
			
			winchobj = element
			
			showWinchMenu()
		end
	end
end
addEventHandler("onClientClick", root, clickWinch, true)

function showWinchMenu()
	if winchobj then
		local parentVehicle = getElementAttachedTo(winchobj) 
		
		if parentVehicle then
			local isControllingAWinch = getElementData(localPlayer, "controlling:vehicle")
			
			if not (isControllingAWinch) or (isControllingAWinch and isControllingAWinch == parentVehicle) then
				local rightclick = exports.rightclick

				local row = {}
				local rcMenu = rightclick:create(winchRightClickNameText)
				 
				if not isControllingAWinch then
					row.takewinch = rightclick:addRow(takeCableButtonText)
					addEventHandler("onClientGUIClick", row.takewinch, function()
						triggerEvent("startWinchPrompt", localPlayer, winchobj)
					end, false)
				else
					row.takewinch = rightclick:addRow(placeBackButtonText)
					addEventHandler("onClientGUIClick", row.takewinch, function()
						triggerEvent("startWinchPrompt", localPlayer, winchobj)
					end, false)
				end
			end
		end
	end
end