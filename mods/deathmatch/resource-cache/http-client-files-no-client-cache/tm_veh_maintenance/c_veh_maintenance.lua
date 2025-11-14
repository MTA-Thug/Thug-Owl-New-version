local maintenanceOpen = false

local rememberedVehicleCache = {}
local rememberedVehicleTimers = {}

loadstring(exports.dgs:dgsImportFunction())()

local sx, sy = guiGetScreenSize()

mechanicMaintenanceGUI = {
	window = {},
	button = {},
	label = {},
	gridlist = {},
	combobox = {},
	tabpanel = {},
	tab = {},
	image = {},
}

function openVehicleMaintenanceGUI(theVehicle, parttype)
	if maintenanceOpen and mechanicMaintenanceGUI.window["main"] then return end
	
	if getElementData(localPlayer, "inspecting:part") then
		outputChatBox(alreadyInspectingPartText, 255, 0, 0)
		return
	end
	
	if theVehicle then
		local maintenanceStats = getElementData(theVehicle, "vehicle:maintenance")
		local vehicleType = getVehicleType(theVehicle)
		
		if maintenanceStats then
			maintenanceOpen = true
			
			showCursor(true)
			
			mechanicMaintenanceGUI.window["main"] = dgsCreateWindow(0, 0, 450, 600, "Mantenimiento de vehículo", false)
			dgsWindowSetSizable(mechanicMaintenanceGUI.window["main"], false)
			local windowBg = dxCreateTexture("images/bg.png", "argb", false)
			dgsSetProperty(mechanicMaintenanceGUI.window["main"], "color", tocolor(255, 255, 255, 200))
			dgsSetProperty(mechanicMaintenanceGUI.window["main"], "titleHeight", 0)
			dgsSetProperty(mechanicMaintenanceGUI.window["main"], "image", windowBg)
			dgsSetProperty(mechanicMaintenanceGUI.window["main"], "outline", {"center",1,tocolor(0,0,0,200),true,true,true,true})
			
			dgsCenterElement(mechanicMaintenanceGUI.window["main"])
			local x, y = dgsGetPosition(mechanicMaintenanceGUI.window["main"])
			dgsSetPosition(mechanicMaintenanceGUI.window["main"], sx-451, y)
			
			addEventHandler("onDgsWindowClose",	mechanicMaintenanceGUI.window["main"], function()		
				if windowFadeTime and tonumber(windowFadeTime) then
					cancelEvent()
				
					dgsAlphaTo(source, 0, "OutQuad", windowFadeTime)
					
					setTimer(function()
						if mechanicMaintenanceGUI.window["main"] and isElement(mechanicMaintenanceGUI.window["main"]) then destroyElement(mechanicMaintenanceGUI.window["main"]) end
						
						maintenanceOpen = false
						showCursor(false)
						
						if isCursorShowing() then
							executeCommandHandler("togglecursor")
						end
					end, windowFadeTime, 1)
				else
					maintenanceOpen = false
					showCursor(false)
					
					if isCursorShowing() then
						executeCommandHandler("togglecursor")
					end
				end
			end, false)
			
			local currentTab = "engine"
			mechanicMaintenanceGUI.tabpanel[1] = dgsCreateTabPanel(1, 125, 448, 475, false, mechanicMaintenanceGUI.window["main"])
			dgsSetProperty(mechanicMaintenanceGUI.tabpanel[1], "tabColor", tocolor(accentColour[1], accentColour[2], accentColour[3], 150))
			dgsSetProperty(mechanicMaintenanceGUI.tabpanel[1], "bgColor", tocolor(50, 50, 50, 0))
			dgsSetProperty(mechanicMaintenanceGUI.tabpanel[1], "tabGapSize", {0, false})
			dgsSetProperty(mechanicMaintenanceGUI.tabpanel[1], "tabMinWidth", {150, false})
			
			addEventHandler("onDgsTabSelect", mechanicMaintenanceGUI.tabpanel[1], function(new, old)
				if new == 1 then
					currentTab = "engine"
				elseif new == 2 then
					currentTab = "chassis"
				else
					currentTab = "electrical"
				end
			end)
			
			mechanicMaintenanceGUI.tab["engine"] = dgsCreateTab(maintenanceCategories[1], mechanicMaintenanceGUI.tabpanel[1])
			dgsSetProperty(mechanicMaintenanceGUI.tab["engine"], "tabColor", {tocolor(accentColour[1], accentColour[2], accentColour[3], 150), tocolor(accentColour[1], accentColour[2], accentColour[3], 200), tocolor(accentColour[1], accentColour[2], accentColour[3], 225)})
			dgsSetProperty(mechanicMaintenanceGUI.tab["engine"], "font", "default-bold")
			mechanicMaintenanceGUI.gridlist["engine"] = dgsCreateGridList(0, 0, 348, 455, false, mechanicMaintenanceGUI.tab["engine"])
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["engine"], "bgColor", tocolor(50, 50, 50, 100))
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["engine"],"leading", 15)
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["engine"], "scrollBarThick", 3)
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["engine"], "rowHeight", 64)
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["engine"], "rowTextPosOffset", {2, 0})
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["engine"], "rowTextSize", {1, 1})
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["engine"], "rowColor", {tocolor(50, 50, 50, 100), tocolor(50, 50, 50, 150), tocolor(50, 50, 50, 200)})
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["engine"], "font", "default-bold")
			local col1 = dgsGridListAddColumn(mechanicMaintenanceGUI.gridlist["engine"], partImageText, 0.25)
			local col2 = dgsGridListAddColumn(mechanicMaintenanceGUI.gridlist["engine"], partNameText, 0.41)
			local col3 = dgsGridListAddColumn(mechanicMaintenanceGUI.gridlist["engine"], partConditionText, 0.33)
			
			mechanicMaintenanceGUI.tab["chassis"] = dgsCreateTab(maintenanceCategories[2], mechanicMaintenanceGUI.tabpanel[1])
			dgsSetProperty(mechanicMaintenanceGUI.tab["chassis"], "font", "default-bold")
			dgsSetProperty(mechanicMaintenanceGUI.tab["chassis"], "tabColor", {tocolor(accentColour[1], accentColour[2], accentColour[3], 150), tocolor(accentColour[1], accentColour[2], accentColour[3], 200), tocolor(accentColour[1], accentColour[2], accentColour[3], 225)})
			mechanicMaintenanceGUI.gridlist["chassis"] = dgsCreateGridList(0, 0, 348, 455, false, mechanicMaintenanceGUI.tab["chassis"])
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["chassis"],"leading", 15)
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["chassis"], "scrollBarThick", 3)
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["chassis"], "rowHeight", 64)
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["chassis"], "rowTextPosOffset", {2, 0})
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["chassis"], "rowTextSize", {1, 1})
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["chassis"], "bgColor", tocolor(50, 50, 50, 100))
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["chassis"], "rowColor", {tocolor(50, 50, 50, 100), tocolor(50, 50, 50, 150), tocolor(50, 50, 50, 200)})
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["chassis"], "font", "default-bold")
			local col1 = dgsGridListAddColumn(mechanicMaintenanceGUI.gridlist["chassis"], partImageText, 0.25)
			local col2 = dgsGridListAddColumn(mechanicMaintenanceGUI.gridlist["chassis"], partNameText, 0.41)
			local col3 = dgsGridListAddColumn(mechanicMaintenanceGUI.gridlist["chassis"], partConditionText, 0.33)
			
			mechanicMaintenanceGUI.tab["electrical"] = dgsCreateTab(maintenanceCategories[3], mechanicMaintenanceGUI.tabpanel[1])
			dgsSetProperty(mechanicMaintenanceGUI.tab["electrical"], "font", "default-bold")
			dgsSetProperty(mechanicMaintenanceGUI.tab["electrical"], "tabColor", {tocolor(accentColour[1], accentColour[2], accentColour[3], 150), tocolor(accentColour[1], accentColour[2], accentColour[3], 200), tocolor(accentColour[1], accentColour[2], accentColour[3], 225)})
			mechanicMaintenanceGUI.gridlist["electrical"] = dgsCreateGridList(0, 0, 348, 455, false, mechanicMaintenanceGUI.tab["electrical"])
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["electrical"],"leading", 15)
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["electrical"], "scrollBarThick", 3)
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["electrical"], "rowHeight", 64)
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["electrical"], "rowTextPosOffset", {2, 0})
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["electrical"], "rowTextSize", {1, 1})
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["electrical"], "bgColor", tocolor(50, 50, 50, 100))
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["electrical"], "rowColor", {tocolor(50, 50, 50, 100), tocolor(50, 50, 50, 150), tocolor(50, 50, 50, 200)})
			dgsSetProperty(mechanicMaintenanceGUI.gridlist["electrical"], "font", "default-bold")
			local col1 = dgsGridListAddColumn(mechanicMaintenanceGUI.gridlist["electrical"], partImageText, 0.25)
			local col2 = dgsGridListAddColumn(mechanicMaintenanceGUI.gridlist["electrical"], partNameText, 0.41)
			local col3 = dgsGridListAddColumn(mechanicMaintenanceGUI.gridlist["electrical"], partConditionText, 0.33)
			
			addPartsToGridlist(maintenanceStats, theVehicle)
			
			if parttype and parttype ~= "engine" then
				if parttype == "chassis" then
					dgsSetSelectedTab(mechanicMaintenanceGUI.tabpanel[1], 2)
				else
					dgsSetSelectedTab(mechanicMaintenanceGUI.tabpanel[1], 3)
				end
			end
			
			local buttonY = 20
			mechanicMaintenanceGUI.button["inspect"] = dgsCreateButton(348, buttonY, 101, 50, inspectButtonText, false, mechanicMaintenanceGUI.tabpanel[1])
			dgsSetProperty(mechanicMaintenanceGUI.button["inspect"], "font", "default-bold")
			dgsSetProperty(mechanicMaintenanceGUI.button["inspect"], "color", {tocolor(accentColour[1], accentColour[2], accentColour[3], 150), tocolor(accentColour[1], accentColour[2], accentColour[3], 200), tocolor(accentColour[1], accentColour[2], accentColour[3], 225)})
			addEventHandler("onDgsMouseClickDown", mechanicMaintenanceGUI.button["inspect"], function()
				local selectedRow, selectedColumn = dgsGridListGetSelectedItem(mechanicMaintenanceGUI.gridlist[currentTab])
				if selectedRow ~= -1 then
					local itemData = dgsGridListGetItemData(mechanicMaintenanceGUI.gridlist[currentTab], selectedRow, 1)
					
					if itemData then
						if rememberedVehicleCache[theVehicle] and rememberedVehicleCache[theVehicle][tonumber(itemData)] then
							-- do nothing, already inspected
							outputChatBox(alreadyInspectedText, 255, 0, 0)
						else
							if currentTab == "engine" then
								if not ifIsNearComponent(theVehicle, "engine") then
									outputChatBox(nearEngineText, 255, 0, 0)
									return
								end
							end
							
							triggerServerEvent("inspectVehiclePartEvent", localPlayer, localPlayer, theVehicle, itemData)
							
							dgsCloseWindow(mechanicMaintenanceGUI.window["main"])
						end
					end
				end
			end, false)
			
			buttonY = buttonY + 60
			mechanicMaintenanceGUI.button["repair"] = dgsCreateButton(348, buttonY, 101, 50, repairButtonText, false, mechanicMaintenanceGUI.tabpanel[1])
			dgsSetProperty(mechanicMaintenanceGUI.button["repair"], "font", "default-bold")
			dgsSetProperty(mechanicMaintenanceGUI.button["repair"], "color", {tocolor(accentColour[1], accentColour[2], accentColour[3], 150), tocolor(accentColour[1], accentColour[2], accentColour[3], 200), tocolor(accentColour[1], accentColour[2], accentColour[3], 225)})
			addEventHandler("onDgsMouseClickDown", mechanicMaintenanceGUI.button["repair"], function()
				local selectedRow, selectedColumn = dgsGridListGetSelectedItem(mechanicMaintenanceGUI.gridlist[currentTab])
				if selectedRow ~= -1 then
					local itemData = dgsGridListGetItemData(mechanicMaintenanceGUI.gridlist[currentTab], selectedRow, 1)
					local itemText = dgsGridListGetItemText(mechanicMaintenanceGUI.gridlist[currentTab], selectedRow, 3)
					
					if itemText == requiresInsepectionText then
						outputChatBox(inspectRepairFirstText, 255, 0, 0)
						return
					end
					
					if itemData then
						if currentTab == "engine" then
							if not ifIsNearComponent(theVehicle, "bonnet_dummy") then
								outputChatBox(nearEngineText, 255, 0, 0)
								return
							end
						end
						
						if not defaultMaintenanceTablesING[vehicleType][itemData].repairID then
							outputChatBox(noRepairText, 255, 0, 0)
							return
						end
						
						triggerServerEvent("repairVehiclePartEvent", localPlayer, localPlayer, theVehicle, itemData)
						
						dgsCloseWindow(mechanicMaintenanceGUI.window["main"])
					end
				end
			end, false)
			
			buttonY = buttonY + 60
			mechanicMaintenanceGUI.button["replace"] = dgsCreateButton(348, buttonY, 101, 50, replaceButtonText, false, mechanicMaintenanceGUI.tabpanel[1])
			dgsSetProperty(mechanicMaintenanceGUI.button["replace"], "font", "default-bold")
			dgsSetProperty(mechanicMaintenanceGUI.button["replace"], "color", {tocolor(accentColour[1], accentColour[2], accentColour[3], 150), tocolor(accentColour[1], accentColour[2], accentColour[3], 200), tocolor(accentColour[1], accentColour[2], accentColour[3], 225)})
			addEventHandler("onDgsMouseClickDown", mechanicMaintenanceGUI.button["replace"], function()
				local selectedRow, selectedColumn = dgsGridListGetSelectedItem(mechanicMaintenanceGUI.gridlist[currentTab])
				if selectedRow ~= -1 then
					local itemData = dgsGridListGetItemData(mechanicMaintenanceGUI.gridlist[currentTab], selectedRow, 1)
					local itemText = dgsGridListGetItemText(mechanicMaintenanceGUI.gridlist[currentTab], selectedRow, 3)
					
					if itemText == requiresInsepectionText then
						outputChatBox(inspectFirstText, 255, 0, 0)
						return
					end
					
					if itemData then
						if currentTab == "engine" then
							if not ifIsNearComponent(theVehicle, "bonnet_dummy") then
								outputChatBox(nearEngineText, 255, 0, 0)
								return
							end
						end
						
						triggerServerEvent("replaceVehiclePartEvent", localPlayer, localPlayer, theVehicle, itemData)
						
						dgsCloseWindow(mechanicMaintenanceGUI.window["main"])
					end
				end
			end, false)
			
			mechanicMaintenanceGUI.button["help"] = dgsCreateButton(348, 425, 101, 50, "Ayuda", false, mechanicMaintenanceGUI.tabpanel[1])
			dgsSetProperty(mechanicMaintenanceGUI.button["help"], "color", {tocolor(accentColour[1], accentColour[2], accentColour[3], 150), tocolor(accentColour[1], accentColour[2], accentColour[3], 200), tocolor(accentColour[1], accentColour[2], accentColour[3], 225)})
			dgsSetProperty(mechanicMaintenanceGUI.button["help"], "font", "default-bold")
			addEventHandler("onDgsMouseClickDown", mechanicMaintenanceGUI.button["help"], function()
				openMaintenanceHelpWindow()
			end, false)
			
			if windowFadeTime and tonumber(windowFadeTime) then
				dgsSetAlpha(mechanicMaintenanceGUI.window["main"], 0)
				dgsAlphaTo(mechanicMaintenanceGUI.window["main"], 1, "OutQuad", windowFadeTime)
			end
		end
	end
