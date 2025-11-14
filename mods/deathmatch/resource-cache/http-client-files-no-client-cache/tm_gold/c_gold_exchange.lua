local goldExchangeNPC = createPed(223, 283.1103515625, -2068.169921875, 3084.7451171875)
setElementRotation(goldExchangeNPC, 0, 0, 90)
setElementDimension(goldExchangeNPC, 0)
setElementInterior(goldExchangeNPC, 0)
setElementData(goldExchangeNPC, "talk", 1, true)
setElementData(goldExchangeNPC, "name", "Solomon Goldstein", true)
setElementData(goldExchangeNPC, "rpp.npc.type", "goldexchange", true)
setElementFrozen(goldExchangeNPC, true)

DGS = exports["dgs"]

goldExchangeStore = false
goldExchangeStoreGUI = {
	window = {},
	button = {},
	label = {},
}
function openGoldExchangeStore(goldPrice)
	if goldExchangeStore == false then
		showCursor(true)
		goldExchangeStore = true
		
		goldExchangeStoreGUI.window["main"] = DGS:dgsCreateWindow(0, 0, 400, 320, "The Goldstein Bullion Brokerage", false)
		DGS:dgsWindowSetCloseButtonEnabled(goldExchangeStoreGUI.window["main"], false)
		DGS:dgsCenterElement(goldExchangeStoreGUI.window["main"])
		
		goldExchangeStoreGUI.label["descriptionlabel"] = DGS:dgsCreateLabel(10, 5, 380, 30, "¡Shalom! ¿Estás aquí para invertir en una verdadera seguridad financiera? Bueno, mi goy\n ¡Soy tu hombre!\n No te daré el rollo habitual, ¡es oro!\n Entonces, ¿cómo puedo ayudarte?\n\nPrecio del Oro Hoy: $"..exports["global"]:formatMoney(roundto(goldPrice, 2)).."/g\n(Actualizado diariamente a las 6 PM)", false, goldExchangeStoreGUI.window["main"], tocolor(255, 255, 255), 1, 1)
		DGS:dgsLabelSetHorizontalAlign(goldExchangeStoreGUI.label["descriptionlabel"], "center")
		DGS:dgsSetProperty(goldExchangeStoreGUI.label["descriptionlabel"],"wordBreak",true)
		
		goldExchangeStoreGUI.button["buygold"] = DGS:dgsCreateButton(0, 140, 150, 40, "Comprar Oro", false, goldExchangeStoreGUI.window["main"])
		DGS:dgsCenterElement(goldExchangeStoreGUI.button["buygold"], false, true)
		addEventHandler("onDgsMouseClickDown", goldExchangeStoreGUI.button["buygold"], function()
			if source == goldExchangeStoreGUI.button["buygold"] then
				DGS:dgsCloseWindow(goldExchangeStoreGUI.window["main"])
				
				openGoldExchangeStoreBuy(goldPrice)
			end
		end)
		
		goldExchangeStoreGUI.button["sellgold"] = DGS:dgsCreateButton(0, 190, 150, 40, "Vender Oro", false, goldExchangeStoreGUI.window["main"])
		DGS:dgsCenterElement(goldExchangeStoreGUI.button["sellgold"], false, true)
		addEventHandler("onDgsMouseClickDown", goldExchangeStoreGUI.button["sellgold"], function()
			if source == goldExchangeStoreGUI.button["sellgold"] then
				DGS:dgsCloseWindow(goldExchangeStoreGUI.window["main"])
				
				openGoldExchangeStoreSell(goldPrice)
			end
		end)
		
		goldExchangeStoreGUI.button["closestore"] = DGS:dgsCreateButton(0, 240, 150, 40, "Cerrar", false, goldExchangeStoreGUI.window["main"])
		DGS:dgsCenterElement(goldExchangeStoreGUI.button["closestore"], false, true)
		
		addEventHandler("onDgsMouseClickDown", goldExchangeStoreGUI.button["closestore"], function()
			if source == goldExchangeStoreGUI.button["closestore"] then
				DGS:dgsCloseWindow(goldExchangeStoreGUI.window["main"])
			end
		end)
		
		addEventHandler("onDgsWindowClose", root, function()
			if source == goldExchangeStoreGUI.window["main"] then
				showCursor(false)
				goldExchangeStore = false
			end
		end)
	end
end
addEvent("openGoldExchangeStore", true)
addEventHandler("openGoldExchangeStore", root, openGoldExchangeStore)

goldExchangeStoreBuy = false
goldExchangeStoreBuyGUI = {
	window = {},
	button = {},
	label = {},
	gridlist = {},
}

