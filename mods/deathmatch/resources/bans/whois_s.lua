--Maxime / 2015.02.27
local mysql = exports.mysql
local opc = outputChatBox
local function outputChatBox(msg, t, r, g, b)
	if not r then
		r, g, b = 255, 194, 14
	end
	return opc(msg, t or root, r, g, b)
end

local currencyCharacter = exports["global"]:getCurrencyCharacter()
local function printWhoisCharacters(target, data)
	for i, char in ipairs(data) do
		local isOnline = exports.global:findPlayerByPartialNick(target, char.charactername, true)
		outputChatBox("#"..i..": "..(char.charactername and string.gsub(char.charactername, "_", " ") or "N/A").." - "..(isOnline and "En línea" or ("Última vez visto: "..char.lastloginago.." día(s) atrás")).." - horas jugadas: ".. char.hoursplayed..", dinero: "..currencyCharacter..""..exports.global:formatMoney(char.money)..", banco: "..currencyCharacter..""..exports.global:formatMoney(char.bankmoney)..(char.active=="0" and " (Desactivado)" or ""), target)
	end
end

local function queryWhoisCharacter(clue, type)
	local sql = "SELECT id, charactername, account, money, bankmoney, gender, age, hoursplayed,"
	.."DATEDIFF(NOW(), `lastlogin`) AS `lastloginago`, active FROM characters WHERE "
	local chars = {}
	if type == "userid" then
		sql = sql.. "account = "..mysql:escape_string(clue)
	end
	sql = sql .. " ORDER BY lastlogin"
	local q = mysql:query(sql)
	while q do
		local char = mysql:fetch_assoc(q)
		if not char then break end
		table.insert(chars, char)
	end
	mysql:free_result(q)
	return chars
end

