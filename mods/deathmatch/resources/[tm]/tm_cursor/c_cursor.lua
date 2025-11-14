loadstring(exports.dgs:dgsImportFunction())()

local sx, sy = guiGetScreenSize()

scaleRatio = sx/1280
scaleRatio = scaleRatio
cursorSize = 16 -- (on 1280x720)

local cursorTextures = {
	arrow = dxCreateTexture("files/arrow.png"),
	click = dxCreateTexture("files/click.png"),
}

function getHoverElement()	
	local cursorX, cursorY, absX, absY, absZ = getCursorPosition()
	if not cursorX or not cursorY then return end
	local cameraX, cameraY, cameraZ = getWorldFromScreenPosition(cursorX, cursorY, 0.1)
	
	if cameraX and cameraY and cameraZ and absX and absY and absZ then
		for _, acceptProtected in pairs({false, true}) do
			local a, b, c, d, element = processLineOfSight(cameraX, cameraY, cameraZ, absX, absY, absZ)
			if element and not acceptProtected and getElementData(element, "protected") then
				element = nil
			end

			--if element and getElementParent(getElementParent(element)) == getResourceRootElement(getResourceFromName("item-world")) then
			if element then
				return element
			elseif element and getElementType(element) == "vehicle" or element and getElementType(element) == "player" and element ~= localPlayer or element and getElementType(element) == "ped" then
				return element
			elseif b and c and d then
				element = nil
				local x, y, z = nil
				local maxdist = 0.34
				
				local px, py, pz = getElementPosition(localPlayer)
				local int, dim = getElementInterior(localPlayer), getElementDimension(localPlayer)
				for key, value in pairs(getElementsWithinRange(px, py, pz, 3, "object", int, dim)) do
					if isElementStreamedIn(value) and isElementOnScreen(value) and getElementData(value, "itemID") then
						
						x, y, z = getElementPosition(value)
						local dist = getDistanceBetweenPoints3D(x, y, z, b, c, d)
						
						if dist < maxdist then
							element = value
							maxdist = dist
						end
					end
				end
				
				if element then
					local px, py, pz = getElementPosition(localPlayer)
					return getDistanceBetweenPoints3D(px, py, pz, getElementPosition(element )) < 3 and element
				end
			end
		end
	end
end

local hoverDgs = false

function drawCustomCursor()
	if not isCursorShowing() then return end -- cursor is not showing, so no need to go any further :)
	setCursorAlpha(0)
	
	local cursorX, cursorY = getCursorPosition()
	local currentAlpha = 255

	local cursorTexture = "arrow"
	local hoverElement = getHoverElement()
	if (hoverDgs) then
		local dgsType = dgsGetType(hoverDgs)
		if dgsType == "dgs-dxbutton" then
			cursorTexture = "click"
		else
			cursorTexture = "arrow"
		end
	elseif hoverElement then
		cursorTexture = "click"
	end
	
	if not cursorTextures[cursorTexture] or not isElement(cursorTextures[cursorTexture]) then
		cursorTextures[cursorTexture] = dxCreateTexture("files/"..cursorTexture..".png")
	end

	dxDrawImage(cursorX*sx, cursorY*sy, scaleRatio*cursorSize, scaleRatio*cursorSize, cursorTextures[cursorTexture], 0, 0, 0, tocolor(255,255,255,currentAlpha), true)
end
addEventHandler("onClientRender", root, drawCustomCursor, true)

addEventHandler( "onDgsMouseHover", root, function(tick, aX, aY)
	hoverDgs = source
end)

addEventHandler("onDgsMouseLeave", root, function(aX, aY)
	hoverDgs = false
end)