function openGoldExchangeStoreBuy(goldPrice)
	if goldExchangeStoreBuy == false then
		showCursor(true)
		goldExchangeStoreBuy = true
		
		goldExchangeStoreBuyGUI.window["main"] = DGS:dgsCreateWindow(0, 0, 400, 350, "The Goldstein Bullion Brokerage - Menú de Compradores", false)
		DGS:dgsWindowSetCloseButtonEnabled(goldExchangeStoreBuyGUI.window["main"], false)
		DGS:dgsCenterElement(goldExchangeStoreBuyGUI.window["main"])
		
		goldExchangeStoreBuyGUI.label["descriptionlabel"] = DGS:dgsCreateLabel(10, 5, 380, 30, "¡Tan kosher que viene envuelto en un paquete de seguridad! ¿Cuánto deseas?\nPrecio del Oro Hoy: $"..exports["global"]:formatMoney(roundto(goldPrice, 2)).."/g + "..goldTaxFee.."% de Comisión\n(Actualizado diariamente a las 6 PM)", false, goldExchangeStoreBuyGUI.window["main"], tocolor(255, 255, 255), 1, 1)
		DGS:dgsLabelSetHorizontalAlign(goldExchangeStoreBuyGUI.label["descriptionlabel"], "center")
		DGS:dgsSetProperty(goldExchangeStoreBuyGUI.label["descriptionlabel"],"wordBreak",true)
		
		goldExchangeStoreBuyGUI.gridlist["goldlist"] = DGS:dgsCreateGridList(10, 70, 380, 140, false, goldExchangeStoreBuyGUI.window["main"])
		DGS:dgsGridListAddColumn(goldExchangeStoreBuyGUI.gridlist["goldlist"], "Peso del Oro", 0.5)
		DGS:dgsGridListAddColumn(goldExchangeStoreBuyGUI.gridlist["goldlist"], "Precio", 0.45)
		
		if goldWeights then
			for k, v in ipairs(goldWeights) do 
				local row = DGS:dgsGridListAddRow(goldExchangeStoreBuyGUI.gridlist["goldlist"])
				DGS:dgsGridListSetItemText(goldExchangeStoreBuyGUI.gridlist["goldlist"], row, 1, v.name)
				local goldPriceWeight = roundto(v.weight * goldPrice, 0)
				local goldPriceDivided = goldPriceWeight/100
				local goldPriceTaxFee = goldPriceDivided * goldTaxFee
				
				DGS:dgsGridListSetItemText(goldExchangeStoreBuyGUI.gridlist["goldlist"], row, 2, "$"..exports["global"]:formatMoney(roundto((v.weight * goldPrice) + goldPriceTaxFee, 0)))
				
				DGS:dgsGridListSetItemData(goldExchangeStoreBuyGUI.gridlist["goldlist"], row, 1, {v.weight, roundto((v.weight * goldPrice), 0), roundto(goldPriceTaxFee, 0)})
			end
		end
		
		goldExchangeStoreBuyGUI.button["buygold"] = DGS:dgsCreateButton(0, 220, 150, 40, "Comprar Oro", false, goldExchangeStoreBuyGUI.window["main"])
		DGS:dgsCenterElement(goldExchangeStoreBuyGUI.button["buygold"], false, true)
		addEventHandler("onDgsMouseClickDown", goldExchangeStoreBuyGUI.button["buygold"], function()
			if source == goldExchangeStoreBuyGUI.button["buygold"] then
				local selectedRow, selectedColumn = DGS:dgsGridListGetSelectedItem(goldExchangeStoreBuyGUI.gridlist["goldlist"])
				if selectedRow ~= -1 then 
					local data = DGS:dgsGridListGetItemData(goldExchangeStoreBuyGUI.gridlist["goldlist"], selectedRow, 1)
					if data then
						triggerServerEvent("buyGoldFromExchangeNPC", localPlayer, localPlayer, data)
						
						DGS:dgsCloseWindow(goldExchangeStoreBuyGUI.window["main"])
						showCursor(false)
						goldExchangeStoreBuy = false
						return
					end
				end
				
				exports["notifications"]:addNotification("Debes seleccionar una cantidad de Oro para comprar.", "error")
			end
		end)
		
		goldExchangeStoreBuyGUI.button["closestore"] = DGS:dgsCreateButton(0, 270, 150, 40, "Cerrar", false, goldExchangeStoreBuyGUI.window["main"])
		DGS:dgsCenterElement(goldExchangeStoreBuyGUI.button["closestore"], false, true)
		
		addEventHandler("onDgsMouseClickDown", goldExchangeStoreBuyGUI.button["closestore"], function()
			if source == goldExchangeStoreBuyGUI.button["closestore"] then
				DGS:dgsCloseWindow(goldExchangeStoreBuyGUI.window["main"])
				showCursor(false)
				goldExchangeStoreBuy = false
			end
		end)
	end
end

goldExchangeStoreSell = false
goldExchangeStoreSellGUI = {
	window = {},
	button = {},
	label = {},
	gridlist = {},
}

