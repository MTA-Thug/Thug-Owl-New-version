--[[
 * ***********************************************************************************************************************
 * Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
 * All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
 * Unauthorized copying of this file, via any medium is strictly prohibited
 * Proprietary and confidential
 * ***********************************************************************************************************************
 ]]

addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), function() 
	for i, player in pairs(getElementsByType("player")) do
		exports.anticheat:changeProtectedElementDataEx(player, "usingThisShop", false, false, true)
	end
end)

function setShopCurrentUser(shop, player)
	local oldShop = getElementData(player, "usingThisShop")
	if oldShop then
		return false
	end
	if shop and getElementType(shop) == "ped" and getElementType(player) == "player" then
		exports.anticheat:changeProtectedElementDataEx(shop, "usingThisShop", player, false, true)
		exports.anticheat:changeProtectedElementDataEx(player, "usingThisShop", shop, false, true)
		return true
	else
		return false
	end
end

function isPlayerUsingThisShop(thePlayer, theShop)
	if not isElement(thePlayer) or not isElement(theShop) then
		return false, "El reproductor o la tienda ya no existen."
	end
	local usingShop = getElementData(thePlayer, "usingThisShop")
	if not usingShop or not isElement(usingShop) then
		return false, "El jugador no está usando ninguna tienda en este momento."
	end
	local usingPlayer = getElementData(usingShop, "usingThisShop")
	if not usingPlayer or not isElement(usingPlayer) then
		return false, "Nadie está usando esta tienda en este momento."
	end
	if usingPlayer == thePlayer and usingShop == theShop then
		return true
	else
		return false, "Este jugador no está usando esta tienda."
	end
end

function removeMeFromCurrentShopUser(player)
	if player then
		source = player
	end
	
	local shop = getElementData(source, "usingThisShop")
	exports.anticheat:changeProtectedElementDataEx(source, "usingThisShop", nil, false, true)
	if not shop or not isElement(shop) or not (getElementType(shop) == "ped") then
		return false
	end
	exports.anticheat:changeProtectedElementDataEx(shop, "usingThisShop", nil, false, true)
	return true
end
addEvent("shop:removeMeFromCurrentShopUser", true)
addEventHandler("shop:removeMeFromCurrentShopUser", root, removeMeFromCurrentShopUser)

function canIAccessThisShop(shop, player)
	if not shop or not isElement(shop) or not (getElementType(shop) == "ped") or not player or not isElement(player) or not (getElementType(player) == "player") then
		return false, "Desconocido"
	end
	local whoIsUsingIt = getElementData(shop, "usingThisShop")
	if not whoIsUsingIt then
		--outputDebugString("Checked : Good")
		return true
	elseif not whoIsUsingIt then
		--outputDebugString("Checked : Good")
		return true
	else
		--outputDebugString("Checked: Bad")
		if whoIsUsingIt and isElement(whoIsUsingIt) and getElementType(whoIsUsingIt) == "player" then
			return false , exports.global:getPlayerName(whoIsUsingIt)
		else
			return true
		end
	end
end