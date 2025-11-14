local blip

function resetTaxiJob()
	if (isElement(blip)) then
		destroyElement(blip)
		removeEventHandler("onClientVehicleEnter", root, startTaxiJob)
	end
end

function displayTaxiJob()
	removeEventHandler("onClientVehicleEnter", root, startTaxiJob)
	blip = createBlip(1787.1259765625, -1903.591796875, 13.394536972046, 0, 4, 255, 255, 0) -- Blip de la estación Unity
	exports.hud:sendBottomNotification(localPlayer, "Conductor de Taxi", "Acércate al blip amarillo en tu radar y entra en un Taxi para comenzar tu trabajo.") -- Texto al seleccionar y aparecer el trabajo
	addEventHandler("onClientVehicleEnter", root, startTaxiJob)
end

function startTaxiJob(thePlayer)
	if (thePlayer==localPlayer) then
		if (getElementModel(source)==438 or getElementModel(source)==420) then
			removeEventHandler("onClientVehicleEnter", root, startTaxiJob)
			exports.hud:sendBottomNotification(localPlayer, "Conductor de Taxi", "Te avisarán cuando alguien haya solicitado un Taxi. Usa /taxilight para activar o desactivar la luz del Taxi.") -- Cuando un conductor de taxi entra en un taxi
			if (isElement(blip)) then
				destroyElement(blip)
			end
		end
	end
end

--[[
-- taxi drivers occupied light
local keytime = 0
local function checkTaxiLights( key, state )
	local vehicle = getPedOccupiedVehicle( localPlayer )
	if getVehicleOccupant( vehicle ) == localPlayer and ( getElementModel( vehicle ) == 438 or getElementModel( vehicle ) == 420 ) then
		if state == "down" then
			keytime = getTickCount()
		elseif state == "up" and keytime ~= 0 then
			local delay = getTickCount() - keytime
			keytime = 0
			
			if delay < 200 then
				triggerServerEvent("toggleTaxiLights", localPlayer, vehicle )
			end
		end
	else
		keytime = 0
	end
end
bindKey("horn", "both", checkTaxiLights)]]