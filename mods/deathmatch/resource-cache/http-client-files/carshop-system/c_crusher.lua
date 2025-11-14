local window = nil

local screenWidth, screenHeight = guiGetScreenSize()
local windowWidth, windowHeight = 350, 170
local left = screenWidth/2 - windowWidth/2
local top = screenHeight - windowHeight * 1.1

local function closeWindow()
	if window then
		destroyElement(window)
		window = nil

		setElementData(localPlayer, "exclusiveGUI", false, false)
	end
end

addEvent('crusher:show', true)
addEventHandler('crusher:show', root,
	function(price)
		local vehicle = source
		if getElementData(localPlayer, "exclusiveGUI") then
			return false
		end

		closeWindow()
		if source == localPlayer then
			return false
		end

		setElementData(localPlayer, "exclusiveGUI", true, false)

		local screenWidth, screenHeight = guiGetScreenSize()
		local windowWidth, windowHeight = 350, 200
		local left = screenWidth / 2 - windowWidth / 2
		local top = screenHeight / 2 - windowHeight / 2

		window = guiCreateStaticImage(left, top, windowWidth, windowHeight, ":resources/window_body.png", false)
		guiCreateLabel(20, 15, windowWidth - 40, 16, 'Estamos a punto de triturar tu vehículo (( eliminar ))!', false, window)
		guiSetFont(guiCreateLabel(40, 40, windowWidth - 40, 16, exports.global:getVehicleName(source), false, window), 'default-bold-small')
		guiSetFont(guiCreateLabel(40, 65, windowWidth - 40, 16, 'VIN: ' .. tostring(getElementData(source, 'dbid')), false, window), 'default-bold-small')
		guiSetFont(guiCreateLabel(40, 90, windowWidth - 40, 16, 'Por '..exports["global"]:getCurrencyCharacter()..'' .. exports.global:formatMoney(price), false, window), 'default-bold-small')

		local accept = guiCreateButton(10, 110, windowWidth / 2 - 15, 40, "¡Sí, tritúralo por favor!", false, window)
		guiSetProperty(accept, 'NormalTextColour', 'FFFF0000')
		guiSetProperty(accept, 'HoverTextColour', 'FFFF0000')
		addEventHandler('onClientGUIClick', accept,
			function()
				closeWindow()
				if getPedOccupiedVehicle(localPlayer) == vehicle and getVehicleOccupant(vehicle) == localPlayer then
					triggerServerEvent('crusher:delete', vehicle)
				end
			end, false)

		local nope = guiCreateButton(windowWidth / 2 + 5, 110, windowWidth / 2 - 15, 40, "No, quiero conservar mi vehículo.", false, window)
		addEventHandler('onClientGUIClick', nope, closeWindow, false)
	end)

addEvent('crusher:hide', true)
--addEventHandler('crusher:hide', localPlayer, closeWindow)

-- Cerrar la ventana cuando el jugador salga del colshape o cambie de personaje
addEventHandler('onClientColShapeLeave', resourceRoot, closeWindow)
addEventHandler("account:changingchar", root, closeWindow)
addEventHandler("onClientChangeChar", root, closeWindow)
