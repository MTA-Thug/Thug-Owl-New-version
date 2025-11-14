--MAXIME
local dgs = {}
function showCreateFactionDropItem(npcID)
	closeCreateFactionDropItem()
	if wCustomShop and isElement(wCustomShop) then
		dgsSetEnabled(wCustomShop, false)
	end
	exports.global:playSoundSuccess()
	dgs.main = dgsCreateStaticImage(566,236,446,294,":resources/window_body.png",false)
	exports.global:centerWindow(dgs.main)
	dgs.lItem = dgsCreateLabel(43,39,117,24,"Weapon:",false,dgs.main)
	dgsLabelSetVerticalAlign(dgs.lItem,"center")
	dgsSetFont(dgs.lItem,"default-bold")

	dgs.cItem = dgsCreateComboBox(170,39,213,24,"None",false,dgs.main)
	local comboItemIndex = {}
	comboItemIndex[0] = {nil, nil, "None"}
	dgsComboBoxAddItem(dgs.cItem, "None")
	local weaponList = exports.weapon:getFactionNpcItems()
	for i = 1, #weaponList do
		local itemName = weaponList[i][3]
		local itemID = weaponList[i][1]
		local itemValue = weaponList[i][2]
		dgsComboBoxAddItem(dgs.cItem, itemName)
		comboItemIndex[i] = {itemID, itemValue, itemName}
	end
	addEventHandler("onDgsComboBoxSelect", dgs.cItem, updateGUIs)

	dgs.lCaliber = dgsCreateLabel(43,73,117,24,"Caliber:",false,dgs.main)
	dgsLabelSetVerticalAlign(dgs.lCaliber,"center")
	dgsSetFont(dgs.lCaliber,"default-bold")
	dgs.eCaliber = dgsCreateEdit(170,73,213,24,"",false,dgs.main)
	dgsEditSetMaxLength(dgs.eCaliber, 50)

	dgs.lItemDesc = dgsCreateLabel(43,107,117,24,"Custom Name:",false,dgs.main)
	dgsLabelSetVerticalAlign(dgs.lItemDesc,"center")
	dgsSetFont(dgs.lItemDesc,"default-bold")
	dgs.eItemDesc = dgsCreateEdit(170,107,213,24,"",false,dgs.main)
	dgsEditSetMaxLength(dgs.eItemDesc, 50)

	local xOffset1 = 70
	dgs.lPrice = dgsCreateLabel(43,141,117,24,"Price:",false,dgs.main)
	dgsLabelSetVerticalAlign(dgs.lPrice,"center")
	dgsSetFont(dgs.lPrice,"default-bold")
	dgs.ePrice = dgsCreateEdit(170-xOffset1,141,80,24,"1",false,dgs.main)
	dgsEditSetMaxLength(dgs.ePrice, 50)

	local xOffset2 = 203
	dgs.lQuan = dgsCreateLabel(43+xOffset2,141,117,24,"Quantity:",false,dgs.main)
	dgsLabelSetVerticalAlign(dgs.lQuan,"center")
	dgsSetFont(dgs.lQuan,"default-bold")
	dgs.eQuan = dgsCreateEdit(170-xOffset1+xOffset2,141,80,24,"1",false,dgs.main)
	dgsEditSetMaxLength(dgs.eQuan, 50)

	dgs.lRetock = dgsCreateLabel(43,175,117,24,"Auto-restock:",false,dgs.main)
	dgsLabelSetVerticalAlign(dgs.lRetock,"center")
	dgsSetFont(dgs.lRetock,"default-bold")
	dgs.eRetock = dgsCreateEdit(170,175,213,24,"0",false,dgs.main)
	dgsEditSetMaxLength(dgs.eRetock, 50)

	dgs.lExplain = dgsCreateLabel(170,202,233,27,"Days after the item restocks with full pre-set quantity.\nInput 0 to disable auto-restock.",false,dgs.main)
	dgsLabelSetHorizontalAlign(dgs.lExplain,"left",true)
	dgsSetFont(dgs.lExplain,"default-small")

	dgs.bCancel = dgsCreateButton(33,239,187,37,"Cancel",false,dgs.main)
	dgsSetFont(dgs.bCancel,"default-bold")
	addEventHandler( "onDgsMouseClickDown", dgs.bCancel,function()
		closeCreateFactionDropItem()
	end, false )

	dgs.bCreate = dgsCreateButton(220,239,191,37,"Create",false,dgs.main)
	dgsSetFont(dgs.bCreate,"default-bold")
	addEventHandler( "onDgsMouseClickDown", dgs.bCreate,function()
		if dgs.main and isElement(dgs.main) then
			dgsSetEnabled(dgs.main, false)
			dgsSetText(dgs.bCreate, "Sending request to server..")
		end
		local selectedItem = dgsComboBoxGetSelectedItem(dgs.cItem)
		local itemID = weaponList[selectedItem][1]
		local itemValue = weaponList[selectedItem][2]
		local itemCaliber = dgsGetText(dgs.eCaliber)
		local itemDesc = dgsGetText(dgs.eItemDesc)
		local itemQuan = dgsGetText(dgs.eQuan)
		local itemRestock = dgsGetText(dgs.eRetock)
		local itemPrice = dgsGetText(dgs.ePrice)
		triggerServerEvent("shop:factionDropCreateItem", localPlayer, npcID, itemID, itemValue, itemPrice, itemQuan, itemCaliber, itemDesc, itemRestock, selectedItem)
	end, false )

	dgsSetInputEnabled(true)
	showCursor(true)
	updateGUIs()
