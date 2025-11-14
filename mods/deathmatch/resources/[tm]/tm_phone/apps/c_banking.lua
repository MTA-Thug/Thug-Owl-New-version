function getTransactionReason(type, reason, from)
	if type == 0 or type == 4 then
		return "Retirar"
	elseif type == 1 or type == 5 then
		return "Depositar"
	elseif type == 6 then
		return tostring(reason or "")
	elseif type == 7 then
		return "Pago diario (Negocio+Interés+Donador)"
	elseif type == 8 then
		return "Presupuesto"
	elseif type == 9 then
		outputDebugString(tostring(reason) .. " " .. tostring(type))
		return tostring("Combustible: "..math.ceil(tonumber(reason)).."L")
	elseif type == 10 then
		return "Reparar"
	else
		return "Transferencia: " .. tostring(reason or "")
	end
end

--BANKING APP START
function phoneAppBanking()	
	setupPhoneApp ("banking")
	
	phoneGUI.image["bankingicon"] = dgsCreateImage(0, 60*scaleRatio, 512/4, 256/4, "files/icons/banking.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["bankingicon"], false, true)
	
	phoneGUI.image["seperator"] = dgsCreateImage(0, 190*scaleRatio, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	phoneGUI.tabpanel["banking"] = dgsCreateTabPanel(0, 200*scaleRatio, phoneWidth, 30, false, phoneGUI.image["phonewallpaper"])
		
	phoneGUI.tab["personal"] = dgsCreateTab(""..personalTabText.."", phoneGUI.tabpanel["banking"])
	dgsSetProperty(phoneGUI.tab["personal"], "width", (phoneWidth)/2-5)
	dgsSetProperty(phoneGUI.tab["personal"], "tabColor", {tocolor(40, 40, 40),tocolor(236, 59, 61, 200),tocolor(236, 59, 61)})
	phoneGUI.tab["business"] = dgsCreateTab(""..businessTabText.."", phoneGUI.tabpanel["banking"])
	dgsSetProperty(phoneGUI.tab["business"], "width", (phoneWidth)/2-5)
	dgsSetProperty(phoneGUI.tab["business"], "tabColor", {tocolor(40, 40, 40),tocolor(236, 59, 61, 200),tocolor(236, 59, 61)})
	
	dgsSetProperty(phoneGUI.tabpanel["banking"], "bgColor", tocolor(236, 59, 61, 200))
	--[[phoneGUI.tab["transfer"] = dgsCreateTab(""..transferTabText.."", phoneGUI.tabpanel["banking"])
	dgsSetProperty(phoneGUI.tab["transfer"], "width", (phoneWidth)/3.4)
	dgsSetProperty(phoneGUI.tab["transfer"],"tabColor", {tocolor(40, 40, 40),tocolor(236, 59, 61, 200),tocolor(236, 59, 61)})]]
	
	addEventHandler("onDgsTabSelect", root, function()
		if source == phoneGUI.tab["personal"] then
			triggerServerEvent("tellTransfersPersonalPhone", localPlayer)
			
			if isElement(phoneGUI.scrollpane["bankscroll"]) then
				destroyElement(phoneGUI.scrollpane["bankscroll"])
			end
			
			phoneGUI.scrollpane["bankscroll"] = dgsCreateScrollPane(0, 240*scaleRatio, phoneWidth, 400*scaleRatio, false, phoneGUI.image["phonewallpaper"])
			dgsSetProperty(phoneGUI.scrollpane["bankscroll"], "scrollBarThick", 0)
			dgsCenterElement(phoneGUI.scrollpane["bankscroll"], false, true)
			
			phoneGUI.label["balance"] = dgsCreateLabel(10*scaleRatio, 0, 167, 10, currentBalanceText, false, phoneGUI.scrollpane["bankscroll"])
			dgsSetProperty(phoneGUI.label["balance"], "textColor", tocolor(255, 255, 255))
			dgsSetFont(phoneGUI.label["balance"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["balance"], "left")
			
			phoneGUI.label["balanceamount"] = dgsCreateLabel(10*scaleRatio, 30*scaleRatio, 180, 10, ""..currencyText..""..exports["global"]:formatMoney(tonumber(getElementData(localPlayer, "bankmoney"))).."", false, phoneGUI.scrollpane["bankscroll"])
			dgsSetProperty(phoneGUI.label["balanceamount"], "textColor", tocolor(255, 255, 255))
			dgsSetFont(phoneGUI.label["balanceamount"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["balanceamount"], "center")
			dgsCenterElement(phoneGUI.label["balanceamount"], false, true)
			
			phoneGUI.image["seperator"] = dgsCreateImage(0, 60*scaleRatio, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.scrollpane["bankscroll"], tocolor(255,255,255,100))
			dgsCenterElement(phoneGUI.image["seperator"], false, true)
			
			phoneGUI.label["transactions"] = dgsCreateLabel(10*scaleRatio, 70*scaleRatio, 180, 10, transactionsText, false, phoneGUI.scrollpane["bankscroll"])
			dgsSetProperty(phoneGUI.label["transactions"], "textColor", tocolor(255, 255, 255))
			dgsSetFont(phoneGUI.label["transactions"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["transactions"], "left")
			
			phoneGUI.gridlist["personaltransactionslist"] = dgsCreateGridList(0, 95*scaleRatio, (phoneWidth), 410*scaleRatio, false, phoneGUI.scrollpane["bankscroll"]) -- 110 is height with transfers
			dgsSetFont(phoneGUI.gridlist["personaltransactionslist"], phoneFont)
			dgsSetProperty(phoneGUI.gridlist["personaltransactionslist"],"rowTextSize",{0.5,0.5})
			dgsSetProperty(phoneGUI.gridlist["personaltransactionslist"],"columnTextSize",{0.7,0.7})
			dgsGridListAddColumn(phoneGUI.gridlist["personaltransactionslist"], "ID", 0.1)
			dgsGridListAddColumn(phoneGUI.gridlist["personaltransactionslist"], "De", 0.5)
			dgsGridListAddColumn(phoneGUI.gridlist["personaltransactionslist"], "A", 0.5)
			dgsGridListAddColumn(phoneGUI.gridlist["personaltransactionslist"], "Cantidad", 0.3)
			dgsGridListAddColumn(phoneGUI.gridlist["personaltransactionslist"], "Fecha y hora", 0.5)
			dgsGridListAddColumn(phoneGUI.gridlist["personaltransactionslist"], "Referencia", 0.5)
			dgsGridListAddColumn(phoneGUI.gridlist["personaltransactionslist"], "", 0.1)
			dgsSetProperty(phoneGUI.gridlist["personaltransactionslist"],"scrollBarThick",3)
			dgsCenterElement(phoneGUI.gridlist["personaltransactionslist"], false, true)
			
			addEventHandler("onDgsGridListSelect", phoneGUI.gridlist["personaltransactionslist"], function ( current, currentcolumn, previous, previouscolumn )
				if current ~= -1 then
					dgsGridListSetSelectedItem(phoneGUI.gridlist["personaltransactionslist"], -1)
				end
			end, false)
			
			--[[phoneGUI.image["seperator"] = dgsCreateImage(10, 190, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.scrollpane["bankscroll"], tocolor(255,255,255,100))
			dgsCenterElement(phoneGUI.image["seperator"], false, true)]]
			
			--[[phoneGUI.label["transfer"] = dgsCreateLabel(10, 200, 180, 10, transferText, false, phoneGUI.scrollpane["bankscroll"])
			dgsSetProperty(phoneGUI.label["transfer"], "textColor", tocolor(255, 255, 255))
			dgsSetFont(phoneGUI.label["transfer"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["transfer"], "left")
			dgsCenterElement(phoneGUI.label["transfer"], false, true)
			
			phoneGUI.label["transferamount"] = dgsCreateLabel(10, 230, 180, 10, transferAmountText, false, phoneGUI.scrollpane["bankscroll"])
			dgsSetProperty(phoneGUI.label["transferamount"], "textColor", tocolor(255, 255, 255))
			dgsSetFont(phoneGUI.label["transferamount"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["transferamount"], "left")
			dgsCenterElement(phoneGUI.label["transferamount"], false, true)
			
			phoneGUI.edit["transferamount"] = dgsCreateEdit(70, 225, 120, 20, "", false, phoneGUI.scrollpane["bankscroll"])
			dgsEditSetMaxLength(phoneGUI.edit["transferamount"], 16)
			
			phoneGUI.label["transferacc"] = dgsCreateLabel(10, 260, 180, 10, transferAccNumberText, false, phoneGUI.scrollpane["bankscroll"])
			dgsSetProperty(phoneGUI.label["transferacc"], "textColor", tocolor(255, 255, 255))
			dgsSetFont(phoneGUI.label["transferacc"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["transferacc"], "left")
			dgsCenterElement(phoneGUI.label["transferacc"], false, true)
			
			phoneGUI.edit["transferacc"] = dgsCreateEdit(70, 255, 120, 20, "", false, phoneGUI.scrollpane["bankscroll"])
			dgsEditSetMaxLength(phoneGUI.edit["transferacc"], 40)
			
			phoneGUI.label["trasferref"] = dgsCreateLabel(10, 290, 180, 10, transferReferenceText, false, phoneGUI.scrollpane["bankscroll"])
			dgsSetProperty(phoneGUI.label["trasferref"], "textColor", tocolor(255, 255, 255))
			dgsSetFont(phoneGUI.label["trasferref"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["trasferref"], "left")
			dgsCenterElement(phoneGUI.label["trasferref"], false, true)
			
			phoneGUI.edit["trasferref"] = dgsCreateEdit(70, 285, 120, 20, "", false, phoneGUI.scrollpane["bankscroll"])
			dgsEditSetMaxLength(phoneGUI.edit["trasferref"], 16)
			
			phoneGUI.label["bankconfirmtext"] = dgsCreateLabel(10, 320, 180, 10, bankTransferConfirmText, false, phoneGUI.scrollpane["bankscroll"])
			dgsSetProperty(phoneGUI.label["bankconfirmtext"], "textColor", tocolor(255, 255, 255))
			dgsLabelSetHorizontalAlign(phoneGUI.label["bankconfirmtext"], "center")
			dgsSetProperty(phoneGUI.label["bankconfirmtext"], "textSize", {0.5, 0.5})
			dgsSetProperty(phoneGUI.label["bankconfirmtext"], "wordBreak", true)
			dgsCenterElement(phoneGUI.label["bankconfirmtext"], false, true)
			
			phoneGUI.button["sendmoney"] = dgsCreateButton(125*scaleRatio, 370, 225*scaleRatio, 50*scaleRatio, transferMoneyText, false, phoneGUI.scrollpane["bankscroll"])
			dgsCenterElement(phoneGUI.button["sendmoney"], false, true)
			dgsSetProperty(phoneGUI.button["sendmoney"], "color", {tocolor(75, 75, 75),tocolor(236, 59, 61),tocolor(236, 59, 61, 200)})
			addEventHandler("onDgsMouseClickDown", phoneGUI.button["sendmoney"], function()
				local accNo = dgsGetText(phoneGUI.edit["transferacc"])
				local transferAmount = dgsGetText(phoneGUI.edit["transferamount"])
				local transferReason = dgsGetText(phoneGUI.edit["trasferref"])
				
				if accNo ~= "" and transferAmount ~= "" then
					triggerServerEvent("bank:transferPhoneMoneyToPersonal", localPlayer, transferAmount, accNo, transferReason)
					
					dgsSetText(phoneGUI.edit["transferacc"], "")
					dgsSetText(phoneGUI.edit["transferamount"], "")
					dgsSetText(phoneGUI.edit["trasferref"], "")
				end
			end, false)]]
		elseif source == phoneGUI.tab["business"] then
			if isElement(phoneGUI.scrollpane["bankscroll"]) then
				destroyElement(phoneGUI.scrollpane["bankscroll"])
			end
			
			phoneGUI.scrollpane["bankscroll"] = dgsCreateScrollPane(0, 240*scaleRatio, phoneWidth, 400*scaleRatio, false, phoneGUI.image["phonewallpaper"])
			dgsSetProperty(phoneGUI.scrollpane["bankscroll"], "scrollBarThick", 0)
			dgsCenterElement(phoneGUI.scrollpane["bankscroll"], false, true)
			
			phoneGUI.label["selectacc"] = dgsCreateLabel(10*scaleRatio, 0, 167, 10, selectAccText, false, phoneGUI.scrollpane["bankscroll"])
			dgsSetProperty(phoneGUI.label["selectacc"], "textColor", tocolor(255, 255, 255))
			dgsSetFont(phoneGUI.label["selectacc"], phoneSmallFont)
			dgsLabelSetHorizontalAlign(phoneGUI.label["selectacc"], "left")
			
			phoneGUI.combobox["selectacc"] = dgsCreateComboBox(125*scaleRatio, 25, 300*scaleRatio, 50*scaleRatio, selectAccountText, false, phoneGUI.scrollpane["bankscroll"])
			dgsCenterElement(phoneGUI.combobox["selectacc"], false, true)
			dgsSetProperty(phoneGUI.combobox["selectacc"],"textSize",{0.6,0.6})
			dgsSetProperty(phoneGUI.combobox["selectacc"],"itemTextSize",{0.5,0.5})
			dgsSetProperty(phoneGUI.combobox["selectacc"],"color",{tocolor(75, 75, 75),tocolor(236, 59, 61),tocolor(236, 59, 61, 200)})
			for k,v in pairs(getElementData(localPlayer, "faction")) do
				dgsComboBoxAddItem(phoneGUI.combobox["selectacc"], exports.factions:getFactionName(k))
			end  
			
			addEventHandler("onDgsComboBoxSelect", phoneGUI.combobox["selectacc"], function (current,previous)
				if current == -1 then return end
				
				local name = dgsComboBoxGetItemText(phoneGUI.combobox["selectacc"], dgsComboBoxGetSelectedItem(phoneGUI.combobox["selectacc"]))
				if name then
					triggerServerEvent("tellTransfersBusinessPhone", localPlayer, name)
				end
			end, false)
		end
	end)
	
	--[[phoneGUI.image["seperator"] = dgsCreateImage(10, 405, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)]]
	
	dgsSetSelectedTab(phoneGUI.tabpanel["banking"], phoneGUI.tab["business"])
	dgsSetSelectedTab(phoneGUI.tabpanel["banking"], phoneGUI.tab["personal"])
end

function sendBackTransferText(transferText)
	if transferText then
		if phoneGUI.label["bankconfirmtext"] and isElement(phoneGUI.label["bankconfirmtext"]) then
			dgsSetText(phoneGUI.label["bankconfirmtext"], transferText)
			dgsSetEnabled(phoneGUI.scrollpane["bankscroll"], false)
			
			setTimer(function()
				--dgsSetText(phoneGUI.label["bankconfirmtext"], bankTransferConfirmText)
				
				if currentApp == "banking" then
					phoneAppBanking()
				end
			end, 2500, 1)
		end
	end
end
addEvent("sendBackTransferTextEvent", true)
addEventHandler("sendBackTransferTextEvent", root, sendBackTransferText)

function fillBusinessScroll(factionID, bankmoney)
	if isElement(phoneGUI.scrollpane["bankscroll"]) then
		destroyElement(phoneGUI.scrollpane["bankscroll"])
	end
	
	phoneGUI.scrollpane["bankscroll"] = dgsCreateScrollPane(0, 240*scaleRatio, phoneWidth, 400*scaleRatio, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.scrollpane["bankscroll"], "scrollBarThick", 0)
	dgsCenterElement(phoneGUI.scrollpane["bankscroll"], false, true)
	
	phoneGUI.button["closeaccount"] = dgsCreateButton(0, 10, 225*scaleRatio, 50*scaleRatio, viewOtherText, false, phoneGUI.scrollpane["bankscroll"])
	dgsSetProperty(phoneGUI.button["closeaccount"], "color", {tocolor(40, 40, 40),tocolor(236, 59, 61),tocolor(236, 59, 61, 200)})
	dgsCenterElement(phoneGUI.button["closeaccount"], false, true)
	dgsSetProperty(phoneGUI.button["closeaccount"],"textSize",{0.6,0.6})
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["closeaccount"], function()
		dgsSetSelectedTab(phoneGUI.tabpanel["banking"], phoneGUI.tab["personal"])
		dgsSetSelectedTab(phoneGUI.tabpanel["banking"], phoneGUI.tab["business"])
	end, false)
	
	phoneGUI.label["balance"] = dgsCreateLabel(10*scaleRatio, 70*scaleRatio, 167, 10, currentBalanceText, false, phoneGUI.scrollpane["bankscroll"])
	dgsSetProperty(phoneGUI.label["balance"], "textColor", tocolor(255, 255, 255))
	dgsSetFont(phoneGUI.label["balance"], phoneSmallFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["balance"], "left")
	
	phoneGUI.label["balanceamount"] = dgsCreateLabel(10, 100*scaleRatio, 180, 10, ""..currencyText..""..exports["global"]:formatMoney(bankmoney).."", false, phoneGUI.scrollpane["bankscroll"])
	dgsSetProperty(phoneGUI.label["balanceamount"], "textColor", tocolor(255, 255, 255))
	dgsSetFont(phoneGUI.label["balanceamount"], phoneSmallFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["balanceamount"], "center")
	dgsCenterElement(phoneGUI.label["balanceamount"], false, true)
	
	phoneGUI.image["seperator"] = dgsCreateImage(10, 130*scaleRatio, phoneWidth, 5*scaleRatio, "files/seperator.png", false, phoneGUI.scrollpane["bankscroll"], tocolor(255,255,255,100))
	dgsCenterElement(phoneGUI.image["seperator"], false, true)
	
	phoneGUI.label["transactions"] = dgsCreateLabel(10*scaleRatio, 160*scaleRatio, 180, 10, transactionsText, false, phoneGUI.scrollpane["bankscroll"])
	dgsSetProperty(phoneGUI.label["transactions"], "textColor", tocolor(255, 255, 255))
	dgsSetFont(phoneGUI.label["transactions"], phoneSmallFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["transactions"], "left")
	
	phoneGUI.gridlist["businesstransactionslist"] = dgsCreateGridList(0, 190*scaleRatio, (phoneWidth), 300*scaleRatio, false, phoneGUI.scrollpane["bankscroll"])
	dgsSetFont(phoneGUI.gridlist["businesstransactionslist"], phoneFont)
	dgsSetProperty(phoneGUI.gridlist["businesstransactionslist"],"rowTextSize",{0.5,0.5})
	dgsSetProperty(phoneGUI.gridlist["businesstransactionslist"],"columnTextSize",{0.7,0.7})
	dgsGridListAddColumn(phoneGUI.gridlist["businesstransactionslist"], "ID", 0.1)
	dgsGridListAddColumn(phoneGUI.gridlist["businesstransactionslist"], "De", 0.5)
	dgsGridListAddColumn(phoneGUI.gridlist["businesstransactionslist"], "A", 0.5)
	dgsGridListAddColumn(phoneGUI.gridlist["businesstransactionslist"], "Cantidad", 0.3)
	dgsGridListAddColumn(phoneGUI.gridlist["businesstransactionslist"], "Fecha y hora", 0.5)
	dgsGridListAddColumn(phoneGUI.gridlist["businesstransactionslist"], "Referencia", 0.5)
	dgsGridListAddColumn(phoneGUI.gridlist["businesstransactionslist"], "", 0.1)
	dgsSetProperty(phoneGUI.gridlist["businesstransactionslist"],"scrollBarThick",3)
	dgsCenterElement(phoneGUI.gridlist["businesstransactionslist"], false, true)
	
	addEventHandler("onDgsGridListSelect", phoneGUI.gridlist["businesstransactionslist"], function ( current, currentcolumn, previous, previouscolumn )
		if current ~= -1 then
			dgsGridListSetSelectedItem(phoneGUI.gridlist["businesstransactionslist"], -1)
		end
	end, false)
	
	--[[phoneGUI.label["transfer"] = dgsCreateLabel(10, 200+offsetForComboFuckSake, 180, 10, transferText, false, phoneGUI.scrollpane["bankscroll"])
	dgsSetProperty(phoneGUI.label["transfer"], "textColor", tocolor(255, 255, 255))
	dgsSetFont(phoneGUI.label["transfer"], phoneSmallFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["transfer"], "left")
	dgsCenterElement(phoneGUI.label["transfer"], false, true)
	
	phoneGUI.label["transferamount"] = dgsCreateLabel(10, 230+offsetForComboFuckSake, 180, 10, transferAmountText, false, phoneGUI.scrollpane["bankscroll"])
	dgsSetProperty(phoneGUI.label["transferamount"], "textColor", tocolor(255, 255, 255))
	dgsSetFont(phoneGUI.label["transferamount"], phoneSmallFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["transferamount"], "left")
	dgsCenterElement(phoneGUI.label["transferamount"], false, true)
	
	phoneGUI.edit["transferamount"] = dgsCreateEdit(70, 225+offsetForComboFuckSake, 120, 20, "", false, phoneGUI.scrollpane["bankscroll"])
	dgsEditSetMaxLength(phoneGUI.edit["transferamount"], 16)
	
	phoneGUI.label["transferacc"] = dgsCreateLabel(10, 260+offsetForComboFuckSake, 180, 10, transferAccNumberText, false, phoneGUI.scrollpane["bankscroll"])
	dgsSetProperty(phoneGUI.label["transferacc"], "textColor", tocolor(255, 255, 255))
	dgsSetFont(phoneGUI.label["transferacc"], phoneSmallFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["transferacc"], "left")
	dgsCenterElement(phoneGUI.label["transferacc"], false, true)
	
	phoneGUI.edit["transferacc"] = dgsCreateEdit(70, 255+offsetForComboFuckSake, 120, 20, "", false, phoneGUI.scrollpane["bankscroll"])
	dgsEditSetMaxLength(phoneGUI.edit["transferacc"], 16)

	phoneGUI.label["trasferref"] = dgsCreateLabel(10, 290+offsetForComboFuckSake, 180, 10, transferReferenceText, false, phoneGUI.scrollpane["bankscroll"])
	dgsSetProperty(phoneGUI.label["trasferref"], "textColor", tocolor(255, 255, 255))
	dgsSetFont(phoneGUI.label["trasferref"], phoneSmallFont)
	dgsLabelSetHorizontalAlign(phoneGUI.label["trasferref"], "left")
	dgsCenterElement(phoneGUI.label["trasferref"], false, true)
	
	phoneGUI.edit["trasferref"] = dgsCreateEdit(70, 285+offsetForComboFuckSake, 120, 20, "", false, phoneGUI.scrollpane["bankscroll"])
	dgsEditSetMaxLength(phoneGUI.edit["trasferref"], 16)
	
	phoneGUI.label["bankconfirmtext"] = dgsCreateLabel(10, 320+offsetForComboFuckSake, 180, 10, bankTransferConfirmText, false, phoneGUI.scrollpane["bankscroll"])
	dgsSetProperty(phoneGUI.label["bankconfirmtext"], "textColor", tocolor(255, 255, 255))
	dgsLabelSetHorizontalAlign(phoneGUI.label["bankconfirmtext"], "center")
	dgsSetProperty(phoneGUI.label["bankconfirmtext"], "textSize", {0.5, 0.5})
	dgsSetProperty(phoneGUI.label["bankconfirmtext"], "wordBreak", true)
	dgsCenterElement(phoneGUI.label["bankconfirmtext"], false, true)
	
	phoneGUI.button["sendmoney"] = dgsCreateButton(125*scaleRatio, 370+offsetForComboFuckSake, 225*scaleRatio, 50*scaleRatio, transferMoneyText, false, phoneGUI.scrollpane["bankscroll"])
	dgsCenterElement(phoneGUI.button["sendmoney"], false, true)
	dgsSetProperty(phoneGUI.button["sendmoney"], "color", {tocolor(75, 75, 75),tocolor(236, 59, 61),tocolor(236, 59, 61, 200)})
	addEventHandler("onDgsMouseClickDown", phoneGUI.button["sendmoney"], function()
		local accNo = dgsGetText(phoneGUI.edit["transferacc"])
		local transferAmount = dgsGetText(phoneGUI.edit["transferacc"])
		local transferReason = dgsGetText(phoneGUI.edit["transferacc"])
		
		if accNo ~= "" and transferAmount ~= "" then
			
		end
	end, false)]]
end

function recievePhoneTransfer(grid,  id, amount, time, type, from, to, reason, details, fID)
	if grid and isElement(grid) then
		if tonumber(fID) and fID < 0 then
			gFactionID = -fID
		end

		local row = dgsGridListAddRow(grid)
		dgsGridListSetItemText(grid, row, 1, tostring(id), false, true)
		dgsGridListSetItemText(grid, row, 2, from, false, false)
		dgsGridListSetItemText(grid, row, 3, to, false, false)
		if amount < 0 then
			dgsGridListSetItemText(grid, row, 4, "-"..currencyText..""..exports.global:formatMoney(math.abs(amount)), false, true)
			dgsGridListSetItemColor(grid, row, 4, 255, 127, 127)
		else
			dgsGridListSetItemText(grid, row, 4, ""..currencyText..""..exports.global:formatMoney(amount), false, true)
			dgsGridListSetItemColor(grid, row, 4, 127, 255, 127)
		end
		dgsGridListSetItemText(grid, row, 5, time, false, false)
		dgsGridListSetItemText(grid, row, 6, " " .. getTransactionReason(type, reason, from), false, false)
		dgsGridListSetItemText(grid, row, 7, " " .. details, false, false)
	end
end

function recievePersonalPhoneTransfer(...)
	recievePhoneTransfer(phoneGUI.gridlist["personaltransactionslist"], ...)
end
addEvent("recievePersonalPhoneTransfer", true)
addEventHandler("recievePersonalPhoneTransfer", localPlayer, recievePersonalPhoneTransfer)

function recieveBusinessPhoneTransfer(...)
	local args = {...}
	
	fillBusinessScroll(args[9], args[10])
	
	recievePhoneTransfer(phoneGUI.gridlist["businesstransactionslist"], ...)
end
addEvent("recieveBusinessPhoneTransfer", true)
addEventHandler("recieveBusinessPhoneTransfer", localPlayer, recieveBusinessPhoneTransfer)
