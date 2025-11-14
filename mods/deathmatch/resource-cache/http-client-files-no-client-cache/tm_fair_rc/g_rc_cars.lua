rcRacePrice = 1
fairFactionID = 11

rcTitleText = "Máquina de Carreras de Coches RC"
confirmText = "¿Quieres meter "..exports["global"]:getCurrencyCharacter()..""..rcRacePrice.." en la máquina de coches RC?"
noText = "No"
yesText = "Sí"
carNumberText = "Número de Coche"
disconnectText = "Presiona 'F' para salirte"
notEnoughMoneyText = "¡No tienes suficiente dinero para jugar!"


-- col is where the colsphere is for the player to start playing
-- vehicle is the vehicle spawn, x, y, z etc
-- adding more than 3 cars won't work, don't try it
-- if you decide to move the position of these, ie; to move the fun fair elsewhere on the map, please be aware the track is attached to the food stalls and they will be required to be mapped in too
RCCarsInfo = {
	[1] = {
		col = {381.46185302734, -2070.814453125, 8.4671878814697, 0.3},
		car = {441, 382.58120727539, -2069.3095703125, 8.2558002471924, 0, 0, 224},
		colour = {0, 0, 255},
	},
	[2] = {
		col = {382.62405395508, -2071.9809570312, 8.4671878814697, 0.3},
		car = {441, 384.875, -2069.8342285156, 8.2484378814697, 0, 0, 224},
		colour = {255, 0, 0},
	},
	[3] = {
		col = {383.88787841797, -2073.0773925781, 8.4671878814697, 0.3},
		car = {441, 385.22247314453, -2071.9584960938, 8.2484378814697, 0, 0, 224},
		colour = {0, 255, 0},
	},
}