end
addEvent("openVehicleMaintenanceGUIEvent", true)
addEventHandler("openVehicleMaintenanceGUIEvent", root, openVehicleMaintenanceGUI)

function openMaintenanceHelpWindow()
	if mechanicMaintenanceGUI.window["main"] and isElement(mechanicMaintenanceGUI.window["main"]) and dgsSetVisible(mechanicMaintenanceGUI.window["main"], false) then
		mechanicMaintenanceGUI.window["help"] = dgsCreateWindow(0, 0, 450, 600, "Mantenimiento de vehículo", false)
		dgsWindowSetSizable(mechanicMaintenanceGUI.window["help"], false)
		local windowBg = dxCreateTexture("images/bg.png", "argb", false)
		dgsSetProperty(mechanicMaintenanceGUI.window["help"], "color", tocolor(255, 255, 255, 200))
		dgsSetProperty(mechanicMaintenanceGUI.window["help"], "titleHeight", 0)
		dgsSetProperty(mechanicMaintenanceGUI.window["help"], "image", windowBg)
		dgsSetProperty(mechanicMaintenanceGUI.window["help"], "outline", {"center",1,tocolor(0,0,0,200),true,true,true,true})
		
		dgsCenterElement(mechanicMaintenanceGUI.window["help"])
		local x, y = dgsGetPosition(mechanicMaintenanceGUI.window["help"])
		dgsSetPosition(mechanicMaintenanceGUI.window["help"], sx-451, y)
		
		local label = dgsCreateLabel(5, 150, 450, 450, maintenanceHelpText, false, mechanicMaintenanceGUI.window["help"], tocolor(255, 255, 255), 1, 1, false, false, false, "center" )
		dgsSetProperty(label, "font", "default-bold")
		dgsSetProperty(label, "wordBreak", true)
		
		addEventHandler("onDgsWindowClose",	mechanicMaintenanceGUI.window["help"], function()			
			dgsSetVisible(mechanicMaintenanceGUI.window["main"], true)
		end, false)
	end
