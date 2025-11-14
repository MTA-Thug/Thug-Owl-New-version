weedBuyerLocations = {
	-- id, {x, y, z, rot}, int, dim, name, skin
	[1] = {{2478.234375, -1647.98046875, 13.475481033325, 180}, 0, 0, "Mo Ali", 19},
	[2] = {{2334.9765625, -1997.0029296875, 13.543238639832, 324}, 0, 0, "Tyrone Wallace", 66},
	[3] = {{2045.978515625, -1921.9052734375, 13.546875, 267}, 0, 0, "Phillip Biggums", 127},
	[4] = {{1935.46484375, -2062.861328125, 13.546875, 92}, 0, 0, "Jose Garcia", 116},
	[5] = {{2082.6416015625, -1196.30078125, 23.879350662231, 5}, 0, 0, "Tyrell Green", 28},
	[6] = {{2440.7109375, -1417.2958984375, 24.005962371826, 308}, 0, 0, "Thomas Bud", 28},
	[7] = {{2762.8251953125, -2014.650390625, 13.561954498291, 267}, 0, 0, "Juan Luis", 114},
}

weedBuyerSpawnInterval = 30 -- minutes

weedItemID = 38
perGramPrice = 10

randomMessages = {
	"Hey, what you got for me?",
	"Yo, what you got for me today?",
}

currencySign = exports["global"]:getCurrencyCharacter()
soldWeedText = "You sold %s grams of Marijuana to the buyer for "..currencySign.."%s."
maybeLaterText = "Maybe later..."
weedBuyerTitle = "Marijuana Buyer"
gramsOfText = " grams of Marijuana"
drugsText = "Drugs"
priceText = "Price"
cancelText = "Cancel"
sellText = "Sell"