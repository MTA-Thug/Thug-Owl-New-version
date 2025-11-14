DGS = exports["dgs"]

local rbsGUI = {
	window = {},
	button = {},
	label = {},
	scrollpane = {},
	image = {},
}

local rbsGUIShowing = false
function createRoadBlockGUI()
	if rbsGUIShowing then
		closeRoadBlockGUIs()
		return
	else
		isInFaction = false
		factions = {}
		
		for k, v in pairs(factionsWithRBS) do
			if exports["factions"]:isPlayerInFaction(localPlayer, tonumber(v)) then
				isInFaction = true
				factions[v] = true
			end
		end
		
		if isInFaction == false then
			return
		end
		
		if getPedOccupiedVehicle(localPlayer) then
			outputChatBox("No puedes usar esto mientras ocupas un vehículo.", 255, 0, 0)
			return
		end
		
		showCursor(true)
		rbsGUIShowing = true
		
		setElementData(localPlayer, "exclusiveGUI", true)
		
		local screenW, screenH = guiGetScreenSize()
		rbsGUI.window[1] = DGS:dgsCreateWindow(screenW-300, screenH-420, 300, 400, "Colocar Bloqueos de Carretera", false)
		DGS:dgsWindowSetCloseButtonEnabled(rbsGUI.window[1], false)
        DGS:dgsWindowSetSizable(rbsGUI.window[1], false)
		
		rbsGUI.scrollpane["scrollobjects"] = DGS:dgsCreateScrollPane(10, 10, 280, 300, false, rbsGUI.window[1])
		DGS:dgsSetProperty(rbsGUI.scrollpane["scrollobjects"], "scrollBarThick", 0)
		
		local showRbs = {}
		local y = 5
		for k, v in ipairs(roadBlocks) do
			if v.factionIDs then
				for _, facID in pairs(v.factionIDs) do
					if factions[facID] then
						showRbs[k] = v
					end
				end
			end
		end
		
		if showRbs then
			for k, v in pairs(showRbs) do
				rbsGUI.image[k] = DGS:dgsCreateImage(0, y, 280, 110, "itembg.png", false, rbsGUI.scrollpane["scrollobjects"])
				
				rbsGUI.label[k] = DGS:dgsCreateLabel(10, 5, dxGetTextWidth(v.name.." - "..v.id, 1, "default-bold"), 15, v.name.." - "..v.id, false, rbsGUI.image[k])
				DGS:dgsLabelSetHorizontalAlign(rbsGUI.label[k], "left", true)
				DGS:dgsSetFont(rbsGUI.label[k], "default-bold")
				
				rbsGUI.label[k.."2"] = DGS:dgsCreateLabel(10, 20, 180, 50, v.desc, false, rbsGUI.image[k])
				DGS:dgsLabelSetHorizontalAlign(rbsGUI.label[k.."2"], "left", true)
				DGS:dgsSetProperty(rbsGUI.label[k.."2"], "wordBreak", true)
				
				rbsGUI.button[k] = DGS:dgsCreateButton(0, 80, 80, 30, "Generar", false, rbsGUI.image[k])
				addEventHandler("onDgsMouseClickDown", rbsGUI.button[k], function()
					if source == rbsGUI.button[k] then
						createPreviewRoadBlock(k)
					end
				end)
				
				y = y + 120
			end
		end
		
		rbsGUI.button["close"] = DGS:dgsCreateButton(10, 320, 280, 40, "Cerrar", false, rbsGUI.window[1])
		addEventHandler("onDgsMouseClickDown", rbsGUI.button["close"], function()
			if source == rbsGUI.button["close"] then
				closeRoadBlockGUIs()
			end
		end)
	end
end

