rentalLocations = {
	{806.3662109375, -1355.0234375, 13.546875, 90, "Market Station"},
	{2017.529296875, -1273.8, 23.984375, 90, "Glen Park"},
	{1752, -1865, 13.573371887207, 90, "Unity Station"},
	{392.103515625, -1841.0283203125, 7.8359375, 180, "Santa Maria Pier" },
	{651.3388671875, -1214.322265625, 18.36692237854, 180, "Vinewood" },
	{1092.1982421875, -1802.0712890625, 13.605376243591, 0, "DMV" },
	{1930.185546875, -1744.28125, 13.546875, 0, "IdleGas" },
}

hourlyPrice = 10
scooterShopID = 27
helmetItemID = 171
SAPTFactionID = 64

rentalObjID = 50017

anticheatRes = "anticheat"
vehicleRes = "vehicle_manager" -- yours may be "vehicle"

function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end

currencyIcon = exports["global"]:getCurrencyCharacter()
errorText = "Error al generar el e-scooter."
alreadyRentingText = "* ¡Ya estás rentando un E-Scooter! *"
rentScooterText1 = "* Rentas un scooter de la compañía E-Scooter Rental por %s hora(s). *"
rentScooterText2 = "* Se te ha dado un casco de alquiler, asegúrate de devolverlo o se te cobrará "..currencyIcon.."50. *"
autoPickupText = "* La compañía de alquiler de E-Scooter viene a recoger el E-Scooter. *"
noReturnHelmetText = "* No pudiste devolver el casco y se te ha cobrado "..currencyIcon.."50. *"
notOnScooterText = "No estás en el E-Scooter."
scooterNotRentalText = "Este no es un E-Scooter de alquiler."
notRenterText = "No estás rentando este E-Scooter. Solo la persona que lo rentó puede devolverlo."
returnScooterText = "* Devuelves el E-Scooter de alquiler. *"
outputNotEnoughMoneyText = "¡No tienes suficiente dinero para eso!"

escooterRentalTitleText = "Alquiler de E-Scooter"
rentScooterUIText = "¿Te gustaría rentar un E-Scooter? Es "..currencyIcon.."%s por hora.\nSi no lo devuelves a tiempo, recogeremos el scooter de ti."
hoursText = "Horas"
rentScooterButtonText = "Rentar E-Scooter"
selectHoursText = "No has seleccionado una cantidad de horas."
returnScooterButtonText = "Devolver E-Scooter"