end

function addPartsToGridlist(maintenanceTable, theVehicle)
	local vehicleType = getVehicleType(theVehicle)
	
	for id, part in pairs(maintenanceTable) do
		local category = part.category
		
		local gridlistName = false
		if category == maintenanceCategories[1] then
			gridlistName = "engine"
		elseif category == maintenanceCategories[2] then
			gridlistName = "chassis"
		else
			gridlistName = "electrical"
		end
		
		row = dgsGridListAddRow(mechanicMaintenanceGUI.gridlist[gridlistName])
		dgsGridListSetItemText(mechanicMaintenanceGUI.gridlist[gridlistName], row, 2, part.name)
		
		dgsGridListSetItemData(mechanicMaintenanceGUI.gridlist[gridlistName], row, 1, id)
		
		if rememberedVehicleCache[theVehicle] and rememberedVehicleCache[theVehicle][part.partID] then
			local conditionText = math.percentProgress(part.health, defaultMaintenanceTablesING[vehicleType][tonumber(part.partID)].health)
			
			print("Client: "..part.health.. " of "..defaultMaintenanceTablesING[vehicleType][tonumber(part.partID)].health)
			
			dgsGridListSetItemText(mechanicMaintenanceGUI.gridlist[gridlistName], row, 3, math.floor(conditionText).."/100%")
			
			local r, g, b = getGradientColor(conditionText)
			
			dgsGridListSetItemColor(mechanicMaintenanceGUI.gridlist[gridlistName], row, 3, tocolor(r, g, b))
		else
			dgsGridListSetItemText(mechanicMaintenanceGUI.gridlist[gridlistName], row, 3, requiresInsepectionText)
		end
		
		local filename = "images/none.png"
		if fileExists("images/"..vehicleType.."/"..part.partID..".png") then
			filename = "images/"..vehicleType.."/"..part.partID..".png"
		end
		
		mechanicMaintenanceGUI.image["part:"..part.partID..":"..id..""] = dgsCreateImage(0, 0, 64, 64, filename, false, mechanicMaintenanceGUI.gridlist[gridlistName])
		dgsAttachToGridList(mechanicMaintenanceGUI.image["part:"..part.partID..":"..id..""], mechanicMaintenanceGUI.gridlist[gridlistName], row, 1)
		
		dgsGridListSetItemData(mechanicMaintenanceGUI.gridlist[gridlistName], row, 1, id)
	end 
