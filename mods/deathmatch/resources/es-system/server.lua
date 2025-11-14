--[[
    health-addon | An injury system that affects the conditions of a player
    Copyright © 2014 Mittell Buurman (http://prospect-gaming.com)

    This program is free software: you can redistribute it and/or modify
    it under the terms of the GNU General Public License as published by
    the Free Software Foundation, either version 3 of the License, or
    (at your option) any later version.

    This program is distributed in the hope that it will be useful,
    but WITHOUT ANY WARRANTY; without even the implied warranty of
    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
    GNU General Public License for more details.

    You should have received a copy of the GNU General Public License
    along with this program.  If not, see <http://www.gnu.org/licenses/>.
]]
addEvent('disp_diagnose', true)
local fID = 4
local show = 0
local gsub = string.gsub
local len = string.len
local sub = string.sub
local random = math.random
local floor = math.floor
local mysql = exports.mysql
local JSON = toJSON({cabeza="0", torso="0", abdomen="0", brazo_izq="0", brazo_der="0", mano_izq="0", mano_der="0", ingle="0", pierna_izq="0", pierna_der="0", pie_izq="0", pie_der="0"})

local body_region ={
	alto = {'cabeza', 'torso'},
	medio = {'abdomen', 'brazo_izq', 'brazo_der', 'mano_izq', 'mano_der'},
	bajo = {"ingle", "pierna_izq", "pierna_der", "pie_izq", "pie_der"}
}


addCommandHandler("injure",
	function(ply, cmd, target, wType, bPart, dmg)
		local body_type = nil
		if (not target) or (not dmg) or (not bPart) or (not wType) or (not dmg) then
			outputChatBox("SINTAXIS: /"..cmd.." <Nombre/ID del jugador> <sharp/blunt> <high/mid/low o parte del cuerpo> <light/heavy>", ply, 255, 200, 0)
			return
		end
		if target then
			local targetply = exports.global:findPlayerByPartialNick(ply, target)
			if (targetply) then
				local px, py = getElementPosition(ply)
				local tx, ty = getElementPosition(targetply)
				local dist = getDistanceBetweenPoints2D(tx, ty, px, py)
				if dist < 7 then
					
					if wType == 'blunt' or wType == 'sharp' then
						if bPart == 'high' then
							local num = random(1, #body_region['high'])
							body_type = body_region.high[num]
						elseif bPart == 'middle' or bPart == 'mid' then
							local num = random(1, #body_region['middle'])
							body_type = body_region.middle[num]
						elseif bPart == 'low' then
							local num = random(1, #body_region['low'])
							body_type = body_region.low[num]
						else
							for i = 2, #BODY do
								if bPart == BODY[i] then
									body_type = bPart
								end
							end
							if (not body_type) then
								outputChatBox("[TIPOS_DE_CUERPO]", ply, 255, 0, 0)
								for i = 2, #BODY do
									outputChatBox("   "..BODY[i], ply, 255, 200, 0)
								end
								return
							end
						end
						
						if dmg == 'light' or dmg == 'heavy' then
							-- Enviar datos al jugador objetivo
							triggerClientEvent(targetply, 'send_damage_data', targetply, getPlayerName(ply), wType, body_type, dmg)
						else
							outputChatBox("SINTAXIS: /"..cmd.." <Nombre/ID del jugador> <sharp/blunt> <high/mid/low o parte del cuerpo> <light/heavy>", ply, 255, 200, 0)
							return
						end
					else
						outputChatBox("SINTAXIS: /"..cmd.." <Nombre/ID del jugador> <sharp/blunt> <high/mid/low o parte del cuerpo> <light/heavy>", ply, 255, 200, 0)
					end
				else
					outputChatBox('¡Estás demasiado lejos!', ply, 255, 150, 0)
					return
				end
			end
		end
	end
)

function target_response(num, ply, bPart, wType, dmg)
	local ch_perc = 100
	local ply = getPlayerFromName(ply)
	local chance = 0
	if num == 0 then
		outputChatBox('El jugador ha rechazado el daño', ply, 255, 220, 0)
		return
	elseif num == 1 then
		-- Obtener los valores
		local charID = getElementData(source, 'dbid')
		if charID then
			local newstring_ext = flag_guarantee(wType)
			local newstring_int = flag_guarantee(wType)
			local get_body_type = list_body_injury[tostring(bType)]
			local guaranteed = flag_guarantee(wType)
			-- Crear probabilidades
			local multiplier = 0.4
			while ch_perc > 20 do
				if dmg == 'light' then
					chance = random(30, 60)
				elseif dmg == 'heavy' then
					chance = random(25, 50)
				end
				if (ch_perc <= chance) then
					break
				else -- añadir otra condición
					local dice = random(1, 10)
					local result = flag_body_damage(bPart, wType, dmg, dice)
					if result then -- verificar si no está ya en la cadena actual
						local length = 0
						if dice <= 5 then
							length = len(newstring_ext)
							if length > 0 then
								for i = 0, length do
									local char = sub(newstring_ext, i, i)
									if char ~= result then
										if i == length then
											newstring_ext = newstring_ext..result
										end
									else
										break
									end
								end
							else
								newstring_ext = newstring_ext..result
							end
						elseif dice >= 6 then
							length = len(newstring_int)
							if length > 0 then
								for i = 0, length do
									local char = sub(newstring_int, i, i)
									if char ~= result then
										if i == length then
											newstring_int = newstring_int..result
										end
									else
										break
									end
								end
							else
								newstring_int = newstring_int..result
							end
						end
					end
					ch_perc = floor(ch_perc * multiplier)
				end
			end
			-- Actualizar la base de datos
			update_json(charID, bPart, newstring_ext, newstring_int)
		end
	end
end
addEvent('send_response_data', true)
addEventHandler('send_response_data', root, target_response)

function update_json(dbid, bPart, ext, int)
	local query = mysql:query_fetch_assoc("SELECT ext_diagnose, int_diagnose FROM health_diagnose WHERE uniqueID="..mysql:escape_string(dbid).." LIMIT 1;")
	if (not query) then
		local result = mysql:query_free("INSERT INTO health_diagnose (uniqueID, int_diagnose, ext_diagnose) VALUES ('"..mysql:escape_string(dbid).."','"..JSON.."','"..JSON.."');")
		mysql:free_result(result)
		update_json(dbid, bPart, ext, int)
		return
	end
	if query then
		local int_dia = fromJSON(query['int_diagnose'])
		if int ~= "" then
			for k, v in pairs(int_dia) do
				if k == bPart then
					local line = v
					local line_length = len(line)
					if line_length ~= 0 and line ~= "0" or line ~= "0" then
						for i = 1, line_length do
							local dbSubString = sub(int, i, i)
							local char = flag_string_add(line, dbSubString)
							if char then
								line = line..dbSubString
							end
						end
					else
						line = int
					end
					-- ahora llenar la tabla con la nueva línea
					int_dia[bPart] = line
					break
				end
			end
			-- convertir de nuevo a JSON
		end
		int_dia = toJSON(int_dia)
		
		local ext_dia = fromJSON(query['ext_diagnose'])
		if ext ~= "" then
			for k, v in pairs(ext_dia) do
				if k == bPart then
					local line = v
					local line_length = len(line)
					if line_length ~= 0 and line ~= "0" or line ~= "0" then
						for i = 1, line_length do
							local dbSubString = sub(ext, i, i)
							local char = flag_string_add(line, dbSubString)
							if char then
								line = line..dbSubString
							end
						end
					else
						line = ext
					end
					-- ahora llenar la tabla con la nueva línea
					ext_dia[bPart] = line
					break
				end
			end
			-- convertir de nuevo a JSON
		end
		ext_dia = toJSON(ext_dia)
		
		-- hemos convertido todas las cadenas, ahora actualizamos la tabla
		mysql:query_free("UPDATE health_diagnose SET int_diagnose='"..int_dia.."', ext_diagnose='"..ext_dia.."' WHERE uniqueID="..dbid.." LIMIT 1;")
	end
	mysql:free_result(query)
end

local targetply
addCommandHandler('diagnose',
	function(ply, cmd, target)
		if target then
			targetply = exports.global:findPlayerByPartialNick(ply, target)
		end
		local charID = ""
		if targetply and targetply ~= ply then
			local px, py = getElementPosition(ply)
			local tx, ty = getElementPosition(targetply)
			local dist = getDistanceBetweenPoints2D(tx, ty, px, py)
			if dist < 7 then
				charID = getElementData(targetply, 'dbid')
				triggerClientEvent(targetply, 'diag_request', targetply, ply, charID)
				return
			else
				outputChatBox('¡Estás demasiado lejos!', ply, 255, 150, 0)
				return
			end
		else
			charID = getElementData(ply, 'dbid')
			disp_diag_window(ply, charID)
		end
	end
)


function disp_diag_window(ply, charID, target, res)
	if res == 1 then
		outputChatBox(gsub(getPlayerName(ply), "_", " ") .. " te está diagnosticando.", target, 255, 200, 0)
	end
	if charID then
		if charID == 'close' then
			triggerClientEvent(ply, 'close_diag_window', ply)
			return
		end
		local query = mysql:query_fetch_assoc("SELECT ext_diagnose, int_diagnose FROM health_diagnose WHERE uniqueID="..mysql:escape_string(charID).." LIMIT 1;")
		if query then
			local ext = fromJSON(query['ext_diagnose'])
			local int = fromJSON(query['int_diagnose'])
			triggerClientEvent(ply, 'show_diagnose_window', ply, int, ext, target)
		else
			triggerClientEvent(ply, 'show_diagnose_window', ply)
		end
		mysql:free_result(query)
	else
		outputChatBox(gsub(getPlayerName(target), "_", " ").." ha rechazado el diagnóstico.", ply, 255, 200, 0)
	end
end
addEventHandler('disp_diagnose', root, disp_diag_window)

-- Manejadores de tratamiento
-- TODO: manejar todas las lesiones individualmente
function treat_single_bodypart(dbid, part) --lesión
	-- tratamiento 
	if dbid then
		local query = mysql:query_fetch_assoc("SELECT ext_diagnose, int_diagnose FROM health_diagnose WHERE uniqueID="..mysql:escape_string(dbid).." LIMIT 1;")
		if query then
			local ext = fromJSON(query['ext_diagnose'])
			local int = fromJSON(query['int_diagnose'])
			-- por ahora, solo limpiar los datos y establecer el valor en 0
			if (ext[part]) then
				ext[part] = "0"
			end
			if int[part] then
				int[part] = "0"
			end
			mysql:query_free("UPDATE health_diagnose SET int_diagnose='"..toJSON(int).."', ext_diagnose='"..toJSON(ext).."' WHERE uniqueID="..dbid.." LIMIT 1;")
		end
		mysql:free_result(query)
	end
end
addEvent('init_treat_bodypart', true)
addEventHandler('init_treat_bodypart', root, treat_single_bodypart)

function treat_all(dbid)
	if dbid then
		local query = mysql:query_fetch_assoc('SELECT * FROM health_diagnose WHERE uniqueID='..dbid.." LIMIT 1;")
		if query then
			local result_ext_table = fromJSON(query['ext_diagnose'])
			local result_int_table = fromJSON(query['int_diagnose'])
			for k, v in pairs(result_ext_table) do
				result_ext_table[k] = "0"
			end
			for k, v in pairs(result_int_table) do
				result_int_table[k] = "0"
			end
			mysql:query_free("UPDATE health_diagnose SET int_diagnose='"..toJSON(result_int_table).."', ext_diagnose='"..toJSON(result_ext_table).."' WHERE uniqueID="..dbid.." LIMIT 1;")
		end
		mysql:free_result(query)
	end
end
addEvent('init_treat_all', true)
addEventHandler('init_treat_all', root, treat_all)

addCommandHandler('treat',
	function(ply, cmd, target, part)
		local targetply, charID, faction, fName, fTeam, ext, int
		if (not target) then
			outputChatBox('Sintaxis: /'..cmd.." <nombre/id del jugador> <parte del cuerpo o todo>", ply, 255,200,0)
			return
		else
			if target then
				targetply = exports.global:findPlayerByPartialNick(ply, target)
				if targetply then
					charID = getElementData(targetply, 'dbid')
					ext, int = getInfo(charID)
					if part and part ~= 'all' then
						local result = nil
						for i=1, #BODY do
							if (BODY[i] == part) then
								result = 1
								break
							end
						end
						if result ~= 1 then
							outputChatBox("#FF0000¡Parte del cuerpo inválida!", ply, 255, 255, 255, true)
							outputChatBox("#EDAD00PARTES_DEL_CUERPO: head, torso, abdomen, l_arm, r_arm, l_hand, r_hand, groin, l_leg, r_leg, l_foot, r_foot", ply, 255, 255, 255, true)
							return
						end
					end

					if exports.integration:isPlayerTrialAdmin(ply) then
						if (part == nil) or part == 'all' then
							treat_all(charID)
						elseif part then
							treat_single_bodypart(charID, part)
							outputChatBox('Has tratado a '..gsub(getPlayerName(targetply), "_", " ")..' de sus lesiones en la parte del cuerpo: '..part..'.', ply, 255, 220, 0)
							outputChatBox('El administrador '..gsub(getPlayerName(ply), "_", " ")..' te ha limpiado de tus lesiones en la parte del cuerpo: '..part..'.', targetply, 255, 220, 0)
							return
						end
						outputChatBox('Has tratado a '..gsub(getPlayerName(targetply), "_", " ")..' de sus lesiones.', ply, 255, 220, 0)
						outputChatBox('El administrador '..gsub(getPlayerName(ply), "_", " ")..' te ha limpiado de tus lesiones.', targetply, 255, 220, 0)
						return
					end

					if targetply == ply then
						if getElementDimension(ply) == 180 then
							triggerClientEvent(targetply, 'req_treat_confirm', targetply, ply, part, int, ext)
							return
						else	
							outputChatBox("Tienes que estar en el hospital para usar este comando", ply, 255,0,0)
							return
						end
					else
						outputChatBox('No eres parte de la LSES, no puedes realizar tratamientos', ply, 255, 0, 0)
					end

					if exports.factions:isPlayerInFaction(ply, 2) then
						outputChatBox('Estás tratando a '..gsub(getPlayerName(targetply), "_", " ")..' de sus lesiones.', ply, 255, 220, 0)
						triggerClientEvent(targetply, 'req_treat_confirm', targetply, ply, part, int, ext)
					end
				end
			end
		end
	end
)

local currencyCharacter = exports["global"]:getCurrencyCharacter()
addEvent('init_treat_response', true)
addEventHandler('init_treat_response', root, 
	function(charID, part, ply, name, money)
		if charID == "no" then
			outputChatBox(name.." ha rechazado el tratamiento.", ply, 255, 200, 0)
			return
		else
			local money = exports.global:hasMoney(ply, money)
			if money then
				if (part == nil) or part == 'all' then
					treat_all(charID)
				elseif part then
					treat_single_bodypart(charID, part)
				end
				outputChatBox("El paciente "..gsub(name, "_", " ").. " ha aceptado el tratamiento. "..currencyCharacter..""..exports.global:formatMoney(money).." ha sido deducido de tu billetera.", ply, 255, 200, 0)
				return
			else
				outputChatBox("No puedes pagar los suministros: "..currencyCharacter..""..exports.global:formatMoney(money).." necesarios para realizar este tratamiento.", ply, 255, 200, 0)
				return
			end
		end
	end
)

function getInfo(charID)
	if charID then
		local query = mysql:query_fetch_assoc('SELECT * FROM health_diagnose WHERE uniqueID='..charID..";")
		if query then
			local result_ext_table = fromJSON(query['ext_diagnose'])
			local result_int_table = fromJSON(query['int_diagnose'])
			mysql:free_result(query)
			return result_ext_table, result_int_table
		end
		mysql:free_result(query)
	end
end

-- esto es principalmente para funcionalidad de ped
addEvent('send_info', true)
addEventHandler('send_info', root,
	function(charID)
		ext, int = getInfo(charID)
		triggerClientEvent(source, 'print_info', source, ext, int)
	end
)

addEvent('ped_treat', true)
addEventHandler('ped_treat', root,
	function (ply, dbid, money)
		if exports.global:hasMoney(ply, money) then
			treat_all(dbid)
			exports.global:takeMoney(ply, money)
			outputChatBox('Has sido tratado y se ha pagado #00DA10'..currencyCharacter..''..exports.global:formatMoney(money), ply, 255,255,255, true)
		else
			outputChatBox('#FF0000No tienes el dinero para pagar el tratamiento', ply, 255, 255, 255, true)
		end
	end
)
