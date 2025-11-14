local pedname = "Sargento E. Stone"

addCommandHandler("multar", function(thePlayer, command, vin)
    if getElementData(thePlayer, "loggedin") == 1 then
        local inFaction = exports.factions:isPlayerInFaction(thePlayer, 1)
        if inFaction then -- Facción LEO
            local charid = getElementData(thePlayer, "dbid") or 0
            local result = exports.mysql:query_fetch_assoc("SELECT last_mdc_acc FROM characters WHERE `id` = '"..exports.mysql:escape_string(charid).."'")
            if result and result.last_mdc_acc and tonumber(result.last_mdc_acc) ~= -1 then
                print(result.last_mdc_acc)
                officer = tonumber(result.last_mdc_acc)
            else
                exports.hud:sendBottomNotification(thePlayer, "Multa Policial", "Nunca has iniciado sesión en una cuenta MDC, por favor hazlo antes de usar /multar.")
                return
            end
    
            local found = false
            if vin then
                found = exports.pool:getElement("vehicle", vin)
            end
            
            triggerClientEvent(thePlayer, "showTicketGUI", thePlayer, found)
        end
    end
end)

addEvent("fetchTickets", true)
addEventHandler("fetchTickets", root, function()
    local tickets = {}
    local query = dbQuery(exports.mysql:getConn('mta_owl'), "SELECT * FROM `mdc_crimes` WHERE `character` = ? ORDER BY `id` DESC", getElementData(source, "dbid"))
    local result = dbPoll(query, -1)
    if result then
        for rid, row in pairs(result) do
            if string.find(row['crime'], "Ticket") and string.find(row['punishment'], "(UNPAID)") then
                table.insert(tickets, {
                    row['id'],
                    row['crime']:gsub("Ticket: ", ""),
                    row['punishment']:gsub("Fine: ", ""),
                    row['timestamp']
                })
            end
        end
        if #tickets > 0 then
            local quotes = {
                "No soy muy hábil con las computadoras, por favor ten paciencia.",
                "Mi nombre es Emma, ¿cómo puedo ayudarte " .. (getElementData(source, "gender") == 1 and "señora" or "señor") .. "?",
                "Tienes " .. #tickets .. " multa" .. (#tickets > 1 and "s" or "") .. " pendiente" .. (#tickets > 1 and "s" or "") .. ", ¿te gustaría pagar " .. (#tickets == 1 and "ella" or "ellas") .. "?"
            }
            outputChatBox(" [Inglés] " .. pedname .. " dice: " .. quotes[math.random(1, 3)], source, 255, 255, 255)
            triggerClientEvent(source, "showPayGUI", source, tickets)
        else
            outputChatBox(" [Inglés] " .. pedname .. " dice: Lo siento. No tienes multas pendientes en el registro.", source, 255, 255, 255)
        end
    end
end)

local currencyCharacter = exports["global"]:getCurrencyCharacter()
addEvent("givePlayerTicket", true)
addEventHandler("givePlayerTicket", root, function(player, fine, offences, date)
    local charid = getElementData(source, "dbid") or 0

    local result = exports.mysql:query_fetch_assoc("SELECT last_mdc_acc FROM characters WHERE `id` = '"..exports.mysql:escape_string(charid).."'")
    if result and result.last_mdc_acc and tonumber(result.last_mdc_acc) ~= -1 then
        officer = result.last_mdc_acc
    else
        exports.hud:sendBottomNotification(source, "Multa Policial", "Nunca has iniciado sesión en una cuenta MDC, por favor hazlo antes de usar /multar.")
        return
    end
    
    exports['item-system']:giveItem(player, 267, date)

    local timestamp = getRealTime().timestamp
    dbExec(exports.mysql:getConn('mta_owl'), "INSERT INTO `mdc_crimes` ( `crime`, `punishment`, `character`, `officer`, `timestamp` ) VALUES ( ?, ?, ?, ?, ? )", "Ticket: " .. offences, "Fine: "..currencyCharacter.."" .. fine .. " (UNPAID)", getElementData(player, "dbid"), officer, timestamp)

    triggerEvent("sendAme", source, "arrastra una multa de su libro de multas y se la entrega a " .. getPlayerName(player):gsub("_", " ") .. ".")
    outputChatBox("Has emitido una multa de "..currencyCharacter.."" .. exports.global:formatMoney(fine) .. " a " .. getPlayerName(player):gsub("_", " ") .. ".", source, 0, 255, 0)
end)

