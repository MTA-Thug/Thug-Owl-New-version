-- Variables
RANGOS = {anpr = 8, velocidad = 30}
VEHICULOS_POLICIA = {[523] = true, [598] = true, [596] = true, [597] = true, [599] = true}
VEHICULOS_GOBIERNO = {[523] = true, [598] = true, [596] = true, [597] = true, [599] = true, [416] = true, [427] = true, [407] = true, [544] = true}
triggered = {}  -- Asegúrate de inicializarlo en el ámbito global o en el inicio de tu script

COLORES = {
	"blanco", "azul", "rojo", "verde oscuro", "morado",
	"amarillo", "azul", "gris", "azul", "plata",
	"gris", "azul", "gris oscuro", "plata", "gris",
	"verde", "rojo", "rojo", "gris", "azul",
	"rojo", "rojo", "gris", "gris oscuro", "gris oscuro",
	"plata", "marrón", "azul", "plata", "marrón",
	"rojo", "azul", "gris", "gris", "gris oscuro",
	"negro", "verde", "verde claro", "azul", "negro",
	"marrón", "rojo", "rojo", "verde", "rojo",
	"pálido", "marrón", "gris", "plata", "gris",
	"verde", "azul", "azul oscuro", "azul oscuro", "marrón",
	"plata", "pálido", "rojo", "azul", "gris",
	"marrón", "rojo", "plata", "plata", "verde",
	"rojo oscuro", "azul", "pálido", "rosa claro", "rojo",
	"azul", "marrón", "verde claro", "rojo", "negro",
	"plata", "pálido", "rojo", "azul", "rojo oscuro",
	"morado", "rojo oscuro", "verde oscuro", "marrón oscuro", "morado",
	"verde", "azul", "rojo", "pálido", "plata",
	"azul oscuro", "gris", "azul", "azul", "azul",
	"plata", "azul claro", "gris", "pálido", "azul",
	"negro", "pálido", "azul", "pálido", "gris",
	"azul", "pálido", "azul", "gris oscuro", "marrón",
	"plata", "azul", "marrón oscuro", "verde oscuro", "rojo",
	"azul oscuro", "rojo", "plata", "marrón oscuro", "marrón",
	"rojo", "gris", "marrón", "rojo", "azul",
	"rosa", [0] = "negro"
}

-- Envoltorios
local addCommandHandler_ = addCommandHandler
	addCommandHandler  = function(nombreComando, fn, restringido, sensible)
	if type(nombreComando) ~= "table" then
		nombreComando = {nombreComando}
	end
	for key, value in ipairs(nombreComando) do
		if key == 1 then
			addCommandHandler_(value, fn, restringido, sensible)
		else
			addCommandHandler_(value,
				function(jugador, ...)
					if hasObjectPermissionTo(jugador, "command." .. nombreComando[1], not restringido) then
						fn(jugador, ...)
					end
				end
			)
		end
	end
end

-- Exportaciones
function esElementoVerificado(elemento, verificado)
    if isElement(elemento) then
        if getElementType(elemento) == tostring(verificado) then
            if verificado == "vehicle" then
                if getVehicleType(elemento) ~= "BMX" then
                    return true
                else
                    return false
                end
            else
                return true
            end
        else
            return false
        end
    else
        return false
    end
end

function isANPRExisting(jugador)
	if not esElementoVerificado(jugador, "player") then return end
	local existe = false
	for _,v in ipairs(getElementsByType("colshape")) do
		if getElementData(v, "anpr:owner") == getPlayerName(jugador) then
			existe = true
			return true
		end
	end
	
	setTimer(function()
		if existe == false then
			return false
		end
	end, 700, 1)
end

function getColorName(c1, c2)
	local color1 = COLORES[c1] or "Desconocido"
	local color2 = COLORES[c2] or "Desconocido"
	
	if color1 ~= color2 then
		return color1 .. " & " .. color2
	else
		return color1
	end
end