local function printWhoisAccount(target, data, forceShowChars)
	for i, acc in ipairs(data) do
		outputChatBox("----------------RESULTADO #"..i.."----------------", target)
		outputChatBox("-Nombre de usuario: "..(acc.username or "N/A"), target)
		outputChatBox("-Correo electrónico: "..(acc.email or "N/A"), target)
		outputChatBox("-Fecha de registro: "..(acc.registerdate or "N/A"), target)
		outputChatBox("-Último inicio de sesión: "..(acc.lastlogin and (acc.lastlogin.." ("..acc.lastloginago.." días atrás)") or "N/A"), target)
		outputChatBox("-Serial: "..(acc.mtaserial or "N/A"), target)
		outputChatBox("-IP: "..(acc.ip or "N/A"), target)
		outputChatBox("-Monitoreado: "..(acc.monitored or "N/A"), target)
		outputChatBox("-Total de personajes: "..(acc.totalchars or "N/A"), target)
		if tonumber(acc.totalchars) > 0 and (#data == 1 or forceShowChars) then
			printWhoisCharacters(target, queryWhoisCharacter(acc.id, "userid"))
		end
	end
end

local function queryWhoisAccount(clue, type)
	local sql = "SELECT id, username, email, DATE_FORMAT(registerdate,'%d %b, %Y a las %h:%i %p') AS `registerdate`, DATE_FORMAT(lastlogin,'%d %b, %Y a las %h:%i %p') AS `lastlogin`, "
	.."DATEDIFF(NOW(), `lastlogin`) AS `lastloginago`, ip, mtaserial, monitored, (SELECT COUNT(*) FROM characters WHERE account=accounts.id) AS `totalchars` FROM accounts WHERE "
	if type == "userid" then
		sql = sql.. "id = "..mysql:escape_string(clue)
		return {mysql:query_fetch_assoc(sql)}
	elseif type == "username" then
		sql = sql.." username LIKE '%"..mysql:escape_string(clue).."%' LIMIT 5"
		local results = {}
		local q = mysql:query(sql)
		while q do
			local result = mysql:fetch_assoc(q)
			if not result then break end
			for k, v in pairs(result) do
				if v == mysql_null() then
					result[k] = nil
				else
					result[k] = tonumber(result[k]) or result[k]
				end
			end
			table.insert(results, result)
		end
		mysql:free_result(q)
		return results
	elseif type == "charactername" then
		sql = "SELECT a.id, username, email, DATE_FORMAT(registerdate,'%d %b, %Y a las %h:%i %p') AS `registerdate`, DATE_FORMAT(a.lastlogin,'%d %b, %Y a las %h:%i %p') AS `lastlogin`,"..
"DATEDIFF(NOW(), a.lastlogin) AS `lastloginago`, ip, mtaserial, monitored, (SELECT COUNT(*) FROM characters WHERE account=a.id) AS `totalchars` FROM accounts a LEFT JOIN characters c ON a.id=c.account WHERE charactername LIKE '%"..mysql:escape_string(clue).."%' GROUP BY a.id LIMIT 5;"
		local results = {}
		local q = mysql:query(sql)
		while q do
			local result = mysql:fetch_assoc(q)
			if not result then break end
			for k, v in pairs(result) do
				if v == mysql_null() then
					result[k] = nil
				else
					result[k] = tonumber(result[k]) or result[k]
				end
			end
			table.insert(results, result)
		end
		mysql:free_result(q)
		return results
	elseif type == "serial" then
		sql = sql.." mtaserial = '"..mysql:escape_string(clue).."' LIMIT 5"
		local results = {}
		local q = mysql:query(sql)
		while q do
			local result = mysql:fetch_assoc(q)
			if not result then break end
			for k, v in pairs(result) do
				if v == mysql_null() then
					result[k] = nil
				else
					result[k] = tonumber(result[k]) or result[k]
				end
			end
			table.insert(results, result)
		end
		mysql:free_result(q)
		return results
	elseif type == "ip" then
		sql = sql.." ip = '"..mysql:escape_string(clue).."' LIMIT 5"
		local results = {}
		local q = mysql:query(sql)
		while q do
			local result = mysql:fetch_assoc(q)
			if not result then break end
			for k, v in pairs(result) do
				if v == mysql_null() then
					result[k] = nil
				else
					result[k] = tonumber(result[k]) or result[k]
				end
			end
			table.insert(results, result)
		end
		mysql:free_result(q)
		return results
	end
end

function awhois(thePlayer, cmd, type, ...)
	if exports.integration:isPlayerTrialAdmin(thePlayer) or exports.integration:isPlayerScripter(thePlayer) then
		if not type or not (...) then
			outputChatBox("USO: /" .. cmd .. " [Tipo] [Pista]", thePlayer, 255, 194, 14)
			outputChatBox("[Tipo]: Tipo de pista que estás rastreando.", thePlayer, 255, 194, 14)
			outputChatBox("   0 : en jugadores en línea por nombre de personaje parcial o ID", thePlayer, 255, 194, 14)
			outputChatBox("   1 : por nombre de usuario parcial.", thePlayer, 255, 194, 14)
			outputChatBox("   2 : por nombre de personaje parcial.", thePlayer, 255, 194, 14)
			outputChatBox("   3 : por serial.", thePlayer, 255, 194, 14)
			outputChatBox("   4 : por IP.", thePlayer, 255, 194, 14)
			outputChatBox("[Pista]: Información que tienes para comenzar el rastreo.", thePlayer, 255, 194, 14)
			return false
		end
		local clue = table.concat({...}, " ")
		clue = tonumber(clue) or clue
		local counter = nil
		if type == "0" then
			local target = exports.global:findPlayerByPartialNick(thePlayer, clue)
			if target then
				local account = getElementData(target, "account:id")
				if account then
					outputChatBox("[1 resultado(s) encontrado(s) en jugadores en línea por nombre de personaje parcial o ID '"..clue.."']", thePlayer)
					printWhoisAccount(thePlayer, queryWhoisAccount(account, "userid"), true)
				end
			end
		elseif type == "1" then 
			local results = queryWhoisAccount(clue, "username")
			outputChatBox("["..(#results >= 5 and "5+" or #results).." resultado(s) encontrado(s) por nombre de usuario parcial '"..clue.."']", thePlayer)
			printWhoisAccount(thePlayer, results, true)
		elseif type == "2" then
			clue = string.gsub(clue, " ", "_")
			local results = queryWhoisAccount(clue, "charactername")
			outputChatBox("["..(#results >= 5 and "5+" or #results).." resultado(s) encontrado(s) por nombre de personaje parcial '"..clue.."']", thePlayer)
			printWhoisAccount(thePlayer, results)
		elseif type == "3" then
			local results = queryWhoisAccount(clue, "serial")
			outputChatBox("["..(#results >= 5 and "5+" or #results).." resultado(s) encontrado(s) por serial '"..clue.."']", thePlayer)
			printWhoisAccount(thePlayer, results)
		elseif type == "4" then
			local results = queryWhoisAccount(clue, "ip")
			outputChatBox("["..(#results >= 5 and "5+" or #results).." resultado(s) encontrado(s) por dirección IP '"..clue.."']", thePlayer)
			printWhoisAccount(thePlayer, results)
		end
	end
end
--addCommandHandler( "trace", awhois )
--addCommandHandler( "awhois", awhois )


local function showIPAlts(thePlayer, ip)
	dbQuery(
		function(qh, thePlayer, ip)
			local result1 = dbPoll(qh, 0)
			if result1 and #result1 > 0 then
				local result = mysql:query("SELECT `appstate`, `lastlogin` FROM `account_details` WHERE `account_id` = '" .. mysql:escape_string(result1[1].id) .. "' ORDER BY `account_id` ASC" )
				if result then
					local count = 0
					
					outputChatBox(" Dirección IP: " .. ip, thePlayer)
					while true do
						local row = mysql:fetch_assoc(result)
						if not row then break end
						
						if result1["lastlogin"] == mysql_null() then
							result1["lastlogin"] = "Nunca"
						end
						
						local text = " #" .. count .. ": " .. tostring(result1[1]["username"])
						
						if tonumber(row["appstate"]) < 3 then
							text = text .. " (Esperando Aplicación)"
						end
						
						outputChatBox(text, thePlayer)
						
						count = count + 1
					end
					mysql:free_result(result)
				else
					outputChatBox("Error #9101 - Reporta en Discord @ "..exports["global"]:getServerDiscordLink().."", thePlayer, 255, 0, 0)
				end
			end
		end, {thePlayer, ip}, mysql:getConn(), "SELECT `id`, `username` FROM `accounts` WHERE `ip`=? LIMIT 1", ip)
end

function findAltAccIP(thePlayer, commandName, ...)
	if exports.integration:isPlayerTrialAdmin(thePlayer) then
		if not (...) then
			outputChatBox("USO: /" .. commandName .. " [Nombre de Jugador Parcial]", thePlayer, 255, 194, 14)
		else
			local targetPlayerName = table.concat({...}, "_")
			local targetPlayer = exports.global:findPlayerByPartialNick(nil, targetPlayerName)

			if not targetPlayer or getElementData(targetPlayer, "loggedin") ~= 1 then
				outputChatBox("Comenzando salida..", thePlayer, 255, 194, 14)
				-- seleccionar por nombre de personaje
				local char_result = mysql:query_fetch_assoc("SELECT account FROM characters WHERE charactername='"..mysql:escape_string(targetPlayerName).."'")
				if char_result and char_result["account"] then
					dbQuery(function(qh, thePlayer)
						local result = dbPoll(qh, 0)
						if result then
							if #result == 1 then
								local ip = result[1]["ip"] or '0.0.0.0'
								showIPAlts(thePlayer, ip)
								return
							end
						else
							dbFree(qh)
						end
					end, {thePlayer}, mysql:getConn(), "SELECT ip FROM accounts WHERE id=? LIMIT 1", char_result["account"])
					mysql:free_result(char_result)
				end
				
				targetPlayerName = table.concat({...}, " ")
				
				-- seleccionar por nombre de cuenta
				dbQuery(function(qh, thePlayer)
					local result = dbPoll(qh, 0)
					if result then
						if #result >= 1 then
							local ip = result[1]["ip"] or '0.0.0.0'
							showIPAlts(thePlayer, ip)
							return
						end
					else
						dbFree(qh)
					end
				end, {thePlayer}, mysql:getConn(), "SELECT ip FROM accounts WHERE username = ?", targetPlayerName)
				
				-- seleccionar por IP
				dbQuery(function(qh, thePlayer)
					local result = dbPoll(qh, 0)
					if result then
						if #result >= 1 then
							local ip = result[1]["ip"] or '0.0.0.0'
							showIPAlts(thePlayer, ip)
							return
						end
					else
						dbFree(qh)
					end
				end, {thePlayer}, mysql:getConn(), "SELECT ip FROM accounts WHERE ip = ?", targetPlayerName)

				outputChatBox("Hecho.", thePlayer, 255, 194, 14)
			else -- seleccionar por jugador en línea
				showIPAlts(thePlayer, getPlayerIP(targetPlayer))
			end
		end
	end
end
addCommandHandler("findip", findAltAccIP)

-- END FIND IP --

-- START FINDALTS --
local function showAlts(thePlayer, id, creation)
    result = mysql:query("SELECT `id`, `charactername`, `cked`, `lastlogin`, `creationdate`, `hoursplayed`, `active` FROM `characters` WHERE `account` = '" .. mysql:escape_string(id) .. "' ORDER BY `charactername` ASC" )
    if result then
        local name = mysql:query_fetch_assoc("SELECT `appstate` FROM `account_details` WHERE `account_id` = '" .. mysql:escape_string(id) .. "'" )
        if name then
            local uname = exports.cache:getUsernameFromId(id)
            if uname then
                outputChatBox("WHOIS " .. uname .. ": ", thePlayer, 255, 194, 14)
                
                if (tonumber(name["appstate"])) < 3 then
                    outputChatBox("Esta cuenta aún no ha pasado la aplicación.", thePlayer, 255, 0, 0)
                end
            else
                outputChatBox("?", thePlayer)
            end
        else
            outputChatBox("?", thePlayer)
        end
        
        local count = 0
        while true do
            local row = mysql:fetch_assoc(result)
            if not row then break end
        
            count = count + 1
            local r = 255
            if getPlayerFromName(row["charactername"]) then
                r = 0
            end
            
            local text = "#" .. count .. ": " .. row["charactername"]:gsub("_", " ")
            if tonumber(row["cked"]) == 1 then
                text = text .. " (Faltante)"
            elseif tonumber(row["cked"]) == 2 then
                text = text .. " (Enterrado)"
            end
            
            if row['lastlogin'] ~= mysql_null() then
                text = text .. " - " .. tostring(row['lastlogin'])
            end
            
            if creation and row['creationdate'] ~= mysql_null() then
                text = text .. " - Creado " .. tostring(row['creationdate'])
            end

            if exports.integration:isPlayerAdmin(thePlayer) then -- Maxime | Ocultar facciones para Trial y menores
                showingFactions = false
                local factions = mysql:query("SELECT faction_id FROM characters_faction WHERE character_id="..tonumber(row["id"]))
                while true do
                    local row1 = mysql:fetch_assoc(factions)
                    if not row1 then break end

                    if not showingFactions then
                        text = text .. " - Facciones: "
                        showingFactions = true 
                    end

                    local faction = tonumber(row1["faction_id"])
                    if faction then
                        text = text .. faction .. ","
                    end
                end
                mysql:free_result(factions)
            end
            
            local hours = tonumber(row.hoursplayed)
            if hours and hours > 0 then
                text = text .. " - " .. hours .. " horas"
            end
            local activated = tonumber(row.active)
            if activated then
                if activated == 0 then
                    text = text .. " (Desactivado)"
                end
            end
            outputChatBox(text, thePlayer, r, 255, 0)
        end
        mysql:free_result(result)
    else
        outputChatBox("Error #9102 - Reporta en Discord @ "..exports["global"]:getServerDiscordLink().."", thePlayer, 255, 0, 0)
    end
end

function findAltChars(thePlayer, commandName, ...)
    if exports.integration:isPlayerTrialAdmin(thePlayer) then
        if not (...) then
            outputChatBox("USO: /" .. commandName .. " [Nombre Parcial del Jugador]", thePlayer, 255, 194, 14)
        else
            local creation = commandName == "findalts2"
            local targetPlayerName = table.concat({...}, "_")
            local targetPlayer = targetPlayerName == "*" and thePlayer or exports.global:findPlayerByPartialNick(nil, targetPlayerName)
            
            if not targetPlayer or getElementData(targetPlayer, "loggedin") ~= 1 then
                -- seleccionar por nombre de personaje
                local result = mysql:query("SELECT account FROM characters WHERE charactername = '" .. mysql:escape_string(targetPlayerName ) .. "'" )
                if result then
                    if mysql:num_rows(result) == 1 then
                        local row = mysql:fetch_assoc(result)
                        local id = tonumber(row["account"]) or 0
                        mysql:free_result(result)
                        showAlts(thePlayer, id, creation)
                        return
                    end
                    mysql:free_result(result)
                end
                
                targetPlayerName = table.concat({...}, " ")
                
                -- seleccionar por nombre de cuenta
                local id = exports.cache:getIdFromUsername(targetPlayerName)
                if id then
                    showAlts(thePlayer, id, creation)
                    return
                end
                
                outputChatBox("Jugador no encontrado o se encontraron varios.", thePlayer, 255, 0, 0)
            else
                local id = getElementData(targetPlayer, "account:id")
                if id then
                    showAlts(thePlayer, id, creation)
                else
                    outputChatBox("Cuenta del juego desconocida.", thePlayer, 255, 0, 0)
                end
            end
        end
    end
end
addCommandHandler("findalts", findAltChars)
addCommandHandler("findalts2", findAltChars)
-- FIN FINDALTS --

-- INICIO FINDSERIAL --
local function showSerialAlts(thePlayer, serial)
    result = mysql:query("SELECT `account_id`, `lastlogin`, `appstate` FROM `account_details` WHERE mtaserial = '" .. mysql:escape_string(serial) .. "'" )
    if result then
        local count = 0
        local continue = true
        while continue do
            local row = mysql:fetch_assoc(result)
            if not row then break end
            count = count + 1
            if (count == 1) then
                outputChatBox(" Serial: " .. serial, thePlayer)
            end
            local username = exports.cache:getUsernameFromId(row["account_id"])
            local text = "#" .. count .. ": " .. username
            
            if tonumber(row["appstate"]) < 3 then
                text = text .. " (Aplicación no pasada)"
            end

            outputChatBox(text, thePlayer)
        end
        mysql:free_result(result)
    else
        outputChatBox("Error #9101 - Reporta en bugs."..exports["global"]:getServerWebLink().."", thePlayer, 255, 0, 0)
    end
end

function findAltAccSerial(thePlayer, commandName, ...)
    if exports.integration:isPlayerTrialAdmin(thePlayer) then
        if not (...) then
            outputChatBox("USO: /" .. commandName .. " [Nombre del Jugador/Serial]", thePlayer, 255, 194, 14)
        else
            local targetPlayerName = table.concat({...}, "_")
            local targetPlayer = exports.global:findPlayerByPartialNick(nil, targetPlayerName)
            
            if not targetPlayer then --or getElementData(targetPlayer, "loggedin") ~= 1 then
                outputChatBox("Comenzando salida..", thePlayer, 255, 194, 14)
                
                -- seleccionar por nombre de personaje
                local result = mysql:query("SELECT a.`mtaserial` FROM `characters` c LEFT JOIN `account_details` a on c.`account`=a.`account_id` WHERE c.`charactername` = '" .. mysql:escape_string(targetPlayerName ) .. "'" )
                if result then
                    if mysql:num_rows(result) == 1 then
                        local row = mysql:fetch_assoc(result)
                        local serial = row["mtaserial"] or 'SerialDesconocido'
                        mysql:free_result(result)
                        showSerialAlts(thePlayer, serial)
                        return
                    end
                    mysql:free_result(result)
                end
                
                targetPlayerName = table.concat({...}, " ")
                
                -- seleccionar por nombre de cuenta
                local acc_id = exports.cache:getIdFromUsername(targetPlayerName)
                if acc_id then
                    local result = mysql:query("SELECT `mtaserial` FROM `account_details` WHERE `account_id` = '" .. mysql:escape_string(acc_id ) .. "'" )
                    if result then
                        if mysql:num_rows(result) == 1 then
                            local row = mysql:fetch_assoc(result)
                            local serial = row["mtaserial"] or 'SerialDesconocido'
                            mysql:free_result(result)
                            showSerialAlts(thePlayer, serial)
                            return
                        end
                        mysql:free_result(result)
                    end
                end
                
                -- seleccionar por IP
                dbQuery(function(qh, thePlayer)
                    local result = dbPoll(qh, 0)
                    if result and #result > 0 then
                        local result = mysql:query("SELECT `mtaserial` FROM `account_details` WHERE `account_id` = '" .. result[1].id .. "'" )
                        if result then
                            if mysql:num_rows(result) >= 1 then
                                local row = mysql:fetch_assoc(result)
                                local serial = row["mtaserial"] or 'SerialDesconocido'
                                mysql:free_result(result)
                                showSerialAlts(thePlayer, serial)
                                return
                            end
                            mysql:free_result(result)
                        end
                    else
                        dbFree(qh)
                    end
                end, {thePlayer}, mysql:getConn(), "SELECT `id` FROM accounts WHERE ip=?", targetPlayerName)

                -- seleccionar por serial
                local result = mysql:query("SELECT `mtaserial` FROM `account_details` WHERE `mtaserial` = '" .. mysql:escape_string(targetPlayerName) .. "'" )
                if result then
                    if mysql:num_rows(result) >= 1 then
                        local row = mysql:fetch_assoc(result)
                        local serial = row["mtaserial"] or 'SerialDesconocido'
                        mysql:free_result(result)
                        showSerialAlts(thePlayer, serial)
                        return
                    end
                    mysql:free_result(result)
                end
                
                outputChatBox("Hecho.", thePlayer, 255, 194, 14)
            else -- seleccionar por jugador en línea
                showSerialAlts(thePlayer, getPlayerSerial(targetPlayer))
            end
        end
    end
end
addCommandHandler("findserial", findAltAccSerial)
-- FIN FINDSERIAL --
