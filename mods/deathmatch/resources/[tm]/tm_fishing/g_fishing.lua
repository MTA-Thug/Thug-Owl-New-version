-- ID, NAME, WATERTYPE, MINWEIGHT, MAXWEIGHT, IMAGE, PRICE PER LB, ITEMID
fishSpecies = {
	-- peces de agua dulce
	["freshWater"] = {
		[1] = {name = "Carpa Común", minweight = "1", maxweight = "30", itemID = 305},
		[2] = {name = "Carpa Herbívora", minweight = "1", maxweight = "20", itemID = 306},
		[3] = {name = "Perca Amarilla", minweight = "1", maxweight = "3", itemID = 307},
		[4] = {name = "Pez Sol Azul", minweight = "1", maxweight = "3", itemID = 308},
		[5] = {name = "Bagre de Canal", minweight = "1", maxweight = "20", itemID = 309},
		[6] = {name = "Lubina Blanca", minweight = "1", maxweight = "5", itemID = 310},
	},
	["freshWaterTrophy"] = {
		[1] = {name = "Carpa Común", minweight = "30", maxweight = "50", itemID = 305},
		[2] = {name = "Carpa Herbívora", minweight = "25", maxweight = "45", itemID = 306},
		[3] = {name = "Esturión Blanco", minweight = "30", maxweight = "130", image="whitesturgeon", itemID = 323}, -- especie migratoria, agua dulce y salada, podría ser más pequeña en agua dulce
	},
	
	-- peces de agua salada
	["seaWater"] = {
		[1] = {name = "Barracuda", minweight = "3", maxweight = "20", image="barracuda", price=1, itemID = 311},
		[2] = {name = "Corvina Spotfin", minweight = "1", maxweight = "6", image="spotfincroaker", price=0.49, itemID = 312},
		[3] = {name = "Rocote del Pacífico", minweight = "5", maxweight = "35", image="pacificrockfish", price=2, itemID = 313},
		[4] = {name = "Halibut de California", minweight = "5", maxweight = "30", image="sanandreashalibut", price=2, itemID = 314},
		[5] = {name = "Jurel Cola Amarilla", minweight = "5", maxweight = "20", image="yellowtailamberjack", price=1.2, itemID = 315},
		[6] = {name = "Corvina Aleta Amarilla", minweight = "1", maxweight = "5", image="yellowfincroaker", price=0.49, itemID = 316},
		[7] = {name = "Perca de Surf Ojo Grande", minweight = "1", maxweight = "5", image="walleyesurfperch", price=0.49, itemID = 317},
		[8] = {name = "Perca de Surf Rayada", minweight = "1", maxweight = "5", image="barredsurfperch", price=0.49, itemID = 318},
		[9] = {name = "Corvina de California", minweight = "2", maxweight = "10", image="sanandreascorbina", price=1, itemID = 319},
	},
	["seaWaterTrophy"] = {
		[1] = {name = "Tiburón Leopardo", minweight = "80", maxweight = "200", image="leopardshark", itemID = 320},
		[2] = {name = "Mantarraya", minweight = "60", maxweight = "150", image="stingray", itemID = 321},
		[3] = {name = "Pez Vela", minweight = "20", maxweight = "70", image="sailfish", itemID = 322},
		[4] = {name = "Esturión Blanco", minweight = "50", maxweight = "130", image="whitesturgeon", itemID = 323}, -- especie migratoria, agua dulce y salada
		[5] = {name = "Atún", minweight = "10", maxweight = "50", image="tuna", price=8, itemID = 324},
	},
	
	-- con artículos, el itemValue también contribuye al peso, por lo que cuanto mayor sea el itemValue, más difícil será sacarlo
	["randomItems"] = {
		[1] = {name = "Bota de Cuero", itemValue = 5, itemID = 80},
		[2] = {name = "Calcetín Viejo", itemValue = 1, itemID = 80},
		[3] = {name = "Botella Rota", itemValue = 1, itemID = 80},
		[4] = {name = "Red de Pesca Rota", itemValue = 4, itemID = 80},
		[5] = {name = "Pajilla de Plástico", itemValue = 1, itemID = 80},
	}
}

function getFishName(id, fishType)
	if id and fishType then
		return fishSpecies[tostring(fishType)][tonumber(id)]["name"]
	else
		return "Unknown"
	end
end

function getRandomFish(thePlayer)
	local waterType = checkWaterType(thePlayer)
	
	math.randomseed(getTickCount());
	if waterType == "seaWater" then -- check if they are lucky enough for a trophy fish
		if math.random(1, 50) == 25 then
			waterType = "seaWaterTrophy"
		end
	elseif waterType == "freshWater" then
		if math.random(1, 50) == 25 then
			waterType = "freshWaterTrophy"
		end
	end
	
	math.randomseed(getTickCount());
	local randomFish = math.random(1, #fishSpecies[waterType])
	if randomFish then		
		local fishName = fishSpecies[waterType][randomFish]["name"]
		local fishItemID = fishSpecies[waterType][randomFish]["itemID"]
		local fishID = randomFish
		local weight = math.random(fishSpecies[waterType][randomFish]["minweight"], fishSpecies[waterType][randomFish]["maxweight"])
		
		return fishName, waterType, fishID, weight, fishItemID
	end
end

function getRandomFishItem(thePlayer)	
	math.randomseed(getTickCount());
	local randomFishItem = math.random(1, #fishSpecies["randomItems"])
	if randomFishItem then		
		local itemName = fishSpecies["randomItems"][randomFishItem]["name"]
		local itemID = fishSpecies["randomItems"][randomFishItem]["itemID"]
		local fishItemID = randomFishItem
		local value = fishSpecies["randomItems"][randomFishItem]["itemValue"] or 1
		
		return itemName, fishItemID, value, itemID
	end
end

function checkWaterType(thePlayer)
	local waterType = nil 
	
	for _, colshape in ipairs(getElementsByType("colshape"))do
		if isElementWithinColShape(thePlayer, colshape) then
			if getElementData(colshape, "fishing:id") then
				return "freshWater"
			end
		end
	end
	
	return "seaWater"
end

function getFishImage(fishType, fishID)
	local fishID = tonumber(fishID)
	if not fishType then fishType = "randomItems" end
	
	--if fishType == "randomItems" then
		return exports["item-system"]:getImage(fishSpecies[fishType][fishID].itemID)
	--end
	
	--[[if fishSpecies[fishType][fishID].image then
		return ":fishing/images/"..fishSpecies[fishType][fishID].image..".png"
	else
		return ":fishing/images/fish.png"
	end]]
end

function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end