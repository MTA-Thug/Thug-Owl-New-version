local isATMRobberyEnabled = true

local minRobberyAmount = 750
local maxRobberyAmount = 3000
local robberyHourTimer = 12

local robberyTimers = {}
local ATMResetTimers = {}

function startATMRobberyAttempt(thePlayer)
	if not isATMRobberyEnabled then return end
	
	if thePlayer then
		local x, y, z = getElementPosition(thePlayer)
		local nearbyElements = getElementsWithinRange(x, y, z, 3, "object", getElementInterior(thePlayer), getElementDimension(thePlayer))
		
		local theATM = false
		for k, v in pairs(nearbyElements) do
			if getElementModel(v) == 2942 then
				theATM = v
				break
			end
		end
		
		if robberyTimers[thePlayer] then
			return false, "Ya estás intentando robar un cajero automatico."	
		end
		
		local inCache, hours = exports["tm_action_cache"]:isUsernameInCache(thePlayer, "atmtheft")
		if inCache then
			return false, "Tu puedes intentar otro robo a un cajero en "..hours.." horas."	
		end
		
		if not theATM then
			return false, "Debe estar parado junto a un cajero automático para usar esto."	
		end
		
		local robbed = getElementData(theATM, "robbed")
		if robbed and ATMResetTimers[theATM] then
			return false, "This ATM has recently been robbed."
		end
		
		local ax, ay, az = getElementPosition(theATM)
		triggerEvent('sendAme', thePlayer, "saca una palanca e intenta abrir el cajero automático.")
		setElementRotation(thePlayer, 0, 0, findRotation(x,y,ax,ay))
		exports.global:applyAnimation(thePlayer, "BOMBER", "BOM_Plant", 10000, true, true, true)
		
		robberyTimers[thePlayer] = setTimer(function(thePlayer, theATM)
			processATMRobberyAttempt(thePlayer, theATM)
		end, 10000, 1, thePlayer, theATM)
		
		return true
	end
end

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function processATMRobberyAttempt(thePlayer, theATM)
	math.randomseed(getTickCount())
	local randomChance = math.random(4, 6)
	
	if randomChance == 5 and exports["tm_action_cache"]:addUsernameToCache(thePlayer, "atmtheft", robberyHourTimer) and exports["item-system"]:hasItem(thePlayer, 325) then
		triggerEvent('sendAme', thePlayer, "logra romper el cajero automático.")
		
		local randomCashAmount =  math.random(minRobberyAmount, maxRobberyAmount)
		exports["item-system"]:giveItem(thePlayer, 326, randomCashAmount)
		
		setElementData(theATM, "robbed", true, true)
		setElementModel(theATM, 2943)
		
		local location = ""
		local situation = "An ATM was robbed for "..currencyCharacter..""..exports["global"]:formatMoney(randomCashAmount).."!"
		
		exports.hud:sendBottomNotification(thePlayer, "Robo del cajero", "Recibiste "..currencyCharacter..""..exports["global"]:formatMoney(randomCashAmount).." en dinero sucio." )
		
		triggerEvent("npc911", thePlayer, thePlayer, location, situation)
		
		exports["item-system"]:takeItem(thePlayer, 325)
		
		ATMResetTimers[theATM] = setTimer(function(theATM)
			setElementData(theATM, "robbed", false, true)
			
			ATMResetTimers[theATM] = nil
		end, (1000 * 60) * 2, 1, theATM)
	else
		triggerEvent('sendAme', thePlayer, "fracasa en intentar abrir el cajero.")
	end
	
	robberyTimers[thePlayer] = nil
end

function findRotation( x1, y1, x2, y2 ) 
    local t = -math.deg( math.atan2( x2 - x1, y2 - y1 ) )
    return t < 0 and t + 360 or t
end