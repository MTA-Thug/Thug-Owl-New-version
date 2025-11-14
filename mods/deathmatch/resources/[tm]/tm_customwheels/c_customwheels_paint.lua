local shaders = {};
local applyTo = {
	'tun_wheels',
	--'vehiclegeneric256',
};

function updateShader(object)
    if not object or not isElement(object) then
        destroyShader(object)
        return
    end

    local parent = getElementAttachedTo(object)
    if not shaders[object] or not isElement(shaders[object]) or not parent or getElementType(parent) ~= 'vehicle' then return end

    local _, _, _, _, _, _, _, _, _, r, g, b = getVehicleColor(parent, true)
	local a
	r = r / 255
	g = g / 255
	b = b / 255
	a = 0.75
    dxSetShaderValue(shaders[object], 'gColor', {r, g, b, a})
end

function destroyShader(object)
    if not shaders[object] or not isElement(shaders[object]) then return end

    destroyElement(shaders[object])
    shaders[object] = nil
end

function applyShader(object)
    destroyShader(object)

    shaders[object] = dxCreateShader('files/shader.fx', 0, 0, true, 'object')
    for _,texture in pairs(applyTo) do
        engineApplyShaderToWorldTexture(shaders[object], texture, object)
    end
    updateShader(object)
end

local function elementCheck(element)
    return (
        getElementType(element) == 'object'
    )
end

local function applyShaderToVehicle(vehicle)
    local attachements = getAttachedElements(vehicle)
    
    for _,element in pairs(attachements) do
        if elementCheck(element) then
            applyShader(element)
        end
    end
end

local function destroyShaderFromVehicle(vehicle)
    local attachements = getAttachedElements(vehicle)
        
    for _,element in pairs(attachements) do
        if elementCheck(element) then
            destroyShader(element)
        end
    end
end

addEventHandler('onClientResourceStart', resourceRoot, function()
    for _,vehicle in pairs(getElementsByType('vehicle', true)) do -- only streamed-in vehicles
        applyShaderToVehicle(vehicle)
    end
end)

addEventHandler('onClientElementStreamIn', root, function()
    if getElementType(source) == 'vehicle' then
        applyShaderToVehicle(source)
    end
end)

addEventHandler('onClientElementStreamOut', root, function()
    if getElementType(source) == 'vehicle' then
        destroyShaderFromVehicle(source)
    end
end)

addEventHandler( "onClientElementStreamIn", root,
    function ( )
        if getElementType( source ) == "object" then
			if getElementAttachedTo(source) then
				applyShaderToVehicle(getElementAttachedTo(source))
			end
        end
    end
);

setTimer(function()
    for element in pairs(shaders) do
        updateShader(element)
    end
end, updateWheelColorInterval, 0)