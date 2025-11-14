local talkToPed = nil

illegalDealerGUI = {
    button = {},
    window = {},
    label = {},
    gridlist = {},
}

local screenW, screenH = guiGetScreenSize()

function openDealerGUI(weaponDealer, level)
	local items = getElementData(weaponDealer, "dealer:items")
	if not items then
		return
	end
	
	if weaponDealer then
		talkToPed = weaponDealer
		--play animation and face towards 
		triggerServerEvent("playTalkDealerAnimation", localPlayer, localPlayer, weaponDealer)
		
		if not illegalDealerGUI.window[1] then
			showCursor(true)
			
			if level == 1 then
				dealerType = "Pobre traficante de armas"
			elseif level == 2 then
				dealerType = "Traficante de armas pesadas"
			elseif level == 3 then
				dealerType = "Traficante de drogas de bajo nivel"
			elseif level == 4 then
				deealerType = "Traficante de drogas de alto nivel"
			end
			
			illegalDealerGUI.window[1] = guiCreateWindow((screenW - 300) / 2, (screenH - 400) / 2, 300, 400, ""..dealerType.."", false)
			guiWindowSetCloseButtonEnabled(illegalDealerGUI.window[1], false)
			guiWindowSetSizable(illegalDealerGUI.window[1], false)
			
			illegalDealerGUI.label["crackheadsays"] = guiCreateLabel(5, 10, 280, 30, "Oye, esto es lo que tengo ahora mismo, tómalo o déjalo, pero date prisa.", false, illegalDealerGUI.window[1])
			guiSetProperty(illegalDealerGUI.label["crackheadsays"], "textColor", tocolor(255, 255, 255))
			guiSetProperty(illegalDealerGUI.label["crackheadsays"], "wordBreak", true)
			guiLabelSetHorizontalAlign(illegalDealerGUI.label["crackheadsays"], "center")
			
			illegalDealerGUI.gridlist[1] = guiCreateGridList(10, 40, 280, 290, false, illegalDealerGUI.window[1])
			itemColumn = guiGridListAddColumn(illegalDealerGUI.gridlist[1], "Nombre Item", 0.3)
			valueColumn = guiGridListAddColumn(illegalDealerGUI.gridlist[1], "Valor Item", 0.4)
			priceColumn = guiGridListAddColumn(illegalDealerGUI.gridlist[1], "Costo", 0.3)	
			
			for k, v in ipairs(items) do
				if v.name then
					local row = guiGridListAddRow(illegalDealerGUI.gridlist[1])
					guiGridListSetItemText(illegalDealerGUI.gridlist[1], row, itemColumn, v.name)
					guiGridListSetItemText(illegalDealerGUI.gridlist[1], row, priceColumn, "$".. v.price)
					guiGridListSetItemText(illegalDealerGUI.gridlist[1], row, valueColumn, exports["item-system"]:getItemDescription(v.itemID, v.itemValue, v.metadata))
					guiGridListSetItemData (illegalDealerGUI.gridlist[1], row, itemColumn, k)
				end
			end
			
			addEventHandler("onguiMouseDoubleClick", illegalDealerGUI.gridlist[1], function ()
				if source == illegalDealerGUI.gridlist[1] then
					local row, col = guiGridListGetSelectedItem(illegalDealerGUI.gridlist[1])
					if row > 0 and col > 0 then
						local itemIndex = guiGridListGetItemData(illegalDealerGUI.gridlist[1], row, col)
						if itemIndex then
							triggerServerEvent("buyItemFromDealerPed", localPlayer, localPlayer, weaponDealer, itemIndex)
							
							showCursor(false)
		
							guiCloseWindow(illegalDealerGUI.window[1]) 
							illegalDealerGUI.window[1] = nil
						end
					end
				end
			end)

			illegalDealerGUI.button[1] = guiCreateButton(125, 335, 150, 30, "Close", false, illegalDealerGUI.window[1])   
			guiCenterElement(illegalDealerGUI.button[1], false, true)
			addEventHandler("onguiMouseClickDown", illegalDealerGUI.button[1], function()
				if source == illegalDealerGUI.button[1] then
					showCursor(false)
		
					guiCloseWindow(illegalDealerGUI.window[1]) 
					illegalDealerGUI.window[1] = nil
				end
			end
			)
		end
	end
end
addEvent("openDealerGUI", true)
addEventHandler("openDealerGUI", root, openDealerGUI)

addEventHandler("onClientElementDestroy", getRootElement(), function ()
	if getElementType(source) == "ped" and talkToPed and talkToPed == source then
		if illegalDealerGUI.window[1] then
			showCursor(false)
				
			guiCloseWindow(illegalDealerGUI.window[1]) 
			illegalDealerGUI.window[1] = nil
			executeCommandHandler("togglecursor")
			
			talkToPed = nil
		end
	end
end)

addEventHandler("onClientElementDataChange", getRootElement(), function (theKey, oldValue, newValue)
	if getElementType(source) == "ped" and talkToPed and talkToPed == source then
		if illegalDealerGUI.window[1] and theKey == "items" then
			guiGridListClear(illegalDealerGUI.gridlist[1])
			if type(newValue) == "table" then
				for k, v in ipairs(newValue) do
					if v.name then
						local row = guiGridListAddRow(illegalDealerGUI.gridlist[1])
						guiGridListSetItemText(illegalDealerGUI.gridlist[1], row, itemColumn, v.name)
						guiGridListSetItemText(illegalDealerGUI.gridlist[1], row, priceColumn, "$".. v.price)
						guiGridListSetItemData (illegalDealerGUI.gridlist[1], row, itemColumn, k)
					end
				end
			end
		end
	end
end)