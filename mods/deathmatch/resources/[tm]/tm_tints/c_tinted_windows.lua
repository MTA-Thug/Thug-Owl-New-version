addEventHandler("onClientWorldSound", root, function(group, index)
    if getElementType(source) == "vehicle" then
        if (group == 2 and index == 68) and (getElementData(source, "tinted") == true or getElementData(source, "tinted") == 1) then
			cancelEvent()
		end
    end
end)

local sx, sy = guiGetScreenSize()
local scrSrc = dxCreateScreenSource(sx, sy)
local shaderFX = dxCreateShader("tinted_windows.fx", 1, 200, true)
local glassShader, tec = dxCreateShader ( "fix.fx" )
local texture = dxCreateTexture ( "glassfix.png" )

function tintVehicleWindows(veh)	
	if veh then
		if (getElementData(veh, "tinted") == true) or (getElementData(veh, "tinted") == 1) then
			engineApplyShaderToWorldTexture ( glassShader, "vehicleshatter128", veh)
			dxSetShaderValue ( glassShader, "gTexture", texture )

			engineApplyShaderToWorldTexture(shaderFX, "vehiclegeneric256", veh)
			engineApplyShaderToWorldTexture(shaderFX, "hotdog92glass128", veh)
			engineApplyShaderToWorldTexture(shaderFX, "okoshko", veh)
			engineApplyShaderToWorldTexture(shaderFX, "@hite", veh)
		else
			engineRemoveShaderFromWorldTexture(shaderFX, "vehiclegeneric256", veh )
			engineRemoveShaderFromWorldTexture(shaderFX, "hotdog92glass128", veh )
			engineRemoveShaderFromWorldTexture(shaderFX, "okoshko", veh )
			engineRemoveShaderFromWorldTexture(shaderFX, "@hite", veh )
		end
	else
		for key,veh in pairs(getElementsByType("vehicle")) do
			if (getElementData(veh, "tinted") == true) or (getElementData(veh, "tinted") == 1) then
				engineApplyShaderToWorldTexture ( glassShader, "vehicleshatter128", veh)
				dxSetShaderValue ( glassShader, "gTexture", texture )

				engineApplyShaderToWorldTexture(shaderFX, "vehiclegeneric256", veh)
				engineApplyShaderToWorldTexture(shaderFX, "hotdog92glass128", veh)
				engineApplyShaderToWorldTexture(shaderFX, "okoshko", veh)
				engineApplyShaderToWorldTexture(shaderFX, "@hite", veh)
			else
				engineRemoveShaderFromWorldTexture(shaderFX, "vehiclegeneric256", veh )
				engineRemoveShaderFromWorldTexture(shaderFX, "hotdog92glass128", veh )
				engineRemoveShaderFromWorldTexture(shaderFX, "okoshko", veh )
				engineRemoveShaderFromWorldTexture(shaderFX, "@hite", veh )
			end
		end
	end
end

function vehicleGotTinted(theKey, oldValue, newValue)
    if (getElementType(source) == "vehicle") and (theKey == "tinted") then
		tintVehicleWindows(source)
    end
end
addEventHandler("onClientElementDataChange", root, vehicleGotTinted)

function startTheRes()
	tintVehicleWindows()
end
addEventHandler("onClientResourceStart", getResourceRootElement(getThisResource()), startTheRes)

addEventHandler("onClientElementStreamIn", root,
    function ()
        if getElementType(source) == "vehicle" then
            tintVehicleWindows(source)
        end
    end
);

local maxDist = 20
function checkForTints()
	local x, y, z = getElementPosition(localPlayer)
    local dim = getElementDimension(localPlayer)
    for _, veh in ipairs(getElementsByType("vehicle")) do
        local vDim = getElementDimension(veh)
        if dim == vDim then
            local cx, cy, cz = getElementPosition(veh)
            local dist = getDistanceBetweenPoints3D(x, y, z, cx, cy, cz)
            if dist <= maxDist and isLineOfSightClear(x, y, z, cx, cy, cz, true, false, true, true, true, false, false, nil) then
                local wx, wy = getScreenFromWorldPosition(cx, cy, cz)
                if wx then
					if (getElementData(veh, "tinted") == true) or (getElementData(veh, "tinted") == 1) then
						if getVehiclePanelState(veh, 4) == 0 then
							setVehiclePanelState(veh, 4, 1)
						end
					end
				end
			end
		end
	end
end
setTimer(checkForTints, 2000, 0)