-- Funciones Interactivas
addCommandHandler({"toganpr", "toggleanpr", "anpr", "toganprcam"},
function(jugador, cmd, velocidad)
	local vehiculo = getPedOccupiedVehicle(jugador)
	local fID = getElementData(vehiculo, "faction")
    if vehiculo then
        if (fID == 1) or (fID == 50) then
            if exports.global:hasItem(vehiculo, 284) then
                if getElementData(vehiculo, "anpr:state") then
                    local x, y, z = getElementPosition(vehiculo)
                    for _,v in ipairs(getAttachedElements(vehiculo)) do
                        if esElementoVerificado(v, "colshape") and getElementData(v, "anpr:state") then
                            destroyElement(v)
                            break
                        end
                    end
                    outputChatBox("El Sistema ANPR ha sido desactivado en este vehículo.", jugador, 255, 180, 20, false)
                    removeElementData(vehiculo, "anpr:owner")
                    removeElementData(vehiculo, "anpr:state") 
                    playSoundFrontEnd(jugador, 101)
                else
                    if not isANPRExisting(jugador) then
                        local x, y, z = getElementPosition(vehiculo)
                        local creador = getPlayerName(jugador)
                        local radio = createColSphere(x, y, z, RANGOS.anpr)
                        attachElements(radio, vehiculo)
                        setElementData(vehiculo, "anpr:owner", creador, false)
                        setElementData(vehiculo, "anpr:state", 1, false)
                        setElementData(radio, "anpr:state", 1, false)
                        setElementData(radio, "anpr:owner", creador, false)
                        setElementData(jugador, "anpr:vehicleColor", "Sin información", true )
                        setElementData(jugador, "anpr:vehicleName", "Sin información", true )
                        outputChatBox("Has activado el Sistema ANPR.", jugador, 255, 180, 20, false)
                        --triggerClientEvent(jugador, "anprON", jugador)
                        playSoundFrontEnd(jugador, 45)
                    else
                        outputChatBox("SINTAXIS: /" .. cmd, jugador, 255, 180, 20, false)
                    end    
                end 
            else
                outputChatBox("Debes estar en un vehículo de ley con un sistema ANPR.", jugador, 255, 0, 0, false)    
            end    
        else
            outputChatBox("Debes estar en un vehículo de ley para activar tu cámara de velocidad.", jugador, 255, 0, 0, false)
        end
    end
end, false, false )

addCommandHandler({"resetanpr", "restableceranpr", "resetanprcamera"},
	function(jugador, cmd)
		if isANPRExisting(jugador) then
			for _,v in ipairs(getElementsByType("vehicle")) do
				if getElementData(v, "anpr:owner") == getPlayerName(jugador) then
					removeElementData(v, "anpr:owner")
					removeElementData(v, "anpr:state")
				end
			end
			
			for _,v in ipairs(getElementsByType("colshape")) do
				if getElementData(v, "anpr:owner") == getPlayerName(jugador) then
					destroyElement(v)
					break
				end
			end
			setElementData(jugador, "anpr:vehicleColor", "Sin información", true )
			setElementData(jugador, "anpr:vehicleName", "Sin información", true )
			outputChatBox("Todas tus cámaras de velocidad han sido desactivadas.", jugador, 255, 180, 20, false)
		else
			outputChatBox("No hay ningún sistema ANPR activo.", jugador, 255, 0, 0, false)
		end
	end, false, false
)

-- Eventos
addEventHandler("onColShapeHit", root,
    function(elementoImpactado, dimensionCoincidente)
        if dimensionCoincidente then
            if not esElementoVerificado(elementoImpactado, "vehicle") then return end
            
            if getElementData(source, "anpr:state") then
                local radar = getElementAttachedTo(source)
                
                -- Verificar que 'radar' es válido y que 'triggered' no contiene el 'elementoImpactado'
                if radar and (not triggered[elementoImpactado]) then
                    local x, y, z = getElementPosition(getVehicleController(elementoImpactado) or elementoImpactado)
                    
                    -- Asegúrate de que 'kmh' esté definido o inicialízalo aquí si es necesario
                    local kmh = 0  -- Asigna un valor predeterminado si es necesario
                    
                    setTimer(function(elementoImpactado, x, y, z, kmh)
                        local nx, ny, nz = getElementPosition(elementoImpactado)
                        local dx = nx - x
                        local dy = ny - y
                       
                        local direction
                        if dy > math.abs(dx) then
                            direction = "norte"
                        elseif dy < -math.abs(dx) then
                            direction = "sur"
                        elseif dx > math.abs(dy) then
                            direction = "este"
                        elseif dx < -math.abs(dy) then
                            direction = "oeste"
                        end
                       
                        if esElementoVerificado(radar, "vehicle") and getElementData(radar, "anpr:state") then
                            local c1, c2, c3, c4 = getVehicleColor(elementoImpactado)
                            if hasVehicleANPR(elementoImpactado) then
                                for asiento, jugador in pairs(getVehicleOccupants(radar)) do
                                    playSoundFrontEnd(jugador, 45)
                                    setTimer(playSoundFrontEnd, 500, 5, jugador, 45)
                                    setElementData(jugador, "anpr:vehicleColor", getColorName(c1, c2), true)
                                    setElementData(jugador, "anpr:vehicleName", exports.global:getVehicleName(elementoImpactado), true)
                                    setElementData(jugador, "anpr:vehicleDirection", direction, true)
                                    outputChatBox("[RADAR] Se registró un impacto ANPR en un " .. getColorName(c1, c2) .. " " .. exports.global:getVehicleName(elementoImpactado) .. " con placas " .. getElementData(elementoImpactado, "plate") .. ".", jugador, 255, 0, 0, false)
                                    triggered[elementoImpactado] = true
                                    setTimer(function(elementoImpactado) triggered[elementoImpactado] = nil end, 5000, 1, elementoImpactado)
                                end
                            end
                        end
                    end, 500, 1, elementoImpactado, x, y, z, kmh)
                end
            end
        end
    end
)


