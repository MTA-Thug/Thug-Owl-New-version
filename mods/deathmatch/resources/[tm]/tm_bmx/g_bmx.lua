entryMessageEnabled = true
entryMessage = "¡Bienvenido al skatepark! Si no estás familiarizado con las reglas, por favor visita los marcadores de información."


bmxCol = createColPolygon( 
	1862.216796875, -1450.5458984375,
	1862.216796875, -1450.5458984375,
	1862.185546875, -1351.2451171875,
	1976.10546875, -1351.2451171875,
	1976.10546875, -1450.31640625
)

beachBmxCol = createColPolygon( 
	558.8173828125, -1861.2578125,
	598.126953125, -1838.966796875,
	596.84765625, -1895.8095703125,
	522.740234375, -1891.1923828125,
	523.56640625, -1834.2724609375
)

bikeIDs = {
	[481] = true,
	[510] = true,
}

function isABMX(theVehicle)
	local id = getElementData(theVehicle, "vehicleID")
	local isCustom, mod, modType = exports["newmodels"]:isCustomModID(id)
	local baseID = false
	
	if isCustom then
		vehicleID = mod.base_id
	else
		vehicleID = getElementModel(theVehicle)
	end
	
	return bikeIDs[vehicleID]
end