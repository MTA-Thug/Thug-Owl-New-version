--CUSTOM SHOP / MAXIME

local mysql = exports.mysql

local warningDebtAmount, limitDebtAmount, wageRate = nil
settings = {}
function fetchSettings()
	settings.warningDebtAmount = tonumber(get( "warningDebtAmount" )) or 500
	settings.limitDebtAmount = tonumber(get( "limitDebtAmount" )) or 1000
	settings.wageRate = tonumber(get( "wageRate" )) or 5
end
addEventHandler("onResourceStart", resourceRoot, fetchSettings)

function requestSettings()
	triggerClientEvent(root, 'npc:receiveServerSettings', resourceRoot, settings)
end
addEvent('npc:requestSettings', true)
addEventHandler('npc:requestSettings', root, requestSettings)

addEvent("shop:saveContactInfo", true)
function saveContactInfo(shopElement, contactInfo)
	local npcID = getElementData(shopElement,"dbid")
	local sucessfullyUpdateToSQL = false
	if mysql:query_fetch_assoc("SELECT `npcID` FROM `shop_contacts_info` WHERE `npcID` = '"..tostring(npcID).."'") then
		if mysql:query_free("UPDATE `shop_contacts_info` SET `sOwner`='"..tostring(contactInfo[1]):gsub("'","''").."', `sPhone`='"..tostring(contactInfo[2]):gsub("'","''").."', `sEmail`='"..tostring(contactInfo[3]):gsub("'","''").."', `sForum`='"..tostring(contactInfo[4]):gsub("'","''").."' WHERE `npcID`='"..tostring(npcID).."'") then
			sucessfullyUpdateToSQL = true
		end
	else
		if mysql:query_free("INSERT INTO `shop_contacts_info` SET `sOwner`='"..tostring(contactInfo[1]):gsub("'","''").."', `sPhone`='"..tostring(contactInfo[2]):gsub("'","''").."', `sEmail`='"..tostring(contactInfo[3]):gsub("'","''").."', `sForum`='"..tostring(contactInfo[4]):gsub("'","''").."', `npcID`='"..tostring(npcID).."'") then
			sucessfullyUpdateToSQL = true
		end
	end
	if sucessfullyUpdateToSQL then
		setElementData(shopElement, "sContactInfo", contactInfo, true)
	end
	--outputDebugString(tostring(sucessfullyUpdateToSQL).. tostring(contactInfo[2]):gsub("'","''"))
	return sucessfullyUpdateToSQL
end
addEventHandler("shop:saveContactInfo", root, saveContactInfo)


addEvent("shop:addItemToCustomShop", true)
function addItemToCustomShop(element, slot, event, worldItem)
	local id, itemID, itemValue, item = nil

	if slot ~= -1 then
		itemdata = exports['item-system']:getItems( source )[ slot ]
		itemID = itemdata[1]
		itemValue = itemdata[2]
		itemMetadata = itemdata[5]
		item = {}
		item['id'] = itemID
		item['value'] = itemValue
		item['metadata'] = itemMetadata
	elseif worldItem then
		item = {}
		id = getElementData( worldItem, "id" )
		itemID = getElementData( worldItem, "itemID" )
		item['id'] = itemID
		itemValue = getElementData( worldItem, "itemValue" )
		item['value'] = itemValue
		itemMetadata = getElementData( worldItem, "metadata" )
		item['metadata'] = itemMetadata
	else
		triggerClientEvent( source, event or "finishItemMove", source )
		return false
	end

	local dbid = getElementDimension(element)

	if exports.global:hasItem(source, 4, dbid) or exports.global:hasItem(source, 5, dbid) then
		if element then
			local npcID = getElementData(element, "dbid") or false
			triggerClientEvent( source, "shop:addItemToShop", source, source, item, slot, worldItem, npcID, element )
			triggerClientEvent( source, event or "finishItemMove", source )
			return true
		end
		outputChatBox("Debes tener llave para poder reabastecerte.",source, 255,0,0)
		return false
	end

	triggerClientEvent( source, event or "finishItemMove", source )
	return false
end
addEventHandler("shop:addItemToCustomShop", root, addItemToCustomShop)

