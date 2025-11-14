local gcExchangeNPC = createPed(57, 30, 9.1630, 45)
setElementRotation(gcExchangeNPC, 0, 0, 270)
setElementDimension(gcExchangeNPC, 331)
setElementInterior(gcExchangeNPC, 24)
setElementData(gcExchangeNPC, "talk", 1, true)
setElementData(gcExchangeNPC, "name", "M. D. Trieux", true)
setElementFrozen(gcExchangeNPC, true)

loadstring(exports.dgs:dgsImportFunction())() --Import functions before

donCoinStore = false

donCoinStoreGUI = {
	window = {},
	button = {},
	label = {},
}

function openDonCoinStoreGUI()
	if donCoinStore == false then
		showCursor(true)
		donCoinStore = true
		
		donCoinStoreGUI.window["main"] = dgsCreateWindow(0, 0, 400, 270, "DonCoin Exchange Store", false)
		dgsWindowSetCloseButtonEnabled(donCoinStoreGUI.window["main"], false)
		dgsCenterElement(donCoinStoreGUI.window["main"])
		
		donCoinStoreGUI.label["descriptionlabel"] = dgsCreateLabel(10, 5, 380, 30, "Hey, do you have any spare American Dollars you would like to exchange for a DonCoin? This is an OOC Currency that can be used in the F7 Donators menu to purchase perks and other OOC Currencies.\n\nDonCoins are $5,000 each. Let me know if you would like to purchase!", false, donCoinStoreGUI.window["main"], tocolor(255, 255, 255), 1, 1)
		dgsSetProperty(donCoinStoreGUI.label["descriptionlabel"],"wordBreak",true)
		
		donCoinStoreGUI.button["buycoin"] = dgsCreateButton(0, 130, 150, 40, "Buy DonCoin - $5,000", false, donCoinStoreGUI.window["main"])
		dgsCenterElement(donCoinStoreGUI.button["buycoin"], false, true)
		
		addEventHandler("onDgsMouseClickDown", donCoinStoreGUI.button["buycoin"], function()
			if source == donCoinStoreGUI.button["buycoin"] then
				triggerServerEvent("buyDonCoinFromMaxime", localPlayer, localPlayer)
				
				dgsCloseWindow(donCoinStoreGUI.window["main"])
				showCursor(false)
				donCoinStore = false
			end
		end)
		if not exports["global"]:hasMoney(localPlayer, 5000) then
			dgsSetEnabled(donCoinStoreGUI.button["buycoin"], false)
		end
		
		donCoinStoreGUI.button["closestore"] = dgsCreateButton(0, 180, 150, 40, "Close", false, donCoinStoreGUI.window["main"])
		dgsCenterElement(donCoinStoreGUI.button["closestore"], false, true)
		
		addEventHandler("onDgsMouseClickDown", donCoinStoreGUI.button["closestore"], function()
			if source == donCoinStoreGUI.button["closestore"] then
				dgsCloseWindow(donCoinStoreGUI.window["main"])
				showCursor(false)
				donCoinStore = false
			end
		end)
	end
end
addEvent("openDonCoinStore", true)
addEventHandler("openDonCoinStore", root, openDonCoinStoreGUI)