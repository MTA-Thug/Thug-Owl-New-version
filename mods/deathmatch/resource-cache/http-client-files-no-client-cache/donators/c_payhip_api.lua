loadstring(exports.dgs:dgsImportFunction())()-- load functions
donationStoreOpen = false

donationStore = {
    staticimage = {},
    button = {},
    window = {},
    gridlist = {},
	label = {},
	scrollpane = {},
	edit = {},
}

local sx, sy = dgsGetScreenSize()

function redeemCodeGUI()
	if not donationStoreOpen then
		donationStoreOpen = true
		showChat(false)
		showCursor(true)
		
		local screenW, screenH = dgsGetScreenSize()
		donationStore.window["redeem"] = dgsCreateWindow((screenW - 400) / 2, (screenH - 250) / 2, 400, 250, "Funciones Premium - Canjear código", false)
		dgsWindowSetSizable(donationStore.window["redeem"], false)
		dgsWindowSetCloseButtonEnabled(donationStore.window["redeem"], false)
		addEventHandler("onDgsWindowClose",donationStore.window["redeem"], function()
			showCursor(false)
			donationStoreOpen = false
			showChat(true)
			setElementData(localPlayer, "exclusiveGUI", false)
		end)

		donationStore.label["uniquecodelabel"] = dgsCreateLabel(10, 10, 380, 30, "Código único: (Formato XXXX-YYYY-ZZZZ-0000)", false, donationStore.window["redeem"])
		dgsSetFont(donationStore.label["uniquecodelabel"], "default-bold")
		donationStore.edit["uniquecode"] = dgsCreateEdit(10, 30, 380, 30, "", false, donationStore.window["redeem"])
		
		donationStore.label["productkeylabel"] = dgsCreateLabel(10, 70, 380, 30, "Clave de producto:", false, donationStore.window["redeem"])
		dgsSetFont(donationStore.label["productkeylabel"], "default-bold")
		donationStore.edit["productkey"] = dgsCreateEdit(10, 90, 380, 30, "", false, donationStore.window["redeem"])
		
		donationStore.button["redeem"] = dgsCreateButton(10, 130, 380, 30, "Canjear", false, donationStore.window["redeem"])
		addEventHandler("onDgsMouseClickDown", donationStore.button["redeem"], function()
			if source == donationStore.button["redeem"] then
				local uniqueCode = dgsGetText(donationStore.edit["uniquecode"])
				local productKey = dgsGetText(donationStore.edit["productkey"])
				
				if uniqueCode and productKey then
					if string.len(uniqueCode) < 23 then
						exports.hud:sendBottomNotification(localPlayer, "Donacion Payhip", "El código único que ha enviado no es lo suficientemente largo.")
						return
					end
					
					if string.len(uniqueCode) < 1 then
						exports.hud:sendBottomNotification(localPlayer, "Donacon Payhip", "La clave de producto que ha enviado no es lo suficientemente larga.")
						return
					end
					
					triggerServerEvent("sendPayHipKeyForAuth", localPlayer, localPlayer, uniqueCode, productKey)
					
					dgsCloseWindow(donationStore.window["redeem"])
				end
			end
		end)
		
		donationStore.button["closereedem"] = dgsCreateButton(10, 170, 380, 30, "Cerrar", false, donationStore.window["redeem"]) 
		addEventHandler("onDgsMouseClickDown", donationStore.button["closereedem"], function()
			if source == donationStore.button["closereedem"] then
				dgsCloseWindow(donationStore.window["redeem"])
			end
		end)
	end
end