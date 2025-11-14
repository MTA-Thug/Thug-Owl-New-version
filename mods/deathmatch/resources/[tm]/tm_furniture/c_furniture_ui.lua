local serverColour = exports["global"]:getServerColour()

loadstring(exports.dgs:dgsImportFunction())() --Import functions before

furnitureUI = {
	window = {},
	button = {},
	gridlist = {},
	combobox = {},
	scrollbar = {},
	tabpanel = {},
	tab = {},
	label = {},
	preview = {},
}

furnitureListShow = false
local windowFading = false
local currentTab = false
local sx, sy = guiGetScreenSize()
local windowBg = dxCreateTexture("images/bg.png", "argb", false)
local rotateFurnitureTimer = false

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function openFurnitureList(skipFade)
	if windowFading then return end
	
	if not serverColour then
		serverColour = exports["global"]:getServerColour()
	end
	
	if not furnitureListShow then
		furnitureListShow = true
		showCursor(true)
		
		local width = 550
		local height = 350
		
		furnitureUI.window["main"] = dgsCreateWindow(sx-width, sy-height-25, width, height, "Lista Muebles - Editor Muebles", false)
		dgsWindowSetCloseButtonEnabled(furnitureUI.window["main"], false)
		dgsWindowSetSizable(furnitureUI.window["main"], false)
		dgsCenterElement(furnitureUI.window["main"])
		if not windowBg then windowBg = dxCreateTexture("images/bg.png", "argb", false) end
		dgsSetProperty(furnitureUI.window["main"], "color", tocolor(255, 255, 255, 175))
		dgsSetProperty(furnitureUI.window["main"], "titleHeight", 0)
		dgsSetProperty(furnitureUI.window["main"], "image", windowBg)
		dgsSetProperty(furnitureUI.window["main"], "outline", {"center",1,tocolor(0,0,0,200),true,true,true,true})
		
		addEventHandler("onDgsWindowClose",	furnitureUI.window["main"], function()		
			if furniturePreview and isElement(furniturePreview) then destroyElement(furniturePreview) furniturePreview = false end
			if furnitureImage and isElement(furnitureImage) then destroyElement(furnitureImage) furnitureImage = false end
			if rotateFurnitureTimer and isTimer(rotateFurnitureTimer) then killTimer(rotateFurnitureTimer) rotateFurnitureTimer = false end
			if furnitureUI.preview["furniturePreview"] and isElement(furnitureUI.preview["furniturePreview"]) then destroyElement(furnitureUI.preview["furniturePreview"]) end
		
			if windowFadeTime and tonumber(windowFadeTime) then
				cancelEvent()
				
				windowFading = true
				
				setTimer(function()
					windowFading = false
				end, windowFadeTime, 1)
				
				dgsAlphaTo(source, 0, "OutQuad", windowFadeTime)
				
				setTimer(function()
					if furnitureUI.window["main"] and isElement(furnitureUI.window["main"]) then destroyElement(furnitureUI.window["main"]) end
					
					furnitureListShow = false
					
					showCursor(false)
					
					if isCursorShowing() then
						executeCommandHandler("togglecursor")
					end
					
					if currentEditingObject then		
						executeCommandHandler("togglecursor")
					end
				end, windowFadeTime, 1)
			else
				furnitureListShow = false
				showCursor(false)
				
				if isCursorShowing() then
					executeCommandHandler("togglecursor")
				end
			end
		end, false)
		
		currentTab = "current"
		
		furnitureUI.tabpanel[1] = dgsCreateTabPanel(5, 5, 540, 340, false, furnitureUI.window["main"])
		dgsSetProperty(furnitureUI.tabpanel[1], "tabGapSize", {0, false})
		dgsSetProperty(furnitureUI.tabpanel[1], "tabMinWidth", {142, false})
		dgsSetProperty(furnitureUI.tabpanel[1], "bgColor", tocolor(50, 50, 50, 0))
		
		furnitureUI.tab["current"] = dgsCreateTab("Muebles Propios", furnitureUI.tabpanel[1])
		dgsSetProperty(furnitureUI.tab["current"], "tabColor", {tocolor(serverColour[1], serverColour[2], serverColour[3], 150), tocolor(serverColour[1], serverColour[2], serverColour[3], 200), tocolor(serverColour[1], serverColour[2], serverColour[3], 225)})
		dgsSetProperty(furnitureUI.tab["current"], "font", "default-bold")
		
		furnitureUI.gridlist["current"] = dgsCreateGridList(0, 0, 300, 320, false, furnitureUI.tab["current"])
		local col1 = dgsGridListAddColumn(furnitureUI.gridlist["current"], "ID", 0.175)
		local col2 = dgsGridListAddColumn(furnitureUI.gridlist["current"], "Nombre", 0.825)
		dgsSetProperty(furnitureUI.gridlist["current"], "bgColor", tocolor(50, 50, 50, 100))
		dgsSetProperty(furnitureUI.gridlist["current"], "rowColor", {tocolor(50, 50, 50, 100), tocolor(50, 50, 50, 150), tocolor(50, 50, 50, 200)})
		dgsSetProperty(furnitureUI.gridlist["current"], "font", "default-bold")
		dgsSetProperty(furnitureUI.gridlist["current"], "rowHeight", 32)
		dgsSetProperty(furnitureUI.gridlist["current"], "rowTextSize", {1.2, 1.2})
		dgsSetProperty(furnitureUI.gridlist["current"], "scrollBarThick", 3)
		dgsSetProperty(furnitureUI.gridlist["current"], "scrollBarState", {nil, false})
		local glsb = dgsGridListGetScrollBar(furnitureUI.gridlist["current"])
		dgsSetProperty(glsb, "cursorColor",{tocolor(serverColour[1], serverColour[2], serverColour[3], 150), tocolor(serverColour[1], serverColour[2], serverColour[3], 200), tocolor(serverColour[1], serverColour[2], serverColour[3], 225)})
		
		addEventHandler("onDgsGridListSelect", furnitureUI.gridlist["current"], handlePreviewWindow)
		
		if currentFurniture and #currentFurniture > 0 then
			for k, v in pairs(currentFurniture) do
				if v and isElement(v) then
					local slot = getElementData(v, "interior:furniture:slot")
					local name = getElementData(v, "interior:furniture:name")
					local model =  getElementData(v, "interior:furniture:id")
					if model and slot and name then
						row = dgsGridListAddRow(furnitureUI.gridlist["current"])
						dgsGridListSetItemText(furnitureUI.gridlist["current"], row, 1, slot)
						dgsGridListSetItemText(furnitureUI.gridlist["current"], row, 2, name)
						
						dgsGridListSetItemData(furnitureUI.gridlist["current"], row, 1, slot)
						dgsGridListSetItemData(furnitureUI.gridlist["current"], row, 2, model)
					end
				end
			end
		end
		
		furnitureUI.tab["catalogue"] = dgsCreateTab("Catalogo Muebles", furnitureUI.tabpanel[1])
		dgsSetProperty(furnitureUI.tab["catalogue"], "tabColor", {tocolor(serverColour[1], serverColour[2], serverColour[3], 150), tocolor(serverColour[1], serverColour[2], serverColour[3], 200), tocolor(serverColour[1], serverColour[2], serverColour[3], 225)})
		dgsSetProperty(furnitureUI.tab["catalogue"], "font", "default-bold")
		
		furnitureUI.gridlist["catalogue"] = dgsCreateGridList(0, 0, 300, 320, false, furnitureUI.tab["catalogue"])
		local col1 = dgsGridListAddColumn(furnitureUI.gridlist["catalogue"], "Modelo", 0.175)
		local col2 = dgsGridListAddColumn(furnitureUI.gridlist["catalogue"], "Nombre", 0.5)
		local col2 = dgsGridListAddColumn(furnitureUI.gridlist["catalogue"], "Precio", 0.325)
		dgsSetProperty(furnitureUI.gridlist["catalogue"], "bgColor", tocolor(50, 50, 50, 100))
		dgsSetProperty(furnitureUI.gridlist["catalogue"], "rowColor", {tocolor(50, 50, 50, 100), tocolor(50, 50, 50, 150), tocolor(50, 50, 50, 200)})
		dgsSetProperty(furnitureUI.gridlist["catalogue"], "font", "default-bold")
		dgsSetProperty(furnitureUI.gridlist["catalogue"], "rowHeight", 32)
		dgsSetProperty(furnitureUI.gridlist["catalogue"], "rowTextSize", {1.2, 1.2})
		dgsSetProperty(furnitureUI.gridlist["catalogue"], "scrollBarThick", 3)
		dgsSetProperty(furnitureUI.gridlist["catalogue"], "scrollBarState", {nil, false})
		local glsb = dgsGridListGetScrollBar(furnitureUI.gridlist["catalogue"])
		dgsSetProperty(glsb, "cursorColor",{tocolor(serverColour[1], serverColour[2], serverColour[3], 150), tocolor(serverColour[1], serverColour[2], serverColour[3], 200), tocolor(serverColour[1], serverColour[2], serverColour[3], 225)})
		
		addEventHandler("onDgsGridListSelect", furnitureUI.gridlist["catalogue"], handlePreviewWindow)
		
		for k, v in pairs(furnitureObjectsTable) do
			local model = k
			local name = v.name
			local price = ""..currencyCharacter..""..exports["global"]:formatMoney(v.price)..""
			
			if model and name and price then
				if (v.SAMPModel and SAMPModelsEnabled) or (v.newModel and newModelsEnabled) or not (v.SAMPModel or v.newModel) then
					row = dgsGridListAddRow(furnitureUI.gridlist["catalogue"])
					dgsGridListSetItemText(furnitureUI.gridlist["catalogue"], row, 1, model)
					dgsGridListSetItemText(furnitureUI.gridlist["catalogue"], row, 2, name)
					dgsGridListSetItemText(furnitureUI.gridlist["catalogue"], row, 3, price)
					
					dgsGridListSetItemData(furnitureUI.gridlist["catalogue"], row, 1, slot)
					dgsGridListSetItemData(furnitureUI.gridlist["catalogue"], row, 2, model)
				end
			end
		end
		
		addEventHandler("onDgsTabSelect", furnitureUI.tabpanel[1], function(new, old)
			if new == 1 then
				currentTab = "current"
			elseif new == 2 then
				currentTab = "catalogue"
			end
			
			handlePreviewWindow()
		end)
		
		if windowFadeTime and tonumber(windowFadeTime) then
			if not skipFade then
				dgsSetAlpha(furnitureUI.window["main"], 0)
				dgsAlphaTo(furnitureUI.window["main"], 1, "OutQuad", windowFadeTime)
				
				windowFading = true
					
				setTimer(function()
					windowFading = false
				end, windowFadeTime, 1)
			end
		end
	else
		if furnitureUI.window["main"] and isElement(furnitureUI.window["main"]) then
			dgsCloseWindow(furnitureUI.window["main"])
		end
	end
