local lcdSignID = 50005
local editingSign = false
local originalSignPos = false

local signRT = {}
local signRTs = 0

function checkForLCDSigns()
	for k, v in pairs(signRT) do
		if v.sign and isElement(v.sign) then
			local signx, signy, signz = getElementPosition(v.sign)
			local px, py, pz = getElementPosition(localPlayer)
		--if isElementOnScreen(v.sign) then
			if getDistanceBetweenPoints3D(signx, signy, signz, px, py, pz) > 15 then
				-- maybe we will do something when they'reo ut of range, we will see how it performs
				if signRT[v.sign] and signRT[v.sign].rt then
					destroyElement(signRT[v.sign].rt)
					signRT[v.sign].rt = nil
				end
			else
				if getElementData(v.sign, "lcd") and getElementData(v.sign, "objectID") == lcdSignID then
					if not signRT[v.sign].rt then
						--outputDebugString("created rt 1")
						signRT[v.sign].rt = dxCreateRenderTarget(512, 512, false)
					end
					handleLCDSign(v.sign)
				end
			--end
			end
		end
	end
end

addEventHandler("onClientElementStreamIn", root, function()
	if getElementType(source) == "object" and getElementData(source, "lcd") then
		if not signRT[source] then
			createTheRT(source)
		end
	end
end)

addEventHandler("onClientElementStreamOut", root, function()
	if getElementType(source) == "object" and getElementData(source, "lcd") then
		if signRT[source] then
			destroyTheRT(source)
		end
	end
end)

addEventHandler("onClientElementDestroy", root, function()
	if getElementType(source) == "object" and getElementData(source, "lcd") then
		if signRT[source] then
			destroyTheRT(source)
		end
	end
end)

function createTheRT(sign)
	if not signRT[sign] then
		signRT[sign] = {}
	end
	if not signRT[sign].sign then
		signRT[sign].sign = sign
	end
	signRTs = signRTs + 1
	if signRTs == 1 then
		addEventHandler("onClientRender", root, checkForLCDSigns)
	end
end

function destroyTheRT(sign)
	if signRT[sign].rt and isElement(signRT[sign].rt) then destroyElement(signRT[sign].rt) end
	if signRT[sign].shader and isElement(signRT[sign].shader) then destroyElement(signRT[sign].shader) end
	signRT[sign] = nil
	signRTs = signRTs - 1
	if signRTs == 0 then
		removeEventHandler("onClientRender", root, checkForLCDSigns)
	end
end

local font = dxCreateFont('files/font.ttf', 30, false, 'proof') or 'default'

function handleLCDSign(sign)
	local message = getElementData(sign, "lcd:message")
	local color = getElementData(sign, "lcd:color")
	if message then
		dxSetRenderTarget(signRT[sign].rt, true)
		dxSetBlendMode("modulate_add")  -- Set 'modulate_add' when drawing stuff on the render target

		local xOffset = (signRT[sign].xOffset or 512) - 1
		local textWidth = dxGetTextWidth(message, 1, font)

		if xOffset <= -textWidth then
			xOffset = 512
		end

		signRT[sign].xOffset = xOffset

		dxDrawText(message, xOffset, 225, 512 + xOffset, 0, tocolor(color[1], color[2], color[3], 255), 1, font)
		dxSetBlendMode("blend")
		dxSetRenderTarget()
		
		if not signRT[sign].shader then
			signRT[sign].shader = dxCreateShader("files/signs.fx", 0, 0, true, "object")
		end
		
		engineApplyShaderToWorldTexture(signRT[sign].shader, "lcdsign", sign)
		dxSetShaderValue(signRT[sign].shader, "gTexture", signRT[sign].rt)
	end
end

-- GUI STUFF
loadstring(exports.dgs:dgsImportFunction())()
ax, ay = nil

local signRightClick = {
	window = {},
	button = {},
	edit = {},
	colorpicker = {},
}

function clickLCDSign(button, state, absX, absY, wx, wy, wz, element)
	if exports["integration"]:isPlayerTrialAdmin(localPlayer) then
		if (button=="right") and (state=="down") then
			if element then
				if getElementData(element, "lcd") then
					local x, y, z = getElementPosition(element)
					local distance = getDistanceBetweenPoints3D(wx, wy, wz, x, y, z)
					if (distance<=5) then
						ax = absX
						ay = absY
						showLCDRightClick(element)
						return
					end
				end
			end
		end
	end
