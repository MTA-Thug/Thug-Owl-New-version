
-- Nando [10/12/22]
-- Simple api fetching script
-- Requires 
    -- <min_mta_version server="1.5.9-9.21244.0"></min_mta_version>
local PRINT_PREFIX = "[data fetcher] "

local FETCH_FREQUENCY = 21600000 -- 6 hours in ms

local DATA_TO_FETCH = {
	["gold_price"] = {
		url = "https://www.goldapi.io/api/XAU/USD/20240817",
		request = {
			options = {
				queueName = "GOLD_API_QUEUE",
				connectionAttempts = 3,
				connectTimeout = 5000,
				method = "GET",
				headers = { ["x-access-token"] = "goldapi-v4ze3slzxqn6ln-io" },
			}
		},
		store = {
			["timestamp"] = "number",
			["metal"] = "string",
			["currency"] = "string",
			["ask"] = "number",
			["bid"] = "number",
			["price"] = "number",
			["price_gram_24k"] = "number",
			["ch"] = "number",
			["chp"] = "number",
		},
	}
}

-- stored in this variable
local dataFetched = {}

function getDataFromName(name)
	local value = dataFetched[name]
	if not value then
		if not DATA_TO_FETCH[name] then
			return false, "Invalid data name"
		end
		return false, "Data is not available yet"
	end
	return value
end

function fetchAllData()
	outputDebugString(PRINT_PREFIX.. "Fetching data now", 3)

	for dataName, info in pairs(DATA_TO_FETCH) do
		local url = info.url
		local request = info.request
		if (url and request) then
			local options = request.options
			if options then
				fetchRemote(url, options, receiveFetchedData, {dataName})
			else
				fetchRemote(url, receiveFetchedData, {dataName})
			end
		end
	end
end
addEvent("fetchGoldPricesNow", true)
addEventHandler("fetchGoldPricesNow", root, fetchAllData)
function processDataValue(key, value, dataType)
	if dataType == "number" then
		return tonumber(value) or false
	elseif dataType == "string" then
		return tostring(value)
	elseif dataType == "table" then
		return fromJSON(value) or false
	else
		outputDebugString(PRINT_PREFIX.. "Error en processDataValue: tipo de dato desconocido '"..dataType.."'", 2)
		return false
	end
end

function receiveFetchedData(data, info, dataName)
	if not (info.success == true) then
		return outputDebugString(PRINT_PREFIX.. "Error al obtener datos para '"..dataName.."' (resultado no exitoso)", 1)
	end
	local info = DATA_TO_FETCH[dataName]
	local store = info.store
	if not store then
		return outputDebugString(PRINT_PREFIX.. "Faltan datos de almacenamiento para '"..dataName.."'", 1)
	end
	data = fromJSON(data)
	if (not data) then
		return outputDebugString(PRINT_PREFIX.. "Error al convertir los datos devueltos a JSON para '"..dataName.."'", 1)
	end
	local storeValues = {}
	for k, v in pairs(data) do
		local dataType = store[k]
		if dataType then
			local value = processDataValue(k, v, dataType)
			if (not value) then
				outputDebugString(PRINT_PREFIX.. "Tipo de dato incorrecto recibido en JSON para '"..dataName.."': '"..k.."' no era un "..dataType, 2)
			else
				storeValues[k] = value
			end
		end
	end
	dataFetched[dataName] = storeValues
	return outputDebugString(PRINT_PREFIX.. "Datos almacenados exitosamente para '"..dataName.."'", 3)
end

addEventHandler("onResourceStart", resourceRoot, function()
	fetchAllData()
end)

function openGoldExchangeStoreServer()
	if client then
		local goldData = getDataFromName("gold_price")
		if goldData and goldData.price_gram_24k then			
			triggerClientEvent(client, "openGoldExchangeStore", client, goldData.price_gram_24k)
		else
			-- Aquí puedes agregar un mensaje de error si es necesario
		end
	end
end
addEvent("openGoldExchangeStoreServer", true)
addEventHandler("openGoldExchangeStoreServer", root, openGoldExchangeStoreServer)