function updateItemToShop(source, item, price, desc, npcID, slot, worldItem, shopElement)
	setElementData(source, "shop:NoAccess", true, true )

	local pedName = getPedName(shopElement)

	local playerName = getPlayerName(source):gsub("_", " ")

	if tonumber(getElementData(shopElement, "sIncome")) < tonumber(getElementData(shopElement, "sPendingWage")) then
		storeKeeperSay(source, "¿Qué pasa con mi salario?", pedName)
		setElementData(source, "shop:NoAccess", false, true )
		triggerClientEvent(source, "hideGeneralshopUI", source)
		return false
	end

	local allowedWeapons = {
	[15] = true, -- Cane
	[14] = true, -- Flowers
	[2] = true, -- Golf Club
	[5] = true, -- Bat
	[10] = true, -- Dildo
	[11] = true, -- Dildo
	[12] = true, -- Vibrator
	[13] = true, -- Vibrator
	}

	-- ban all weapons except the above, ban all kinds of ammo.
	if item['id'] == 116 or ( item['id'] == 115 and not allowedWeapons[tonumber( split( item['value'], ":")[1] )] ) then
		storeKeeperSay(source, "¡! No se nos permite vender esto!", pedName)
		setElementData(source, "shop:NoAccess", false, true )
		triggerClientEvent(source, "hideGeneralshopUI", source)
		return false
	end

	if item['id'] == 3 or item['id'] == 4 or item['id'] == 5 then --Keys , to prevent alt->alt
		exports.global:sendLocalText(source, "* "..pedName.." se ríe de "..playerName..".", 255, 51, 102, 30, {}, true)
		storeKeeperSay(source, "Jaja, ¿de verdad crees que la gente compraría una llave de mierda?", pedName)
		setElementData(source, "shop:NoAccess", false, true )
		triggerClientEvent(source, "hideGeneralshopUI", source)
		return false
	end

	local itemName = exports["item-system"]:getItemName(item['id'], item['value'], item['metadata'])
	if tonumber(price) < 0 then
		exports.global:sendLocalText(source, "* "..pedName.." no está de acuerdo con "..playerName.." sobre el precio de un "..itemName..".", 255, 51, 102, 30, {}, true)
		storeKeeperSay(source, "No se vende simplemente una cosa a un precio negativo, sí?", pedName)
		setElementData(source, "shop:NoAccess", false, true )
		triggerClientEvent(source, "hideGeneralshopUI", source)
		return false
	end
	local meta = null
	if type(item['metadata']) == 'table' then
		meta = toJSON(item['metadata'])
		if type(meta) ~= 'string' then
			meta = null
		else
			meta = "'" .. exports.mysql:escape_string(meta) .. "'"
		end
	end


	local addToShop = mysql:query_free("INSERT INTO `shop_products` SET `pItemID`='"..tostring(item['id']).."', `pItemValue`='"..tostring(item['value']):gsub("'","''").."', `pMetadata`="..(meta or 'NULL')..", `npcID`='"..tostring(npcID).."', `pPrice`='"..tostring(price).."', `pDesc`='"..tostring(desc):gsub("'","''").."' ") or false
	if addToShop then
		if slot == -1 and worldItem and isElement(worldItem) then
			local id = getElementData( worldItem, "id" )
			mysql:query_free("DELETE FROM `worlditems` WHERE `id`='" .. id .. "'")
			destroyElement(worldItem)
		else
			exports['item-system']:takeItemFromSlot( source, slot )
		end
		exports.logs:dbLog(source, 39, source, getPlayerName( source ) .. "-> PED: " .. pedName .. " - #" .. tostring(item['id']) .. " - " .. itemName .. " - " ..  tostring(item['value']))
		triggerEvent('sendAme', source, "hands "..pedName.." a "..itemName..".")
		local playerGender = getElementData(source,"gender")
		if playerGender == 0 then
			storeKeeperSay(source, "Muy bien, lo tengo, señor.", pedName)
		else
			storeKeeperSay(source, "Muy bien, lo tengo, señora.", pedName)
		end
		setElementData(source, "shop:NoAccess", false, true )
		local currentCap = tonumber(getElementData(shopElement, "currentCap")) + 1
		setElementData(shopElement, "currentCap", currentCap, true)
		triggerClientEvent(source, "hideGeneralshopUI", source)
		return true
	end
