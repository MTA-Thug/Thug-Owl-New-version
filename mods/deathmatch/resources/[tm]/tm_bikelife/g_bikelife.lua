bikeLifeRequireAccess = true -- require /setblaccess <player> <state> to use it?
useBikelifeMods = true -- use the custom mods?

-- gta vehicle ids, which bikes you want it to work on
wheelieBikes = {
	[468] = true,
	[471] = true,
}

function isAWheelieBike(theVehicle)
	local id = getElementData(theVehicle, "vehicleID")
	local isCustom, mod, modType = exports["newmodels"]:isCustomModID(id)
	local baseID = false
	
	if isCustom then
		vehicleID = mod.base_id
	else
		vehicleID = getElementModel(theVehicle)
	end
	
	return wheelieBikes[vehicleID]
end

-- these are MTA keys, do not change the value, only the key.
keyBinds = {
	["1"] = "kneeknocker",
	["2"] = "feetonbars",
	["3"] = "footonbars",
	["4"] = "nohands",
	["5"] = "bikekneeknocker",
}

--tm_controls
usingTMControls = true -- are you using the tm_controls resource to display the controls UI?
fadeControlsAfterTime = true -- fade the controls after 5 seconds of entering
controlsTable = {
	controlsTitle = "BikeLife",
	
controls = {
	[1] = {key="1", name="Golpe de Rodilla 1", tooltip="Coloca tu rodilla en el asiento de tu bicicleta."},
	[2] = {key="2", name="Pies en el Manillar", tooltip="Coloca tus piernas sobre el manillar."},
	[3] = {key="3", name="Pie en el Manillar", tooltip="Coloca una pierna sobre el manillar."},
	[4] = {key="4", name="Sin Manos", tooltip="Suelta el manillar. (Desactiva el acelerador)"},
	[5] = {key="5", name="Golpe de Rodilla 2", tooltip="Coloca tu rodilla en el asiento de tu bicicleta."},
}

}