end

function handlePreviewWindow(current, currentcolumn, previous, previouscolumn)
	local function destroyPreview()
		if furniturePreview and isElement(furniturePreview) then destroyElement(furniturePreview) furniturePreview = false end
		if furnitureImage and isElement(furnitureImage) then destroyElement(furnitureImage) furnitureImage = false end
		if rotateFurnitureTimer and isTimer(rotateFurnitureTimer) then killTimer(rotateFurnitureTimer) rotateFurnitureTimer = false end
		if furnitureUI.preview["furniturePreview"] and isElement(furnitureUI.preview["furniturePreview"]) then destroyElement(furnitureUI.preview["furniturePreview"]) end
		if furnitureUI.label["furniturePreview"] and isElement(furnitureUI.label["furniturePreview"]) then destroyElement(furnitureUI.label["furniturePreview"]) end
		if furnitureUI.button["buyorsell"] and isElement(furnitureUI.button["buyorsell"]) then destroyElement(furnitureUI.button["buyorsell"]) end
		if furnitureUI.button["editfurniture"] and isElement(furnitureUI.button["editfurniture"]) then destroyElement(furnitureUI.button["editfurniture"]) end
	end
	
	local function createFurniturePreview(objID, info)
		dgsLocateObjectPreviewResource("object_preview")  -- Locate resource object preview (Ensure that object preview is running)
		
		local itsANewModel = false
		local baseID = false
		if info.SAMPModel or info.newModel then
			itsANewModel = true
			
			local result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(objID))
			if mod then
				baseID = mod.base_id
			end
		end
		
		furnitureUI.preview["furniturePreview"] = createObject(itsANewModel and baseID or objID, 0, 0, 0)
		if itsANewModel and baseID then
			setElementData(furnitureUI.preview["furniturePreview"], "objectID", objID)
		end
		
		furniturePreview = dgsCreateObjectPreviewHandle(furnitureUI.preview["furniturePreview"],0,0,0)  -- Create object preview handle
		furnitureImage = dgsCreateImage(352, 0, 150, 150, _, false, furnitureUI.tab[currentTab])  -- Create an image

		setElementInterior(furnitureUI.preview["furniturePreview"], getElementInterior(localPlayer))
		setElementDimension(furnitureUI.preview["furniturePreview"], getElementDimension(localPlayer))
		dgsAttachObjectPreviewToImage(furniturePreview, furnitureImage)  -- Apply
		
		furnitureUI.label["furniturePreview"] = dgsCreateLabel(352, 160, 150, 65, info.name.."\nID Modelo: "..objID.."\nCategoria: "..info.category.."\nValor: "..currencyCharacter..""..exports["global"]:formatMoney(math.floor(currentTab == "current" and info.price*furnitureSellRatio or info.price)), false, furnitureUI.tab[currentTab], false, 1, 1, false, false, false, "center", "top")
		dgsSetFont(furnitureUI.label["furniturePreview"], "default-bold")
		
		furnitureUI.button["buyorsell"] = dgsCreateButton(352, 235, 150, 35, (currentTab=="current" and "Vender Mueble") or "Comprar Mueble", false, furnitureUI.tab[currentTab])
		dgsSetProperty(furnitureUI.button["buyorsell"], "color", {tocolor(serverColour[1], serverColour[2], serverColour[3], 150), tocolor(serverColour[1], serverColour[2], serverColour[3], 200), tocolor(serverColour[1], serverColour[2], serverColour[3], 225)})
		dgsSetFont(furnitureUI.button["buyorsell"], "default-bold")
		addEventHandler("onDgsMouseClickDown", furnitureUI.button["buyorsell"], function()
			local buttonText = dgsGetText(source)
			
			if buttonText == "Comprar Mueble" then
				local myLimit = getPlayerFurnitureObjectLimit(localPlayer)
				if currentFurniture and #currentFurniture and #currentFurniture + 1 > myLimit then
					exports.hud:sendBottomNotification(localPlayer, "Editor H:RP", "Has alcanzado el límite de objetos muebles de "..myLimit..".")
						
					return
				end		
				
				-- create the object and put it in the table, then save it, reload and update.
				local furnitureID = objID
				
				if furnitureID then
					if currentEditingObject then
						exports.hud:sendBottomNotification(localPlayer, "Editor H:RP", "Debes terminar de editar un objeto antes de poder comprar otro.")
						
						return
					end
					
					local _, _, _, myX, myY, myZ = getCameraMatrix()
					local newX, newY, newZ = getWorldFromScreenPosition(myX, myY, 50)
					
					local hit, hitX, hitY, hitZ = processLineOfSight(myX, myY, myZ, newX, newY, newZ, true, true, false, true, false, true, false, true)
					
					if hit then
						dgsSetEnabled(source, false)
							
						triggerServerEvent("buyFurnitureObject", localPlayer, localPlayer, furnitureID, {myX,myY,hitZ})
					else
						exports.hud:sendBottomNotification(localPlayer, "Editor H:RP", "¡No pudimos encontrar un área sólida para generar los nuevos muebles!")
						
						return
					end
				end
			else
				-- delete the object, remove it from the table, save it, reload and update.
				local slot = dgsGridListGetItemData(furnitureUI.gridlist["current"], current, 1)
				if slot and currentFurniture[slot] then
					local furnitureID = objID
					
					if furnitureID then
						if currentEditingObject and currentEditingObject == currentFurniture[slot] then currentEditingObject = false end
						
						dgsSetEnabled(source, false)

						triggerServerEvent("sellFurnitureObject", localPlayer, localPlayer, furnitureID, slot)
					end
				end
			end
		end, false)
			
		if dgsGetText(furnitureUI.button["buyorsell"]) == "Vender Mueble" then
			local slot = dgsGridListGetItemData(furnitureUI.gridlist["current"], current or -1, 1)
			local stopEdit = false
			if slot and currentFurniture[slot] and currentEditingObject and currentEditingObject == currentFurniture[slot] then
				stopEdit = true
			end
			
			furnitureUI.button["editfurniture"] = dgsCreateButton(352, 275, 150, 35, stopEdit and "Parar de Editar" or "Editar Mueble", false, furnitureUI.tab[currentTab])
			dgsSetProperty(furnitureUI.button["editfurniture"], "color", {tocolor(serverColour[1], serverColour[2], serverColour[3], 150), tocolor(serverColour[1], serverColour[2], serverColour[3], 200), tocolor(serverColour[1], serverColour[2], serverColour[3], 225)})
			dgsSetFont(furnitureUI.button["editfurniture"], "default-bold")
			addEventHandler("onDgsMouseClickDown", furnitureUI.button["editfurniture"], function()
				local slot = dgsGridListGetItemData(furnitureUI.gridlist["current"], current, 1)
				if slot and currentFurniture[slot] then
					if furnitureUI.window["main"] and isElement(furnitureUI.window["main"]) then
						dgsCloseWindow(furnitureUI.window["main"])
					end
					
					setObjectEditing(currentFurniture[slot])
				end
			end, false)
		end
		
		exports.object_preview:setRotation(furniturePreview, 0, 25, 0)
		exports.object_preview:setPositionOffsets(furniturePreview, 0, 0, 0)
		
		if not rotateFurnitureTimer then
			rotateFurnitureTimer = setTimer(function()
				exports.object_preview:setRotation(furniturePreview,0,25,getTickCount()/100%360)
			end, 50, 0)
		end
	end
	
	if not current then
		current, currentcolumn = dgsGridListGetSelectedItem(furnitureUI.gridlist[currentTab])
	end
	
	if current then
		if current == -1 then -- deselected/just opened
			destroyPreview()
		else -- selected a piece of furniture
			local model = dgsGridListGetItemData(furnitureUI.gridlist[currentTab], current, 2)
			if model and furnitureObjectsTable[model] then
				destroyPreview()
				
				createFurniturePreview(model, furnitureObjectsTable[model])
			else
				--print("wat")
				-- it should never wat.
			end
		end
	end
end

local hammerSound
function playHammerSound()
	if hammerSound and isElement(hammerSound) then destroyElement(hammerSound) end
	
	hammerSound = playSound("sounds/woodhammer.mp3", false)
end
addEvent("playHammerSoundEvent", true)
addEventHandler("playHammerSoundEvent", root, playHammerSound)

local sawSound
function playSawSound()
	if sawSound and isElement(sawSound) then destroyElement(sawSound) end
	
	sawSound = playSound("sounds/woodsaw.mp3", false)
end
addEvent("playSawSoundEvent", true)
addEventHandler("playSawSoundEvent", root, playSawSound)