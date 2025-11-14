local maintenanceShopOpen = false

maintenanceShopGUI = {
	window = {},
	button = {},
	label = {},
	gridlist = {},
	combobox = {},
	tabpanel = {},
	tab = {},
	image = {},
}

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function openMaintenanceShopWindow()
	if not maintenanceShopOpen then
		maintenanceShopOpen	= true
		showCursor(true)
		
		maintenanceShopGUI.window["main"] = dgsCreateWindow(0, 0, 550, 600, "Tienda de mantenimientos mecánicos", false)
		dgsWindowSetSizable(maintenanceShopGUI.window["main"], false)
		local windowBg = dxCreateTexture("images/shopbg.png", "argb", false)
		dgsSetProperty(maintenanceShopGUI.window["main"], "color", tocolor(150, 150, 150, 200))
		dgsSetProperty(maintenanceShopGUI.window["main"], "titleHeight", 0)
		dgsSetProperty(maintenanceShopGUI.window["main"], "image", windowBg)
		dgsSetProperty(maintenanceShopGUI.window["main"], "outline", {"center",1,tocolor(0,0,0,200),true,true,true,true})
		
		dgsCenterElement(maintenanceShopGUI.window["main"])
		
		maintenanceShopGUI.tabpanel["main"] = dgsCreateTabPanel(1, 125, 549, 475, false, maintenanceShopGUI.window["main"])
		dgsSetProperty(maintenanceShopGUI.tabpanel["main"], "tabColor", tocolor(accentColour[1], accentColour[2], accentColour[3], 150))
		dgsSetProperty(maintenanceShopGUI.tabpanel["main"], "bgColor", tocolor(50, 50, 50, 0))
		dgsSetProperty(maintenanceShopGUI.tabpanel["main"], "tabGapSize", {0, false})
		dgsSetProperty(maintenanceShopGUI.tabpanel["main"], "tabMinWidth", {55, false})
		
		maintenanceShopGUI.tab[0] = dgsCreateTab(toolsTabName, maintenanceShopGUI.tabpanel["main"])
		dgsSetProperty(maintenanceShopGUI.tab[0], "tabColor", {tocolor(accentColour[1], accentColour[2], accentColour[3], 150), tocolor(accentColour[1], accentColour[2], accentColour[3], 200), tocolor(accentColour[1], accentColour[2], accentColour[3], 225)})
		dgsSetProperty(maintenanceShopGUI.tab[0], "font", "default-bold")
		
		maintenanceShopGUI.gridlist[0] = dgsCreateGridList(0, 0, 549, 405, false, maintenanceShopGUI.tab[0])
		dgsSetProperty(maintenanceShopGUI.gridlist[0], "bgColor", tocolor(50, 50, 50, 100))
		dgsSetProperty(maintenanceShopGUI.gridlist[0],"leading", 15)
		dgsSetProperty(maintenanceShopGUI.gridlist[0], "scrollBarThick", 3)
		dgsSetProperty(maintenanceShopGUI.gridlist[0], "rowHeight", 64)
		dgsSetProperty(maintenanceShopGUI.gridlist[0], "rowTextPosOffset", {2, 0})
		dgsSetProperty(maintenanceShopGUI.gridlist[0], "rowTextSize", {1, 1})
		dgsSetProperty(maintenanceShopGUI.gridlist[0], "rowColor", {tocolor(50, 50, 50, 100), tocolor(50, 50, 50, 150), tocolor(50, 50, 50, 200)})
		dgsSetProperty(maintenanceShopGUI.gridlist[0], "font", "default-bold")
		dgsSetProperty(maintenanceShopGUI.gridlist[0], "clip", false) -- Permite que el texto fluya en varias líneas.
