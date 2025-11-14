cooldown = 0
cooldownTimer = nil

function isPD()
	return exports.factions:isInFactionType(localPlayer, 2) -- Facciones de Ley
end

function switchModex()
	if isPD() and (getPedWeapon(localPlayer) == 25) and (getPedTotalAmmo(localPlayer) > 0) then -- tiene una escopeta no vacía
		local mode = getElementData(localPlayer, "shotgunmode")
		if mode == 0 then -- bolsa de frijoles
			triggerServerEvent("shotgunmode", localPlayer, 1)
			outputChatBox("Has cambiado el modo de tu escopeta a Modo Letal.", 0, 255, 0)
		elseif mode == 1 then -- modo letal
			outputChatBox("Has cambiado el modo de tu escopeta a Modo balas de gomas.", 0, 255, 0)
			triggerServerEvent("shotgunmode", localPlayer, 0)
		end
		triggerServerEvent("sendLocalMeAction", localPlayer, localPlayer, "cambia el modo de su escopeta.")
	end
end

function bindKeysX(res)
	bindKey("n", "down", switchModex)
	
	local mode = getElementData(localPlayer, "shotgunmode")
	if not (mode) then triggerServerEvent("shotgunmode", localPlayer, 0) end
end
addEventHandler("onClientResourceStart", getResourceRootElement(), bindKeysX)

function enableCooldownX()
	cooldown = 1
	cooldownTimer = setTimer(disableCooldownX, 500, 1)
	toggleControl("fire", false)
	setElementData(localPlayer, "shotgun:reload", true)
end

function disableCooldownX()
	cooldown = 0
	--toggleControl("fire", true)
	setElementData(localPlayer, "shotgun:reload", false)

	if (cooldownTimer ~= nil) then
		killTimer(cooldownTimer)
		cooldownTimer = nil
	end
end
addEventHandler("onClientPlayerWeaponSwitch", root, disableCooldownX)

function weaponFireX(weapon, ammo, ammoInClip, hitX, hitY, hitZ, hitElement)
	if (weapon == 25) then -- escopeta
		local mode = getElementData(localPlayer, "shotgunmode")
		if (mode == 0) then -- modo bolsa de frijoles
			enableCooldownX()
			playSoundFrontEnd(38)
			triggerServerEvent("beanbagFired", localPlayer, hitX, hitY, hitZ, hitElement)
		end
	end
end
addEventHandler("onClientPlayerWeaponFire", localPlayer, weaponFireX)

-- código para la persona objetivo/afectada por bolsa de frijoles
function cancelBeanbagDamage(attacker, weapon, bodypart, loss)
	if (weapon == 25) then -- escopeta
		local mode = getElementData(attacker, "shotgunmode")
		if (mode == 0) then -- modo bolsa de frijoles
			cancelEvent()
		end
	end
end
addEventHandler("onClientPlayerDamage", localPlayer, cancelBeanbagDamage)

local underfire = false
local fireelement = nil
local originalRot = 0
local shotsfired = 0

function onTargetPDPedx(element)
	if (isElement(element)) then
		if (getElementType(element) == "ped") and (getElementModel(element) == 282) and not (underfire) and (getPedControlState(localPlayer, "aim_weapon")) then
			underfire = true
			fireelement = element
			originalRot = getPedRotation(element)
			addEventHandler("onClientRender", root, makeCopFireOnPlayerX)
			addEventHandler("onClientPlayerWasted", localPlayer, onDeathX)
		end
	end
end
addEventHandler("onClientPlayerTarget", localPlayer, onTargetPDPedx)

function makeCopFireOnPlayerX()
	if (underfire) and (fireelement) then
		local rot = getPedRotation(localPlayer)
		local x, y, z = getPedBonePosition(localPlayer, 7)
		
		setPedRotation(fireelement, rot - 180)
		
		setPedControlState(fireelement, "aim_weapon", true)
		setPedAimTarget(fireelement, x, y, z)
		setPedControlState(fireelement, "fire", true)
		shotsfired = shotsfired + 1
		
		if (shotsfired > 40) then
			triggerServerEvent("killmebyped", localPlayer, fireelement)
		end
	end
end

function onDeathX()
	if (fireelement) and (underfire) then
		setPedControlState(fireelement, "aim_weapon", false)
		setPedControlState(fireelement, "fire", false)
		setPedRotation(fireelement, originalRot)
		
		fireelement = nil
		underfire = false
		removeEventHandler("onClientRender", root, makeCopFireOnPlayerX)
		removeEventHandler("onClientPlayerWasted", localPlayer, onDeathX)
	end
end