end
addEvent("shop:updateItemToShop", true )
addEventHandler("shop:updateItemToShop", root, updateItemToShop)

function editItemToShop(source, price, desc, proID, itemName, shopElement)
	setElementData(source, "shop:NoAccess", true, true )

	local pedName = getPedName(shopElement)
	local playerName = getPlayerName(source):gsub("_", " ")

	if tonumber(getElementData(shopElement, "sIncome")) < tonumber(getElementData(shopElement, "sPendingWage")) then
		storeKeeperSay(source, "Qué pasa con mi salario??", pedName)
		setElementData(source, "shop:NoAccess", false, true )
		triggerClientEvent(source, "hideGeneralshopUI", source)
		return false
	end

	if tonumber(price) < 0 then
		exports.global:sendLocalText(source, "* "..pedName.." no está de acuerdo con "..playerName.." sobre el precio de un "..itemName..".", 255, 51, 102, 30, {}, true)
		storeKeeperSay(source, "No se vende simplemente una cosa a un precio negativo, sí?", pedName)
		setElementData(source, "shop:NoAccess", false, true )
		triggerClientEvent(source, "hideGeneralshopUI", source)
		return false
	end

	local check = mysql:query_fetch_assoc("SELECT `pID` FROM `shop_products` WHERE `pID`='"..tostring(proID).."'") or false
	local checkingItem = false
	if check then
		checkingItem = check["pID"]
	end
	if checkingItem then
		local addToShop = mysql:query_free("UPDATE `shop_products` SET `pPrice`='"..tostring(price).."', `pDesc`='"..tostring(desc):gsub("'","''").."' WHERE `pID`='"..checkingItem.."'") or false
		if addToShop then
			triggerEvent("sendAme", source, "discute con "..pedName.." acerca de "..itemName..".")
			storeKeeperSay(source, "Seguro.. seguro..", pedName)
			setElementData(source, "shop:NoAccess", false, true )
			triggerClientEvent(source, "hideGeneralshopUI", source)
		end
	else
		outputChatBox(" "..itemName.." ya no existe en la tienda.", source, 255,0, 0)
		setElementData(source, "shop:NoAccess", false, true )
		triggerClientEvent(source, "hideGeneralshopUI", source)
	end
end
addEvent("shop:EditItemToShop", true )
addEventHandler("shop:EditItemToShop", root, editItemToShop)

function takeOffProductFromShop(source, proID, itemI, itemV, itemName, shopElement, metadata)
	itemI = tonumber(itemI)
	itemV = tostring(itemV)
	setElementData(source, "shop:NoAccess", true, true )

	local pedName = getPedName(shopElement)
	local playerName = getPlayerName(source):gsub("_", " ")

	if tonumber(getElementData(shopElement, "sIncome")) < tonumber(getElementData(shopElement, "sPendingWage")) then
		storeKeeperSay(source, "¿Qué pasa con mi salario?", pedName)
		setElementData(source, "shop:NoAccess", false, true )
		triggerClientEvent(source, "hideGeneralshopUI", source)
		return false
	end

	if itemI == 115 or itemI == 116 then -- armas y munición
		if getElementData( source, "license.gun" ) ~= 1 then
			storeKeeperSay(source, "No, lo siento. No puedo darte esto a menos que me muestres la licencia...", pedName)
			setElementData(source, "shop:NoAccess", false, true )
			triggerClientEvent(source, "hideGeneralshopUI", source)
			return false
		end
	end

	local check = mysql:query_fetch_assoc("SELECT `pID` FROM `shop_products` WHERE `pID`='"..tostring(proID).."'") or false
	local checkingItem = false
	if check then
		checkingItem = check["pID"]
	end
	if checkingItem then
		local success, reason = exports["item-system"]:giveItem( source, itemI, itemV, false, false, metadata )
		if success then
			exports.global:sendLocalText(source, "* "..playerName.." toma un "..itemName.." de "..pedName..".", 255, 51, 102, 30, {}, true)
			local playerGender = getElementData(source,"gender")
			if playerGender == 0 then
				storeKeeperSay(source, "Aquí tienes, señor.", pedName)
			else
				storeKeeperSay(source, "Aquí tienes, señora.", pedName)
			end
		else
			outputChatBox(reason,source, 255, 0, 0)
			setElementData(source, "shop:NoAccess", false, true )
			triggerClientEvent(source, "hideGeneralshopUI", source)
			return false
		end
		exports.logs:dbLog(source, 39, source, getPlayerName( source ) .."<- PED: " .. pedName .. " - " .. itemName .. " - " ..  itemV)

		local addToShop = mysql:query_free("DELETE FROM `shop_products` WHERE `pID`='"..tostring(proID).."'") or false
		if addToShop then

			setElementData(shopElement, "currentCap", tonumber(getElementData(shopElement, "currentCap")) - 1, true)

			setElementData(source, "shop:NoAccess", false, true )
			triggerClientEvent(source, "hideGeneralshopUI", source)
		end
	else
		outputChatBox(" "..itemName.." ya no existe en la tienda.", source, 255,0, 0)
		setElementData(source, "shop:NoAccess", false, true )
		triggerClientEvent(source, "hideGeneralshopUI", source)
	end
