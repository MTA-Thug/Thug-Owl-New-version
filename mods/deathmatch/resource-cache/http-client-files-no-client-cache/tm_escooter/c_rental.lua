local currencyCharacter = exports["global"]:getCurrencyCharacter()
loadstring(exports.dgs:dgsImportFunction())()

local antiSpamTrigger = nil
local ANTISPAM_DELAY = 2000

function initializeRentalMarkers()
	for k, v in pairs(rentalLocations) do
		local object = createObject(1337, v[1], v[2], v[3]-1, 0, 0, v[4])
		setElementData(object, "objectID", rentalObjID)
		setElementData(object, "scooter:rental", true)
		setElementData(object, "scooter:rental:name", v[5])
		
		local blip = createBlipAttachedTo(object, 34)
		setBlipColor(blip, 255, 255, 255, 255)
	end
end
addEventHandler("onClientResourceStart", resourceRoot, initializeRentalMarkers)

function clickPunchMachine(button, state, absX, absY, wx, wy, wz, element)
	if button == "right" then
		if element and getElementType(element) =="object" and state=="up" and getElementParent(getElementParent(element)) == getResourceRootElement() and getElementData(element, "scooter:rental") then
			local px, py, pz = getElementPosition( localPlayer )
			local ax, ay, az = getElementPosition( element )
			if getDistanceBetweenPoints3D( px, py, pz, ax, ay, az ) < 2 then
				if getElementData(localPlayer, "exclusiveGUI") then
					return false
				end
				
				local theVehicle = getPedOccupiedVehicle(localPlayer)
				if (theVehicle and getElementModel(theVehicle) == 448 and getElementData(localPlayer, "realinvehicle")==1) then
					openScooterRentalWindow(theVehicle)
				elseif (not theVehicle) then
					openScooterRentalWindow()
				end
			end
		end
	end
end
addEventHandler( "onClientClick", root, clickPunchMachine)

local screenX, screenY = guiGetScreenSize()

scooterRental = {
    button = {},
    window = {},
    label = {},
    scrollpane = {},
    image = {},
    edit = {},
    combobox = {},
}

function openScooterRentalWindow(scooterVehicle)
	if isElement(scooterRental.window["main"]) then
		return
	end

	if isTimer(antiSpamTrigger) then
		return
	end

	if (not scooterVehicle) then
	
		scooterRental.window["main"] = dgsCreateWindow(screenX/2-200/2, screenY/2-260/2, 200, 260, escooterRentalTitleText, false)
		
		scooterRental.label["desc"] = dgsCreateLabel(15, 10, 170, 35, string.format(rentScooterUIText, hourlyPrice), false, scooterRental.window["main"])
		dgsSetProperty(scooterRental.label["desc"], "wordBreak", true)
		dgsLabelSetHorizontalAlign(scooterRental.label["desc"], "center", true)
		
		scooterRental.label["hours"] = dgsCreateLabel(15, 135, 170, 15, hoursText..":", false, scooterRental.window["main"])
		dgsLabelSetHorizontalAlign(scooterRental.label["hours"], "left", true)
		dgsSetFont(scooterRental.label["hours"], "default-bold")
		
		scooterRental.combobox[1] = dgsCreateComboBox(15, 150, 170, 30, "", false, scooterRental.window["main"])
		for i=1, 5 do
			dgsComboBoxAddItem(scooterRental.combobox[1], i.." "..hoursText.."")
			i = i + 1
		end
		
		scooterRental.button[1] = dgsCreateButton(15, 190, 170, 30, rentScooterButtonText, false, scooterRental.window["main"])
		addEventHandler("onDgsMouseClickDown", scooterRental.button[1], function()
			local item = dgsComboBoxGetSelectedItem(scooterRental.combobox[1])
			if item and item > 0 then
				antiSpamTrigger = setTimer(function()
					antiSpamTrigger = nil
				end, ANTISPAM_DELAY, 1)

				triggerServerEvent("spawnRentedScooter", localPlayer, item)
				dgsCloseWindow(scooterRental.window["main"])
			else
				outputChatBox(selectHoursText, 255, 0, 0)
			end
		end, false)

	else
		scooterRental.window["main"] = dgsCreateWindow(screenX/2-200/2, screenY/2-90/2, 200, 90, escooterRentalTitleText, false)
		
		scooterRental.button[1] = dgsCreateButton(15, 15, 170, 30, returnScooterButtonText, false, scooterRental.window["main"])
		addEventHandler("onDgsMouseClickDown", scooterRental.button[1], function()

			antiSpamTrigger = setTimer(function()
				antiSpamTrigger = nil
			end, ANTISPAM_DELAY, 1)

			triggerServerEvent("returnRentedScooter", localPlayer, scooterVehicle)
			dgsCloseWindow(scooterRental.window["main"])
		end, false)
	end
	
	addEventHandler("onDgsWindowClose", scooterRental.window["main"], function()
		showCursor(false)
	end, false)
	
	showCursor(true)
end