winchNewmodelsID = 50006
winchObjectID = 953
maxWinchDistance = 40

winchOffsets = {
	[578] = {0, 3.2, -0.3, 0, 0, 0},
}

function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

function findRotation( x1, y1, x2, y2 ) 
    local t = -math.deg( math.atan2( x2 - x1, y2 - y1 ) )
    return t < 0 and t + 360 or t
end

local odsEnabled = false

function rotation_difference(angle1, angle2)
    local difference = math.abs(angle1 - angle2)
    return math.min(difference, 360 - difference)
end


function ods(message)
	if not odsEnabled then return end
	
	local prefix = "[TM]"
	outputDebugString(prefix.." "..message, 4, 68, 71, 242)
end

grabWinchText = "grabs the winch cable."
hookCableText = "hooks the winch cable to the vehicle."
winchCableRetractText = "* The cable retracts back to the winch *"
reelCableText = "reels the winch cable back."

winchRightClickNameText = "Winch"
takeCableButtonText = "Take Winch Cable"
placeBackButtonText = "Place Back Winch"

someoneUsingText = "Someone is already using this winch."
handbrakeText = "The vehicle must be handbraked!"
noVehicleText = "You can't place this whilst in a vehicle."
noPersonText = "You can't anchor your winch to a person."
noHereText = "You can't hook this there!"
tooFarText = "You are too far away from that point!"

winchControlKey = "space" -- https://wiki.multitheftauto.com/wiki/Key_names

usingTMControls = true
controlsTable = {
	controlsTitle = "Tow Winch",
	
	controls = {
		[1] = {key="MOUSELEFT", name="Place Winch Hook", tooltip="Click a vehicle to place the winch hook on."},
		[2] = {key="SPACE", name="Reel Winch Cable", tooltip="Reel the winch cable into the winch."},
	}
}