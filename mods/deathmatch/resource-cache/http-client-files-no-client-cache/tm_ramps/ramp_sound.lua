rampSounds = {}
rampSoundsTimers = {}

function playRampSound(theRamp)
	if rampSounds[theRamp] and isElement(rampSounds[theRamp]) then destroyElement(rampSounds[theRamp]) rampSounds[theRamp] = nil end
	if rampSoundsTimers[theRamp] and isTimer(rampSoundsTimers[theRamp]) then killTimer(rampSoundsTimers[theRamp]) rampSoundsTimers[theRamp] = nil end
	
	local x, y, z = getElementPosition(theRamp)
	rampSounds[theRamp] = playSound3D("files/lifts.mp3", x, y, z, true)
	setElementDimension(rampSounds[theRamp], getElementDimension(theRamp))
	setElementInterior(rampSounds[theRamp], getElementInterior(theRamp))
	setSoundVolume(rampSounds[theRamp], 0.7)
	
	rampSoundsTimers[theRamp] = setTimer(function()
		if rampSounds[theRamp] and isElement(rampSounds[theRamp]) then destroyElement(rampSounds[theRamp]) rampSounds[theRamp] = nil end
	end, 4000, 1)
end
addEvent("playRampSoundEvent", true)
addEventHandler("playRampSoundEvent", root, playRampSound)