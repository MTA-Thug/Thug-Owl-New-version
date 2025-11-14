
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
local len = string.len
local sub = string.sub
local gsub = string.gsub
BODY = _G['BODY']
x, y = guiGetScreenSize()
local sw, sh = 530, 600
local injuries = {}
local col = {}
local gui = {	tab = {},	grid = {},	button = {}, memo={}	}
local showing = 0

local legend = [[
Solicitud de limpieza - Se necesita un curador de heridas para eliminar contaminantes.
Solicitud de cirugía - Se necesita un cirujano para extirpar tejido necrótico o reparar daño en órganos.
Solicitud de medicación - Se requiere medicamento.
Solicitud de sutura - Se necesita un suturador para reparar cortes, heridas y daños en nervios.
Solicitud de ajuste - Se necesita un doctor de huesos para ajustar los huesos fracturados del sujeto.
Solicitud de vendaje - Se necesita un curador de heridas para completar el procedimiento médico usando vendajes de tela.
Solicitud de inmovilización - Se necesita un yeso (curador de heridas) o una férula (doctor de huesos) para estabilizar una fractura reparada.
Se necesita muleta - Se necesita una muleta para que el sujeto pueda caminar.

Sangrado abundante - El sujeto está perdiendo sangre rápidamente a través de muchas heridas o arterias desgarradas. Esto es una emergencia.
Sangrado - El sujeto está perdiendo sangre a través de una herida.
Pérdida severa de sangre - El sujeto está pálido. Causado por una pérdida masiva de sangre, típicamente de un miembro seccionado.
Desmayo - El sujeto está desmayado. Causado por una pérdida moderada de sangre debido a heridas o necrosis.
Parálisis - El sujeto está completamente paralizado. Efecto común de una lesión en la parte superior de la columna vertebral. La muerte por asfixia es inminente.
Parálisis parcial - Uno o más miembros inutilizables debido a nervios seccionados.
Lento - Característico de parálisis débil o en disminución.
Completamente adormecido - Síntoma de síndromes o daño en los nervios sensoriales. Elimina la sensación de dolor en las áreas afectadas y obstaculiza severamente la capacidad motora. Los efectos prolongados del síndrome pueden causar daños permanentes.
Parcialmente adormecido - Síntoma de síndromes o daño en los nervios sensoriales. Reduce aún más el dolor en las áreas afectadas y dificulta la capacidad motora fina.
Ligeramente adormecido - Síntoma de síndromes o daño en los nervios sensoriales. Reduce el dolor en las áreas afectadas.

Fiebre grave - Signo de advertencia típico de síndromes más peligrosos.
Fiebre moderada - Signo de advertencia típico de síndromes más peligrosos.
Fiebre menor - Relativamente inofensiva.
Mareado - Síntoma común de mordeduras de serpiente. Oportunidad de que el sujeto tropiece en una dirección aleatoria en lugar de realizar una acción, dependiendo de la severidad.
Dolor extremo - Fractura ósea o una gran cantidad de heridas superficiales. El sujeto no puede soportar más y pierde el conocimiento, cediendo al dolor.
Dolor moderado - Daño serio y reciente en músculo y/o grasa. Interfiere con las acciones.
Dolor leve - El sujeto ha sufrido cortes o moretones menores.
Aturdido - El viento ha sido sacado del sujeto por una caída inesperada, impacto, derrumbe o derribo.
Sobrecargado - Última etapa de cansancio, causado por ejemplo por combates prolongados.
Exhausto - Segunda etapa de cansancio. Reduce la velocidad.
Cansado - Causado por ejecutar muchas acciones en poco tiempo.

Perdido - Cuando pierdes una parte del cuerpo o toda una parte del cuerpo por completo.
Dañado - Cuando el daño es lo suficientemente severo como para perjudicar el uso de un miembro.
Arteria principal desgarrada - Lesión en el corazón o garganta desgarrada. Esto es invariablemente fatal.
Arteria desgarrada - El sujeto probablemente sufrirá algún tipo de sangrado. Esto puede ser una emergencia.
Fractura superpuesta - Una fractura de miembro ampliamente desplazada.
Fractura compuesta - Una fractura que también ha roto un tejido directamente subordinado al hueso, como uñas o nervios espinales. También se cuentan los tejidos desgarrados por fragmentos óseos atravesándolos.
Tendón desgarrado - Daño en los tendones. El miembro está incapacitado. No puede ser ajustado, sana por sí mismo.
Esguince de tendón - Daño en los tendones.
Moretón en tendón - Daño en los tendones.
Músculo desgarrado - Daño en el músculo.
Esguince muscular - Daño en el músculo.
Moretón en músculo - Daño en el músculo.
Tejido roto - Daño irreparable en el tejido.
]]


