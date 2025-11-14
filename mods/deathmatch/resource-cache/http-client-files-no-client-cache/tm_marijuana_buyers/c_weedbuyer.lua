local currentBuyer = false

loadstring(exports.dgs:dgsImportFunction())() --Import functions before

weedBuyerGUI = {
	window = {},
	button = {},
	label = {},
	gridlist = {},
}

function openWeedBuyerGUI(weedBuyer)
	if weedBuyer then
		currentBuyer = weedBuyer
		
		showCursor(true)
		
		local windowHeight = 275
		
		weedBuyerGUI.window[1] = dgsCreateWindow(0, 0, 400, windowHeight, weedBuyerTitle, false)
		dgsCenterElement(weedBuyerGUI.window[1])
		dgsWindowSetCloseButtonEnabled(weedBuyerGUI.window[1], false)
		addEventHandler("onDgsWindowClose", weedBuyerGUI.window[1], function()
			showCursor(false)
			
			currentBuyer = false
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
		end, false)
		
		local randomBuyerMessage = randomMessages[math.random(1, #randomMessages)]
		weedBuyerGUI.label["talk"] = dgsCreateLabel(10, 10, 380, 15, randomBuyerMessage, false, weedBuyerGUI.window[1])
		dgsLabelSetHorizontalAlign(weedBuyerGUI.label["talk"], "center", true)
		
		weedBuyerGUI.gridlist[1] = dgsCreateGridList(10, 40, 380, 150, false, weedBuyerGUI.window[1])
		local col1 = dgsGridListAddColumn(weedBuyerGUI.gridlist[1], drugsText, 0.7)
		local col1 = dgsGridListAddColumn(weedBuyerGUI.gridlist[1], priceText, 0.3)
		
		local currentItems = exports["item-system"]:getItems(localPlayer)
		if currentItems then
			for k, v in pairs(currentItems) do
				if tonumber(v[1]) == weedItemID then
					if tonumber(v[2]) then
						local row = dgsGridListAddRow(weedBuyerGUI.gridlist[1])
						dgsGridListSetItemText(weedBuyerGUI.gridlist[1], row, 1, v[2].." "..gramsOfText)
						dgsGridListSetItemText(weedBuyerGUI.gridlist[1], row, 2, ""..currencySign..""..exports["global"]:formatMoney(tonumber(v[2])*perGramPrice))
						
						dgsGridListSetItemData(weedBuyerGUI.gridlist[1], row, 1, v[2])
					end
				end
			end
		end
		
		--CANCEL BUTTON
		weedBuyerGUI.button["no"] = dgsCreateButton(10, windowHeight-75, 100, 35, cancelText, false, weedBuyerGUI.window[1])
		addEventHandler("onDgsMouseClickDown", weedBuyerGUI.button["no"], function()
			dgsCloseWindow(weedBuyerGUI.window[1])
		end, false)
		
		--SELL BUTTON
		weedBuyerGUI.button["yes"] = dgsCreateButton(400-10-100, windowHeight-75, 100, 35, sellText, false, weedBuyerGUI.window[1])
		addEventHandler("onDgsMouseClickDown", weedBuyerGUI.button["yes"], function()
			local row, col = dgsGridListGetSelectedItem(weedBuyerGUI.gridlist[1])
			if row ~= -1 then
				local itemValue = dgsGridListGetItemData(weedBuyerGUI.gridlist[1], row, 1)
				triggerServerEvent("weedbuyer:sell", localPlayer, localPlayer, itemValue)
				dgsCloseWindow(weedBuyerGUI.window[1])
			end
		end, false)
	end
end
addEvent("weedbuyer:talk", true)
addEventHandler("weedbuyer:talk", root, openWeedBuyerGUI)

function pedDestroyed()
	if source and currentBuyer and source == currentBuyer then
		if weedBuyerGUI.window[1] and isElement(weedBuyerGUI.window[1]) then
			dgsCloseWindow(weedBuyerGUI.window[1])
		end
	end
end
addEventHandler("onClientElementDestroy", resourceRoot, pedDestroyed)

function itemsChanged()
	--if source and source == localPlayer and theKey == "items" then
		if weedBuyerGUI.window[1] and isElement(weedBuyerGUI.window[1]) then
			dgsCloseWindow(weedBuyerGUI.window[1])
		end
	--end
end
addEventHandler("recieveItems", root, itemsChanged)