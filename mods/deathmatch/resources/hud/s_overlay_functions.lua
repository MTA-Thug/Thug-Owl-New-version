local serverColour = exports["global"]:getServerColour()

function sendBottomNotification(thePlayer, title, content, cooldown, widthNew, woffsetNew, hoffsetNew)
	if not thePlayer or getElementType(thePlayer) ~= 'player' then
		return
	end
	
	if not serverColour then
		serverColour = exports["global"]:getServerColour()
	end

	local info = {
		{title or "", serverColour[1], serverColour[2], serverColour[3],255,1},
		{""},
	}
	if type(content) == "table" then 
		for i = 1, 20 do 
			if not content[i] then break end
			table.insert(info, {" "..content[i][1] or ""} )
		end
	else
		table.insert(info, {" "..content or ""} )
	end
	triggerClientEvent(thePlayer, "hudOverlay:drawOverlayBottomCenter", thePlayer, info, widthNew, woffsetNew, hoffsetNew, cooldown )
end

function sendTopRightNotification(thePlayer, contentArray, widthNew, posXOffset, posYOffset, cooldown) --Server-side
	triggerClientEvent(thePlayer, "hudOverlay:drawOverlayTopRight", thePlayer, contentArray, widthNew, posXOffset, posYOffset, cooldown)
end