function closeRoadBlockGUIs()
	setElementData(localPlayer, "exclusiveGUI", false)
	DGS:dgsCloseWindow(rbsGUI.window[1])
	showCursor(false)
	rbsGUIShowing = false
	
	if isElement(previewObject) then
		destroyElement(previewObject)
		previewObject = nil
		previewObjectID = nil
	end
	
	setElementCollisionsEnabled(localPlayer, true)
		
	setCameraTarget(localPlayer)
end

function getPositionFromElementOffset(element,offX,offY,offZ)
    local m = getElementMatrix ( element )  -- Get the matrix
    local x = offX * m[1][1] + offY * m[2][1] + offZ * m[3][1] + m[4][1]  -- Apply transform
    local y = offX * m[1][2] + offY * m[2][2] + offZ * m[3][2] + m[4][2]
    local z = offX * m[1][3] + offY * m[2][3] + offZ * m[3][3] + m[4][3]
    return x, y, z                               -- Return the transformed point
end

local previewObject = nil
local previewObjectID = nil
local roll = 0
local height = 12
local snap = false
local currentState = nil
local objectRotation = nil
local buildTimerStart = nil
local guiTimer = nil

function createPreviewRoadBlock(id)
	previewObjectID = id
	local x, y, z = getPositionFromElementOffset(localPlayer, 0, 2, 0)
	local rz = getPedRotation(localPlayer)
	
	local result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(roadBlocks[id].id))
	if mod then
		objectID = mod.base_id
	else
		objectID = roadBlocks[id].id
	end
	
	previewObject = createObject(objectID, x, y, z, 0, 0, rz+roadBlocks[id].rot)
	_, _, objectRotation = getElementRotation(previewObject)
	
	if mod then
		setElementData(previewObject, "objectID", roadBlocks[id].id)
	end
	
	setElementCollisionsEnabled(localPlayer, false)
	setElementCollisionsEnabled(previewObject, false)
	
	setElementDimension(previewObject, getElementDimension(localPlayer))
	setElementInterior(previewObject, getElementInterior(localPlayer))
	
	if previewObject then
		DGS:dgsSetVisible(rbsGUI.window[1], false)
		currentState = "preview"
		addEventHandler("onClientRender", root, showPreviewRoadBlockScreen)
	end
end

function cancelPreviewRoadBlock()
	removeEventHandler("onClientRender", root, showPreviewRoadBlockScreen)
	currentState = nil
	guiTimer = nil
	buildTimerStart = nil
	
	if isElement(previewObject) then
		destroyElement(previewObject)
		previewObject = nil
	end
	previewObjectID = nil
	
	DGS:dgsSetVisible(rbsGUI.window[1], true)
	setCameraTarget(localPlayer)
end

local sx, sy =  guiGetScreenSize()
sy = sy - 80

