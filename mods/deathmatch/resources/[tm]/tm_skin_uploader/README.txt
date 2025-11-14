ADD CUSTOMSKIN FIELD TO CHARACTERS MYSQL

SKIN IMAGE C_INVENTORY:
if fileExists(":account-system/img/" .. ("%03d"):format(tonumber(itemValue)) .. ".png") then
	return ":account-system/img/" .. ("%03d"):format(tonumber(itemValue)) .. ".png"
elseif fileExists(":tm_skinuploader/images/"..itemValue..".png") then
	return ":tm_skinuploader/images/"..itemValue..".png"
else
	return ":account-system/img/000.png"
end

SKIN WEARING S_ITEM_SYSTEM:
local result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(skin))			
if mod then
	setElementData(source, "skinID", tonumber(skin), true)
	mysql:query_free( "UPDATE characters SET customskin = " .. skin .. " WHERE id = " .. getElementData( source, "dbid" ) )
else

ADD CUSTOMSKIN TO characterList() IN ACCOUNT

ABOVE SPAWNPLAYER()
if characterData["customskin"] and tonumber(characterData["customskin"]) > 0 then
	result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(characterData["customskin"]))			
	if result and mod then
		gtaSkinID = 0 -- base model for custom skins
		newSkinID = tonumber(characterData["customskin"])
	else
		outputDebugString("INVALID CUSTOM SKIN ID: " .. characterData["customskin"], 2)
	end
end
BELOW SPAWNPLAYER()
if newSkinID then
	setElementData(client, "skinID", newSkinID, true)
end

C_CHARACTERS
local result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(v[21]))	
if mod then
	setElementData(thePed, "skinID", tonumber(v[21]), true)
else
	setElementModel(thePed, tonumber(v[9]))
end