dgsSetProperty(maintenanceShopGUI.gridlist[0], "wordBreak", true) -- Permite la ruptura de palabras para ajustarse en varias líneas.

		local col1 = dgsGridListAddColumn(maintenanceShopGUI.gridlist[0], partImageText, 0.3)
		local col2 = dgsGridListAddColumn(maintenanceShopGUI.gridlist[0], partNameText, 0.57)
		local col3 = dgsGridListAddColumn(maintenanceShopGUI.gridlist[0], partPriceText, 0.4)
		
		for toolID, tool in pairs(toolItems) do
			row = dgsGridListAddRow(maintenanceShopGUI.gridlist[0])
			dgsGridListSetItemText(maintenanceShopGUI.gridlist[0], row, 2, tool.name)
			dgsGridListSetItemText(maintenanceShopGUI.gridlist[0], row, 3, "          "..currencyCharacter..""..exports["global"]:formatMoney((tool.cost or 0)*easyShopInflationRate))
			
			local filename = "images/none.png"
			if fileExists("images/Tools/"..toolID..".png") then
				filename = "images/Tools/"..toolID..".png"
			end
			
			maintenanceShopGUI.image["part:tools:"..toolID] = dgsCreateImage(0, 0, 64, 64, filename, false, maintenanceShopGUI.gridlist[0])
			dgsAttachToGridList(maintenanceShopGUI.image["part:tools:"..toolID], maintenanceShopGUI.gridlist[0], row, 1)
			
			dgsGridListSetItemData(maintenanceShopGUI.gridlist[0], row, 1, {partType="tool", id=toolID})
		end
		
		addEventHandler("onDgsGridListItemDoubleClick", maintenanceShopGUI.gridlist[0], function(button,state,item)
			if button == "left" and state == "down" then
				if item ~= -1 then
					local details = dgsGridListGetItemData(source, item, 1)
					
					triggerServerEvent("buyItemFromMaintenanceShopEvent", localPlayer, localPlayer, "tool", details.id)
					
					if closeWindowAfterPurchase then
						dgsCloseWindow(maintenanceShopGUI.window["main"])
					end
				end
			end
		end, false)
		
		for k, v in pairs(defaultMaintenanceTables) do
			maintenanceShopGUI.tab[k] = dgsCreateTab(k, maintenanceShopGUI.tabpanel["main"])
			dgsSetProperty(maintenanceShopGUI.tab[k], "tabColor", {tocolor(accentColour[1], accentColour[2], accentColour[3], 150), tocolor(accentColour[1], accentColour[2], accentColour[3], 200), tocolor(accentColour[1], accentColour[2], accentColour[3], 225)})
			dgsSetProperty(maintenanceShopGUI.tab[k], "font", "default-bold")
			
			maintenanceShopGUI.gridlist[k] = dgsCreateGridList(0, 0, 549, 405, false, maintenanceShopGUI.tab[k])
			dgsSetProperty(maintenanceShopGUI.gridlist[k], "bgColor", tocolor(50, 50, 50, 100))
			dgsSetProperty(maintenanceShopGUI.gridlist[k],"leading", 15)
			dgsSetProperty(maintenanceShopGUI.gridlist[k], "scrollBarThick", 3)
			dgsSetProperty(maintenanceShopGUI.gridlist[k], "rowHeight", 64)
			dgsSetProperty(maintenanceShopGUI.gridlist[k], "rowTextPosOffset", {2, 0})
			dgsSetProperty(maintenanceShopGUI.gridlist[k], "rowTextSize", {1, 1})
			dgsSetProperty(maintenanceShopGUI.gridlist[k], "rowColor", {tocolor(50, 50, 50, 100), tocolor(50, 50, 50, 150), tocolor(50, 50, 50, 200)})
			dgsSetProperty(maintenanceShopGUI.gridlist[k], "font", "default-bold")
			dgsSetProperty(maintenanceShopGUI.gridlist[0], "clip", false) -- Permite que el texto fluya en varias líneas.
