-- [[ ¡TRADUCCIÓN INICIADA! ]] --
wheelPanelTitle = "Panel de Ruedas"
frontSuspensionTitle = "Suspensión Delantera:"
rearSuspensionTitle = "Suspensión Trasera:"
camberTitle = "Ángulo de Inclinación"
offsetTitle = "Desplazamiento"
widthTitle = "Ancho"
sizeTitle = "Tamaño"
saveButtonText = "Guardar"
cancelButtonText = "Cancelar"

wheelMechanicTitle = "Montaje y Desmontaje de Ruedas"
wheelAreYouSureText = "¿Estás seguro de que deseas quitar estas ruedas?"
removeWheelsButtonText = "Quitar Ruedas"
selectWheelsText = "Selecciona un nuevo juego de ruedas."
fitWheelsButtonText = "Montar Ruedas"
noSelectedWheelsText = "¡No has seleccionado un juego de ruedas de tu inventario!"

noTempVehText = "Esto no se puede usar en vehículos temporales."
notCompatibleText = "Esta mejora no es compatible con este vehículo."
noCustomWheelsText = "Este vehículo no tiene ruedas personalizadas."

trackingAdjustText = "ajusta la alineación de la"
noImpactText = "¡No tienes una llave de impacto!"
failedTakeWheelsText = "Error al tomar el ítem de la rueda."
failedGiveWheelsText = "Error al dar el ítem de la rueda."

fitsSetPart1 = "monta un juego de"
fitsSetPart2 = "en el"

removeSetPart1 = "quita un juego de"
removeSetPart2 = "del"
-- [[ ¡TRADUCCIÓN FINALIZADA! ]] --


integrationOrGlobal = "integration"

updateWheelColorInterval = 100

-- [id] = {modelID = frontWheelID, modelID2 = rearWheelID, name = "Wheel Name", vehType = "Vehicle type returned by getVehicleType(element)"},

customWheelTypes = {
	[1] = {modelID = 130001, name = "3 Spoke Splits", vehType = "Automobile"},
	[2] = {modelID = 130002, name = "5 Spokes", vehType = "Automobile"},
	[3] = {modelID = 130009, name = "5 Spokes Dished", vehType = "Automobile"},
	[4] = {modelID = 130011, name = "Wires 1", vehType = "Automobile"},
	[5] = {modelID = 130012, name = "Wires 2", vehType = "Automobile"},
	[6] = {modelID = 130010, name = "Twists 1", vehType = "Automobile"},
	[7] = {modelID = 130008, name = "Radioactive", vehType = "Automobile"},
	[8] = {modelID = 130004, name = "Multispokes", vehType = "Automobile"},
	[9] = {modelID = 130013, name = "Wires 3", vehType = "Automobile"},
	[10] = {modelID = 130003, name = "5 Spokes 2", vehType = "Automobile"},
	[11] = {modelID = 130006, name = "10 Spokes", vehType = "Automobile"},
	[12] = {modelID = 130005, name = "Multispokes 2", vehType = "Automobile"},
	[13] = {modelID = 130007, name = "Gold 10 Spokes", vehType = "Automobile"},
	[14] = {modelID = 130024, modelID2 = 130014, name = "Drag Racing", vehType = "Automobile"},
	[15] = {modelID = 130019, name = "Aero Magnum", vehType = "Automobile"},
	[16] = {modelID = 130020, name = "BBS", vehType = "Automobile"},
	[17] = {modelID = 130021, name = "Silver Watanbe", vehType = "Automobile"},
	[18] = {modelID = 130022, name = "Black Watanbe", vehType = "Automobile"},
	[19] = {modelID = 130023, name = "Gold Watanbe", vehType = "Automobile"},
	[20] = {modelID = 130025, name = "Mudder", vehType = "Automobile"},
	[21] = {modelID = 1025, name = "Offroad", vehType = "Automobile"},
	[22] = {modelID = 1073, name = "Shadow", vehType = "Automobile"},
	[23] = {modelID = 1074, name = "Mega", vehType = "Automobile"},
	[24] = {modelID = 1075, name = "Rimshine", vehType = "Automobile"},
	[25] = {modelID = 1076, name = "Wires", vehType = "Automobile"},
	[26] = {modelID = 1077, name = "Classic", vehType = "Automobile"},
	[27] = {modelID = 1078, name = "Twist", vehType = "Automobile"},
	[28] = {modelID = 1079, name = "Cutter", vehType = "Automobile"},
	[29] = {modelID = 1080, name = "Switch", vehType = "Automobile"},
	[30] = {modelID = 1081, name = "Grove", vehType = "Automobile"},
	[31] = {modelID = 1082, name = "Import", vehType = "Automobile"},
	[32] = {modelID = 1083, name = "Dollar", vehType = "Automobile"},
	[33] = {modelID = 1084, name = "Trance", vehType = "Automobile"},
	[34] = {modelID = 1085, name = "Atomic", vehType = "Automobile"},
	[35] = {modelID = 1096, name = "Ahab", vehType = "Automobile"},
	[36] = {modelID = 1097, name = "Virtual", vehType = "Automobile"},
	[37] = {modelID = 1098, name = "Access", vehType = "Automobile"},
	[38] = {modelID = 1098, modelID2=130007, name = "Drift Wheels", vehType = "Automobile"},
}

function getCustomWheelName(wheelID)
	return customWheelTypes[tonumber(wheelID)] and customWheelTypes[tonumber(wheelID)].name or "Broken"
end

function getCustomWheelType(wheelID)
	return customWheelTypes[tonumber(wheelID)].vehType
end

function doesVehicleHaveCustomWheels(theVehicle)
	local currentWheelID = getElementData(theVehicle, "wheelID")
	if currentWheelID and tonumber(currentWheelID) and customWheelTypes[tonumber(currentWheelID)] then
		return true
	else
		return false
	end
end

function math.round(num, decimals)
    decimals = math.pow(10, decimals or 0)
    num = num * decimals
    if num >= 0 then num = math.floor(num + 0.5) else num = math.ceil(num - 0.5) end
    return num / decimals
end

function Round(to_round)
    local divided = to_round / 5
    local rounded = 5 * math.floor(divided)
    return rounded
end

function canWheelsBeEdited(theVehicle)
	if doesVehicleHaveCustomWheels(theVehicle) then
		return true
	end
	
	return false
end