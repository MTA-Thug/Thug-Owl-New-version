local infosDx = {}

local screenW, screenH = guiGetScreenSize()
local x, y = (screenW/1366), (screenH/768)

local font = dxCreateFont("files/fonts/semibold.ttf", 10)
local font2 = dxCreateFont("files/fonts/medium.ttf", 10)
local font3 = dxCreateFont("files/fonts/medium.ttf", 8)

_dxDrawText = dxDrawText
function dxDrawText (text, x, y, w, h, ...)
    return _dxDrawText (text, x, y, (x + w), (y + h), ...)
end

function dx()
    if #infosDx ~= 0 then
        for i,v in ipairs(infosDx) do
            local height = (getHeight(v.message) + y * (50))
            local heightT = (getHeight(v.message))
            local posY = getPosY(i)
            local width = interpolateBetween(0, 0, 0, 100, 0, 0, (getTickCount() - v.tick)/ v.tempCount, "Linear")
            dxDrawRoundedRectangle(x * 10, y * posY, x* 241, height, 5, tocolor(255, 255, 255, 255), true, v.colorcoded)
            dxDrawRoundedRectangleTwo(x * 10, y * posY, x* 42, height, 5, v.color, true)
            dxDrawImage(x * 10, (y * (posY) + (heightT/2)), x * 42, y * 42, v.path, 0, 0, 0, tocolor(255, 255, 255, 255), true)
            dxDrawText(v.nameInfo, x * 61, (y * (posY+6)), (x * 156), (y * (13)), v.color, 1.00, font, "left", "center", false, false, true, false, false)
            dxDrawText("x"..v.dup, x * 223, (y * (posY+6)), (x * 23), (y * (13)), tocolor(255, 255, 255, 153), 1.00, font3, "right", "center", false, false, true, false, false)
            dxDrawText(v.message, x * 61, (y * (posY + 20)), (x * 179), (y * (13) + height), tocolor(255, 255, 255, 89), 1.00, font2, "left", "top", false, true, true)

            if width == 100 then
                table.remove(infosDx, i)
            end
        end
    end
end
addEventHandler("onClientRender", root, dx)

function addBox(text, type)
	local text = tostring(removeHex(text))
    if #infosDx + 1 > 3 then
        table.remove(infosDx, 1)
    end
	local tableInfoBox = setmetatable({
		message = text,
		dup = 1,
		color = tocolor(unpack(config["Types"][type].color)),
		path = config["Types"][type].path,
		nameInfo = config["Types"][type].name,
        colorcoded = config["Types"][type].colorcoded,
		tick = getTickCount(),
		tickDisapper = 5000,
		tempCount = 5000,
		style = type,
	}, infosDx)

	for i, info in ipairs(infosDx) do
		if (info.dup > 1) then
			if (info.message == text and info.style == type) then
				table.remove(infosDx, i)
				if (tableInfoBox) then
					tableInfoBox.dup = info.dup + 1
					tableInfoBox.color = info.color
					tableInfoBox.path = info.path
					tableInfoBox.nameInfo = info.nameInfo
					tableInfoBox.tick = info.tick
					tableInfoBox.tickDisapper = info.tickDisapper
					tableInfoBox.style = info.style
					tableInfoBox.message = text
				end
			end
		else
			if (info.message == text and info.style == type) then
				table.remove(infosDx, i)
				if (tableInfoBox) then
					tableInfoBox.dup = info.dup + 1
					tableInfoBox.color = info.color
					tableInfoBox.path = info.path
					tableInfoBox.nameInfo = info.nameInfo
					tableInfoBox.tick = info.tick
					tableInfoBox.tickDisapper = info.tickDisapper
					tableInfoBox.style = info.style
					tableInfoBox.message = text
				end
			end
		end
	end

    if isElement(sound) then destroyElement(sound) end
    sound = playSound(config["Types"][type].soundpath, false, false)

	table.insert(infosDx, tableInfoBox)
	return tableInfoBox
end
addEvent("addBox", true)
addEventHandler("addBox", root, addBox)

function getHeight(message)
    local textWidth, textHeight = dxGetTextSize(message, x*(358), 1, font2, true)
    return textHeight
end

function getPosY(index)

    local posY = 706

    local theVehicle = getPedOccupiedVehicle(localPlayer)
    if theVehicle then
        posY = 510
    end

    for i,v in ipairs(infosDx) do
        local Height = (getHeight(v.message))
        if i == 1 then
            posY = posY - Height
        else
            posY = posY - ((60) + Height)
        end
        if index == i then
            break
        end
    end
    return posY
end

function isEventHandlerAdded( sEventName, pElementAttachedTo, func )
    if type( sEventName ) == "string" and isElement( pElementAttachedTo ) and type( func ) == "function" then
        local aAttachedFunctions = getEventHandlers( sEventName, pElementAttachedTo )
        if type( aAttachedFunctions ) == "table" and #aAttachedFunctions > 0 then
            for i, v in ipairs( aAttachedFunctions ) do
                if v == func then
                    return true
                end
            end
        end
    end
    return false
end

svgsRectangle = {};
function dxDrawRoundedRectangle(x, y, w, h, radius, color, post, colorcoded)
    if not svgsRectangle[radius] then
        svgsRectangle[radius] = {}
    end
    if not svgsRectangle[radius][colorcoded] then
        svgsRectangle[radius][colorcoded] = {}
    end
    if not svgsRectangle[radius][colorcoded][w] then
        svgsRectangle[radius][colorcoded][w] = {}
    end
    if not svgsRectangle[radius][colorcoded][w][h] then
        local path = string.format([[
        <svg width="%s" height="%s" viewBox="0 0 %s %s" fill="none" xmlns="http://www.w3.org/2000/svg">
        <rect width="%s" height="%s" rx="%s" fill="url(#paint0_linear_4838_1585)" fill-opacity="0.92"/>
        <defs>
        <linearGradient id="paint0_linear_4838_1585" x1="-318" y1="42" x2="102" y2="42" gradientUnits="userSpaceOnUse">
        <stop stop-color=%s/>
        <stop offset="1" stop-color="#242424"/>
        </linearGradient>
        </defs>
        </svg>
        ]], w, h, w, h, w, h, radius, colorcoded)
        svgsRectangle[radius][colorcoded][w][h] = svgCreate(w, h, path)
    end
    if svgsRectangle[radius][colorcoded][w][h] then
        dxDrawImage(x, y, w, h, svgsRectangle[radius][colorcoded][w][h], 0, 0, 0, color, post or false)
    end
end

svgsRectangleTwo = {};
function dxDrawRoundedRectangleTwo(x, y, w, h, radius, color, post)
    if not svgsRectangleTwo[radius] then
        svgsRectangleTwo[radius] = {}
    end
    if not svgsRectangleTwo[radius][w] then
        svgsRectangleTwo[radius][w] = {}
    end
    if not svgsRectangleTwo[radius][w][h] then
        local path = string.format([[
        <svg width="%s" height="%s" viewBox="0 0 %s %s" fill="none" xmlns="http://www.w3.org/2000/svg">
        <rect opacity="1" width="%s" height="%s" rx="%s" fill="#FFFFFF"/>
        </svg>
        ]], w, h, w, h, w, h, radius)
        svgsRectangleTwo[radius][w][h] = svgCreate(w, h, path)
    end
    if svgsRectangleTwo[radius][w][h] then
        dxDrawImage(x, y, w, h, svgsRectangleTwo[radius][w][h], 0, 0, 0, color, post or false)
    end
end