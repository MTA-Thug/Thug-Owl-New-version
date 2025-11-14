mysql = exports["mysql"]

function createInteriorFurnitureElement(interiorElement, interiorID, furnitureTable)
	if furnitureTable and fromJSON(furnitureTable) then
	--if setElementData(interiorElement, "interior:furniture", fromJSON(furnitureTable or ""), true) then
		local newTable = convertFurnitureTable(furnitureTable)
		
		if setElementData(interiorElement, "interior:furniture", newTable, true) then
			ods("[SERVER] Loaded furniture data to Interior Element #"..interiorID.."")
		end
	end
end