addEvent("show_diagnose_window", true)
addEventHandler("show_diagnose_window", localPlayer,
	function(int_tbl, ext_tbl, patient)
		local name = getPlayerName(localPlayer)
		if patient ~= nil then
			name = getPlayerName(patient)
		end
		if gui['window'] then 
			closeWindow()
			return
		end			
		gui['window'] = guiCreateWindow((x/2)-(sw/2), (y/2)-(sh/2), sw, sh-80, "Mostrando al paciente: "..gsub(name, "_", " "), false)
		gui.button[1] = guiCreateButton(sw-60, sh-105, 50, 25, "Cerrar", false, gui['window'])

		gui['w_tab'] = guiCreateTabPanel(0, 25, sw-10, sh-140, false, gui['window'])
		gui.tab[1] = guiCreateTab('Externo', gui['w_tab'])
		gui.tab[2] = guiCreateTab('Interno', gui['w_tab'])
		--gui.tab[3] = guiCreateTab('Estado', gui['w_tab'])
		gui.tab[4] = guiCreateTab('Leyenda', gui['w_tab'])
		--addEventHandler('onClientGUIClick', gui['w_tab'], showtab)
		gui.memo = guiCreateMemo(0, 0, sw-10, sh-140, legend, false, gui.tab[4])
		
		if (not gui.grid[1]) then
			gui.grid[1] = guiCreateGridList(0, 0, sw-10, sh-160, false, gui.tab[1])
			gui.grid[2] = guiCreateGridList(0, 0, sw-10, sh-160, false, gui.tab[2])
			
			--columnas
			for k, v in ipairs(BODY) do
				col[k] = guiGridListAddColumn(gui.grid[1], tostring(BODY[k]), 0.05)
				col[k] = guiGridListAddColumn(gui.grid[2], tostring(BODY[k]), 0.05)
			end
			--Tenía algún código antiguo donde explicaba cosas interesantes sobre las banderas
			--Encontré algo que lo hará mucho más simple (mira el archivo antiguo y verás a qué me refiero)
			gui_fill('EXT_LIST_MAIN', 'injuries', gui.grid[1])
			gui_fill('EXT_LIST_MAIN', 'symptoms', gui.grid[1])
			gui_fill('INT_LIST_MAIN', 'injuries', gui.grid[2])
			gui_fill('INT_LIST_MAIN', 'symptoms', gui.grid[2])

			guiGridListAutoSizeColumn(gui.grid[1], col[1])
			guiGridListAutoSizeColumn(gui.grid[2], col[1])
			showCursor(true)
		end
		
		if ext_tbl then
			fill_grid(ext_tbl, gui.grid[1])
		end
		
		if int_tbl then
			fill_grid(int_tbl, gui.grid[2])
		end
		addEventHandler('onClientGUIClick', gui.button[1], 
			function (button, state)
				if source == gui.button[1] then
					closeWindow()
				end
			end
		)
	end
)

function gui_fill(tbl, val, grid)
	local list = tbl_index_getValue(tbl, val)
	if val == 'symptoms' then
		val = 'Sintomas'
	elseif val == 'injuries' then
		val = 'Lesiones'
	end
	
	if list then
		local row = guiGridListAddRow(grid)
		guiGridListSetItemText(grid, row, 1, val, false, false)
		guiGridListSetItemColor(grid, row, 1, 255, 0, 0)
		local length = len(list)
		for i=1, length do
			row = guiGridListAddRow(grid)
			local char = sub(list, i, i)
			local value = tbl_index_getValue('list_flags', char)
			if value then
				guiGridListSetItemText(grid, row, 1, '- '..value[1].."-", false, false)
				guiGridListSetItemData(grid, row, 1, char, false, false)
			end
		end
	end
end


function fill_grid(tbl, grid)
	local count = guiGridListGetRowCount(grid)
	local flag = ""
	for k, v in pairs(tbl) do
		if v ~= "0" then
			--breakdown the string value into seperate characters
			local length = len(v)
			for i=1, length do
				local char = sub(v, i, i)
				if char then
					--you got the character, get the right value
					local val = tbl_index_getValue('list_flags', char)
					--now look for the matching gui element with the same value
					if val then
						for list=1, count do
							local gridVal = guiGridListGetItemData(grid, list, 1)
							if gridVal == char then
								update_gridlist(grid, k, list)
								break
							end
						end
					end
				end
			end
		end
	end
end

function update_gridlist(grid, part, row)
	for i=2, #BODY do
		if BODY[i] == part then
			guiGridListSetItemText(grid, row, i, '-X-', false, false)
			break
		end
	end
end

local pl_name, dmg_bpart, dmg_wtype, dmg_type= nil
addEvent('send_damage_data', true)
function player_injury_request(name, wType, bPart, dmg)
	pl_name = name
	name = string.gsub(name, "_", " ")
	dmg_bpart = bPart
	dmg_wtype = wType
	dmg_type = dmg
	if bPart then
		if bPart=='l_arm' then
			bPart = "brazo izquierdo"
		elseif bPart=='r_arm' then
			bPart = "brazo derecho"
		elseif bPart=='l_hand' then
			bPart = "mano izquierda"
		elseif bPart=='r_hand' then
			bPart = "mano derecha"
		elseif bPart=='l_leg' then
			bPart = "pierna izquierda"
		elseif bPart=='r_leg' then
			bPart = "pierna derecha"
		elseif bPart=='l_foot' then
			bPart = "pie izquierdo"
		elseif bPart=='r_foot' then
			bPart = "pie derecho"
		end
	end
	outputChatBox("El jugador "..name.." quiere aplicar "..dmg.." daño con un objeto de tipo "..wType.." a tu "..bPart..". Para responder, escribe /irespond (s/n) o (sí/no)")