end
addEvent("shop:takeOffProductFromShop", true )
addEventHandler("shop:takeOffProductFromShop", root, takeOffProductFromShop)

function customShopBuy(proID, itemI, itemV, itemPrice, itemName, payByBank, shopElement, metadata)
	setElementData(client, "shop:NoAccess", true, true )
	itemI = tonumber(itemI)
	itemV = tostring(itemV)
	local logString = false
	local ownerNoti = nil
	local r = getRealTime()
	local timeString = ("%02d/%02d/%04d %02d:%02d"):format(r.monthday, r.month + 1, r.year+1900, r.hour, r.minute)

	local pedName = getPedName(shopElement)
	local playerName = getPlayerName(client):gsub("_", " ")

	if itemI == 115 or itemI == 116 then -- armas y munición
		if getElementData( client, "license.gun" ) ~= 1 then
			storeKeeperSay(client, "No, lo siento. No puedo venderte esto a menos que me muestres la licencia...", pedName)
			setElementData(client, "shop:NoAccess", false, true )
			triggerClientEvent(client, "hideGeneralshopUI", client)
			return false
		end
	end

	local check = mysql:query_fetch_assoc("SELECT `pID`, `pPrice` FROM `shop_products` WHERE `pID`='"..tostring(proID).."'") or false
	local checkingItem, checkingPrice = false
	if check then
		checkingItem = check["pID"]
		checkingPrice = check["pPrice"]
	end
	if checkingItem and checkingPrice and (tonumber(checkingPrice) == tonumber(itemPrice) ) then
		--outputDebugString(itemI.."-"..itemV)
		local success, reason = exports["item-system"]:giveItem( client, itemI, itemV, false, false, metadata )
		if success then
			local playerGender = getElementData(client,"gender")
			if not payByBank then
				playBuySound(shopElement)
				if playerGender == 0 then
					triggerEvent('sendAme', client, "saca un par de billetes de "..currencyName.." de su billetera y se los entrega a "..pedName)
				else
					triggerEvent('sendAme', client, "saca un par de billetes de "..currencyName.." de su billetera y se los entrega a "..pedName)
				end

				if exports.global:takeMoney(client, itemPrice) then
					--
				else
					storeKeeperSay(client, "Lo siento, pero esto parece no ser suficiente...", pedName)
					exports.global:takeItem( client, itemI, itemV )
					setElementData(client, "shop:NoAccess", false, true )
					triggerClientEvent(client, "hideGeneralshopUI", client)
					return false
				end
				ownerNoti = "Un cliente compró un "..itemName.." por "..currencyCharacter..""..exports.global:formatMoney(itemPrice).."."
				logString = "- "..timeString.." : Un cliente compró un "..itemName.." por "..currencyCharacter..""..exports.global:formatMoney(itemPrice)..".\n"
			else
				playBuySound(shopElement)
				if playerGender == 0 then
					triggerEvent('sendAme', client, "saca una tarjeta de crédito de su billetera y se la entrega a "..pedName)
				else
					triggerEvent('sendAme', client, "saca una tarjeta de crédito de su billetera y se la entrega a "..pedName)
				end

				if exports.bank:takeBankMoney(client, itemPrice) then
					exports.bank:addBankTransactionLog(getElementData(client, "dbid"), nil, itemPrice, 0, "Compra", "Compró "..itemName.." por "..itemPrice..""..currencyCharacter.." a "..getElementData(shopElement, "name"), nil, nil)
				else
					storeKeeperSay(client, "Lo siento, pero esto parece no ser suficiente...", pedName)
					exports.global:takeItem( client, itemI, itemV )
					setElementData(client, "shop:NoAccess", false, true )
					triggerClientEvent(client, "hideGeneralshopUI", client)
					return false
				end
				ownerNoti = getPlayerName(client):gsub("_", " ").."(Tarjeta de Débito) compró un "..itemName.." por "..currencyCharacter..""..exports.global:formatMoney(itemPrice).."."

				logString = "- "..timeString.." : "..getPlayerName(client):gsub("_", " ").."(Tarjeta de Débito) compró un "..itemName.." por "..currencyCharacter..""..exports.global:formatMoney(itemPrice)..".\n"
			end

			local additionalText = ""
			if payByBank then
				additionalText = " y devuelve la tarjeta de débito"
			end

			triggerEvent("sendAme", shopElement, "le dio a "..playerName.." un "..itemName..additionalText..".")

			storeKeeperSay(client, "Aquí tienes. Y...", pedName)
			if playerGender == 0 then
				storeKeeperSay(client, "¡Gracias, señor! ¡Que tenga un buen día!", pedName)
			else
				storeKeeperSay(client, "¡Gracias, señora! ¡Que tenga un buen día!", pedName)
			end

		else
			outputChatBox(reason, client, 255, 0, 0)
			setElementData(client, "shop:NoAccess", false, true )
			triggerClientEvent(client, "hideGeneralshopUI", client)
			return false
		end

		local addToShop = mysql:query_free("DELETE FROM `shop_products` WHERE `pID`='"..tostring(proID).."'") or false
		if addToShop then

			--notifyAllShopOwners(shopElement, ownerNoti.." Ven a recoger el dinero cuando tengas tiempo ;)")
			--outputDebugString(ownerNoti)

			local previousSales = getElementData(shopElement, "sSales") or ""
			logString = string.sub(logString..previousSales,1,5000)
			setElementData(shopElement, "sSales", logString, true)
			mysql:query_free("UPDATE `shops` SET `sIncome` = `sIncome` + '" .. tostring(itemPrice) .. "', `sSales` = '"..logString:gsub("'","''").."' WHERE `id` = '"..tostring(getElementData(shopElement,"dbid")).."'")

			exports.anticheat:setEld(shopElement, "sIncome", tonumber(getElementData(shopElement, "sIncome")) + tonumber(itemPrice), 'all')
			setElementData(shopElement, "currentCap", tonumber(getElementData(shopElement, "currentCap")) - 1, true)

			setElementData(client, "shop:NoAccess", false, true )
			triggerClientEvent(client, "hideGeneralshopUI", client)
		end
	else
		outputChatBox(" "..itemName.." ya no existe en la tienda.", client, 255,0, 0)
		setElementData(client, "shop:NoAccess", false, true )
		triggerClientEvent(client, "hideGeneralshopUI", client)
	end
