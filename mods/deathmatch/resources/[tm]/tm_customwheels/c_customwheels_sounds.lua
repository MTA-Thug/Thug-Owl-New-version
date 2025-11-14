playerSounds = {}

function playImpactSoundWheels(thePlayer)
	local x, y, z = getElementPosition(thePlayer)
	
	playerSounds[thePlayer] = playSound3D("files/impact.mp3", x, y, z, true)
	setElementInterior(playerSounds[thePlayer], getElementInterior(thePlayer))
	setElementDimension(playerSounds[thePlayer], getElementDimension(thePlayer))
	setSoundVolume(playerSounds[thePlayer], 0.5)
end
addEvent("playImpactSoundEventWheels", true)
addEventHandler("playImpactSoundEventWheels", root, playImpactSoundWheels)

function playRatchetSoundWheels(thePlayer)
	local x, y, z = getElementPosition(thePlayer)
	
	playerSounds[thePlayer] = playSound3D("files/ratchet.mp3", x, y, z, true)
	setElementInterior(playerSounds[thePlayer], getElementInterior(thePlayer))
	setElementDimension(playerSounds[thePlayer], getElementDimension(thePlayer))
	setSoundVolume(playerSounds[thePlayer], 0.5)
end
addEvent("playRatchetSoundEventWheels", true)
addEventHandler("playRatchetSoundEventWheels", root, playRatchetSoundWheels)

function killPlayerSoundsWheels(thePlayer)
	if playerSounds[thePlayer] and isElement(playerSounds[thePlayer]) then destroyElement(playerSounds[thePlayer]) end
end
addEvent("killPlayerSoundsEventWheels", true)
addEventHandler("killPlayerSoundsEventWheels", root, killPlayerSoundsWheels)

function onTheElementDestroy()
	if playerSounds[source] and isElement(playerSounds[source]) then destroyElement(playerSounds[source]) end
end
addEventHandler("onClientElementDestroy", root, onTheElementDestroy)