end

function closeCreateFactionDropItem()
	if dgs.main and isElement(dgs.main) then
		destroyElement(dgs.main)
		dgs = {}
		if wCustomShop and isElement(wCustomShop) then
			dgsSetEnabled(wCustomShop, true)
		end
	end
	dgsSetInputEnabled(false)
	showCursor(false)
end

function updateGUIs()
	if not dgs.main or not isElement(dgs.main) or not dgs.cItem or not isElement(dgs.cItem) then
		return false
	end

	local disableAll = function ()
		dgsSetEnabled(dgs.eCaliber, false)
		dgsSetEnabled(dgs.eItemDesc, false)
		dgsSetEnabled(dgs.eQuan, false)
		dgsSetEnabled(dgs.eRetock, false)
		dgsSetEnabled(dgs.ePrice, false)
		dgsSetEnabled(dgs.bCreate, false)
	end

	local index = dgsComboBoxGetSelectedItem(dgs.cItem)
	if not index or index < 1 then
		disableAll()
		return false
	end

	local weaponList = exports.weapon:getFactionNpcItems()

	local itemID = weaponList[index][1]
	if not itemID then
		disableAll()
	else
		dgsSetEnabled(dgs.eItemDesc, true)
		dgsSetEnabled(dgs.eQuan, true)
		dgsSetEnabled(dgs.eRetock, true)
		dgsSetEnabled(dgs.bCreate, true)
		dgsSetText(dgs.eCaliber, "")
		dgsSetText(dgs.eItemDesc, "")
		dgsSetEnabled(dgs.ePrice, true)
		if itemID == 115 then --gun
			dgsSetText(dgs.lItemDesc, "Custom Name:")
			--dgsSetEnabled(dgs.eCaliber, true)
			dgsSetText(dgs.eItemDesc, "")
		elseif itemID == 116 then --ammo
			dgsSetText(dgs.lItemDesc, "Bullets/Mag:")
			--dgsSetEnabled(dgs.eCaliber, false)
			local pack = exports.weapon:getAmmo(weaponList[index][2])
			dgsSetText(dgs.eItemDesc, pack and pack.rounds or "1")
		end
	end
end

function factionDropResponseFromServer(state, msg)
	if dgs.main and isElement(dgs.main) then
		dgsSetEnabled(dgs.main, true)
		dgsSetText(dgs.bCreate, "Create")
	end

	if state then
		exports.global:playSoundCreate()
		closeCreateFactionDropItem()
	else
		exports.global:playSoundError()
		dgsSetText(dgs.lExplain, msg)
		dgsLabelSetColor(dgs.lExplain, 255,0,0)
	end

end
addEvent("shop:factionDropResponseFromServer", true )
addEventHandler("shop:factionDropResponseFromServer", root, factionDropResponseFromServer)