dgsSetProperty(maintenanceShopGUI.gridlist[0], "wordBreak", true) -- Permite la ruptura de palabras para ajustarse en varias líneas.

			local col1 = dgsGridListAddColumn(maintenanceShopGUI.gridlist[k], partImageText, 0.25)
			local col2 = dgsGridListAddColumn(maintenanceShopGUI.gridlist[k], partNameText, 0.57)
			local col3 = dgsGridListAddColumn(maintenanceShopGUI.gridlist[k], partPriceText, 0.33)
			
			addEventHandler("onDgsGridListItemDoubleClick", maintenanceShopGUI.gridlist[k], function(button,state,item)
				if button == "left" and state == "down" then
					if item ~= -1 then
						local details = dgsGridListGetItemData(source, item, 1)
						
						triggerServerEvent("buyItemFromMaintenanceShopEvent", localPlayer, localPlayer, details.partType, details.id)
					end
				end
			end, false)
			
			local addedReplaceParts = {}
			local addedRepairParts = {}
			
			for _, vehPart in pairs(v) do
				if vehPart.replaceID then
					if not addedReplaceParts[vehPart.replaceID] then
						addedReplaceParts[vehPart.replaceID] = true
						
						row = dgsGridListAddRow(maintenanceShopGUI.gridlist[k])
						dgsGridListSetItemText(maintenanceShopGUI.gridlist[k], row, 2, replacementParts[vehPart.replaceID].name)
						dgsGridListSetItemText(maintenanceShopGUI.gridlist[k], row, 3, "          "..currencyCharacter..""..exports["global"]:formatMoney((replacementParts[vehPart.replaceID].cost or 0)*easyShopInflationRate))
						
						local filename = "images/none.png"
						if fileExists("images/Replacements/"..vehPart.replaceID..".png") then
							filename = "images/Replacements/"..vehPart.replaceID..".png"
						end
						
						maintenanceShopGUI.image["part:replace:"..vehPart.replaceID] = dgsCreateImage(0, 0, 64, 64, filename, false, maintenanceShopGUI.gridlist[k])
						dgsAttachToGridList(maintenanceShopGUI.image["part:replace:"..vehPart.replaceID], maintenanceShopGUI.gridlist[k], row, 1)
						
						dgsGridListSetItemData(maintenanceShopGUI.gridlist[k], row, 1, {partType="replace", id=vehPart.replaceID})
					end
				end
				
				if vehPart.repairID then
					if not addedRepairParts[vehPart.repairID] then
						addedRepairParts[vehPart.repairID] = true
						
						row = dgsGridListAddRow(maintenanceShopGUI.gridlist[k])
						dgsGridListSetItemText(maintenanceShopGUI.gridlist[k], row, 2, repairParts[vehPart.repairID].name)
						dgsGridListSetItemText(maintenanceShopGUI.gridlist[k], row, 3, "          "..currencyCharacter..""..exports["global"]:formatMoney((repairParts[vehPart.repairID].cost or 0)*easyShopInflationRate))
						
						local filename = "images/none.png"
						if fileExists("images/Repairs/"..vehPart.repairID..".png") then
							filename = "images/Repairs/"..vehPart.repairID..".png"
						end
						
						maintenanceShopGUI.image["part:repair:"..vehPart.repairID] = dgsCreateImage(0, 0, 64, 64, filename, false, maintenanceShopGUI.gridlist[k])
						dgsAttachToGridList(maintenanceShopGUI.image["part:repair:"..vehPart.repairID], maintenanceShopGUI.gridlist[k], row, 1)
						
						dgsGridListSetItemData(maintenanceShopGUI.gridlist[k], row, 1, {partType="repair", id=vehPart.repairID})
					end
				end
			end
		end
		
		addEventHandler("onDgsWindowClose",	maintenanceShopGUI.window["main"], function()		
			if windowFadeTime and tonumber(windowFadeTime) then
				cancelEvent()
			
				dgsAlphaTo(source, 0, "OutQuad", windowFadeTime)
				
				setTimer(function()
					destroyElement(maintenanceShopGUI.window["main"])
					
					maintenanceShopOpen = false
					showCursor(false)
					
					if isCursorShowing() then
						executeCommandHandler("togglecursor")
					end
				end, windowFadeTime, 1)
			else
				maintenanceShopOpen = false
				showCursor(false)
				
				if isCursorShowing() then
					executeCommandHandler("togglecursor")
				end
			end
		end, false)
		
		maintenanceShopGUI.label["doubleclick"] = dgsCreateLabel(10, 565, 430, 15, doubleClickToPurchaseText, false, maintenanceShopGUI.window["main"])
		dgsLabelSetHorizontalAlign(maintenanceShopGUI.label["doubleclick"], "center")
		dgsSetFont(maintenanceShopGUI.label["doubleclick"], "default-bold")
		
		if windowFadeTime and tonumber(windowFadeTime) then
			dgsSetAlpha(maintenanceShopGUI.window["main"], 0)
			dgsAlphaTo(maintenanceShopGUI.window["main"], 1, "OutQuad", windowFadeTime)
		end
	end
end
addEvent("openMaintenanceShopWindowEvent", true)
addEventHandler("openMaintenanceShopWindowEvent", root, openMaintenanceShopWindow)