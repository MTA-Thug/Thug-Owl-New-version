laundererUI = {
	window = {},
	button = {},
	label = {},
	gridlist = {},
}

local laundererPed = createPed(100, -660.2373046875, 878.2255859375, 2.0071310997009)
setElementRotation(laundererPed, 0, 0, 130)
setElementDimension(laundererPed, 0)
setElementInterior(laundererPed, 0)
setElementData(laundererPed, "rpp.npc.name", "Dinero sucio", true)
setElementData(laundererPed, "rpp.npc.type", "dirtymoney", true)
setElementFrozen(laundererPed, true)

local sx, sy = guiGetScreenSize()

local laundererUIShowing = false

function showDirtymoneyGUIFunction(thePed)
	if not laundererUIShowing then
		laundererUIShowing = true
		showCursor(true)
		
		local width, height = 500, 400
		
		laundererUI.window["main"] = guiCreateWindow(sx/2-width/2, sy/2-height/2, width, height, "Blanqueador de dinero", false)
		guiWindowSetCloseButtonEnabled(laundererUI.window["main"], false)
		
		local pedName = getElementData(thePed, "rpp.npc.name") or "Guy"
		laundererUI.label["welcome"] = guiCreateLabel(20, 5, 460, 30, pedName.." dice:", false, laundererUI.window["main"])
		guiLabelSetVerticalAlign(laundererUI.label["welcome"], "center")
		guiLabelSetHorizontalAlign(laundererUI.label["welcome"], "left")
		guiSetFont(laundererUI.label["welcome"], "default-bold")
		
		laundererUI.label["welcome"] = guiCreateLabel(20, 30, 460, 30, "¿Quieres blanquear dinero sucio? Te lo cambio por dinero limpio, pero quiero un porcentaje del 35 %...", false, laundererUI.window["main"])
		guiLabelSetVerticalAlign(laundererUI.label["welcome"], "center")
		guiLabelSetHorizontalAlign(laundererUI.label["welcome"], "center")
		guiSetProperty(laundererUI.label["welcome"], "wordBreak", true)
		--guiSetFont(laundererUI.label["welcome"], "default-bold")
		
		laundererUI.label["carriedmoney"] = guiCreateLabel(20, 70, 460, 10, "Tu dinero sucio:", false, laundererUI.window["main"])
		guiLabelSetVerticalAlign(laundererUI.label["carriedmoney"], "center")
		guiLabelSetHorizontalAlign(laundererUI.label["carriedmoney"], "left")
		guiSetFont(laundererUI.label["carriedmoney"], "default-bold")
		
		laundererUI.gridlist["moneylist"] = guiCreateGridList(20, 85, 460, 200, false, laundererUI.window["main"])
		moneyNameCol = guiGridListAddColumn(laundererUI.gridlist["moneylist"], "Valor del dinero sucio", 0.5)
		dirtyMoneyNameCol = guiGridListAddColumn(laundererUI.gridlist["moneylist"], "Valor del dinero limpio", 0.5)
		
		triggerServerEvent("getPlayerDirtyMoney", localPlayer, localPlayer)
		
		laundererUI.button["sellmoney"] = guiCreateButton(20, 290, 460, 30, "Dinero limpio", false, laundererUI.window["main"])
		guiSetEnabled(laundererUI.button["sellmoney"], false)
		addEventHandler("onguiMouseClickDown", root, function()
			if source == laundererUI.button["sellmoney"] then
				local row = guiGridListGetSelectedItem(laundererUI.gridlist["moneylist"])
				if row ~= -1 then
					laundererUIShowing = false
					local itemValue = guiGridListGetItemData(laundererUI.gridlist["moneylist"], row, 1)
					
					triggerServerEvent("swapDirtyMoney", localPlayer, localPlayer, itemValue)
					
					guiCloseWindow(laundererUI.window["main"])
					showCursor(false)
				end
			end
		end)
		
		addEventHandler("onguiMouseClickDown", root, function() -- enable button when click on a money
			if source == laundererUI.gridlist["moneylist"] then
				local row = guiGridListGetSelectedItem(laundererUI.gridlist["moneylist"])
				if row ~= -1 then
					guiSetEnabled(laundererUI.button["sellmoney"], true)
				else
					guiSetEnabled(laundererUI.button["sellmoney"], false)
				end
			end
		end)
		
		laundererUI.button["closemarket"] = guiCreateButton(20, 330, 460, 30, "Leave", false, laundererUI.window["main"])
		addEventHandler("onguiMouseClickDown", root, function()
			if source == laundererUI.button["closemarket"] then
				guiCloseWindow(laundererUI.window["main"])
				showCursor(false)
				laundererUIShowing = false
			end
		end)
	end
end
addEvent("showDirtyMoneyGUI", true)
addEventHandler("showDirtyMoneyGUI", root, showDirtymoneyGUIFunction)

function sendBackMoneyFunction(moneyItems)
	if moneyItems then
		if laundererUI.gridlist["moneylist"] then
			guiGridListClear(laundererUI.gridlist["moneylist"])
			
			for slot, item in ipairs(moneyItems) do
				if item.itemValue then
					local row = guiGridListAddRow(laundererUI.gridlist["moneylist"])
					
					local name = ""
					local desc = exports["item-system"]:getItemDescription(item.itemID, item.itemValue)
					
					local amount65 = math.floor((item.itemValue/100) * 65)
					
					if name ~= desc and #desc > 0 then
						name = desc
					end
					
					local value = "Valer: $"..exports["global"]:formatMoney(amount65).." Dinero limpio"
					
					guiGridListSetItemText(laundererUI.gridlist["moneylist"], row, 1, name, false, false)
					guiGridListSetItemText(laundererUI.gridlist["moneylist"], row, 2, value, false, false)
					guiGridListSetItemData(laundererUI.gridlist["moneylist"], row, 1, item.itemValue)
				end
			end
		end
	end
end
addEvent("sendBackMoney", true)
addEventHandler("sendBackMoney", root, sendBackMoneyFunction)