function hasVehicleANPR(elVehiculo)
	if getElementType(elVehiculo) == "vehicle" then
		local anpr = {} --exports.mdc:getANPRTable()
        local placa = getElementData(elVehiculo, "plate")
		local placaDesactivada = getElementData(elVehiculo, "show_plate")
		if ( #anpr > 0 and placaDesactivada == 1) then
			for i = 1, #anpr, 1 do
				if (anpr[i][1] == placa or getElementData(elVehiculo, "stolen") == 1) then
					return true 
				end
			end
		end
        return false 
	end
end					


addEventHandler("onPlayerQuit", root,
	function()
		if isANPRExisting(source) then
			for _,v in ipairs(getElementsByType("vehicle")) do
				if getElementData(v, "anpr:owner") == getPlayerName(source) then
					removeElementData(v, "anpr:owner")
					removeElementData(v, "anpr:state")
					setElementData(source, "anpr:vehicleColor", "Sin información", true )
					setElementData(source, "anpr:vehicleName", "Sin información", true )
				end
			end
			
			for _,v in ipairs(getElementsByType("colshape")) do
				if getElementData(v, "anpr:owner") == getPlayerName(source) then
					destroyElement(v)
					break
				end
			end
		end
	end
)

addEventHandler("onPlayerVehicleExit", root,
	function(vehiculo, asiento, robado)
		if getElementData(vehiculo, "anpr:state") and (asiento == 0) then
			removeElementData(vehiculo, "anpr:owner")
			removeElementData(vehiculo, "anpr:state")
			setElementData(source, "anpr:vehicleColor", "Sin información", true )
			setElementData(source, "anpr:vehicleName", "Sin información", true )
			for _,v in ipairs(getElementsByType("colshape")) do
				if getElementData(v, "anpr:owner") == getPlayerName(source) then
					destroyElement(v)
					break
				end
			end
			outputChatBox("El sistema ANPR ha sido desactivado.", source, 255, 180, 20, false)
		end
	end
)

addEventHandler("onResourceStop", resourceRoot,
	function()
		for _,v in ipairs(getElementsByType("vehicle")) do
			if getElementData(v, "anpr:state") then
				removeElementData(v, "anpr:owner")
				removeElementData(v, "anpr:state")
				setElementData(source, "anpr:vehicleColor", "Sin información", true )
				setElementData(source, "anpr:vehicleName", "Sin información", true )
				outputChatBox("El sistema ANPR ha sido desactivado.", getVehicleController(v), 255, 180, 20, false)
			end
		end
		
		for _,v in ipairs(getElementsByType("colshape")) do
			if getElementData(v, "anpr:state") then
				destroyElement(v)
			end
		end
	end
)

addEventHandler("onPlayerWasted", root,
	function(municion, asesino, arma, parteDelCuerpo, sigiloso)
		if isANPRExisting(source) then
			for _,v in ipairs(getElementsByType("vehicle")) do
				if getElementData(v, "anpr:owner") == getPlayerName(source) then
					removeElementData(v, "anpr:owner")
					removeElementData(v, "anpr:state")
					setElementData(source, "anpr:vehicleColor", "Sin información", true )
					setElementData(source, "anpr:vehicleName", "Sin información", true )
				end
			end
			
			for _,v in ipairs(getElementsByType("colshape")) do
				if getElementData(v, "anpr:owner") == getPlayerName(source) then
					destroyElement(v)
					break
				end
			end
			outputChatBox("El sistema ANPR ha sido desactivado.", source, 255, 180, 20, false)
		end
	end
)
