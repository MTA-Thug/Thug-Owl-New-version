cooldown = 0
cooldownTimer = nil


function switchMode()
	if (getPedWeapon(localPlayer) == 24) and (getPedTotalAmmo(localPlayer) > 0) then -- tiene una Desert Eagle no vacía
		local mode = getElementData(localPlayer, "deaglemode")
		local team = getPlayerTeam(localPlayer)
		if mode == 0 then -- modo Taser
			triggerServerEvent("deaglemode", localPlayer, 1)
			outputChatBox("Has cambiado tu pistola multipropósito a Modo Letal.", 0, 255, 0)
		elseif mode == 1 and (exports.factions:isInFactionType(localPlayer, 2) or exports.factions:isInFactionType(localPlayer, 3)) then -- modo letal
			outputChatBox("Has cambiado tu pistola multipropósito a Modo Radar.", 0, 255, 0)
			triggerServerEvent("deaglemode", localPlayer, 2)
		elseif mode == 2 or mode == 1 and (exports.factions:isInFactionType(localPlayer, 2) or exports.factions:isInFactionType(localPlayer, 3)) then -- modo radar
			outputChatBox("Has cambiado tu pistola multipropósito a Modo Taser.", 0, 255, 0)
			triggerServerEvent("deaglemode", localPlayer, 0)
		end
		--triggerServerEvent("sendLocalMeAction", localPlayer, localPlayer, "cambió el modo de su pistola multipropósito.")
	end
end
addCommandHandler("cambiarmodo", switchMode, false, false)

function bindKeys(res)
	bindKey("n", "down", switchMode)

	local mode = getElementData(localPlayer, "deaglemode")
	if not (mode) then triggerServerEvent("deaglemode", localPlayer, 0) end
end
addEventHandler("onClientResourceStart", getResourceRootElement(), bindKeys)

function enableCooldown()
	cooldown = 1
	cooldownTimer = setTimer(disableCooldown, 3000, 1)
	toggleControl("fire", false)
	setElementData(localPlayer, "deagle:reload", true)
end

function disableCooldown()
	cooldown = 0
	--toggleControl("fire", true)
	setElementData(localPlayer, "deagle:reload", false)

	if (cooldownTimer ~= nil) then
		killTimer(cooldownTimer)
		cooldownTimer = nil
	end
end
addEventHandler("onClientPlayerWeaponSwitch", root, disableCooldown)

function weaponFire(weapon, ammo, ammoInClip, hitX, hitY, hitZ, hitElement)
	if (weapon == 24) then -- Desert Eagle
		local mode = getElementData(localPlayer, "deaglemode")
		if (mode == 0) then -- modo Taser
			enableCooldown()
			local px, py, pz = getElementPosition(localPlayer)
			local distance = getDistanceBetweenPoints3D(hitX, hitY, hitZ, px, py, pz)

			if (distance < 35) then
				fxAddSparks(hitX, hitY, hitZ, 1, 1, 1, 1, 10, 0, 0, 0, true, 3, 1)
			end
			playSoundFrontEnd(38)
			triggerServerEvent("tazerFired", localPlayer, hitX, hitY, hitZ, hitElement)
		end
	end
end
addEventHandler("onClientPlayerWeaponFire", localPlayer, weaponFire)

function weaponAim(target)
	if (target) then
		if (getElementType(target) == "vehicle") then
			if (getPedWeapon(localPlayer) == 24) then
				local mode = getElementData(localPlayer, "deaglemode")

				if (mode == 2 and getPedOccupiedVehicle(localPlayer) ~= target) then
					actualspeed = exports.global:getVehicleVelocity(target)
					local speedName = "MPH"
					local speedType = exports["global"]:getGlobalSpeedType()
					if speedType ~= "mph" then
						speedName = "KMH"
					else
						actualspeed = actualspeed * 0.621371
					end
					
					outputChatBox(exports.global:getVehicleName(target) .. " tiene una velocidad de " .. math.floor(actualspeed) .. " " .. speedName .. ".", 255, 194, 14)
				end
			end
		end
	end
end
addEventHandler("onClientPlayerTarget", root, weaponAim)

-- código para la persona objetivo/taser
function cancelTazerDamage(attacker, weapon, bodypart, loss)
	if (weapon == 24) then -- Desert Eagle
		local mode = getElementData(attacker, "deaglemode")
		if (mode == 0 or mode == 2) then -- modo Taser / modo radar
			cancelEvent()
		end
	end
end
addEventHandler("onClientPlayerDamage", localPlayer, cancelTazerDamage)

function showTazerEffect(x, y, z)
	fxAddSparks(x, y, z, 1, 1, 1, 1, 100, 0, 0, 0, true, 3, 2)
	playSoundFrontEnd(38)
end
addEvent("showTazerEffect", true)
addEventHandler("showTazerEffect", root, showTazerEffect)

local underfire = false
local fireelement = nil
local originalRot = 0
local shotsfired = 0

function onTargetPDPed(element)
	if (isElement(element)) then
		if (getElementType(element) == "ped") and (getElementModel(element) == 282 or getElementModel(element) == 280 or getElementModel(element) == 285) and not (underfire) and (getPedControlState(localPlayer, "aim_weapon")) then
			underfire = true
			fireelement = element
			originalRot = getPedRotation(element)
			addEventHandler("onClientRender", root, makeCopFireOnPlayer)
			addEventHandler("onClientPlayerWasted", localPlayer, onDeath)
		end
	end
end
--addEventHandler("onClientPlayerTarget", localPlayer, onTargetPDPed)

function makeCopFireOnPlayer()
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

function onDeath()
	if (fireelement) and (underfire) then
		setPedControlState(fireelement, "aim_weapon", false)
		setPedControlState(fireelement, "fire", false)
		setPedRotation(fireelement, originalRot)

		fireelement = nil
		underfire = false
		removeEventHandler("onClientRender", root, makeCopFireOnPlayer)
		removeEventHandler("onClientPlayerWasted", localPlayer, onDeath)
	end
end
