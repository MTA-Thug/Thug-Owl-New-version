function replaceRCMods()
	engineImportTXD(engineLoadTXD("files/rccar.txd"), 441)
	engineReplaceModel(engineLoadDFF("files/rccar.dff"), 441, true)
	
	setVehicleModelWheelSize(441, "all_wheels", 0.15)
end
addEventHandler("onClientResourceStart", resourceRoot, replaceRCMods)

local rcWindow = {
	window = {},
	label = {},
	button = {},
}

DGS = exports["dgs"]

function openRCGUIFunction(carID)
	if carID then
		if ( rcWindow.window["main"] == nil ) then		
			local width, height = 300, 150
			local scrWidth, scrHeight = DGS:dgsGetScreenSize()
			
			rcWindow.window["main"] = DGS:dgsCreateWindow(0, 0, width, height, rcTitleText, false)
			DGS:dgsWindowSetCloseButtonEnabled(rcWindow.window["main"], false)
			DGS:dgsCenterElement(rcWindow.window["main"])
			
			rcWindow.button["1"] = DGS:dgsCreateLabel(10, 30, 280, 30, confirmText, false, rcWindow.window["main"])
			DGS:dgsLabelSetHorizontalAlign (rcWindow.button["1"], "center", true)

			rcWindow.button["no"] = DGS:dgsCreateButton(10, 90, 100, 30, noText, false, rcWindow.window["main"])
			addEventHandler("onDgsMouseClickDown", rcWindow.button["no"], function()
				DGS:dgsCloseWindow(rcWindow.window["main"])
				rcWindow.window["main"] = nil
				showCursor(false)
				
				triggerServerEvent("removeFromRCCancel", localPlayer, localPlayer, carID)
			end)
			
			rcWindow.button["yes"] = DGS:dgsCreateButton(190, 90, 100, 30, yesText, false, rcWindow.window["main"])
			addEventHandler("onDgsMouseClickDown", rcWindow.button["yes"], function()
				DGS:dgsCloseWindow(rcWindow.window["main"])
				rcWindow.window["main"] = nil
				showCursor(false)
				
				triggerServerEvent("enterPlayerRC", localPlayer, localPlayer, carID)
			end)

			showCursor(true)
		end
	end
end
addEvent("openRCGUI", true)
addEventHandler("openRCGUI", root, openRCGUIFunction)

-- GUI STUFF

local sx, sy = guiGetScreenSize()
local distance = 0

local defaultFOV = getCameraFieldOfView("player")
local stopping = false

function checkForRemoteControlHUDState(theKey, oldValue, newValue)
    if (source == localPlayer and theKey == "rc:ped") then
        if newValue and isElement(newValue) then
			addEventHandler("onClientRender", root, drawRemoteControlCameraAndHUD)
			
			setCameraTarget(newValue)
			setCameraFieldOfView("player", 50)
			
			showChat(false)
			
			setElementData(localPlayer, "exclusiveGUI", true)
		else
			if not getCameraTarget(localPlayer) then
				setCameraTarget(localPlayer)
				setCameraFieldOfView("player", defaultFOV)
			end
			
			removeEventHandler("onClientRender", root, drawRemoteControlCameraAndHUD)
			
			setElementData(localPlayer, "exclusiveGUI", false)
			showChat(true)
			
			stopping = false
			
			toggleControl("enter_exit", true)
		end
    end
end
addEventHandler("onClientElementDataChange", root, checkForRemoteControlHUDState)

function drawRemoteControlCameraAndHUD()
	local theVehicle = getPedOccupiedVehicle(localPlayer)
	if theVehicle then
		if isControlEnabled("enter_exit") then
			toggleControl("enter_exit", false)
		end

		--dxDrawRectangle(0, 0, sx, 120, tocolor(0, 0, 0))
		dxDrawRectangle(0, sy, sx, -120, tocolor(0, 0, 0))
		
		--dxDrawText("Car Number: "..getElementData(localPlayer, "rc:id").." - Colour:", 10, sy-50, 0, 0, nil, 2, "default-bold")
		dxDrawText(""..carNumberText..": "..getElementData(localPlayer, "rc:id").."", 10, sy-50, 0, 0, nil, 2, "default-bold")
		--dxDrawText("Press 'R' to Respawn - (Not Done)", 10, sy-80, 0, 0, nil, 2, "default-bold")
		dxDrawText(disconnectText, 10, sy-110, 0, 0, nil, 2, "default-bold")

		if not (stopping) and not isCursorShowing() and not isConsoleActive() and getKeyState("f")then
			stopping = true
			
			triggerServerEvent("removeFromRC", localPlayer, localPlayer, getElementData(localPlayer, "rc:id"))
		end
	end
end