end

function ifIsNearComponent(theVehicle, componentName)
	local x, y, z = getElementPosition(localPlayer)
	local x1, y1, z1 = getVehicleComponentPosition(theVehicle, componentName, "world")
	local bx, by, bz = getElementPosition(theVehicle)
	
	if not x1 or y1 or z1 then
		x1, y1, z1 = bx, by, bz
	end
	
	if getDistanceBetweenPoints3D(x, y, z, x1, y1, z1) <= 4 then 
		return true
	end
	
	return false
end

function successfulInspectedVehiclePart(theVehicle, partID)
	if theVehicle and partID then
		if not rememberedVehicleCache[theVehicle] then
			rememberedVehicleCache[theVehicle] = {}
		end
		
		if not rememberedVehicleCache[theVehicle][partID] then
			rememberedVehicleCache[theVehicle][partID] = true
		end
		
		if rememberedVehicleTimers[theVehicle] then
			if isTimer(rememberedVehicleTimers[theVehicle]) then killTimer(rememberedVehicleTimers[theVehicle]) end
		end
		
		rememberedVehicleTimers[theVehicle] = setTimer(function(vehicle)
			rememberedVehicleTimers[vehicle] = nil
			rememberedVehicleCache[vehicle] = nil
		end, 1000 * 60 * minutesToForget, 1, theVehicle)
		
		--openVehicleMaintenanceGUI(theVehicle, parttype)
		
		-- add an output message here about the part inspection
	end