function factionDropWeaponBuy(products, proID, shopElement)
	closeFactionDropWeaponBuy()
	showCursor(true)
	dgsSetInputEnabled(true)
	local screenwidth, screenheight = dgsGetScreenSize()
	local Width = 438
	local Height = 199
	local X = (screenwidth - Width)/2
	local Y = (screenheight - Height)/2

	local item = {}
	local quantity = 0
	if products and proID then
		for key, value in ipairs(products) do
			if value["pID"] == proID then
				item = value
				quantity = tonumber(value["pQuantity"])
				--[[item[1] = value[2]
				item[2] = value[3]
				item[3] = value[4]
				item[4] = value[5]
				item[5] = value[1]
				]]
				break
			end
		end
	end

	wfactionDropWeaponBuy = dgsCreateWindow( X, Y, Width, Height,"Product Purchase",false)
	dgsWindowSetCloseButtonEnabled(wfactionDropWeaponBuy,false)
	exports.global:playSoundSuccess()
	local itemURL = exports['item-system']:getImage(tonumber(item["pItemID"]), item["pItemValue"])
	local itemName = exports["item-system"]:getItemName( tonumber(item["pItemID"]), tostring(item["pItemValue"]) ) or ""
	local itemValue = exports["item-system"]:getItemValue( tonumber(item["pItemID"]), tostring(item["pItemValue"]) ) or ""
	local itemPrice = (tonumber(item["pPrice"]) or 0)
	local itemDesc = ""
	local iProductImage = dgsCreateStaticImage(9,27,128,128,itemURL,false,wfactionDropWeaponBuy)
	local lProductName = dgsCreateLabel(147,27,280,18,"Product Name: "..itemName or ""..".",false,wfactionDropWeaponBuy)
	local lAmount = dgsCreateLabel(147,45,280,18,"Details: "..itemValue or ""..".",false,wfactionDropWeaponBuy)
	local lPrice = dgsCreateLabel(147,63,42,18,"Price: "..exports["global"]:getCurrencyCharacter().."",false,wfactionDropWeaponBuy)
	local ePrice = dgsCreateLabel(189,62,238,20,exports.global:formatMoney(itemPrice),false,wfactionDropWeaponBuy)
	local lDesc = dgsCreateLabel(147,81,250,18,"In-Character Reason to purchase this item: ",false,wfactionDropWeaponBuy)
	local mDesc = dgsCreateMemo(147,99,280,56,itemDesc or "",false,wfactionDropWeaponBuy)

	local bankmoney = getElementData(localPlayer, "bankmoney") or 0
	local money = getElementData(localPlayer, "money") or 0

	--outputDebugString(bankmoney.."..".. money)

	bRemove = dgsCreateButton(9,161,142,27,"Take Down",false,wfactionDropWeaponBuy)

	if canPlayerAdminShop(localPlayer) then
		addEventHandler( "onDgsMouseClickDown", bRemove, function ()
			triggerServerEvent( "shop:factionDropTakeDown", localPlayer, tonumber(proID), shopElement)
			dgsSetText(bRemove, "Taking item down..")
			togFactionDropWeaponBuy(false)
		end, false )
	else
		dgsSetEnabled(bRemove, false)
	end

	local bPayByCash = dgsCreateButton(151,161,142,27,"Pay By Cash",false,wfactionDropWeaponBuy)
	if money >= itemPrice and quantity > 0 then
		addEventHandler( "onDgsMouseClickDown", bPayByCash, function ()
			triggerServerEvent( "shop:factionDropWeaponBuy", localPlayer, tonumber(proID), shopElement, dgsGetText(mDesc))
			dgsSetText(bPayByCash, "Buying..")
			togFactionDropWeaponBuy(false)
		end, false )
	else
		dgsSetEnabled(bPayByCash, false)
	end
	dgsSetEnabled(bPayByCash, false)
	addEventHandler("onDgsTextChange", mDesc, function(element)
		if money >= itemPrice then
			local text = dgsGetText(element)
			if string.len(text) < 10 or string.len(text) > 200 then
				dgsSetEnabled(bPayByCash, false)
			else
				dgsSetEnabled(bPayByCash, true)
			end
		end
	end)


	local bCancel = dgsCreateButton(291,161,136,27,"Cancel",false,wfactionDropWeaponBuy)
	addEventHandler( "onDgsMouseClickDown", bCancel, function ()
		closeFactionDropWeaponBuy()
	end, false )
end
addEvent("shop:factionDropWeaponBuy", true )
addEventHandler("shop:factionDropWeaponBuy", root, factionDropWeaponBuy)

function closeFactionDropWeaponBuy()
	if wfactionDropWeaponBuy then
		destroyElement(wfactionDropWeaponBuy)
		wfactionDropWeaponBuy = nil
		showCursor(false)
		dgsSetInputEnabled(false)
		togMainShop(true)
	end
end

function togFactionDropWeaponBuy(state)
	if wfactionDropWeaponBuy and isElement(wfactionDropWeaponBuy) then
		dgsSetEnabled(wfactionDropWeaponBuy, state)
	end
end

function factionDropResponseFromServer2(state, msg)
	togFactionDropWeaponBuy(true)
	closeFactionDropWeaponBuy()
	local r, g, b = 255, 0, 0
	if state then
		r = 0
		g = 255
		exports.global:playSoundCreate()
	else
		exports.global:playSoundError()
	end
	outputChatBox(msg, r, g, b)
end
addEvent("shop:factionDropResponseFromServer:2", true )
addEventHandler("shop:factionDropResponseFromServer:2", root, factionDropResponseFromServer2)