function openGoldExchangeStoreSell(goldPrice)
	if goldExchangeStoreSell == false then
		showCursor(true)
		goldExchangeStoreSell = true
		
		goldExchangeStoreSellGUI.window["main"] = DGS:dgsCreateWindow(0, 0, 400, 350, "The Goldstein Bullion Brokerage - Menú de Vendedores", false)
		DGS:dgsWindowSetCloseButtonEnabled(goldExchangeStoreSellGUI.window["main"], false)
		DGS:dgsCenterElement(goldExchangeStoreSellGUI.window["main"])
		
		goldExchangeStoreSellGUI.label["descriptionlabel"] = DGS:dgsCreateLabel(10, 5, 380, 30, "¡Tan kosher que viene envuelto en un paquete de seguridad! ¿Cuánto deseas?\nPrecio del Oro Hoy: $"..exports["global"]:formatMoney(roundto(goldPrice, 2)).."/g - "..goldSellTaxFee.."% de Comisión\n(Actualizado diariamente a las 6 PM)", false, goldExchangeStoreSellGUI.window["main"], tocolor(255, 255, 255), 1, 1)
		DGS:dgsLabelSetHorizontalAlign(goldExchangeStoreSellGUI.label["descriptionlabel"], "center")
		DGS:dgsSetProperty(goldExchangeStoreSellGUI.label["descriptionlabel"],"wordBreak",true)
		
		goldExchangeStoreSellGUI.gridlist["goldlist"] = DGS:dgsCreateGridList(10, 70, 380, 140, false, goldExchangeStoreSellGUI.window["main"])
		DGS:dgsGridListAddColumn(goldExchangeStoreSellGUI.gridlist["goldlist"], "Artículo de Oro", 0.5)
		DGS:dgsGridListAddColumn(goldExchangeStoreSellGUI.gridlist["goldlist"], "Serial del Oro", 0.22)
		DGS:dgsGridListAddColumn(goldExchangeStoreSellGUI.gridlist["goldlist"], "Precio", 0.225)
		
		local items = exports["item-system"]:getItems(localPlayer)
		if items then
			for k, v in pairs(items) do 
				local itemID = v[1]
				local itemValue = v[2] 
				local metadata = v[4] 
				
				if itemID == 61 and metadata and metadata.gold_serial and exports["item-system"]:hasItem(localPlayer, 97, tonumber(metadata.gold_serial)) then
					local goldPriceWeight = goldPrice * itemValue
					local goldPriceDivided = goldPriceWeight/100
					local goldPriceSaleTaxFee = goldPriceDivided * goldSellTaxFee
					
					local row = DGS:dgsGridListAddRow(goldExchangeStoreSellGUI.gridlist["goldlist"])
					DGS:dgsGridListSetItemText(goldExchangeStoreSellGUI.gridlist["goldlist"], row, 1, exports["item-system"]:getItemName(itemID, itemValue))
					DGS:dgsGridListSetItemText(goldExchangeStoreSellGUI.gridlist["goldlist"], row, 2, metadata.gold_serial)
					DGS:dgsGridListSetItemText(goldExchangeStoreSellGUI.gridlist["goldlist"], row, 3, "$"..exports["global"]:formatMoney(roundto(goldPriceWeight - roundto(goldPriceSaleTaxFee, 0), 0)))
					
					DGS:dgsGridListSetItemData(goldExchangeStoreSellGUI.gridlist["goldlist"], row, 1, {itemValue, roundto((itemValue * goldPrice), 0), roundto(goldPriceSaleTaxFee, 0), metadata})
				end
			end
		end
		
		goldExchangeStoreSellGUI.button["sellgold"] = DGS:dgsCreateButton(0, 220, 150, 40, "Vender Oro", false, goldExchangeStoreSellGUI.window["main"])
		DGS:dgsCenterElement(goldExchangeStoreSellGUI.button["sellgold"], false, true)
		addEventHandler("onDgsMouseClickDown", goldExchangeStoreSellGUI.button["sellgold"], function()
			if source == goldExchangeStoreSellGUI.button["sellgold"] then
				local selectedRow, selectedColumn = DGS:dgsGridListGetSelectedItem(goldExchangeStoreSellGUI.gridlist["goldlist"])
				if selectedRow ~= -1 then 
					local data = DGS:dgsGridListGetItemData(goldExchangeStoreSellGUI.gridlist["goldlist"], selectedRow, 1)
					if data then
						triggerServerEvent("sellGoldToExchangeNPC", localPlayer, localPlayer, data)
						
						DGS:dgsCloseWindow(goldExchangeStoreSellGUI.window["main"])
						showCursor(false)
						goldExchangeStoreSell = false
						return
					end
				end
				
				exports["notifications"]:addNotification("Debes seleccionar una pieza de Oro para vender.", "error")
			end
		end)
		
		goldExchangeStoreSellGUI.button["closestore"] = DGS:dgsCreateButton(0, 270, 150, 40, "Cerrar", false, goldExchangeStoreSellGUI.window["main"])
		DGS:dgsCenterElement(goldExchangeStoreSellGUI.button["closestore"], false, true)
		
		addEventHandler("onDgsMouseClickDown", goldExchangeStoreSellGUI.button["closestore"], function()
			if source == goldExchangeStoreSellGUI.button["closestore"] then
				DGS:dgsCloseWindow(goldExchangeStoreSellGUI.window["main"])
				showCursor(false)
				goldExchangeStoreSell = false
			end
		end)
	end
end
