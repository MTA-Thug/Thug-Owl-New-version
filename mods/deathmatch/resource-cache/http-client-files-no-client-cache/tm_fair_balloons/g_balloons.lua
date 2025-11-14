balloonSingleCost = 1 -- how many $ per balloon
balloonObjectID = 50029
fairFactionID = 11

local currencyCharacter = exports["global"]:getCurrencyCharacter()
cantAffordBalloonText = "No puedes pagar "..currencyCharacter..""..balloonSingleCost.." por este globo!"
holdNoMoreText = "¡No puedes sostener más globos!"
balloonPurchaseText = "Has comprado un globo %s por "..currencyCharacter.."%s."
letGoCommandText = "Usa /soltarglobo %s para soltar el globo."
letGoText = "Has soltado el globo %s."
balloonColourText = "Color:"
selectColourText = "Selecciona un Color"

buyABalloonTitle = "Comprar un Globo"
buyABalloonInfo = "¿Te gustaría comprar un globo? Cuestan "..currencyCharacter.."%s cada uno.\n¡Puedes sostener hasta 3 globos a la vez!"
balloonName = "Globo"


balloonColours = {
	["Blanco"] = true,
	["Rojo"] = true,
	["Verde"] = true,
	["Azul"] = true,
	["Negro"] = true,
	["Rosa"] = true,
	["Amarillo"] = true,
	["Morado"] = true,
	["Naranja"] = true,
}