end
addEventHandler("onClientClick", root, clickLCDSign)

function showLCDRightClick(signOBJ)
	if editingSign then return end
	local signID = tonumber(getElementData(signOBJ, "dbid"))
	local rightclick = exports.rightclick
	local row = {}
	local rcMenu = rightclick:create("LCD Sign ID " .. signID .. "")
	row.settext = rightclick:addRow("Set Text")
	addEventHandler("onClientGUIClick", row.settext, function()
		setSignText(signID)
	end, false)
	row.setcolour = rightclick:addRow("Set Colour")
	addEventHandler("onClientGUIClick", row.setcolour, function()
		setSignColour(signID)
	end, false)
	row.editsign = rightclick:addRow("Edit Position")
	addEventHandler("onClientGUIClick", row.editsign, function()
		editSignPosition(signOBJ)
	end, false)
end

function closeSignRightClick()
	showCursor(false)
	if isCursorShowing() then
		executeCommandHandler("togglecursor")
	end
end

function setSignText(signID)
	signRightClick.window[2] = dgsCreateWindow(0, 0, 350, 125, "LCD Sign - Set Text", false)
	dgsWindowSetCloseButtonEnabled(signRightClick.window[2], false)
	dgsCenterElement(signRightClick.window[2])
	signRightClick.edit[1] = dgsCreateEdit(0, 10, 300, 30, "", false, signRightClick.window[2])
	dgsCenterElement(signRightClick.edit[1], false, true)
	signRightClick.button[5] = dgsCreateButton(190, 55, 135, 30, "Save Text", false, signRightClick.window[2])
	addEventHandler("onDgsMouseClickDown", signRightClick.button[5], function()
		local message = dgsGetText(signRightClick.edit[1])
		if message then
			triggerServerEvent("setSignTextServerEvent", localPlayer, localPlayer, signID, message)
			dgsCloseWindow(signRightClick.window[2])
			executeCommandHandler("togglecursor")
			showCursor(false)
			signRightClick.window[2] = nil
			closeSignRightClick()
		end
	end, false)
	signRightClick.button[6] = dgsCreateButton(25, 55, 135, 30, "Cancel", false, signRightClick.window[2])
	addEventHandler("onDgsMouseClickDown", signRightClick.button[6], function()
		dgsCloseWindow(signRightClick.window[2])
		executeCommandHandler("togglecursor")
		showCursor(false)
		signRightClick.window[2] = nil
		closeSignRightClick()
	end, false)
end

function setSignColour(signID)
	signRightClick.window[3] = dgsCreateWindow(0, 0, 350, 375, "LCD Sign - Set Colour", false)
	dgsWindowSetCloseButtonEnabled(signRightClick.window[3], false)
	dgsCenterElement(signRightClick.window[3])
	signRightClick.colorpicker[1] = dgsCreateColorPicker("HSVRing", 0, 10, 290, 290, false, signRightClick.window[3])
	dgsCenterElement(signRightClick.colorpicker[1], false, true)
	signRightClick.button[7] = dgsCreateButton(190, 310, 135, 30, "Save Colour", false, signRightClick.window[3])
	addEventHandler("onDgsMouseClickDown", signRightClick.button[7], function()
		local r, g, b = dgsColorPickerGetColor(signRightClick.colorpicker[1], "RGB")
		if r and g and b then
			triggerServerEvent("setSignColourServerEvent", localPlayer, localPlayer, signID, r, g, b)
			dgsCloseWindow(signRightClick.window[3])
			executeCommandHandler("togglecursor")
			showCursor(false)
			signRightClick.window[3] = nil
			closeSignRightClick()
		end
	end, false)
	signRightClick.button[8] = dgsCreateButton(25, 310, 135, 30, "Cancel", false, signRightClick.window[3])
	addEventHandler("onDgsMouseClickDown", signRightClick.button[8], function()
		dgsCloseWindow(signRightClick.window[3])
		executeCommandHandler("togglecursor")
		showCursor(false)
		signRightClick.window[3] = nil
		closeSignRightClick()
	end, false)
end

