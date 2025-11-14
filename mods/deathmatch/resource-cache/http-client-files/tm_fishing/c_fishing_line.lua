--[[ some stuff so we can check if we have any fishingLines streamed in for optimization purposes, could use this to optimize a few other things too ]]
renderEventToggled = false
fishingLinesStreamedInCount = 0
fishingLinesStreamedIn = {}
fishingFloatsStreamedIn = {}

addEventHandler( "onClientResourceStart", root, 
    function ()
		for k, v in pairs(getElementsByType("player")) do
			if isElementStreamedIn(v) then
				if getElementData(v, "equipped") and getElementData(v, "equipped") == "fishingrod" then
					fishingLinesStreamedIn[v] = v
					
					if not fishingFloatsStreamedIn[v] then
						fishingFloatsStreamedIn[v] = createObject(1337, 0, 0, 0)
						setElementData(fishingFloatsStreamedIn[v], "objectID", 50035)
					end
					
					fishingLinesStreamedInCount = fishingLinesStreamedInCount + 1
					
					if fishingLinesStreamedInCount == 1 then
						if not renderEventToggled then
							renderEventToggled = true
							--print("toggle render on")
							addEventHandler("onClientRender", root, renderFishingLines)
						end
					end
				end
			end
		end
    end
)

addEventHandler( "onClientElementStreamIn", root, 
    function ()
        if getElementType(source) == "player"  then
            if getElementData(source, "equipped") and getElementData(source, "equipped") == "fishingrod" then
				fishingLinesStreamedIn[source] = source
				
				if not fishingFloatsStreamedIn[source] then
					fishingFloatsStreamedIn[source] = createObject(1337, 0, 0, 0)
					setElementData(fishingFloatsStreamedIn[source], "objectID", 50035)
				end
				
				fishingLinesStreamedInCount = fishingLinesStreamedInCount + 1
				
				if fishingLinesStreamedInCount == 1 then
					if not renderEventToggled then
						renderEventToggled = true
						--print("toggle render on")
						addEventHandler("onClientRender", root, renderFishingLines)
					end
				end
			end
        end
    end
)

addEventHandler( "onClientElementStreamOut", root, 
    function ()
        if getElementType(source) == "player"  then
            if getElementData(source, "equipped") and getElementData(source, "equipped") == "fishingrod" then
				fishingLinesStreamedIn[source] = source
				
				fishingLinesStreamedInCount = fishingLinesStreamedInCount - 1
				
				if fishingFloatsStreamedIn[source] then
					if isElement(fishingFloatsStreamedIn[source]) then destroyElement(fishingFloatsStreamedIn[source]) end
					fishingFloatsStreamedIn[source] = nil
				end
				
				if fishingLinesStreamedInCount == 0 then
					if renderEventToggled then
						renderEventToggled = false
						--print("toggle render off")
						removeEventHandler("onClientRender", root, renderFishingLines)
					end
				end
			end
        end
    end
)

function fishingStateTracker(theKey, oldValue, newValue)
    if (getElementType(source) == "player") and (theKey == "equipped") then
		if newValue and newValue == "fishingrod" then
			fishingLinesStreamedIn[source] = source
				
			fishingLinesStreamedInCount = fishingLinesStreamedInCount + 1
		
			if not fishingFloatsStreamedIn[source] then
				fishingFloatsStreamedIn[source] = createObject(1337, 0, 0, 0)
				setElementData(fishingFloatsStreamedIn[source], "objectID", 50035)
			end
			
			if fishingLinesStreamedInCount == 1 then
				if not renderEventToggled then
					renderEventToggled = true
					--print("toggle render on")
					addEventHandler("onClientRender", root, renderFishingLines)
				end
			end
		elseif oldValue == "fishingrod" then
			fishingLinesStreamedIn[source] = nil
			
			if fishingFloatsStreamedIn[source] then
				if isElement(fishingFloatsStreamedIn[source]) then destroyElement(fishingFloatsStreamedIn[source]) end
				fishingFloatsStreamedIn[source] = nil
			end
				
			fishingLinesStreamedInCount = fishingLinesStreamedInCount - 1
			
			if fishingLinesStreamedInCount == 0 then
				if renderEventToggled then
					renderEventToggled = false
					--print("toggle render off")
					removeEventHandler("onClientRender", root, renderFishingLines)
				end
			end
		end
    end
end
addEventHandler("onClientElementDataChange", root, fishingStateTracker)

function getPositionFromElementOffset(element,offX,offY,offZ)
	local m = getElementMatrix ( element )  -- Get the matrix
	local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
	local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
	local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
	return x, y, z                               -- Return the transformed point
end

function renderFishingLines()
	for k, v in pairs(fishingLinesStreamedIn) do
		local attachedObj = exports["pAttach"]:getAttacheds(v)
		local rod
		for _, o in pairs(attachedObj) do
			if getElementData(o, "artifact") == "rod" then -- need to get a better way to do this
				rod = o
				break
			end
		end
		
		if rod then
			local rodX, rodY, rodZ = getPositionFromElementOffset(rod, 0.1, 0, -2.6)
			local endPosX, endPosY, endPosZ = getPositionFromElementOffset(rod, 0.6, 0, -2.6)
			
			local x, y, z = getPositionFromElementOffset(localPlayer,0, 4, 4)
			
			if getElementData(v, "fishing:reel:progress") then
				local fishWeight = getElementData(v, "currentfishweight")
				local fishingState = getElementData(v, "fishing:state")
				
				if (fishingState and fishingState == 2) or fishWeight and fishingState then
					endPosX, endPosY, endPosZ = getPositionFromElementOffset(v, 0, 26-(getElementData(v, "fishing:reel:progress")/4), 0)
					
					local x2, y2, z2 = getPositionFromElementOffset(localPlayer, 0, 12, -20)
					local water, x, y, z = testLineAgainstWater(x, y, z, x2, y2, z2)
					if z then endPosZ = z end -- set the line pos to the water level

					if fishWeight then
						local randomUpOrDown = math.random(0, 10)
						endPosZ = endPosZ - (randomUpOrDown/1000) -- make the float bob
						
						if fishingState == 4 then -- if reeling in(got a fish in) then lower the float
							endPosZ = endPosZ - 0.3
							
							--[[if getGroundPosition(endPosX, endPosY, endPosZ+1) > endPosZ then
								endPosZ = getGroundPosition(endPosX, endPosY, endPosZ) + 0.1
							end]]
						end
					end
				end
			end
			
			dxDrawLine3D(rodX, rodY, rodZ, endPosX, endPosY, endPosZ, tocolor(166, 207, 173, 200), 0.2)
			
			if fishingFloatsStreamedIn[v] then
				setElementPosition(fishingFloatsStreamedIn[v], endPosX, endPosY, endPosZ)
			end
		end
	end
end