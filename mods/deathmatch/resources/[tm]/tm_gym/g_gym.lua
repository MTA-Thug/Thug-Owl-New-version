globalOrIntegration = "integration"

equipmentTypes = {
	["bike"] = {model=2630, etype="bike", defaultRot=0, zOffset=-1, tickPerAmount=5000},
	["bench"] = {model=2629, etype="bench", defaultRot=180, zOffset=-1, tickPerAmount=4000},
	["treadmill"] = {model=2627, etype="treadmill", defaultRot=180, zOffset=-1, tickPerAmount=10000},
}

function ods(message)
	local no = true
	if no then
		return false
	end
	
	outputDebugString(message)
end

function getPositionFromElementOffset(element,offX,offY,offZ) 
    local m = getElementMatrix ( element )  -- Get the matrix 
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform 
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2] 
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3] 
    return x, y, z                               -- Return the transformed point 
end 