function showPreviewRoadBlockScreen()
	if not guiTimer then
		guiTimer = getTickCount()
	end
	
	dxDrawRectangle(10, sy-160, 250, 30, tocolor(100, 100, 100, 200, 230), false) -- FONDO
	dxDrawRectangle(10, sy-130, 250, 170, tocolor(20, 20, 20, 150)) -- FONDO
	
	dxDrawText("Controles de Bloqueo de Carretera:", 20, sy-150, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Clic Izquierdo - Colocar", 20, sy-120, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Clic Derecho - Cancelar", 20, sy-100, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Rueda del Ratón (Arriba/Abajo) - Rotar", 20, sy-80, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("Ctrl Izq + Rueda del Ratón - Ajuste Rotac.", 20, sy-60, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("A - Girar a la Izquierda", 20, sy-40, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("D - Girar a la Derecha", 20, sy-20, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("W - Acercar", 20, sy-0, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("S - Alejar", 20, sy+20, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	
	if getTickCount() - guiTimer > 500 then
		if getKeyState("mouse1") then
			if not buildTimerStart then
				buildTimerStart = getTickCount()
				currentState = "building"
				triggerServerEvent("buildingAnimationOn", localPlayer, localPlayer)
			end

			if getTickCount() - buildTimerStart > 5000 then
				local x, y, z = getElementPosition(previewObject)
				local _, _, rz = getElementRotation(previewObject)
				
				triggerServerEvent("addRoadBlockObject", localPlayer, localPlayer, previewObjectID, x, y, z, rz)
				
				triggerServerEvent("buildingAnimationOff", localPlayer, localPlayer)
				cancelPreviewRoadBlock()
				return
			end
		else
			if buildTimerStart then
				buildTimerStart = nil
				currentState = "preview"
				triggerServerEvent("buildingAnimationOff", localPlayer, localPlayer)
			end
		end
	
		if getKeyState("mouse2") then
			cancelPreviewRoadBlock()
			return
		end
	end
	
	if getKeyState("lctrl") then
		snap = true
	else
		snap = false
	end
	
	local x, y, z = getElementPosition(localPlayer)
	local roofZ = getRoofPosition(x, y, z)
	
	if getKeyState("a") then
		roll = roll - 1
	elseif getKeyState("d") then
		roll = roll + 1
	elseif getKeyState("w") then
		if height > 2 then
			height = height - 0.1
		end
	elseif getKeyState("s") then
		if height < 18 then 
			height = height + 0.1
		end
	end
		
	if roofZ and z + 18 > roofZ then 
	else
		setCameraMatrix(x, y, z+height, x, y, z, roll, 70)
	end
	
	if currentState == "preview" then
		local sx, sy = guiGetScreenSize()
		local relX, relY = getCursorPosition()
		if relX and relY then
			cursorX, cursorY = relX * sx, relY * sy
			local camX, camY, camZ = getCameraMatrix()
			local cursorWorldPosX, cursorWorldPosY, cursorWorldPosZ = getWorldFromScreenPosition(cursorX, cursorY, 1000)
			local hit, hitX, hitY, hitZ, hitElement, normalX, normalY, normalZ = processLineOfSight(camX, camY, camZ, cursorWorldPosX, cursorWorldPosY, cursorWorldPosZ, true, true, true, true, true, true, false, true)
			
			if hitElement and hitElement == localPlayer or hitElement and hitElement == previewObject or hitElement and getElementType(hitElement) == "vehicle" or hitElement and getElementType(hitElement) == "player" or hitElement and getElementType(hitElement) == "ped" then
			
			else
				local x, y, z = getElementPosition(localPlayer)
				if hitX and hitY and hitZ then
					if getDistanceBetweenPoints3D(hitX, hitY, hitZ, x, y, z) <= 10 then
						setElementPosition(previewObject, hitX, hitY, hitZ+roadBlocks[previewObjectID].zOffset)
					end
				end
			end
		end
	end
end

function setPreviewObjectRotation()
	if currentState == "preview" and previewObject then
		if isElementAttached(previewObject) then
			local x, y, z = getElementPosition(localPlayer)
			local gz = getGroundPosition(x, y, z)
			local offset = z - gz
			setElementAttachedOffsets(previewObject, 0, 2, 0-offset+placeableObjects[objectID].zOffset, 0, 0, objectRotation) -- actualizar offsets
		else
			setElementRotation(previewObject, 0, 0, objectRotation)
		end
	end
end

function scrollUP()
	if currentState == "preview" then
		if objectRotation == nil then
			objectRotation = getElementRotation(previewObject)
		end
		if snap then
			objectRotation = objectRotation - 45
		else
			objectRotation = objectRotation - 1
		end
		setPreviewObjectRotation()
	end
end 
  
function scrollDOWN()
	if currentState == "preview" then
		if objectRotation == nil then
			objectRotation = getElementRotation(previewObject)
		end
		if snap then
			objectRotation = objectRotation + 45
		else
			objectRotation = objectRotation + 1
		end
		setPreviewObjectRotation()
	end
end 

bindKey("mouse_wheel_up","down",scrollUP) 
bindKey("mouse_wheel_down","down",scrollDOWN)
