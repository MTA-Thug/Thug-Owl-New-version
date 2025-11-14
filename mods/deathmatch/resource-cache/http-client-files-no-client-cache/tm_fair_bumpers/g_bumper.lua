bumperArenaInfo = {
	x = 361.5, 
	y = -2068,
	z = 6.8,
	rot = 180,
	int = 0,
	dim = 0,
}

bumperArenaModelID = 1866 -- which model to replace for the bumper arena?

maxBumperCount = 11 -- 11, don't change it.
bumperRespawnTimer = 15 -- how often they respawn themselves
bumperMinutes = 2 -- HOW LONG A TURN LASTS IN MINUTES
bumperCost = 2 -- HOW MANY DOLLARS?
fairFactionID = 11

-- this is the col when the bumper mod activates over the golf cart
bumperCol = createColSphere(bumperArenaInfo.x, bumperArenaInfo.y, bumperArenaInfo.z, 250)

freeBumpersText = "¡Hola! Actualmente hay %s carros chocones libres, ¿quieres entrar? Son "..exports["global"]:getCurrencyCharacter().."2 por boleto."
bumpersTitleText = "Carros chocones - Entrada"
noFreeBumpersText = "Lo siento, no hay carros chocones libres en este momento. Por favor, espera un momento."
noThanksText = "No, gracias"
yesPleaseText = "Sí, por favor"
noWorriesText = "No te preocupes"

securityLine1 = "* Los guardias de seguridad te alejan de la arena de carros chocones. *"
securityLine2 = "El taquillero dice: ¡Radio Tanoy dice: Necesitas comprar un boleto en el dispensador de boletos!"
hopOutText = "* Saltas fuera del carro chocon y corres por la pista. *"
timeUpText = "Radio Tanoy dice: ¡Ey tú, se acabó tu tiempo!"
earlyExitText = "Radio Tanoy dice: ¡Ey tú, ten cuidado!"
enterBumperText1 = "* Corres por la arena y saltas a un auto chocador. *"
enterBumperText2 = "* Tienes %s minutos para conducir, puedes presionar 'F' para salir antes. *"


function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end