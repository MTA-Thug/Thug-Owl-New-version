loadstring(exports.dgs:dgsImportFunction())()

fishmongerGUI = {
	window = {},
	button = {},
	label = {},
	gridlist = {},
}

local sx, sy = guiGetScreenSize()

local fishmongerGUIShowing = false
function showFishmongerGUI()
	if not fishmongerGUIShowing then
		fishmongerGUIShowing = true
		showCursor(true)
		
		local width, height = 500, 500
		
		fishmongerGUI.window["main"] = dgsCreateWindow(sx/2-width/2, sy/2-height/2, width, height, "Mercado de Pescado", false)
		dgsWindowSetCloseButtonEnabled(fishmongerGUI.window["main"], false)
		
		fishmongerGUI.label["welcome"] = dgsCreateLabel(20, 5, 460, 30, "El pescadero dice:", false, fishmongerGUI.window["main"])
		dgsLabelSetVerticalAlign(fishmongerGUI.label["welcome"], "center")
		dgsLabelSetHorizontalAlign(fishmongerGUI.label["welcome"], "left")
		dgsSetFont(fishmongerGUI.label["welcome"], "default-bold")
		
		fishmongerGUI.label["welcome"] = dgsCreateLabel(20, 30, 460, 30, "Oye, ¿tienes algún buen pescado que quieras vender? A veces la gente trae cosas equivocadas, pero puedo echar un vistazo si no estás seguro...", false, fishmongerGUI.window["main"])
		dgsLabelSetVerticalAlign(fishmongerGUI.label["welcome"], "center")
		dgsLabelSetHorizontalAlign(fishmongerGUI.label["welcome"], "center")
		dgsSetProperty(fishmongerGUI.label["welcome"], "wordBreak", true)
		--dgsSetFont(fishmongerGUI.label["welcome"], "default-bold")
		
		fishmongerGUI.label["carriedfish"] = dgsCreateLabel(20, 70, 460, 10, "Pescado llevado:", false, fishmongerGUI.window["main"])
		dgsLabelSetVerticalAlign(fishmongerGUI.label["carriedfish"], "center")
		dgsLabelSetHorizontalAlign(fishmongerGUI.label["carriedfish"], "left")
		dgsSetFont(fishmongerGUI.label["carriedfish"], "default-bold")
		
		fishmongerGUI.gridlist["fishlist"] = dgsCreateGridList(20, 85, 460, 300, false, fishmongerGUI.window["main"])
		fishNameCol = dgsGridListAddColumn(fishmongerGUI.gridlist["fishlist"], "Nombre - Peso", 0.95)
		triggerServerEvent("getPlayerFish", localPlayer, localPlayer)
		
		fishmongerGUI.button["valuefish"] = dgsCreateButton(20, 390, 460, 30, "Valorar Pescado", false, fishmongerGUI.window["main"])
		dgsSetEnabled(fishmongerGUI.button["valuefish"], false)
		addEventHandler("onDgsMouseClickDown", fishmongerGUI.button["valuefish"], function()
			local row, col = dgsGridListGetSelectedItem(fishmongerGUI.gridlist["fishlist"])
			if col ~= -1 and row ~= -1 then
				fishmongerGUIShowing = false
				local data = dgsGridListGetItemData(fishmongerGUI.gridlist["fishlist"], row, col)
				local theFishItemID = data[1]
				local theFishItemValue = data[2]
				
				showValueFishGUI(theFishItemID, theFishItemValue)
				
				dgsCloseWindow(fishmongerGUI.window["main"])
			end
		end, false)
		
		addEventHandler("onDgsMouseClickDown", root, function() -- enable button when click on a fish
			if source == fishmongerGUI.gridlist["fishlist"] then
				local row, col = dgsGridListGetSelectedItem(fishmongerGUI.gridlist["fishlist"])
				if col ~= -1 and row ~= -1 then
					dgsSetEnabled(fishmongerGUI.button["valuefish"], true)
				else
					dgsSetEnabled(fishmongerGUI.button["valuefish"], false)
				end
			end
		end)
		
		fishmongerGUI.button["closemarket"] = dgsCreateButton(20, 430, 460, 30, "Salir del Mercado", false, fishmongerGUI.window["main"])
		addEventHandler("onDgsMouseClickDown", root, function()
			if source == fishmongerGUI.button["closemarket"] then
				dgsCloseWindow(fishmongerGUI.window["main"])
				showCursor(false)
				fishmongerGUIShowing = false
			end
		end)
	end
