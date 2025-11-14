local talkToPed = nil

crackheadTalk = {
    button = {},
    window = {},
    label = {},
}

local screenW, screenH = guiGetScreenSize()

function openCrackHeadTalkGUI(crackhead)
	if crackhead then
		if getPedOccupiedVehicle(localPlayer) then
			outputChatBox("No puedes hablar con un adicto al crack desde tu vehículo.", 255, 0, 0)
			return
		end
		talkToPed = crackhead
		
		--play animation and face towards 
		triggerServerEvent("playTalkCrackheadAnimation", localPlayer, localPlayer, crackhead)
		
		if not crackheadTalk.window[1] then
			showCursor(true)
			
			crackheadTalk.window[1] = guiCreateWindow((screenW - 286) / 2, (screenH - 100) / 2, 286, 160, "El drogadicto dice:", false)
			guiWindowSetCloseButtonEnabled(crackheadTalk.window[1], false)
			guiWindowSetSizable(crackheadTalk.window[1], false)
			
			if getElementData(crackhead, "gotdrugs") then
				drugAskText = "* El drogadicto parece incoherente *"
				
				crackheadTalk.label["crackheadsays"] = guiCreateLabel(5, 50, 276, 30, drugAskText, false, crackheadTalk.window[1])
				guiSetProperty(crackheadTalk.label["crackheadsays"], "textColor", tocolor(255, 255, 255))
				guiSetProperty(crackheadTalk.label["crackheadsays"], "wordBreak", true)
				guiLabelSetHorizontalAlign(crackheadTalk.label["crackheadsays"], "center")
								
				crackheadTalk.button[1] = guiCreateButton(70, 100, 147, 29, "Close", false, crackheadTalk.window[1])   
				addEventHandler("onguiMouseClickDown", crackheadTalk.button[1], function()
					if source == crackheadTalk.button[1] then
						showCursor(false)
			
						guiCloseWindow(crackheadTalk.window[1]) 
						crackheadTalk.window[1] = nil
					end
				end
				)
			else
				local addictType = getElementData(crackhead, "addictType")
				local drugID = tonumber(getElementData(crackhead, "drugtype"))
				local drugAmount = tonumber(getElementData(crackhead, "drugamount"))
				
				if addictType then
					if drugIDs[addictType][drugID].name == "Pastilla de éxtasis" or drugIDs[addictType][drugID].name == "Pastillas de éxtasis" then
						gramOrGrams = ""
					elseif drugAmount > 1 then
						gramOrGrams = " gramos de"
					else
						gramOrGrams = " gramo de"
					end
					
					drugAskText = "Oye hombre, lo tienes "..drugAmount..""..gramOrGrams.." "..drugIDs[addictType][drugID].name.."?\n Tengo el dinero... $"..drugIDs[addictType][drugID].price * drugAmount..", ¿bien?"
					
					crackheadTalk.label["crackheadsays"] = guiCreateLabel(5, 10, 276, 30, drugAskText, false, crackheadTalk.window[1])
					guiSetProperty(crackheadTalk.label["crackheadsays"], "textColor", tocolor(255, 255, 255))
					guiSetProperty(crackheadTalk.label["crackheadsays"], "wordBreak", true)
					guiLabelSetHorizontalAlign(crackheadTalk.label["crackheadsays"], "center")
					
					crackheadTalk.button[2] = guiCreateButton(70, 60, 147, 29, "Lo tengo", false, crackheadTalk.window[1])   
					addEventHandler("onguiMouseClickDown", crackheadTalk.button[2], function()
						if source == crackheadTalk.button[2] then
							triggerServerEvent("sellDrugsToCrackhead", localPlayer, localPlayer, crackhead, drugID, drugAmount)
							showCursor(false)
				
							guiCloseWindow(crackheadTalk.window[1]) 
							crackheadTalk.window[1] = nil
							executeCommandHandler("togglecursor")
							
							talkToPed = nil
						end
					end
					)
					guiSetEnabled(crackheadTalk.button[2], false)
					
					if exports["item-system"]:hasItem(localPlayer, drugIDs[addictType][drugID].itemID, tonumber(drugAmount)) then
						guiSetEnabled(crackheadTalk.button[2], true)
					end
				end
				
				crackheadTalk.button[1] = guiCreateButton(70, 100, 147, 29, "Close", false, crackheadTalk.window[1])   
				addEventHandler("onguiMouseClickDown", crackheadTalk.button[1], function()
					if source == crackheadTalk.button[1] then
						showCursor(false)
			
						guiCloseWindow(crackheadTalk.window[1]) 
						crackheadTalk.window[1] = nil
						executeCommandHandler("togglecursor")
						
						talkToPed = nil
					end
				end
				)
			end
		end
	end
end
addEvent("openCrackHeadTalkGUI", true)
addEventHandler("openCrackHeadTalkGUI", root, openCrackHeadTalkGUI)

addEventHandler("onClientElementDestroy", getRootElement(), function ()
	if getElementType(source) == "ped" and talkToPed and talkToPed == source then
		if crackheadTalk.window[1] then
			showCursor(false)
				
			guiCloseWindow(crackheadTalk.window[1]) 
			crackheadTalk.window[1] = nil
			executeCommandHandler("togglecursor")
			
			talkToPed = nil
		end
	end
end)