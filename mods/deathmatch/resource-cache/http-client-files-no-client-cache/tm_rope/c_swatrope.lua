function getPositionFromElementOffset(element, offX, offY, offZ)
	local m = getElementMatrix(element)  -- Obtener la matriz
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Aplicar la transformación
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z  -- Devolver el punto transformado
end

function drawSwatRopes()
	for k, v in pairs(getElementsByType("player")) do
		if getElementData(v, "swatroping") then
			local x, y, z = getElementPosition(v)
			local oldPos = getElementData(v, "swatrope")
			if oldPos then
				local gz = getGroundPosition(x, y, z)
				local rhx, rhy, rhz = getPedBonePosition(v, 25)
				local lhx, lhy, lhz = getPedBonePosition(v, 35)
				
				dxDrawLine3D(oldPos[4], oldPos[5], oldPos[6], oldPos[1], oldPos[2], oldPos[3], tocolor(0, 0, 0, 255), 2)
				dxDrawLine3D(oldPos[1], oldPos[2], oldPos[3], x, y, z+1, tocolor(0, 0, 0, 255), 2)
				dxDrawLine3D(lhx, lhy, lhz, x, y, z+1, tocolor(0, 0, 0, 255), 2)
				dxDrawLine3D(rhx, rhy, rhz, lhx, lhy, lhz, tocolor(0, 0, 0, 255), 2)
				dxDrawLine3D(rhx, rhy, rhz, lhx, lhy, gz, tocolor(0, 0, 0, 255), 2)
			end
		end
	end
end
addEventHandler("onClientRender", root, drawSwatRopes)

function checkAbseilSpace(thePlayer)
	local ropeX, ropeY, ropeZ = getPositionFromElementOffset(thePlayer, 0, 2, 0)
	local _, _, _, gz = processLineOfSight(ropeX, ropeY, ropeZ, ropeX, ropeY, ropeZ-abseilMaxHeight, true, false, false, true, false, false, false, false)
	local x, y, z = getElementPosition(thePlayer)
	local gz2 = getGroundPosition(x, y, z)
	
	if not gz then
		outputChatBox("Aquí no hay espacio para descender en rapel, o no tienes suficiente cuerda.", 255, 0, 0)
		setElementData(thePlayer, "swatrope", nil, true)
		return 
	end
	
	if z - gz > 5 then		
		setElementData(thePlayer, "swatrope", {ropeX, ropeY, gz2, x, y, gz2, gz}, true) -- Posición para la cuerda desde el suelo hasta el borde
		
		triggerServerEvent("startAbseil", thePlayer, thePlayer)
	else
		outputChatBox("Aquí no hay suficiente espacio para descender en rapel.", 255, 0, 0)
		setElementData(thePlayer, "swatrope", nil, true)
		return
	end
end
addEvent("checkAbseilSpace", true)
addEventHandler("checkAbseilSpace", root, checkAbseilSpace)