function buyGoldFromExchangeNPC(thePlayer, data)
	if thePlayer and data then
		local weight = data[1]
		local price = data[2]
		local tax = data[3]
		local totalPrice = price + tax
		
		mQuery1 = mysql:query_free("UPDATE settings SET value = value + 1 WHERE name='goldBarsSold'")
		if mQuery1 then
			if exports["bank"]:hasBankMoney(thePlayer, totalPrice) then
				local result = mysql:query_fetch_assoc("SELECT * FROM settings WHERE name='goldBarsSold' LIMIT 1")
				local goldBarNumber = tonumber(result["value"])
				local goldBarSerial = ("%08d"):format(goldBarNumber)
				local metadata = {gold_serial=goldBarSerial, buyer_name=getPlayerName(thePlayer)}
				
				if exports["item-system"]:giveItem(thePlayer, 330, weight, false, false, metadata) then
					takeBankMoney(thePlayer, totalPrice)
					
					exports.hud:sendBottomNotification(thePlayer, "Intercambio de Oro", "¡Has comprado "..data[1].."g de Oro por $"..exports["global"]:formatMoney(totalPrice).."! El Número de Serie es "..goldBarSerial.."")
					
					exports.logs:dbLog(thePlayer, 39, thePlayer, "BUYGOLD "..goldBarSerial.." "..weight.."g $"..totalPrice.."")
					
					outputDebugString("[GOLD-EX] "..getPlayerName(thePlayer):gsub("_", " ").." Compró "..weight.."g de oro Serial "..goldBarSerial.." por $"..exports["global"]:formatMoney(totalPrice).."")
					
					addBankTransactionLog(getElementData(thePlayer,"dbid"), -12, totalPrice, 4, "Compra de Oro - "..goldBarSerial.."")
					
					exports["item-system"]:giveItem(thePlayer, 331, tostring(goldBarSerial))
					
					setPedAnimation(thePlayer, "DEALER", "shop_pay", 4000, false, false, true, false, 500, false)
			
					triggerEvent('sendAme', thePlayer, "realiza un intercambio con el comerciante de oro.")
				else
					exports.hud:sendBottomNotification(thePlayer, "Intercambio de Oro", "¡No tienes espacio para "..data[1].."g de Oro!")
					return
				end
			else
				exports.hud:sendBottomNotification(thePlayer, "Intercambio de Oro", "No tienes suficiente dinero en el banco para realizar esta compra.")
			end
		else
			exports.hud:sendBottomNotification(thePlayer, "Intercambio de Oro", "El mostrador de ventas de oro está fuera de servicio actualmente.")
		end
	end
end
addEvent("buyGoldFromExchangeNPC", true)
addEventHandler("buyGoldFromExchangeNPC", root, buyGoldFromExchangeNPC)

function sellGoldToExchangeNPC(thePlayer, data)
	if thePlayer and data then
		local weight = data[1]
		local price = data[2]
		local tax = data[3]
		local metadata = data[4]
		local totalPrice = price - tax
		
		if not exports["item-system"]:hasItem(thePlayer, 331, metadata.gold_serial) then
			exports.hud:sendBottomNotification(thePlayer, "Intercambio de Oro", "No tienes un recibo para esta pieza de Oro.")
			return
		end
		
		if not exports["item-system"]:hasItem(thePlayer, 330, tonumber(weight), metadata) then
			exports.hud:sendBottomNotification(thePlayer, "Intercambio de Oro", "No tienes este artículo de oro.")
			return
		end
		
		if exports["item-system"]:takeItem(thePlayer, 331, metadata.gold_serial) and exports["item-system"]:takeItem(thePlayer, 330, tonumber(weight), metadata) then
			mQuery1 = mysql:query_free("UPDATE settings SET value = value + 1 WHERE name='goldBarsBought'")
					
			giveBankMoney(thePlayer, totalPrice)
			addBankTransactionLog(-12, getElementData(thePlayer,"dbid"), totalPrice, 5, "Venta de Oro - "..metadata.gold_serial or "Serial Faltante".."")
			
			outputDebugString("[GOLD-EX] "..getPlayerName(thePlayer):gsub("_", " ").." Vendió "..weight.."g de oro Serial "..metadata.gold_serial or "Serial Faltante".." por $"..exports["global"]:formatMoney(totalPrice).."")
			
			exports.logs:dbLog(thePlayer, 39, thePlayer, "SELLGOLD "..weight.."g $"..totalPrice.."")
			
			exports.hud:sendBottomNotification(thePlayer, "Intercambio de Oro", "¡Has vendido "..weight.."g de Oro por $"..exports["global"]:formatMoney(totalPrice).."!")
			
			setPedAnimation(thePlayer, "DEALER", "shop_pay", 4000, false, false, true, false, 500, false)
			
			triggerEvent('sendAme', thePlayer, "realiza un intercambio con el comerciante de oro.")
		else
			exports.hud:sendBottomNotification(thePlayer, "Intercambio de Oro", "No tienes este artículo de oro.")
		end
	end
end
addEvent("sellGoldToExchangeNPC", true)
addEventHandler("sellGoldToExchangeNPC", root, sellGoldToExchangeNPC)
