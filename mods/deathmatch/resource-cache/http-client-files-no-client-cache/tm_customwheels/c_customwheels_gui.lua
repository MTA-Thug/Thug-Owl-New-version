frontCamberEdit = 0
frontOffsetEdit = 0
frontWidthEdit = 0
frontSizeEdit = 0
rearCamberEdit = 0
rearOffsetEdit = 0
rearWidthEdit = 0
rearSizeEdit = 0
editingVehicle = false

editWheelID = false

loadstring(exports.dgs:dgsImportFunction())() --Import functions before

wheelsGUI = {
	window = {},
	button = {},
	gridlist = {},
	combobox = {},
	scrollbar = {},
	label = {},
}

local wheelGUIShowing = false
local sx, sy = guiGetScreenSize()

function openWheelsTrackingGUI(theVehicle)
	if not wheelGUIShowing then
		wheelGUIShowing = true
		
		editingVehicle = theVehicle
		addEventHandler("onClientRender", root, checkDistanceFromVehicleTracking)
		
		local width = 300
		local height = 570
		
		wheelsGUI.window["main"] = dgsCreateWindow(sx-width, sy-height-25, width, height, wheelPanelTitle, false)
		dgsWindowSetCloseButtonEnabled(wheelsGUI.window["main"], false)
		
		local y = 10
		wheelsGUI.label["frontstats"] = dgsCreateLabel(10, y, 280, 15, frontSuspensionTitle, false, wheelsGUI.window["main"])
		dgsSetFont(wheelsGUI.label["frontstats"], "default-bold")
		dgsLabelSetHorizontalAlign(wheelsGUI.label["frontstats"], "center", true)
		y = y + 20
		
		wheelsGUI.label["frontcamber"] = dgsCreateLabel(10, y, 280, 15, ""..camberTitle..": 0°", false, wheelsGUI.window["main"])
		dgsLabelSetHorizontalAlign(wheelsGUI.label["frontcamber"], "center", true)
		y = y + 20
		wheelsGUI.scrollbar["frontcamber"] = dgsCreateScrollBar(10, y, 280, 20, true, false, wheelsGUI.window["main"])
		
		-- modifiers
		--[[dgsScrollBarSetGrades(wheelsGUI.scrollbar["frontcamber"], 25)
		dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["frontcamber"], 50, true)]]
		y = y + 30
		
		wheelsGUI.label["frontoffset"] = dgsCreateLabel(10, y, 280, 15, ""..offsetTitle..": 0mm", false, wheelsGUI.window["main"])
		dgsLabelSetHorizontalAlign(wheelsGUI.label["frontoffset"], "center", true)
		y = y + 20
		wheelsGUI.scrollbar["frontoffset"] = dgsCreateScrollBar(10, y, 280, 20, true, false, wheelsGUI.window["main"])
		
		--[[dgsScrollBarSetGrades(wheelsGUI.scrollbar["frontoffset"], 25)
		dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["frontoffset"], 50, true)]]
		y = y + 30
		
		wheelsGUI.label["frontwidth"] = dgsCreateLabel(10, y, 280, 15, ""..widthTitle..":", false, wheelsGUI.window["main"])
		dgsLabelSetHorizontalAlign(wheelsGUI.label["frontwidth"], "center", true)
		y = y + 20
		wheelsGUI.scrollbar["frontwidth"] = dgsCreateScrollBar(10, y, 280, 20, true, false, wheelsGUI.window["main"])
		
		--[[dgsScrollBarSetGrades(wheelsGUI.scrollbar["frontwidth"], 25)
		dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["frontwidth"], 50, true)]]
		y = y + 30
		
		wheelsGUI.label["frontsize"] = dgsCreateLabel(10, y, 280, 15, ''..sizeTitle..': 17"', false, wheelsGUI.window["main"])
		dgsLabelSetHorizontalAlign(wheelsGUI.label["frontsize"], "center", true)
		y = y + 20
		wheelsGUI.scrollbar["frontsize"] = dgsCreateScrollBar(10, y, 280, 20, true, false, wheelsGUI.window["main"])
		
		--[[dgsScrollBarSetGrades(wheelsGUI.scrollbar["frontsize"], 25)
		dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["frontsize"], 50, true)]]
		y = y + 30
		
		wheelsGUI.label["rearstats"] = dgsCreateLabel(10, y, 280, 15, rearSuspensionTitle, false, wheelsGUI.window["main"])
		dgsSetFont(wheelsGUI.label["rearstats"], "default-bold")
		dgsLabelSetHorizontalAlign(wheelsGUI.label["rearstats"], "center", true)
		y = y + 20
		
		wheelsGUI.label["rearcamber"] = dgsCreateLabel(10, y, 280, 15, ""..camberTitle..": 0°", false, wheelsGUI.window["main"])
		dgsLabelSetHorizontalAlign(wheelsGUI.label["rearcamber"], "center", true)
		y = y + 20
		wheelsGUI.scrollbar["rearcamber"] = dgsCreateScrollBar(10, y, 280, 20, true, false, wheelsGUI.window["main"])
		
		-- modifiers
		--[[dgsScrollBarSetGrades(wheelsGUI.scrollbar["rearcamber"], 25)
		dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["rearcamber"], 50, true)]]
		y = y + 30
		
		wheelsGUI.label["rearoffset"] = dgsCreateLabel(10, y, 280, 15, ""..offsetTitle..": 0mm", false, wheelsGUI.window["main"])
		dgsLabelSetHorizontalAlign(wheelsGUI.label["rearoffset"], "center", true)
		y = y + 20
		wheelsGUI.scrollbar["rearoffset"] = dgsCreateScrollBar(10, y, 280, 20, true, false, wheelsGUI.window["main"])
		
		-- modifiers
		--[[dgsScrollBarSetGrades(wheelsGUI.scrollbar["rearoffset"], 25)
		dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["rearoffset"], 50, true)]]
		y = y + 30
		
		wheelsGUI.label["rearwidth"] = dgsCreateLabel(10, y, 280, 15, ""..widthTitle..":", false, wheelsGUI.window["main"])
		dgsLabelSetHorizontalAlign(wheelsGUI.label["rearwidth"], "center", true)
		y = y + 20
		wheelsGUI.scrollbar["rearwidth"] = dgsCreateScrollBar(10, y, 280, 20, true, false, wheelsGUI.window["main"])
		
		-- modifiers
		--[[dgsScrollBarSetGrades(wheelsGUI.scrollbar["rearwidth"], 25)
		dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["rearwidth"], 50, true)]]
		y = y + 30
		
		wheelsGUI.label["rearsize"] = dgsCreateLabel(10, y, 280, 15, ''..sizeTitle..': 17"', false, wheelsGUI.window["main"])
		dgsLabelSetHorizontalAlign(wheelsGUI.label["rearsize"], "center", true)
		y = y + 20
		wheelsGUI.scrollbar["rearsize"] = dgsCreateScrollBar(10, y, 280, 20, true, false, wheelsGUI.window["main"])
		
		-- modifiers
		--[[dgsScrollBarSetGrades(wheelsGUI.scrollbar["rearsize"], 25)
		dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["rearsize"], 50, true)]]
		y = y + 30
		
		addEventHandler("onDgsElementScroll", root, function(scb,new,old)
			if scb == wheelsGUI.scrollbar["frontcamber"] then
				frontCamberEdit = new - 50
				
				frontCamberEdit = frontCamberEdit / 3
				
				if frontCamberEdit > 0 then
					frontCamberEditText = -frontCamberEdit
				else
					frontCamberEditText = math.abs(frontCamberEdit)
				end
				
				dgsSetText(wheelsGUI.label["frontcamber"], ""..camberTitle..": "..math.floor(frontCamberEditText).."°")
			elseif scb == wheelsGUI.scrollbar["frontoffset"] then
				frontOffsetEdit = (new/1000)
				
				local mmFrontOffsetEdit = frontOffsetEdit * 1000
				dgsSetText(wheelsGUI.label["frontoffset"], ""..offsetTitle..": ".. math.floor(mmFrontOffsetEdit)-50 .."mm")
			elseif scb == wheelsGUI.scrollbar["frontwidth"] then
				frontWidthEdit = new - 50
				
				frontWidthEdit = frontWidthEdit / 100
				
				dgsSetText(wheelsGUI.label["frontwidth"], ''..widthTitle..': '.. Round(215+(math.floor(frontWidthEdit*100))) ..'')
			elseif scb == wheelsGUI.scrollbar["frontsize"] then
				frontSizeEdit = new - 50
				
				frontSizeEdit = frontSizeEdit / 500
				
				dgsSetText(wheelsGUI.label["frontsize"], ''..sizeTitle..': '.. math.round(17 + math.floor(frontSizeEdit*500)/5, 0) ..'"')
			elseif scb == wheelsGUI.scrollbar["rearcamber"] then
				rearCamberEdit = new - 50
				
				rearCamberEdit = rearCamberEdit / 3
				
				if rearCamberEdit > 0 then
					rearCamberEditText = -rearCamberEdit
				else
					rearCamberEditText = math.abs(rearCamberEdit)
				end
				
				dgsSetText(wheelsGUI.label["rearcamber"], ""..camberTitle..": "..math.floor(rearCamberEditText).."°")
			elseif scb == wheelsGUI.scrollbar["rearoffset"] then
				rearOffsetEdit = (new/1000)
				
				local mmRearOffsetEdit = rearOffsetEdit * 1000
				dgsSetText(wheelsGUI.label["rearoffset"], ""..offsetTitle..": ".. math.floor(mmRearOffsetEdit)-50 .."mm")
			elseif scb == wheelsGUI.scrollbar["rearwidth"] then
				rearWidthEdit = new - 50
				
				rearWidthEdit = rearWidthEdit / 100
				
				dgsSetText(wheelsGUI.label["rearwidth"], ''..widthTitle..': '.. Round(215+(math.floor(rearWidthEdit*100))) ..'')
			elseif scb == wheelsGUI.scrollbar["rearsize"] then
				rearSizeEdit = new - 50
				
				rearSizeEdit = rearSizeEdit / 500
				
				dgsSetText(wheelsGUI.label["rearsize"], ''..sizeTitle..': '.. math.round(17 + math.floor(rearSizeEdit*500)/5, 0) ..'"')
			end
		end)
		
		--[[ BUTTONS ]]--
		wheelsGUI.button["save"] = dgsCreateButton(10, y, 280, 35, saveButtonText, false, wheelsGUI.window["main"])
		y = y + 50
		addEventHandler("onDgsMouseClickDown", wheelsGUI.button["save"], function()
			newWheelStatsTable = {
				["camber_front"] = frontCamberEdit,
				["width_front"] = frontWidthEdit,
				["size_front"] = frontSizeEdit,
				["offset_front"] = frontOffsetEdit,
				
				["camber_rear"] = rearCamberEdit,
				["width_rear"] = rearWidthEdit,
				["size_rear"] = rearSizeEdit,
				["offset_rear"] = rearOffsetEdit,
			}
			
			triggerServerEvent("saveNewCustomWheelStats", localPlayer, localPlayer, theVehicle, newWheelStatsTable)
					
			dgsCloseWindow(wheelsGUI.window["main"])
			
			wheelGUIShowing = false
			
			removeEventHandler("onClientRender", root, checkDistanceFromVehicleTracking)
			editingVehicle = false
			
			frontCamberEdit = 0
			frontOffsetEdit = 0
			frontWidthEdit = 0
			frontSizeEdit = 0
			rearCamberEdit = 0
			rearOffsetEdit = 0
			rearWidthEdit = 0
			rearSizeEdit = 0
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
		end, false)
		
		wheelsGUI.button["cancel"] = dgsCreateButton(10, y, 280, 35, cancelButtonText, false, wheelsGUI.window["main"])
		addEventHandler("onDgsMouseClickDown", wheelsGUI.button["cancel"], function()
			dgsCloseWindow(wheelsGUI.window["main"])
			
			wheelGUIShowing = false
			
			removeEventHandler("onClientRender", root, checkDistanceFromVehicleTracking)
			editingVehicle = false
			
			frontCamberEdit = 0
			frontOffsetEdit = 0
			frontWidthEdit = 0
			frontSizeEdit = 0
			rearCamberEdit = 0
			rearOffsetEdit = 0
			rearWidthEdit = 0
			rearSizeEdit = 0
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
		end, false)
		
		local wheelData = getElementData(editingVehicle, "wheelData")
		if wheelData then
			if wheelData["camber_front"] then
				dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["frontcamber"], 50 + (wheelData["camber_front"]*3)) --Set the position in the scroll bar
				dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["rearcamber"], 50 + (wheelData["camber_rear"]*3)) --Set the position in the scroll bar
				dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["frontoffset"], (wheelData["offset_front"]*1000)) --Set the position in the scroll bar
				dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["rearoffset"], (wheelData["offset_rear"]*1000)) --Set the position in the scroll bar
				dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["frontwidth"], 50 + (wheelData["width_front"]*100)) --Set the position in the scroll bar
				dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["rearwidth"], 50 + (wheelData["width_rear"]*100)) --Set the position in the scroll bar
				dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["frontsize"], 50 + (wheelData["size_front"]*500)) --Set the position in the scroll bar
				dgsScrollBarSetScrollPosition(wheelsGUI.scrollbar["rearsize"], 50 + (wheelData["size_rear"]*500)) --Set the position in the scroll bar
			end
		end
	end