end
addEvent("shop:customShopBuy", true )
addEventHandler("shop:customShopBuy", root, customShopBuy)

function expandBiz(shopID, capacity)
	mysql:query_free("UPDATE `shops` SET `sCapacity`='"..tostring(capacity).."' WHERE `id`='"..tostring(shopID).."'")
end
addEvent("shop:expand", true )
addEventHandler("shop:expand", root, expandBiz)

function storeKeeperSay(thePlayer, content, pedName)
	local languageslot = getElementData(thePlayer, "languages.current") or 1
	local language = getElementData(thePlayer, "languages.lang" .. languageslot)
	local languagename = call(getResourceFromName("language-system"), "getLanguageName", language)
	pedName = string.gsub(pedName, "_" , " ")
	if languagename == "<Invalid/Bugged Language>" then
		outputDebugString("LANGUAGE " .. tostring(languageslot) .. " " .. tostring(language) )
	end
	exports.global:sendLocalText(thePlayer, "["..(languagename or 'Español').."] "..tostring(pedName).." dice: "..content, 255, 255, 255, 30, {}, true)
end
addEvent("shop:storeKeeperSay", true )
addEventHandler("shop:storeKeeperSay", root, storeKeeperSay)

function updateSaleLogs(thePlayer, shopID, content)
	--outputDebugString(shopID.."-"..content)
	content = string.sub(content, 1, 5000)
	local update = mysql:query_free("UPDATE `shops` SET `sSales`='"..tostring(content).."' WHERE `id`='"..tostring(shopID).."' ") or false
	if update and thePlayer then
		outputChatBox("Registros de ventas actualizados.", thePlayer, 0, 255,0)
	end
