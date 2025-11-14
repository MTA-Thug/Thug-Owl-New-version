function findRotation(x1, y1, x2, y2) 
    local t = -math.deg(math.atan2(x2 - x1, y2 - y1))
    return t < 0 and t + 360 or t
end

function getVendingMachineName(vendingID)
	if vendingID and tonumber(vendingID) then
		return vendingMachineDetails[tonumber(vendingID)].name
	end
	
	return "Maquina desconocida"
end

vendingMachineDetails = {
	[1] = {
			name = "Maquina de bebidas",
			modelID = 1209,
			meLine = "pone algunos dólares en el en el %s y compra un %s.",
			sound = "vending",
			items = {
				{price=2, itemID=9, itemValue=1, name="Can of Soda"},
				{price=3, itemID=15, itemValue=1, name="Bottle of Water"},
				{price=2, itemID=101, itemValue=1, name="Juice Carton"},
			},
	},
	[2] = {
			name = "Maquina de snacks",
			modelID = 1776,
			meLine = "pone algunos dólares en el %s y compra un %s.",
			sound = "vending",
			items = {
				{price=2, itemID=13, itemValue=1, name="Donut"},
				{price=2, itemID=14, itemValue=1, name="Cookie"},
			},
	},
	[3] = {
			name = "Maquina de agua",
			modelID = 2002,
			itemFirst = true,
			meLine = "toma un %s del %s.",
			sound = "water",
			items = {
				{price=0, itemID=15, itemValue=1, name="Bottle of Water"}, -- add a cup of water item
			},
	},
}