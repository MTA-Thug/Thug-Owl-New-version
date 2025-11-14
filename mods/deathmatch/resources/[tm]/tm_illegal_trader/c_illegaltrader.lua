local currentTrader = false

loadstring(exports.dgs:dgsImportFunction())() --Import functions before

illegalTraderGUI = {
	window = {},
	button = {},
	label = {},
	gridlist = {},
}

function openIllegalTraderGUI(illegalTrader, items)
	if illegalTrader then
		currentTrader = illegalTrader
		
		showCursor(true)
		
		local windowHeight = 275
		
		illegalTraderGUI.window[1] = dgsCreateWindow(0, 0, 500, windowHeight, illegalTraderTitle, false)
		dgsCenterElement(illegalTraderGUI.window[1])
		dgsWindowSetCloseButtonEnabled(illegalTraderGUI.window[1], false)
		addEventHandler("onDgsWindowClose", illegalTraderGUI.window[1], function()
			showCursor(false)
			
			currentTrader = false
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
		end, false)
		
		local randomBuyerMessage = randomMessages[math.random(1, #randomMessages)]
		illegalTraderGUI.label["talk"] = dgsCreateLabel(10, 10, 480, 15, randomBuyerMessage, false, illegalTraderGUI.window[1])
		dgsLabelSetHorizontalAlign(illegalTraderGUI.label["talk"], "center", true)
		
		illegalTraderGUI.gridlist[1] = dgsCreateGridList(10, 40, 480, 150, false, illegalTraderGUI.window[1])
		local col1 = dgsGridListAddColumn(illegalTraderGUI.gridlist[1], drugsText, 0.3)
		local col1 = dgsGridListAddColumn(illegalTraderGUI.gridlist[1], drugsDescText, 0.55)
		local col1 = dgsGridListAddColumn(illegalTraderGUI.gridlist[1], priceText, 0.15)
		
		local currentItems = items
		if currentItems then
			for k, v in pairs(currentItems) do
				if tonumber(v[2]) then
					local row = dgsGridListAddRow(illegalTraderGUI.gridlist[1])
					dgsGridListSetItemText(illegalTraderGUI.gridlist[1], row, 1, exports["item-system"]:getItemName(v[1], v[2]))
					dgsGridListSetItemText(illegalTraderGUI.gridlist[1], row, 2, exports["item-system"]:getItemDescription(v[1], v[2]))
					dgsGridListSetItemText(illegalTraderGUI.gridlist[1], row, 3, ""..currencySign..""..exports["global"]:formatMoney(tonumber(v[3])))
					
					dgsGridListSetItemData(illegalTraderGUI.gridlist[1], row, 1, k)
				end
			end
		end
		
		--CANCEL BUTTON
		illegalTraderGUI.button["no"] = dgsCreateButton(10, windowHeight-75, 100, 35, cancelText, false, illegalTraderGUI.window[1])
		addEventHandler("onDgsMouseClickDown", illegalTraderGUI.button["no"], function()
			dgsCloseWindow(illegalTraderGUI.window[1])
		end, false)
		
		--SELL BUTTON
		illegalTraderGUI.button["yes"] = dgsCreateButton(500-10-100, windowHeight-75, 100, 35, buyText, false, illegalTraderGUI.window[1])
		addEventHandler("onDgsMouseClickDown", illegalTraderGUI.button["yes"], function()
			local row, col = dgsGridListGetSelectedItem(illegalTraderGUI.gridlist[1])
			if row ~= -1 then
				local itemValue = dgsGridListGetItemData(illegalTraderGUI.gridlist[1], row, 1)
				triggerServerEvent("illegaltrader:buy", localPlayer, localPlayer, itemValue)
			end
		end, false)
	end
end
addEvent("illegaltrader:talk", true)
addEventHandler("illegaltrader:talk", root, openIllegalTraderGUI)

function pedDestroyed()
	if source and currentTrader and source == currentTrader then
		if illegalTraderGUI.window[1] and isElement(illegalTraderGUI.window[1]) then
			dgsCloseWindow(illegalTraderGUI.window[1])
		end
	end
end
addEventHandler("onClientElementDestroy", resourceRoot, pedDestroyed)

function refreshPedItems(newItems)
	if currentTrader and illegalTraderGUI.gridlist[1] then
		dgsGridListClear(illegalTraderGUI.gridlist[1])
		
		if newItems then
			for k, v in pairs(newItems) do
				if tonumber(v[2]) then
					local row = dgsGridListAddRow(illegalTraderGUI.gridlist[1])
					dgsGridListSetItemText(illegalTraderGUI.gridlist[1], row, 1, exports["item-system"]:getItemName(v[1], v[2]))
					dgsGridListSetItemText(illegalTraderGUI.gridlist[1], row, 2, exports["item-system"]:getItemDescription(v[1], v[2]))
					dgsGridListSetItemText(illegalTraderGUI.gridlist[1], row, 3, ""..currencySign..""..exports["global"]:formatMoney(tonumber(v[3])))
					
					dgsGridListSetItemData(illegalTraderGUI.gridlist[1], row, 1, k)
				end
			end
		end
	end
end
addEvent("refreshIllegalTrader", true)
addEventHandler("refreshIllegalTrader", root, refreshPedItems)