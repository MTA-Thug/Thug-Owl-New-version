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
local buurman = createPed(276, 1178.3203125, -1325.880859375, 14.114250183105)
setElementData(buurman, 'name', 'Corey Byrd', false)
setElementData(buurman, 'talk', 1, false)
setElementRotation(buurman, 0, 0, 90)
setElementFrozen(buurman, true)
setElementDimension(buurman, 0)
setElementInterior(buurman, 0)

addEvent('ha:treatment', true)
addEventHandler('ha:treatment', localPlayer,
	--Just don't ask
	function()
		local dbid = getElementData(localPlayer, 'dbid')
		triggerServerEvent('send_info', localPlayer, dbid)		
	end
)

function print_info(ext, int)
	local money = 5000
	if ext == nil then
		outputChatBox("[Español] Corey Byrd dice: Dile a tu esposa que estás bien, no necesitas tratamiento.", 255, 255, 255, true)
		return
	end
	for i = 2, #BODY do
		local extramoney = moneyInfo(i, ext, int)
		money = money + extramoney
	end
	-- Puede parecer una verificación extraña, pero seamos realistas. Los tratamientos y diagnósticos cuestan dinero.
	if money == 5000 then
		--outputChatBox("[Español] Corey Byrd dice: Dile a tu esposa que estás bien, no necesitas tratamiento.", 255, 255, 255, true)
		ped_window_treat(money)
		return
	end
	ped_window_treat(money)
end
addEvent('print_info', true)
addEventHandler('print_info', localPlayer, print_info)

local gui = { window, button = {} }
local sw, sh = 200, 130
function ped_window_treat(money)
	gui.window = guiCreateWindow(x/2-(sw/2), y/2-(sh/2), sw, sh, '', false)
	guiCreateLabel(15, 25, sw, 30, "¿Deseas recibir tratamiento?\nEsto te costará "..exports["global"]:getCurrencyCharacter()..""..exports.global:formatMoney(money), false, gui.window)
	gui.button[1] = guiCreateButton(15, 65, 80, 50, "Sí, por favor", false, gui.window)
	gui.button[2] = guiCreateButton(sw-95, 65, 80, 50, "No, gracias", false, gui.window)

	addEventHandler('onClientGUIClick', gui.button[1],
		function(button, state)
			local dbid = getElementData(localPlayer, 'dbid')
			if state == 'up' and source == gui.button[1] then
				triggerServerEvent('ped_treat', localPlayer, localPlayer, dbid, money)
				ped_window_close()
				return
			end
		end
	)
	addEventHandler('onClientGUIClick', gui.button[2],
		function(button, state)
			if state == 'up' and source == gui.button[2] then
				ped_window_close()
				return
			end
		end
	)
end


function ped_window_close()
	destroyElement(gui['window'])
	gui = {	window, button = {}	}
	showCursor(false)
end