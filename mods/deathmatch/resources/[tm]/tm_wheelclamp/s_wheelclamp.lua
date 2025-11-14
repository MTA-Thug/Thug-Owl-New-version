function setVehicleClampState(thePlayer, theVehicle)
	if thePlayer and theVehicle then
		if exports["factions"]:isPlayerInFaction(thePlayer, towingFactionID) then
			local dutydata = exports["factions"]:getCurrentFactionDuty(thePlayer)
			
			local vehFaction = getElementData(theVehicle, "faction")
			if (vehFaction and unauthorizedFactions[tonumber(vehFaction)]) or getElementData(theVehicle, "job") > 0 then
				outputChatBox("No tienes permiso para inmovilizar este vehiculo.", thePlayer, 255, 0, 0)
				return
			end
			
			if dutydata and dutydata == towingFactionID then
				local clampState = getElementData(theVehicle, "clamped")
				
				if clampState == 1 then
					if exports["item-system"]:giveItem(thePlayer, 297, 1, nil, nil, {duty=true}) then
						setElementData(theVehicle, "clamped", 0, true)
					
						triggerEvent('sendAme', thePlayer, "remueve una abrazadera de la rueda del vehiculo.")
						
						setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", 1500, false, false, false, false, 500, true)
					end
				else
					if exports["item-system"]:takeItem(thePlayer, 297) then
						setElementData(theVehicle, "clamped", 1, true)
						
						triggerEvent('sendAme', thePlayer, "coloca una abrazadera de rueda al vehiculo.")
						
						exports["item-system"]:giveItem(theVehicle, noteItemID, "*Inmovilizado por "..towingFactionName.." - Firmado por "..getPlayerName(thePlayer):gsub("_", " ").."", nil, nil, {item_name="Aviso de Inmovilizacion"})
						setPedAnimation(thePlayer, "BOMBER", "BOM_Plant_In", 1500, false, false, false, false, 500, true)
					end
				end
			else
				outputChatBox("Debes estar en servicio para hacer esto.", thePlayer, 255, 0, 0)
				return false
			end
		else
			outputChatBox("Debes saber como usar una de estas antes de intentarlo. Intenta unirte a "..towingFactionName..".", thePlayer, 255, 0, 0)
			return false
		end
	end
end
addEvent("setVehicleClampState", true)
addEventHandler("setVehicleClampState", root, setVehicleClampState)

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function payForClampRemoval(thePlayer, theVehicle)
	if thePlayer and theVehicle then
		if exports["global"]:takeMoney(thePlayer, unclampPrice) or exports["bank"]:takeBankMoney(thePlayer, unclampPrice) then
			setElementData(theVehicle, "clamped", 0, true)
			
			triggerEvent('sendAme', thePlayer, "paga a "..towingFactionName.." para remover la abrazadera del vehiculo.")
			
			local thefaction = exports.pool:getElement("team", 4)
			if thefaction then
				if exports["bank"]:giveBankMoney(thefaction, unclampPrice) then
					exports["bank"]:addBankTransactionLog(getElementData(thePlayer,"dbid"), -4, unclampPrice, 5, "Remocion de Abrazadera - "..getElementData(theVehicle,"dbid"))
				end
			end
		else
			outputChatBox("No tienes los "..currencyCharacter..""..exports["global"]:formatMoney(unclampPrice).." para pagar la remocion de la abrazadera.", thePlayer, 255, 0, 0)
			return false
		end
	end
end
addEvent("payForClampRemoval", true)
addEventHandler("payForClampRemoval", root, payForClampRemoval)
