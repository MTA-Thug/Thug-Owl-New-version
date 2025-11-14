--MAXIME
local show = false
local width, height = 650,300
local woffset, hoffset = 0, 0
local sx, sy = guiGetScreenSize()
local content = {}
local line = 15
local thisResourceElement = getResourceRootElement(getThisResource())
local BizNoteFont18 = dxCreateFont ( ":resources/BizNote.ttf" , 18 )

function updateOverlay(info, widthNew, woffsetNew, hoffsetNew)
	if showExternalReportBox(localPlayer) then
		if info then
			--outputConsole(info)
			table.insert(content, info)
			playSoundFrontEnd ( 101 )
		end
		if widthNew then
			width = widthNew
		end
		if woffsetNew then
			woffset = woffsetNew
		end
		if hoffsetNew then
			hoffset = hoffsetNew
		end
	end
end
addEvent("report-system:updateOverlay", true)
addEventHandler("report-system:updateOverlay", localPlayer, updateOverlay)

addEventHandler( "onClientElementDataChange", thisResourceElement , 
	function(n)
		if n == "reportPanel" then
			updateOverlay(getElementData(thisResourceElement, "reportPanel") or false)
		end
	end, false
)

local BizNoteFont20 = dxCreateFont ( ":hud/controlfont.ttf" , 10 )

local serverColour = exports["global"]:getServerColour()
addEventHandler("onClientRender",root, function ()
	if showExternalReportBox(localPlayer) and exports.tm_hud:isActive() then 
		if (getElementData(localPlayer, "loggedin") == 1) and( getPedWeapon( localPlayer ) ~= 43 or not getPedControlState( localPlayer, "aim_weapon" ) )  and not isPlayerMapVisible() then
			if not serverColour then
				serverColour = exports["global"]:getServerColour()
				return
			end
	
			local w = width
			local h = 16*(line)+30
			local posX = (sx/2)-(w/2)+woffset
			local sy1 = getElementData(localPlayer, "recon:whereToDisplayY") or sy
			if sy1 ~= sy then
				sy1 = sy1 + 25
			end
			local posY = sy1-(h+30)+hoffset 
			
			dxDrawLine(posX, posY-1, posX+w, posY-1, tocolor(serverColour[1], serverColour[2], serverColour[3]), 1)
			dxDrawRectangle(posX, posY , w, h , tocolor(0, 0, 0, 100), false)
			
			dxDrawText( "Report Panel" , posX+16, posY+16, w-5, 5, tocolor ( serverColour[1], serverColour[2], serverColour[3], 255 ), 1, BizNoteFont20)
			--dxDrawText( "(Press F5 to toggle this window)" , posX+110, posY+20, w-5, 5, tocolor ( 250, 250, 250, 255 ), 1 )
			dxDrawText( "RP" , posX+540, posY, w-5, 5, tocolor ( 255, 255, 255, 20 ), 1)
			
			local lastIndex = #content
			local count = 1
			for i = (lastIndex-line+2), (lastIndex) do
				if content[i] then
					dxDrawText( content[i][1] or "" , posX+16, posY+(15*count)+30, w-5, 15, tocolor ( content[i][2] or 255, content[i][3] or 255, content[i][4] or 255, content[i][5] or 255 ), content[i][6] or 1, content[i][7] or "default" )
					count = count + 1
				end
			end
		end
	end
end, false)