addEvent("giveVehicleTicket", true)
addEventHandler("giveVehicleTicket", root, function(vehicle, info, fine, offences, date)
    local charid = getElementData(source, "dbid") or 0
    
    -- intentar encontrar cuenta MDC, de lo contrario usar John Fox
    local result = exports.mysql:query_fetch_assoc("SELECT last_mdc_acc FROM characters WHERE `id` = '"..exports.mysql:escape_string(charid).."'")
    if result and result.last_mdc_acc and tonumber(result.last_mdc_acc) ~= -1 then
        officer = result.last_mdc_acc
    else
        exports.hud:sendBottomNotification(source, "Multa Policial", "Nunca has iniciado sesión en una cuenta MDC, por favor hazlo antes de usar /multar.")
        return
    end
    
    local owner = tonumber(getElementData(vehicle, "owner"))
    exports['item-system']:giveItem(vehicle, 267, date)

    local timestamp = getRealTime().timestamp
    dbExec(exports.mysql:getConn('mta_owl'), "INSERT INTO `mdc_crimes` ( `crime`, `punishment`, `character`, `officer`, `timestamp` ) VALUES ( ?, ?, ?, ?, ? )", "Ticket: " .. offences, "Fine: "..currencyCharacter.."" .. fine .. " (UNPAID)", owner, officer, timestamp)

    triggerEvent("sendAme", source, "arrastra una multa de su libro de multas y la coloca en el parabrisas del " .. getElementData(vehicle, "year") .. " " .. getElementData(vehicle, "brand") .. " " .. getElementData(vehicle, "maximemodel") .. ".")
    outputChatBox("Has emitido una multa de "..currencyCharacter.."" .. exports.global:formatMoney(fine) .. " al " .. getElementData(vehicle, "year") .. " " .. getElementData(vehicle, "brand") .. " " .. getElementData(vehicle, "maximemodel") .. " con placa " .. info .. ".", source, 0, 255, 0)
end)

addEvent("chargePlayer", true)
addEventHandler("chargePlayer", root, function(amount, method, crime_id, date)
    dbExec(exports.mysql:getConn('mta_owl'), "UPDATE `mdc_crimes` SET `punishment`=? WHERE `id`=?", "Fine: "..currencyCharacter.."" .. amount, crime_id)
    if method == 1 then
        exports.global:takeMoney(source, amount)
    else
        exports.bank:takeBankMoney(source, amount)
        outputChatBox(""..currencyCharacter.."" .. exports.global:formatMoney(amount) .. " ha sido retirado de tu cuenta bancaria.", source, 0, 255, 0)
    end

    -- Distribuir dinero entre el PD y el Gobierno
    local tax = exports.global:getTaxAmount()
    exports.global:giveMoney(exports.factions:getFactionFromID(1), math.ceil((1-tax)*amount))
    exports.global:giveMoney(exports.factions:getFactionFromID(3), math.ceil(tax*amount))

    -- eliminar ticket(s) coincidentes
    for i, v in ipairs(exports['item-system']:getItems(source)) do
        if v[1] == 217 and v[2] == date then
            exports['item-system']:takeItemFromSlot(source, i)
        end
    end
end)

addEventHandler("onVehicleEnter", root, function(thePlayer)
    if exports['item-system']:hasItem(source, 267) then
        outputChatBox("★ Una multa blanca es visible en el parabrisas del vehículo.", thePlayer, 255, 51, 102)
    end
end)