end
addEvent("shop:updateSaleLogs", true )
addEventHandler("shop:updateSaleLogs", root, updateSaleLogs)

function notifyAllShopOwners(shopElement, content)
	local maxDebt = exports.global:formatMoney(settings.limitDebtAmount)
	local warningDebt = exports.global:formatMoney(settings.warningDebtAmount)
	local contentList = {
		{	-- 1. Pedir dinero cuando la deuda supera los $1500
			"Hola jefe, me debes al menos "..currencyCharacter..""..warningDebt.." ahora, ¿quieres pagarme o no..?",
			"Bueno, no quiero ser un idiota, pero me debes al menos "..currencyCharacter..""..warningDebt.." ahora..",
			"Ven aquí y resuelve la maldita deuda.. Me debes al menos "..currencyCharacter..""..warningDebt.." ahora.",
			"Si no vienes y solucionas mi maldita deuda, me voy..",
			"¡Jefe! ¡Resuelve mi salario ahora!!!",
		},
		{ 	-- 2. Renunciar
			"Hola jefe, renuncio a mi trabajo, diviértete con tu tienda vacía..",
			"Adiós jefe, y siento tu tienda vacía.. LOL",
			"Renuncié a mi trabajo y aún me debes los malditos "..currencyCharacter..""..maxDebt.."..",
			"Hola hijo de puta, me debes los malditos "..currencyCharacter..""..maxDebt.." y no quieres pagar?? Di adiós a tus cosas entonces..",
			"Hola jefe, lamento tener que renunciar a mi trabajo, tu negocio simplemente no es rentable..",
		},
	}
	local contentTemp = nil
	if tonumber(content) then
		contentTemp = tonumber(content)
		content = contentList[content][math.random( 1, 5 )]
		if contentTemp == 0 then -- Desactivado temporalmente / MAXIME
			shopLeaveNoteOnLeave(shopElement, content)
		end
	end

	local pedName = getPedName(shopElement)
	setTimer(function()
		--exports.global:sendLocalText(shopElement, "*"..pedName.." saca un teléfono celular y comienza a enviar mensajes de texto.", 255, 51, 102, 30, {}, true)

		local possibleOwners = getElementsByType("player")
		--local number = {"545683", "234233", "887563", "686831", "222323", "777887", "999870", "434666", "109583", "667233"}
		local effectedPlayers = 0
		for _, owner in ipairs(possibleOwners) do
			local bizKey = getElementDimension(shopElement)
			local isBizOwner, bizName = isBizOwner(owner, bizKey)
			if isBizOwner then
				if exports.global:hasItem(owner, 2) then
					local languageslot = getElementData(owner, "languages.current") or 1
					local language = getElementData(owner, "languages.lang" .. languageslot)
					local languagename = call(getResourceFromName("language-system"), "getLanguageName", language)
					local ownerName = getPlayerName(owner):gsub("_", " ")

					exports.global:sendLocalText(owner, "*"..ownerName.." recibe un mensaje de texto.", 255, 51, 102, 30, {}, true)

					outputChatBox("["..languagename.."] SMS de "..pedName.." en "..bizName..": "..content, owner, 120, 255, 80)
					effectedPlayers = effectedPlayers + 1
				end
			end
		end
		if effectedPlayers == 0 then
			local r = getRealTime()
			local timeString = ("%02d/%02d/%04d %02d:%02d"):format(r.monthday, r.month + 1, r.year+1900, r.hour, r.minute)

			logString = "- "..timeString.." : "..content.." ("..pedName..")\n"
			local previousSales = getElementData(shopElement, "sSales") or ""
			logString = logString..previousSales
			logString = string.sub(logString, 1, 5000)
			setElementData(shopElement, "sSales", logString, true)
			mysql:query_free("UPDATE `shops` SET `sSales` = '"..logString:gsub("'","''").."' WHERE `id` = '"..tostring(getElementData(shopElement,"dbid")).."'")
		end
	end, 2000, 1)
