--[[
* ***********************************************************************************************************************
* Copyright (c) 2015 Owl Gaming Community - All Rights Reserved
* All rights reserved. This program and the accompanying materials are private property belongs to Owl Gaming Community
* Unauthorized copying of this file, via any medium is strictly prohibited
* Proprietary and confidential
* ***********************************************************************************************************************
]]

local currencyCharacter = exports["global"]:getCurrencyCharacter()
local currencyName = exports["global"]:getCurrencyName()

donationPerks = {
			[1] = { "Toggear mensajes privados", 																		5, 		7 },

--					Title																											Points	Time
}

function getPerks(perkId)
	if not perkId or not tonumber(perkId) or not donationPerks[tonumber(perkId)] then
		return donationPerks
	else
		return donationPerks[tonumber(perkId)]
	end
end