end
addEvent("openWheelsTrackingGUIEvent", true)
addEventHandler("openWheelsTrackingGUIEvent", root, openWheelsTrackingGUI)

function checkDistanceFromVehicleTracking()
	if editingVehicle then
		local x, y, z = getElementPosition(localPlayer)
		local vx, vy, vz = getElementPosition(editingVehicle)
		local distance = getDistanceBetweenPoints3D(x, y, z, vx, vy, vz)
		
		if distance > 5 or getPedOccupiedVehicle(localPlayer) then
			removeEventHandler("onClientRender", root, checkDistanceFromVehicleTracking)
			
			dgsCloseWindow(wheelsGUI.window["main"])
			
			wheelGUIShowing = false
			
			editingVehicle = false
			
			frontCamberEdit = 0
			frontOffsetEdit = 0
			frontWidthEdit = 0
			frontSizeEdit = 0
			rearCamberEdit = 0
			rearOffsetEdit = 0
			rearWidthEdit = 0
			rearSizeEdit = 0
		end
		
		return
	end
	
	removeEventHandler("onClientRender", root, checkDistanceFromVehicleTracking)
end

function openWheelsFittingGUI(theVehicle)
	if not wheelGUIShowing then
		wheelGUIShowing = true
		
		editingVehicle = theVehicle
		addEventHandler("onClientRender", root, checkDistanceFromVehicleFitting)
		
		local width = 300
		local height = 200
		
		wheelsGUI.window["fitwheels"] = dgsCreateWindow(sx-width, sy-height-25, width, height, wheelMechanicTitle, false)
		dgsWindowSetCloseButtonEnabled(wheelsGUI.window["fitwheels"], false)
		
		local y = 10
		
		local wheelID = getElementData(theVehicle, "wheelID")
		
		if wheelID and wheelID > 0 then
			wheelsGUI.label["fitwheels"] = dgsCreateLabel(10, y, 280, 15, wheelAreYouSureText, false, wheelsGUI.window["fitwheels"])
			dgsSetFont(wheelsGUI.label["fitwheels"], "default-bold")
			dgsLabelSetHorizontalAlign(wheelsGUI.label["fitwheels"], "center", true)
			y = y + 20
			
			local wheelData = getElementData(editingVehicle, "wheelData")
			if wheelData and wheelData["camber_front"] then
				frontCamberEdit = wheelData["camber_front"]
				frontWidthEdit = wheelData["width_front"]
				frontSizeEdit = wheelData["size_front"]
				frontOffsetEdit = wheelData["offset_front"]
				
				rearCamberEdit = wheelData["camber_rear"]
				rearWidthEdit = wheelData["width_rear"]
				rearSizeEdit = wheelData["size_rear"]
				rearOffsetEdit = wheelData["offset_rear"]
			end
			
			--[[ BUTTONS ]]--
			wheelsGUI.button["removewheels"] = dgsCreateButton(10, y, 280, 35, removeWheelsButtonText, false, wheelsGUI.window["fitwheels"])
			y = y + 50
			addEventHandler("onDgsMouseClickDown", wheelsGUI.button["removewheels"], function()
				dgsCloseWindow(wheelsGUI.window["fitwheels"])
				
				wheelGUIShowing = false
				
				triggerServerEvent("removeCustomWheelsFromVehicle", localPlayer, localPlayer, editingVehicle)
				
				removeEventHandler("onClientRender", root, checkDistanceFromVehicleFitting)
				
				frontCamberEdit = 0
				frontOffsetEdit = 0
				frontWidthEdit = 0
				frontSizeEdit = 0
				rearCamberEdit = 0
				rearOffsetEdit = 0
				rearWidthEdit = 0
				rearSizeEdit = 0
				
				editingVehicle = false
				editWheelID = false
				
				if isCursorShowing() then
					executeCommandHandler("togglecursor")
				end
			end, false)
		else
			wheelsGUI.label["fitwheels"] = dgsCreateLabel(10, y, 280, 15, selectWheelsText, false, wheelsGUI.window["fitwheels"])
			dgsSetFont(wheelsGUI.label["fitwheels"], "default-bold")
			dgsLabelSetHorizontalAlign(wheelsGUI.label["fitwheels"], "center", true)
			y = y + 20
			
			wheelsGUI.combobox["selectwheels"] = dgsCreateComboBox(10, y, 280, 25, "...", false, wheelsGUI.window["fitwheels"])
			local items = exports["item-system"]:getItems(localPlayer)
			for k, v in pairs(items) do
				if v[1] and tonumber(v[1]) == 78001 then
					local itemValue = tonumber(v[2])
					
					if customWheelTypes[itemValue] then
						local item = dgsComboBoxAddItem(wheelsGUI.combobox["selectwheels"])
						
						dgsComboBoxSetItemText(wheelsGUI.combobox["selectwheels"], item, customWheelTypes[itemValue].name)
						dgsComboBoxSetItemData(wheelsGUI.combobox["selectwheels"], item, itemValue)
					end
				end
			end
			
			addEventHandler("onDgsComboBoxSelect", wheelsGUI.combobox["selectwheels"], function(curr, prev)
				if curr ~= -1 then
					editWheelID = dgsComboBoxGetItemData(wheelsGUI.combobox["selectwheels"], curr)
					
					setElementData(editingVehicle, "wheelID", tonumber(editWheelID))
				else
					if editWheelID then
						setElementData(editingVehicle, "wheelID", 0)
					end
			
					editWheelID = false
				end
			end, false)
			y = y + 40
			
			--[[ BUTTONS ]]--
			wheelsGUI.button["fitwheels"] = dgsCreateButton(10, y, 280, 35, fitWheelsButtonText, false, wheelsGUI.window["fitwheels"])
			y = y + 50
			addEventHandler("onDgsMouseClickDown", wheelsGUI.button["fitwheels"], function()
				local selectedWheels = dgsComboBoxGetSelectedItem(wheelsGUI.combobox["selectwheels"])
				
				if selectedWheels ~= -1 then
					local realWheelID = dgsComboBoxGetItemData(wheelsGUI.combobox["selectwheels"], selectedWheels)
										
					dgsCloseWindow(wheelsGUI.window["fitwheels"])
					
					wheelGUIShowing = false
					
					if editWheelID then
						setElementData(editingVehicle, "wheelID", 0)
					end
					
					editWheelID = false
					
					removeEventHandler("onClientRender", root, checkDistanceFromVehicleFitting)
					
					triggerServerEvent("fitCustomWheelsToVehicle", localPlayer, localPlayer, editingVehicle, realWheelID)
					
					editingVehicle = false
					
					if isCursorShowing() then
						executeCommandHandler("togglecursor")
					end
				else
					outputChatBox(noSelectedWheelsText, 255, 0, 0)
				end
			end, false)
		end
		
		wheelsGUI.button["cancel"] = dgsCreateButton(10, y, 280, 35, cancelButtonText, false, wheelsGUI.window["fitwheels"])
		addEventHandler("onDgsMouseClickDown", wheelsGUI.button["cancel"], function()
			dgsCloseWindow(wheelsGUI.window["fitwheels"])
			
			wheelGUIShowing = false
			
			if editWheelID then
				setElementData(editingVehicle, "wheelID", 0)
			end
			
			editWheelID = false
			
			editingVehicle = false
			
			removeEventHandler("onClientRender", root, checkDistanceFromVehicleFitting)
			
			frontCamberEdit = 0
			frontOffsetEdit = 0
			frontWidthEdit = 0
			frontSizeEdit = 0
			rearCamberEdit = 0
			rearOffsetEdit = 0
			rearWidthEdit = 0
			rearSizeEdit = 0
			
			if isCursorShowing() then
				executeCommandHandler("togglecursor")
			end
		end, false)
	end
end
addEvent("openWheelsFittingGUIEvent", true)
addEventHandler("openWheelsFittingGUIEvent", root, openWheelsFittingGUI)

function checkDistanceFromVehicleFitting()
	if editingVehicle then
		local x, y, z = getElementPosition(localPlayer)
		local vx, vy, vz = getElementPosition(editingVehicle)
		local distance = getDistanceBetweenPoints3D(x, y, z, vx, vy, vz)
		
		if distance > 5 or getPedOccupiedVehicle(localPlayer) then
			removeEventHandler("onClientRender", root, checkDistanceFromVehicleFitting)
			
			dgsCloseWindow(wheelsGUI.window["fitwheels"])
			
			wheelGUIShowing = false
			
			editWheelID = false
			
			setElementData(editingVehicle, "wheelID", 0)
			
			editingVehicle = false
		end
		
		return
	end
	
	removeEventHandler("onClientRender", root, checkDistanceFromVehicleFitting)
end