end
addEvent("showFishmongerGUI", true)
addEventHandler("showFishmongerGUI", root, showFishmongerGUI)

function sendBackFish(playerItems)
	if playerItems then
		if fishmongerGUI.gridlist["fishlist"] then
			for slot, item in pairs(playerItems) do
				if tonumber(item[1]) >= 305 and tonumber(item[1]) <= 324 then
					local fishType = false
					
					for k, v in pairs(fishSpecies) do
						for k2, v2 in pairs(v) do
							if v2.itemID == tonumber(item[1]) then
								fishType = k
								break
							end
						end
					end

					if fishType then
						local metadata = item[4]
						local newitemID = tonumber(item[1])
						local newitemValue = tonumber(item[2]) 
						
						if metadata then
							local row = dgsGridListAddRow(fishmongerGUI.gridlist["fishlist"])
							local name = exports["item-system"]:getItemName(newitemID, newitemValue)
							local desc = exports["item-system"]:getItemDescription(newitemID, newitemValue)
							
							if desc and name ~= desc and #desc > 0 then
								name = name .. " - " .. desc
							end
							
							dgsGridListSetItemText(fishmongerGUI.gridlist["fishlist"], row, 1, name, false, false)
							dgsGridListSetItemData(fishmongerGUI.gridlist["fishlist"], row, 1, {newitemID, newitemValue})
						end
					end
				end
			end
		end
	end
end
addEvent("sendBackFish", true)
addEventHandler("sendBackFish", root, sendBackFish)

valueFishGUI = {
	window = {},
	button = {},
	image = {},
	label = {},
}

function explode(div,str) -- credit: http://richard.warburton.it
  if (div=='') then return false end
  local pos,arr = 0,{}
  -- for each divider found
  for st,sp in function() return string.find(str,div,pos,true) end do
    table.insert(arr,string.sub(str,pos,st-1)) -- Attach chars left of current divider
    pos = sp + 1 -- Jump past current divider
  end
  table.insert(arr,string.sub(str,pos)) -- Attach chars right of last divider
  return arr
end