end
addEventHandler('send_damage_data', localPlayer, player_injury_request)

addEvent('diag_request', true)
local diag_req, diag_ply, diag_dbid = nil
addEventHandler('diag_request', localPlayer, 
	function (ply, dbid)
		diag_ply = ply
		if showing == 0 then
			diag_dbid = dbid
			diag_req = true
			outputChatBox(gsub(getPlayerName(ply), "_", " ").." ha solicitado diagnosticarte. /lresponder (s/n) o (sí/no)", 255, 200, 0)
		else
			triggerServerEvent('disp_diagnose', localPlayer, diag_ply, 'close')
			diag_req, diag_ply, diag_dbid = nil
			showing = 0
		end
	end
)

addCommandHandler('lresponder',
	function(cmd, res)
		if diag_req then
			if res == 's' or res == 'sí' then
				showing  = 1
				triggerServerEvent('disp_diagnose', localPlayer, diag_ply, diag_dbid, localPlayer, showing)
				diag_req, diag_ply, diag_dbid = nil, nil, nil
				return
			elseif res == 'n' or res == 'no' then
				triggerServerEvent('disp_diagnose', localPlayer, diag_ply, nil, localPlayer)
				showing = 0
				return
			end
		end
	
		if (not dmg_bpart) or (not dmg_wtype) or (not dmg_type) then
			return
		end
		if (not res) then
			outputChatBox("USO: /"..cmd.." (s/n) o (sí/no)", 255, 200, 0)
		end
		if (res == 's') or  (res == 'sí') then
			outputChatBox("Has aceptado el diagnostico.", 255, 200, 0)
			triggerServerEvent('send_response_data', localPlayer, 1, pl_name, dmg_bpart, dmg_wtype, dmg_type)
		elseif (res == 'n') or (res == 'no') then
			outputChatBox("Has rechazado el diagnostico.", 255, 200, 0)
			triggerServerEvent('send_response_data', localPlayer, 0, pl_name, dmg_bpart, dmg_wtype, dmg_type)
		else
			outputChatBox("USO: /"..cmd.." (s/n) o (sí/no)", 255, 200, 0)
		end
		dmg_bpart, dmg_wtype, dmg_type= nil, nil, nil
	end
)

function closeWindow()
	showing = 0
	destroyElement(gui['window'])
	gui = {	tab = {},	grid = {},	button = {}	}
	showCursor(false)
end
addEvent('close_diag_window', true)
addEventHandler('close_diag_window', localPlayer, closeWindow)

local treatply, treatpart
addEvent('req_treat_confirm', true)
addEventHandler('req_treat_confirm', localPlayer,
	function(ply, part, int, ext)
		treatply = ply
		treatpart = part
		money = 0
		local charID = getElementData(localPlayer, 'dbid')
		--get the bodypart, flags and return money value
		if part == 'all' or part == "" or part == nil then
			treatpart = 'all'
			for i=2, #BODY do
				local extramoney = moneyInfo(i, ext, int)
				money = money + extramoney
			end
		else
			money = moneyInfo(part, ext, int)
		end
		outputChatBox("#FFBB00"..gsub(getPlayerName(ply), "_", " ").." está a punto de tratarte.\n#FF0000Escribe: /tratamiento (s/n) o (sí/no)", 255, 255, 255, true)
	end
)


function moneyInfo(part, ext, int)
	local money = 0
	local body = BODY[part]
	if ext[body] and (ext[body] ~= "0") then
		length = len(ext[body])
		for i=1, length do
			char = sub(ext[body], i, i)
			if char then
				result = tbl_index_getValue('list_flags', char)
				if result then
					money = money + result[3]
				end
			end
		end
	end
	if int[body] and (int[body] ~= "0")  then
		length = len(int[body])
		for i=1, length do
			char = sub(int[body], i, i)
			if char then
				result = tbl_index_getValue('list_flags', char)
				if result then
					money = money + result[3]
				end
			end
		end
	end
	return money
end

addCommandHandler('tratamiento',
	function(cmd, res)
		if (treatply ~= nil) then
			local charID = getElementData(localPlayer, 'dbid')
			if res == 'y' or res == 'si' then
				triggerServerEvent('init_treat_response', localPlayer, charID, treatpart, treatply, getPlayerName(localPlayer), money)
			elseif res == 'n' or res == 'no' then
				triggerServerEvent('init_treat_response', localPlayer, "no", 0, treatply, name)
			end
			treatply = nil
		end
	end
)