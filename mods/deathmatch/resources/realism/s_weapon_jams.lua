--[[function toggleFiring(enabled, showJamMessage)
	toggleControl(source, "fire", enabled)
	
	if (showJamMessage) then
		exports.global:sendLocalMeAction(source, "'s weapon jams.")
	end
end
addEvent("togglefiring", true)
addEventHandler("togglefiring", root, toggleFiring)

function resourceStart(res)
	for key, value in ipairs(exports.pool:getPoolElementsByType("player")) do
		toggleControl(value, "fire", true)
	end
end
addEventHandler("onResourceStart", getResourceRootElement(), resourceStart)

function weaponJammed()
	exports.anticheat:changeProtectedElementDataEx(source, "jammed", 1, false)
end
addEvent("jammed", true)
addEventHandler("jammed", root, weaponJammed)

function weaponUnjammed()
	exports.anticheat:changeProtectedElementDataEx(source, "jammed", 0, false)
end
addEvent("notjammed", true)
addEventHandler("notjammed", root, weaponUnjammed)

addEvent("onPlayerHeadshot")
addEventHandler("onPlayerDamage", root,
	function (attacker, weapon, bodypart, loss)
		if bodypart == 9 then
			killPed(source, attacker, weapon, bodypart)
		end
	end
)]]