end
addEvent("shop:notifyAllShopOwners", true )
addEventHandler("shop:notifyAllShopOwners", root, notifyAllShopOwners)

function isBizOwner(player, bizKey)
	local key = bizKey
	local possibleInteriors = getElementsByType("interior")
	local isOwner = false
	local interiorName = false
	for _, interior in ipairs(possibleInteriors) do
		if tonumber(key) == getElementData(interior, "dbid") then
			interiorName = getElementData(interior, "name") or ""
			local status = getElementData(interior, "status")
			interiorSupplies = status.supplies or 0
			if status.type ~= 2 then
				if status.owner == getElementData(player, "dbid") then
					isOwner = true
					break
				end
			end
		end
	end
	if not interiorName then
		return false, false
	end
	return isOwner, interiorName
end

function resetPendingWage(thePlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		local adminUsername = getElementData(thePlayer, "account:username")
		local hiddenAdmin = getElementData(thePlayer, "hiddenadmin")
		local adminTitle = exports.global:getPlayerAdminTitle(thePlayer)

		outputDebugString("AJUSTES DEL SISTEMA DE NEGOCIOS: wageRate="..settings.wageRate..", limitDebtAmount="..settings.limitDebtAmount..", warningDebtAmount="..settings.warningDebtAmount.."")
		outputChatBox("AJUSTES DEL SISTEMA DE NEGOCIOS: wageRate="..settings.wageRate..", limitDebtAmount="..settings.limitDebtAmount..", warningDebtAmount="..settings.warningDebtAmount.."", thePlayer)
		outputDebugString("------------INICIO DEL REINICIO DE SUELDOS DE TIENDAS------------")
		outputChatBox("------------INICIO DEL REINICIO DE SUELDOS DE TIENDAS------------", thePlayer)
		local count = 0
		local possibleShops = getElementsByType("ped")
		for _, shop in ipairs(possibleShops) do
			if getElementData(shop, "customshop") then
				local shopID = getElementData(shop, "dbid") or false
				if shopID then
					local sPendingWage = tonumber(getElementData(shop, "sPendingWage")) or 0
					local update = mysql:query_free("UPDATE `shops` SET `sPendingWage`='0' WHERE `id`='"..tostring(shopID).."' ") or false
					if update then
						outputDebugString("Shop ID#"..shopID.." Sueldo de personal reiniciado "..sPendingWage.." -> 0")
						outputChatBox("Shop ID#"..shopID.." Sueldo de personal reiniciado "..sPendingWage.." -> 0", thePlayer)
						if hiddenAdmin == 0 then
							notifyAllShopOwners(shop, "(("..adminTitle.." "..adminUsername.." ha reiniciado el sueldo de esta tienda a "..currencyCharacter.."0.))")
						else
							notifyAllShopOwners(shop, "((Un administrador oculto ha reiniciado el sueldo de esta tienda a "..currencyCharacter.."0.))")
						end
						count = count + 1
						exports.anticheat:setEld(shop, "sPendingWage", 0, 'all')
					else
						outputDebugString("Shop ID#"..shopID.." Falló al reiniciar el sueldo de personal.")
						outputChatBox("Shop ID#"..shopID.." Falló al reiniciar el sueldo de personal.", thePlayer)
					end
				end
			end
		end
		outputDebugString("------------REINICIO DE "..count.." SUELDOS DE TIENDAS------------")
		outputChatBox("------------REINICIO DE "..count.." SUELDOS DE TIENDAS------------", thePlayer)

		if hiddenAdmin == 0 then
			exports.global:sendMessageToAdmins("[SISTEMA DE NEGOCIOS]: "..adminTitle.." ".. getPlayerName(thePlayer):gsub("_", " ").. " ("..adminUsername..") ha reiniciado "..count.." sueldos de tiendas personalizadas a "..currencyCharacter.."0.")
		else
			exports.global:sendMessageToAdmins("[SISTEMA DE NEGOCIOS]: Un administrador oculto ha reiniciado "..count.." sueldos de tiendas personalizadas a "..currencyCharacter.."0.")
		end
	end
end
addCommandHandler("resetshopwage", resetPendingWage)

function shopLeaveNoteOnLeave(shopElement, content)
	local itemID = 72 -- nota
	local itemValue = content
	local x, y, z = getElementPosition(shopElement)
	local dimension = getElementDimension(shopElement)
	local interior = getElementInterior(shopElement)
	local rz2 = -1
	local creator = 14652 -- El encargado de la tienda
	local protected = 0
	local modelid = exports['item-system']:getItemModel(itemID, itemValue)
	local rx, ry, rz, zoffset = exports['item-system']:getItemRotInfo(itemID)
	local id = SmallestID()
	local insert = mysql:query_free("INSERT INTO `worlditems` SET `id` = '"..tostring(id).."', `itemid`='"..tostring(itemID).."',`itemvalue`='"..tostring(itemValue):gsub("'","''").."', `x`='"..tostring(x).."', `y`='"..tostring(y).."', `z`='"..tostring(z).."', `dimension`='"..tostring(dimension).."', `interior`='"..tostring(interior).."', `rz`='"..tostring(rz2).."', `creator`='"..tostring(creator).."' ") or false

	if insert then
		local obj = exports["item-world"]:createItem(id, itemID, itemValue, modelid, x, y, z + ( zoffset or 0 ), rx, ry, rz+rz2)
		exports.pool:allocateElement(obj)
		setElementDimension(obj, dimension)
		setElementInterior(obj, interior)
		setElementData(obj, "creator", creator, false)
	end
end


function showCustomShopStatus(thePlayer)
	outputDebugString("AJUSTES DEL SISTEMA DE NEGOCIOS: wageRate="..settings.wageRate..", limitDebtAmount="..settings.limitDebtAmount..", warningDebtAmount="..settings.warningDebtAmount.."")
	outputDebugString("------------INICIO------------")
	if thePlayer then
		outputChatBox("AJUSTES DEL SISTEMA DE NEGOCIOS: wageRate="..settings.wageRate..", limitDebtAmount="..settings.limitDebtAmount..", warningDebtAmount="..settings.warningDebtAmount.."", thePlayer)
		outputChatBox("------------INICIO------------", thePlayer)
	end
	local count = 0
	local possibleShops = getElementsByType("ped", resourceRoot)
	for _, shop in ipairs(possibleShops) do
		if getElementData(shop, "customshop") then
			local shopID = getElementData(shop, "dbid") or false
			if shopID then
				local sCapacity = tonumber(getElementData(shop, "sCapacity")) or 0
				local sPendingWage = tonumber(getElementData(shop, "sPendingWage")) or 0
				local sNewPendingWage = math.floor((sCapacity/wageRate)) + sPendingWage
				local sIncome = tonumber(getElementData(shop, "sIncome")) or 0
				local sProfit = sIncome-sNewPendingWage
				local currentCap = tonumber(getElementData(shop, "currentCap")) or 0

				outputDebugString("CShop ID#"..shopID..": Capacidad: "..currentCap.."/"..sCapacity..", Ingresos: "..currencyCharacter..""..sIncome..", Sueldo: "..currencyCharacter..""..sPendingWage.." (->"..currencyCharacter..""..sNewPendingWage.."), Beneficio: "..currencyCharacter..""..sProfit..".")
				if thePlayer then
					outputChatBox("CShop ID#"..shopID..": Capacidad: "..currentCap.."/"..sCapacity..", Ingresos: "..currencyCharacter..""..sIncome..", Sueldo: "..currencyCharacter..""..sPendingWage.." (->"..currencyCharacter..""..sNewPendingWage.."), Beneficio: "..currencyCharacter..""..sProfit..".", thePlayer)
				end
				count = count + 1
			end
		end
	end
	outputDebugString("------------MOSTRADOS "..count.." CSHOP------------")
	if thePlayer then
		outputChatBox("------------MOSTRADOS "..count.." CSHOP------------", thePlayer)
	end
end

function forceShowAllCustomShop(thePlayer)
	if (exports.integration:isPlayerTrialAdmin(thePlayer)) then
		showCustomShopStatus(thePlayer)
	end
end
addCommandHandler("showallcustomshops", forceShowAllCustomShop)

