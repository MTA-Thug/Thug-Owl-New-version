local vendingMachineOpen = false
local vendingSound = false
loadstring(exports.dgs:dgsImportFunction())()
local ax, ay = nil, nil

function clickVendingMachine(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement)
	if vendingMachineOpen then
		return
	end
	
    if button == 'right' and state == 'down' and clickedElement then
		if getElementData(clickedElement, "vendingmachine") == true then
			if getPedOccupiedVehicle(localPlayer) then
				outputChatBox("No puedes llegar a esa máquina expendedora.", 255, 0, 0)
				return
			end
			
			local vendingMachineType = getElementData(clickedElement, "vendingmachine:type")
			local px, py, pz = getElementPosition(localPlayer)
			local tx, ty, tz = getElementPosition(clickedElement)
			local distance = getDistanceBetweenPoints3D(px, py, pz, tx, ty, tz)
			if distance <= 4 then
				ax = absoluteX
				ay = absoluteY

				openVendingMachineGUI(clickedElement, vendingMachineType)
			end
		end
    end
end
addEventHandler('onClientClick', root, clickVendingMachine)

vendingMachine = {
    button = {},
    window = {},
    scrollpane = {},
    label = {},
    image = {},
}

function openVendingMachineGUI(clickedVendingMachine, vendingMachineType)	
	if not vendingMachineOpen then
		if vendingMachineType and vendingMachineDetails[tonumber(vendingMachineType)] then
			name = vendingMachineDetails[tonumber(vendingMachineType)].name
			items = vendingMachineDetails[tonumber(vendingMachineType)].items
			meLine = vendingMachineDetails[tonumber(vendingMachineType)].meLine
		else
			return
		end
		
		showCursor(true)
		vendingMachineOpen = true
		local previewTex =  dxCreateTexture("files/preview.png", "argb")
		local buttonTex =  dxCreateTexture("files/vendingbutton.png", "argb")
		
		local screenW, screenH = guiGetScreenSize()
		vendingMachine.window[1] = dgsCreateWindow(0, 0, 320, 405, name, false)
		dgsSetProperty(vendingMachine.window[1], "color", tocolor(30, 30, 30))
		--dgsSetProperty(vendingMachine.window[1], "titleHeight", 0)
		dgsCenterElement(vendingMachine.window[1])
        dgsWindowSetSizable(vendingMachine.window[1], false)
		addEventHandler("onDgsWindowClose", vendingMachine.window[1], function()
			showCursor(false)
			vendingMachineOpen = false
			
			if previewTex and isElement(previewTex) then destroyElement(previewTex) end
			if buttonTex and isElement(buttonTex) then destroyElement(buttonTex) end
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
			
			clickedVendingMachine = nil
		end, false)
	
		if items then
			if #items > 8 then
				vendingMachine.scrollpane[1] = dgsCreateScrollPane(0, 5, 320, 380, false, vendingMachine.window[1])
				dgsSetProperty(vendingMachine.scrollpane[1], "scrollBarThick", 0)
			else
				vendingMachine.scrollpane[1] = vendingMachine.window[1]
			end
			
			local itemY = 10
			for k, v in ipairs(items) do
				local priceText = ""..exports["global"]:getCurrencyCharacter()..""..v.price
				if v.price == 0 then
					priceText = "Free"
				end
				
				vendingMachine.button[k] = dgsCreateButton(10, itemY, 220, 60, exports["item-system"]:getItemName(v.itemID, v.itemValue).. " - "..priceText, false, vendingMachine.scrollpane[1])  
				dgsSetProperty(vendingMachine.button[k], "image", previewTex)
				dgsSetProperty(vendingMachine.button[k], "textOffset", {15,0,false})
				--dgsSetProperty(vendingMachine.button[k], "color", {tocolor(220, 220, 220), tocolor(255, 138, 0, 225), tocolor(255, 138, 0, 225)})
				dgsSetProperty(vendingMachine.button[k], "color", {tocolor(220, 220, 220), tocolor(220, 220, 220), tocolor(220, 220, 220)})
				
				vendingMachine.button["button"..k] = dgsCreateButton(220+25, itemY, 60, 60, "", false, vendingMachine.scrollpane[1])  
				dgsSetProperty(vendingMachine.button["button"..k], "image", buttonTex)
				dgsSetProperty(vendingMachine.button["button"..k], "color", {tocolor(220, 220, 220), tocolor(222, 181, 31, 225), tocolor(222, 181, 31, 225)})
				
				local image = ":item-system/images/none.png"
				if fileExists(":item-system/images/"..v.itemID..".png") then
					image = ":item-system/images/"..v.itemID..".png"
				end
				
				vendingMachine.image[k] = dgsCreateImage (5, 10, 40, 40, image, false, vendingMachine.button[k])
				
				itemY = itemY + 70
				
				addEventHandler("onDgsMouseClickDown", vendingMachine.button["button"..k], function()
					triggerServerEvent("buyItemFromVendingMachine", localPlayer, localPlayer, clickedVendingMachine, v.itemID, v.itemValue, v.price, meLine)
					
					dgsCloseWindow(vendingMachine.window[1])
				end, false)
			end
			
			if #items < 9 then
				dgsSetSize(vendingMachine.window[1], 320, 10 + itemY + 15)
				dgsCenterElement(vendingMachine.window[1])
			end
		end
	end
end
addEvent("openVendingMachineGUIEvent", true)
addEventHandler("openVendingMachineGUIEvent", root, openVendingMachineGUI)

function vendingSFXF(vendingType)
	vendingSound = playSound("files/"..vendingMachineDetails[tonumber(vendingType)].sound..".mp3", false)
end
addEvent("vendingSFX", true)
addEventHandler("vendingSFX", root, vendingSFXF)