local valueFishGUIShowing = false
function showValueFishGUI(fishItemID, fishItemValue)
	if not valueFishGUIShowing then
		--print(fishItemValue)
		
		local fishID = false
		local fishType = false
		local fishWeight = tonumber(fishItemValue)
		
		for k, v in pairs(fishSpecies) do
			for k2, v2 in pairs(v) do
				if v2.itemID == tonumber(fishItemID) then
					fishID = k2
					fishType = k
					break
				end
			end
		end
		
		if fishID and fishType and fishWeight then
			valueFishGUIShowing = true
			showCursor(true)
			local width, height = 350, 400
			
			valueFishGUI.window["main"] = dgsCreateWindow(sx/2-width/2, sy/2-height/2, width, height, "Mercado de Pescado - Evaluación", false)
			dgsWindowSetCloseButtonEnabled(valueFishGUI.window["main"], false)
			
			valueFishGUI.label["speciestitle"] = dgsCreateLabel(20, 5, 310, 30, "Especies:", false, valueFishGUI.window["main"])
			dgsLabelSetVerticalAlign(valueFishGUI.label["speciestitle"], "center")
			dgsLabelSetHorizontalAlign(valueFishGUI.label["speciestitle"], "left")
			dgsSetFont(valueFishGUI.label["speciestitle"], "default-bold")
			
			valueFishGUI.label["species"] = dgsCreateLabel(20, 30, 155, 30, getFishName(fishID, fishType), false, valueFishGUI.window["main"])
			dgsLabelSetVerticalAlign(valueFishGUI.label["species"], "center")
			dgsLabelSetHorizontalAlign(valueFishGUI.label["species"], "center")
			dgsSetFont(valueFishGUI.label["species"], "default-bold")
			
			valueFishGUI.label["weighttitle"] = dgsCreateLabel(195, 5, 310, 30, "Peso:", false, valueFishGUI.window["main"])
			dgsLabelSetVerticalAlign(valueFishGUI.label["weighttitle"], "center")
			dgsLabelSetHorizontalAlign(valueFishGUI.label["weighttitle"], "left")
			dgsSetFont(valueFishGUI.label["weighttitle"], "default-bold")
			
			valueFishGUI.label["weighttitle"] = dgsCreateLabel(195, 30, 155, 30, fishWeight.."lbs", false, valueFishGUI.window["main"])
			dgsLabelSetVerticalAlign(valueFishGUI.label["weighttitle"], "center")
			dgsLabelSetHorizontalAlign(valueFishGUI.label["weighttitle"], "center")
			dgsSetFont(valueFishGUI.label["weighttitle"], "default-bold")
			
			local imgSize = 200
			valueFishGUI.image["catchimage"] = dgsCreateImage(350/2-imgSize/2, 60, imgSize, imgSize, getFishImage(fishType, fishID), false, valueFishGUI.window["main"])
			
			local fishValue = math.floor((fishSpecies[fishType][fishID].price or 0) * fishWeight)
			
			valueFishGUI.button["keepfish"] = dgsCreateButton(20, 320, 100, 30, "Quedarse con el Pescado", false, valueFishGUI.window["main"])
			addEventHandler("onDgsMouseClickDown", root, function()
				if source == valueFishGUI.button["keepfish"] then
					dgsCloseWindow(valueFishGUI.window["main"])
					showCursor(false)
					valueFishGUIShowing = false
					showFishmongerGUI()
				end
			end)
			
			valueFishGUI.button["sellfish"] = dgsCreateButton(350-20-100, 320, 100, 30, "Vender Pescado", false, valueFishGUI.window["main"])
			addEventHandler("onDgsMouseClickDown", valueFishGUI.button["sellfish"], function()
				dgsCloseWindow(valueFishGUI.window["main"])
				showCursor(false)
				valueFishGUIShowing = false
				
				triggerServerEvent("sellFishToMarket", localPlayer, fishItemID, fishWeight, fishValue)
			end, false)
			
			valueFishGUI.label["fishmongersays"] = dgsCreateLabel(20, 265, 310, 20, "El pescadero dice:", false, valueFishGUI.window["main"])
			dgsLabelSetHorizontalAlign(valueFishGUI.label["fishmongersays"], "left")
			dgsSetFont(valueFishGUI.label["fishmongersays"], "default-bold")
			
			if fishSpecies[fishType][fishID] and fishSpecies[fishType][fishID].price and fishValue >= 1 then
				valueFishGUI.label["fishmongersays"] = dgsCreateLabel(20, 285, 310, 20, "Oye, ese es un buen pescado, te podemos dar "..exports["global"]:getCurrencyCharacter()..""..fishValue.." por él.", false, valueFishGUI.window["main"])
				dgsLabelSetHorizontalAlign(valueFishGUI.label["fishmongersays"], "center")
				dgsSetEnabled(valueFishGUI.button["keepfish"], true)
			else
				valueFishGUI.label["fishmongersays"] = dgsCreateLabel(20, 285, 310, 20, "Lo siento amigo, eso no vale nada para nosotros.", false, valueFishGUI.window["main"])
				dgsLabelSetHorizontalAlign(valueFishGUI.label["fishmongersays"], "center")
				dgsSetEnabled(valueFishGUI.button["sellfish"], false)
			end
		else
			outputChatBox("El pescadero dice: Hay algo raro con ese pescado...", 255, 255, 255)
		end
	end
end
addEvent("showValueFishGUI", true)
addEventHandler("showValueFishGUI", root, showValueFishGUI)