end
addEvent("successfulInspectedVehiclePartEvent", true)
addEventHandler("successfulInspectedVehiclePartEvent", root, successfulInspectedVehiclePart)

playerSounds = {}

function playMaintenanceSound(thePlayer)
	local x, y, z = getElementPosition(thePlayer)
	
	playerSounds[thePlayer] = playSound3D("sounds/wrench.mp3", x, y, z, true)
	setElementInterior(playerSounds[thePlayer], getElementInterior(thePlayer))
	setElementDimension(playerSounds[thePlayer], getElementDimension(thePlayer))
	setSoundVolume(playerSounds[thePlayer], 0.5)
end
addEvent("playMaintenanceSoundEvent", true)
addEventHandler("playMaintenanceSoundEvent", root, playMaintenanceSound)

function killMaintenanceSound(thePlayer)
	if playerSounds[thePlayer] and isElement(playerSounds[thePlayer]) then destroyElement(playerSounds[thePlayer]) end
end
addEvent("killMaintenanceSoundEvent", true)
addEventHandler("killMaintenanceSoundEvent", root, killMaintenanceSound)

function onTheElementDestroy()
	if playerSounds[source] and isElement(playerSounds[source]) then destroyElement(playerSounds[source]) end
end
addEventHandler("onClientElementDestroy", root, onTheElementDestroy)