local controlsTable = {
	controlsTitle = "LCD Sign Editor",
	controls = {
		[1] = {key = "M", name = "Enable Mouse", tooltip = "Toggle the mouse cursor."},
		[2] = {key = "W", name = "Move Forward", tooltip = "Move the object position forward."},
		[3] = {key = "A", name = "Move Left", tooltip = "Move the object position left."},
		[4] = {key = "S", name = "Move Backward", tooltip = "Move the object position backward."},
		[5] = {key = "D", name = "Move Right", tooltip = "Move the object position right."},
		[6] = {key = "E", name = "Rotate left", tooltip = "Rotate the object to the left."},
		[7] = {key = "Q", name = "Rotate right", tooltip = "Rotate the object to the right."},
		[8] = {key = "SPACE", name = "Move Up", tooltip = "Move the object up."},
		[9] = {key = "LSHIFT", name = "Move Down", tooltip = "Move the object down."},
		[10] = {key = "ENTER", name = "Save Editor", tooltip = "Exit the LCD Editor and save."},
		[11] = {key = "BACKSPACE", name = "Cancel & Exit", tooltip = "Exit the LCD Editor without saving."},
	}
}

function editSignPosition(sign)
	if sign and isElement(sign) then
		local x, y, z = getElementPosition(sign)
		local rx, ry, rz = getElementRotation(sign)
		editingSign = sign
		originalSignPos = {x, y, z, rx, ry, rz}
		addEventHandler("onClientRender", root, editSignControls)
		if not exports["tm_controls"]:areControlsImported("lcd-signs") then
			exports["tm_controls"]:importControlPack("lcd-signs", controlsTable, "tm_lcdsigns")
		end
		exports["tm_controls"]:showControlPack("lcd-signs")
	end
end

function editSignControls()
	if editingSign and isElement(editingSign) and isCursorShowing() then
		if getKeyState("backspace") then
			removeEventHandler("onClientRender", root, editSignControls)
			setElementPosition(editingSign, originalSignPos[1], originalSignPos[2], originalSignPos[3])
			setElementRotation(editingSign, originalSignPos[4], originalSignPos[5], originalSignPos[6])
			editingSign = false
			originalSignPos = false
			exports["tm_controls"]:removeControlPack("lcd-signs")
		elseif getKeyState("enter") then
			removeEventHandler("onClientRender", root, editSignControls)
			local x, y, z = getElementPosition(editingSign)
			local rx, ry, rz = getElementRotation(editingSign)
			triggerServerEvent("saveLCDSignPositionEvent", localPlayer, localPlayer, getElementData(editingSign, "dbid"), {x, y, z, rx, ry, rz, getElementInterior(editingSign), getElementDimension(editingSign)})
			editingSign = false
			originalSignPos = false
			exports["tm_controls"]:removeControlPack("lcd-signs")
		elseif getKeyState("d") then
			local x, y, z = getPositionFromElementOffset(editingSign, 0, 0.05, 0)
			setElementPosition(editingSign, x, y, z)
		elseif getKeyState("a") then
			local x, y, z = getPositionFromElementOffset(editingSign, 0, -0.05, 0)
			setElementPosition(editingSign, x, y, z)
		elseif getKeyState("s") then
			local x, y, z = getPositionFromElementOffset(editingSign, 0.05, 0, 0)
			setElementPosition(editingSign, x, y, z)
		elseif getKeyState("w") then
			local x, y, z = getPositionFromElementOffset(editingSign, -0.05, 0, 0)
			setElementPosition(editingSign, x, y, z)
		elseif getKeyState("q") then
			local _, _, rz = getElementRotation(editingSign)
			setElementRotation(editingSign, 0, 0, rz + 1)
		elseif getKeyState("e") then
			local _, _, rz = getElementRotation(editingSign)
			setElementRotation(editingSign, 0, 0, rz - 1)
		elseif getKeyState("space") then
			local x, y, z = getPositionFromElementOffset(editingSign, 0, 0, 0.025)
			setElementPosition(editingSign, x, y, z)
		elseif getKeyState("lshift") then
			local x, y, z = getPositionFromElementOffset(editingSign, 0, 0, -0.025)
			setElementPosition(editingSign, x, y, z)
		end
	end
end
