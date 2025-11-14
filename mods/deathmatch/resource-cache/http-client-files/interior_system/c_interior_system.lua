--loadstring(exports.dgs:dgsG2DLoadHooker())()  --Load G2D Hooker
loadstring(exports.dgs:dgsImportFunction())()

purchaseProperty = {
    button = {},
    window = {},
    label = {},
    rad = {}
}

gInteriorName, gOwnerName, gBuyMessage, gBizMessage = nil

timer = nil

currencyCharacter = exports["global"]:getCurrencyCharacter()
-- Mensaje al entrar
function showIntName(name, ownerName, inttype, cost, ID, bizMsg)
	bizMessage = bizMsg
	if (isElement(gInteriorName) and dgsGetVisible(gInteriorName)) then
		if timer and isTimer(timer) then
			killTimer(timer)
			timer = nil
		end

		destroyElement(gInteriorName)
		gInteriorName = nil

		if isElement(gOwnerName) then
			destroyElement(gOwnerName)
			gOwnerName = nil
		end

		if (gBuyMessage) then
			destroyElement(gBuyMessage)
			gBuyMessage = nil
		end

		if (gBizMessage) then
			destroyElement(gBizMessage)
			gBizMessage = nil
		end

	end
	if name == "None" then
		return
	elseif name then
		if (inttype == 3) then -- Nombre del interior y Propietario para alquilado
			gInteriorName = dgsCreateLabel(0.0, 0.84, 1.0, 0.3, tostring(name), true)
			dgsSetFont(gInteriorName, intNameFont)
			dgsLabelSetHorizontalAlign(gInteriorName, "center", true)
			dgsSetAlpha(gInteriorName, 0.0)

			if (exports.integration:isPlayerTrialAdmin(localPlayer) and getElementData(localPlayer, "duty_admin") == 1) or exports.global:hasItem(localPlayer, 4, ID) then
				gOwnerName = dgsCreateLabel(0.0, 0.90, 1.0, 0.3, "Alquilado por: " .. tostring(ownerName), true)
				dgsSetFont(gOwnerName, "default")
				dgsLabelSetHorizontalAlign(gOwnerName, "center", true)
				dgsSetAlpha(gOwnerName, 0.0)
			end

		else -- Nombre del interior y Propietario para el resto
			if bizMessage then
				gInteriorName = dgsCreateLabel(0.0, 0.80, 1.0, 0.3, tostring(name), true)
				gBizMessage = dgsCreateLabel(0.0, 0.864, 1.0, 0.3, tostring(bizMessage), true)
				dgsLabelSetHorizontalAlign(gBizMessage, "center", true)
				dgsSetAlpha(gBizMessage, 0.0)
				dgsSetFont(gBizMessage, BizNoteFont)
			else
				gInteriorName = dgsCreateLabel(0.0, 0.84, 1.0, 0.3, tostring(name), true)
			end
			dgsSetFont(gInteriorName, intNameFont)
			dgsLabelSetHorizontalAlign(gInteriorName, "center", true)
			dgsSetAlpha(gInteriorName, 0.0)
			if (exports.integration:isPlayerTrialAdmin(localPlayer) and getElementData(localPlayer, "duty_admin") == 1) or exports.global:hasItem(localPlayer, 4, ID) or exports.global:hasItem(localPlayer, 5, ID) then
				gOwnerName = dgsCreateLabel(0.0, 0.90, 1.0, 0.3, "Propietario: " .. tostring(ownerName), true)
				dgsSetFont(gOwnerName, "default")
				dgsLabelSetHorizontalAlign(gOwnerName, "center", true)
				dgsSetAlpha(gOwnerName, 0.0)
			end
		end
		if (ownerName == "None") and (inttype == 3) then -- Tipo 3 sin dueño (alquilable)
			gBuyMessage = dgsCreateLabel(0.0, 0.915, 1.0, 0.3, "Presiona F para alquilar por " .. currencyCharacter .. tostring(exports.global:formatMoney(cost)) .. ".", true)
			dgsSetFont(gBuyMessage, "default")
			dgsLabelSetHorizontalAlign(gBuyMessage, "center", true)
			dgsSetAlpha(gBuyMessage, 0.0)
		elseif (ownerName == "None") and (inttype < 2) then -- Sin dueño de cualquier otro tipo
			gBuyMessage = dgsCreateLabel(0.0, 0.915, 1.0, 0.3, "Presiona F para comprar por " .. currencyCharacter .. tostring(exports.global:formatMoney(cost)) .. ".", true)
			dgsSetFont(gBuyMessage, "default")
			dgsLabelSetHorizontalAlign(gBuyMessage, "center", true)
			dgsSetAlpha(gBuyMessage, 0.0)
		else
			local msg = "Presiona F para entrar."
			gBuyMessage = dgsCreateLabel(0.0, 0.915, 1.0, 0.3, msg, true)
			dgsSetFont(gBuyMessage, "default")
			dgsLabelSetHorizontalAlign(gBuyMessage, "center", true)
		end

		timer = setTimer(fadeMessage, 50, 20, true)
	end
end
addEvent("displayInteriorName", true)
addEventHandler("displayInteriorName", root, showIntName)


function fadeMessage(fadein)
	local alpha = dgsGetAlpha(gInteriorName)

	if (fadein) and (alpha) then
		local newalpha = alpha + 0.05
		dgsSetAlpha(gInteriorName, newalpha)
		if isElement(gOwnerName) then
			dgsSetAlpha(gOwnerName, newalpha)
		end

		if (gBuyMessage) then
			dgsSetAlpha(gBuyMessage, newalpha)
		end

		if gBizMessage then
			dgsSetAlpha(gBizMessage, newalpha)
		end

		if(newalpha>=1.0) then
			timer = setTimer(hideIntName, 15000, 1)
		end
	elseif (alpha) then
		local newalpha = alpha - 0.05
		dgsSetAlpha(gInteriorName, newalpha)
		if isElement(gOwnerName) then
			dgsSetAlpha(gOwnerName, newalpha)
		end

		if (gBuyMessage) then
			dgsSetAlpha(gBuyMessage, newalpha)
		end

		if (gBizMessage) then
			dgsSetAlpha(gBizMessage, newalpha)
		end

		if(newalpha<=0.0) then
			destroyElement(gInteriorName)
			gInteriorName = nil

			if isElement(gOwnerName) then
				destroyElement(gOwnerName)
				gOwnerName = nil
			end

			if (gBuyMessage) then
				destroyElement(gBuyMessage)
				gBuyMessage = nil
			end

			if (gBizMessage) then
				destroyElement(gBizMessage)
				gBizMessage = nil
			end
		end
	end
end

function hideIntName()
	setTimer(fadeMessage, 50, 20, false)
end

--[[
-- Creation of clientside blips
function createBlipsFromTable(interiors)
	-- remove existing house blips
	for key, value in ipairs(getElementsByType("blip")) do
		local blipicon = getBlipIcon(value)

		if (blipicon == 31 or blipicon == 32) then
			destroyElement(value)
		end
	end

	-- spawn the new ones
	for key, value in ipairs(interiors) do
		createBlipAtXY(interiors[key][1], interiors[key][2], interiors[key][3])
	end
end
addEvent("createBlipsFromTable", true)
addEventHandler("createBlipsFromTable", root, createBlipsFromTable)
]]

function createBlipAtXY(inttype, x, y)
	if inttype and tonumber(inttype) then
		if inttype == 3 then inttype = 0 end
		createBlip(x, y, 10, 31+inttype, 2, 255, 0, 0, 255, 0, 300)
	end
end
addEvent("createBlipAtXY", true)
addEventHandler("createBlipAtXY", root, createBlipAtXY)

function removeBlipAtXY(inttype, x, y)
	if inttype == 3 or type(inttype) ~= 'number' then inttype = 0 end
	for key, value in ipairs(getElementsByType("blip")) do
		local bx, by, bz = getElementPosition(value)
		local icon = getBlipIcon(value)

		if (icon==31+inttype and bx==x and by==y) then
			destroyElement(value)
			break
		end
	end
end
addEvent("removeBlipAtXY", true)
addEventHandler("removeBlipAtXY", root, removeBlipAtXY)

local house = nil
local houseID = nil
function showHouseMenu(absX, absY)
	rightclick = exports.rightclick

	local interior = house
	if getElementType(house) == "elevator" then
		interior = getElementByID('int' .. houseID) or interior
	end

	rcMenu = rightclick:create(getElementData(interior, "name") or ("Interior ID #" .. tostring(houseID)))
	local row = { }

	row.lock = rightclick:addRow("Bloquear/Desbloquear")
	addEventHandler("onClientGUIClick", row.lock, lockUnlockHouse, false)

	row.knock = rightclick:addRow("Llamar a la Puerta")
	addEventHandler("onClientGUIClick", row.knock, knockHouse, false)
	
	-- tm_furniture
	if getElementDimension(localPlayer) == tonumber(houseID) and hasKey(houseID) then
		row.furniture = rightclick:addRow("Editar Muebles")
		addEventHandler("onClientGUIClick", row.furniture, function()
			triggerServerEvent("toggleFurnitureEditor", localPlayer, localPlayer)
		end, false)
	end

	if getElementType(house) == "interior" then
		if hasKey(houseID, true) then
			row.note = rightclick:addRow("Editar Mensaje de Saludo")
			addEventHandler("onClientGUIClick", row.note, function()
				dgsSetInputEnabled(true)
				local width, height = 506, 103
				local sx, sy = dgsGetScreenSize()
				local posX = (sx/2)-(width/2)
				local posY = (sy/2)-(height/2)
				wBizNote = dgsCreateWindow(posX, posY, width, height, "Editar Mensaje de Saludo - " .. (getElementData(house, "name") or ("Interior ID #" .. tostring(houseID))), false)
				dgsWindowSetCloseButtonEnabled(wBizNote, false)
				local eBizNote = dgsCreateEdit(9, 2, 488, 40, "", false, wBizNote)
				local bRemove = dgsCreateButton(9, 48, 163, 28, "Eliminar", false, wBizNote)
				local bSave = dgsCreateButton(172, 48, 163, 28, "Guardar", false, wBizNote)
				local bCancel = dgsCreateButton(335, 48, 163, 28, "Cancelar", false, wBizNote)
				addEventHandler("onDgsMouseClickDown", bRemove, function()
					if triggerServerEvent("businessSystem:setBizNote", localPlayer, localPlayer, houseID) then
						hideHouseMenu()
					end
				end, false)

				addEventHandler("onDgsMouseClickDown", bSave, function()
					if triggerServerEvent("businessSystem:setBizNote", localPlayer, localPlayer, houseID, dgsGetText(eBizNote)) then
						hideHouseMenu()
					end
				end, false)

				addEventHandler("onDgsMouseClickDown", bCancel, function()
					if wBizNote then
						destroyElement(wBizNote)
						wBizNote = nil
					end
				end, false)

			end, false)
		end

		local interiorStatus = getElementData(house, "status")
		local interiorType = interiorStatus.type or 2
		if interiorType >= 0 and interiorType < 3 then
			row.mailbox = rightclick:addRow("Buzón")
			addEventHandler("onClientGUIClick", row.mailbox, function(button)
				if button == "left" and not getElementData(localPlayer, "exclusiveGUI") then
					triggerServerEvent("openFreakinInventory", localPlayer, house, absX, absY)
				end
			end, false)
		end
	end
end

local lastKnocked = 0
function knockHouse()
	local tick = getTickCount()
	if tick - lastKnocked > 5000 then
		triggerServerEvent("onKnocking", localPlayer, house)
		hideHouseMenu()
		lastKnocked = tick
	else
		outputChatBox("Por favor, espera un poco antes de llamar de nuevo.", 255, 0, 0)
	end
end


function lockUnlockHouse( )
	local tick = getTickCount( )
	if tick - lastKnocked > 2000 then
		local px, py, pz = getElementPosition(localPlayer)
		local interiorEntrance = getElementData(house, "entrance")
		local interiorExit = getElementData(house, "exit")

		if getElementType(house) == "elevator" then
			interiorEntrance = { x = interiorEntrance[1], y = interiorEntrance[2], z = interiorEntrance[3] }
			interiorExit = { x = interiorExit[1], y = interiorExit[2], z = interiorExit[3] }
		end

		local x, y, z = getElementPosition(house)
		if getDistanceBetweenPoints3D(interiorEntrance.x, interiorEntrance.y, interiorEntrance.z, px, py, pz) < 5 then
			triggerServerEvent( "lockUnlockHouseID", localPlayer, houseID, nil, house )
		elseif getDistanceBetweenPoints3D(interiorExit.x, interiorExit.y, interiorExit.z, px, py, pz) < 5 then
			triggerServerEvent( "lockUnlockHouseID", localPlayer, houseID, nil, house )
		end
		hideHouseMenu()
	end
end

function hideHouseMenu( )
	--[[if wRightClick then
		destroyElement( wRightClick )
		wRightClick = nil
		showCursor( false )
	end]]
	if wBizNote then
		destroyElement(wBizNote)
		wBizNote = nil
	end
	house = nil
	houseID = nil
	dgsSetInputEnabled(false)
	showCursor(false)
end

function hasKey( key, biz_only )
	if (not biz_only and exports.global:hasItem(localPlayer, 4, key)) or exports.global:hasItem(localPlayer, 5,key) then
		return true, false
	else
		if getElementData(localPlayer, "duty_admin") == 1 then
			return true, true
		else
			return false, false
		end
	end
	return false, false
end

function clickHouse(button, state, absX, absY, wx, wy, wz, e)
	--outputDebugString(tostring(e))
	if (button == "right") and (state=="down") and not e then
		if getElementData(localPlayer, "exclusiveGUI") then
			return
		end

		local element, id = nil, nil
		local px, py, pz = getElementPosition(localPlayer)
		local x, y, z = nil
		local interiorres = getResourceRootElement(getResourceFromName("interior_system"))
		local elevatorres = getResourceRootElement(getResourceFromName("elevator-system"))

		for key, value in ipairs(getElementsByType("colshape")) do
			x, y, z = getElementPosition(value)
			local minx, miny, minz, maxx, maxy, maxz
			local offset = 4

			minx = x - offset
			miny = y - offset
			minz = z - offset

			maxx = x + offset
			maxy = y + offset
			maxz = z + offset

			if (wx >= minx and wx <=maxx) and (wy >= miny and wy <=maxy) and (wz >= minz and wz <=maxz) then
				local dbid = getElementData(getElementParent( value ), "dbid")
				if getElementType(getElementParent( value )) == "interior" then -- house found
					element = getElementParent( value )
					id = dbid
					break
				elseif  getElementType(getElementParent( value ) ) == "elevator" then
					-- it's an elevator
					if getElementData(value, "dim") and getElementData(value, "dim")  ~= 0 then
						element = getElementParent( value )
						id = getElementData(value, "dim")
						break
					elseif getElementData( getElementData( value, "other" ), "dim")  and getElementData( getElementData( value, "other" ), "dim")  ~= 0 then
						element = getElementParent( value )
						id = getElementData( getElementData( value, "other" ), "dim")
						break
					end
				end
			end
		end

		if element then
			if getDistanceBetweenPoints3D(x, y, z, px, py, pz) < 5 then
				ax, ay = getScreenFromWorldPosition(x, y, z, 0, false)
				if ax then
					hideHouseMenu()
					house = element
					houseID = id
					showHouseMenu(absX, absY)
				end
			else
				--outputChatBox("You are too far away from this house.", 255, 0, 0)
			end
		else
			hideHouseMenu()
		end
	end
end
addEventHandler("onClientClick", root, clickHouse, true)

local cache = { }
function findProperty(thePlayer, dimension)
	local dbid = tonumber(dimension) or getElementDimension( thePlayer )
	if dbid > 0 then
		if cache[ dbid ] then
			return unpack( cache[ dbid ] )
		end
		-- find the entrance and exit
		local entrance, exit = nil, nil
		local res = exports.global:isResourceRunning( 'interior_load' )
		if res then
			for key, value in pairs( getElementsByType( "pickup", res ) ) do
				if getElementData(value, "dbid") == dbid then
					entrance = value
					break
				end
			end
		end
		if entrance then
			cache[ dbid ] = { dbid, entrance }
			return dbid, entrance
		end
	end
	cache[ dbid ] = { 0 }
	return 0
end

function findParent( element, dimension )
	local dbid, entrance = findProperty( element, dimension )
	return entrance
end

addEvent( "setPlayerInsideInterior", true )
addEventHandler( "setPlayerInsideInterior", getRootElement( ),
	function( targetLocation, targetInterior, furniture, camerafade)
		setTimer(function()
			if camerafade then
				fadeCamera(true)
			end
		end, 2000, 1)

		for i = 0, 4 do
    		setInteriorFurnitureEnabled(i, furniture and true or false)
		end
		--[[
		local adminnote = tostring(getElementData(targetInterior, "adminnote"))
		if string.sub(tostring(adminnote),1,8) ~= "userdata" and adminnote ~= "\n" and getElementData(localPlayer, "duty_admin") == 1 then
			outputChatBox("[INT MONITOR]: "..adminnote:gsub("\n", " ").."[..]", 255,0,0)
			outputChatBox("'/checkint "..getElementData(targetInterior, "dbid").." 'for details.",255,255,0)
		end
		]]
	end
)

addEvent( "setPlayerInsideInterior2", true )
addEventHandler( "setPlayerInsideInterior2", getRootElement( ),
	function( targetLocation, targetInterior, furniture)
		if inttimer then
			outputDebugString("setPlayerInsideInterior2: aborted because of inttimer")
			return
		end

		targetLocation = tempFix( targetLocation )

		if targetLocation.dim ~= 0 then
			setGravity(0)
		end

		setElementFrozen(localPlayer, true)
		setElementPosition(localPlayer, targetLocation.x, targetLocation.y, targetLocation.z, true)

		local currentInt = getElementInterior(localPlayer)
		local currentDim = getElementDimension(localPlayer)
		if(targetLocation.int ~= currentInt) then
			setElementInterior(localPlayer, targetLocation.int)
		end
		if(targetLocation.dim ~= currentDim) then
			setElementDimension(localPlayer, targetLocation.dim)
		end

		setCameraInterior(targetLocation.int)

		local rot = targetLocation.rot or targetLocation[INTERIOR_ANGLE]
		if rot then
			setPedRotation( localPlayer, rot )
		end

		for i = 0, 4 do
    		setInteriorFurnitureEnabled(i, furniture and true or false)
		end

		inttimer = setTimer(onPlayerPutInInteriorSecond, 1000, 1, targetLocation.dim, targetLocation.int)

		if false and targetInterior then
			local adminnote = tostring(getElementData(targetInterior, "adminnote"))
			if string.sub(tostring(adminnote),1,8) ~= "userdata" and adminnote ~= "\n" and getElementData(localPlayer, "duty_admin") == 1 then
				outputChatBox("[INT MONITOR]: "..adminnote:gsub("\n", " ").."[..]", 255,0,0)
				outputChatBox("'/checkint "..getElementData(targetInterior, "dbid").." 'para detalles.",255,255,0)
			end
		end
	end
)

function onPlayerPutInInteriorSecond(dimension, interior)
	setCameraInterior(interior)

	local safeToSpawn = true
	if(getResourceFromName("object-system"))then
		safeToSpawn = exports['object-system']:isSafeToSpawn()
	end

	if (safeToSpawn) then
		inttimer = nil
		if isElement(localPlayer) then
			setTimer(onPlayerPutInInteriorThird, 1000, 1)
		end
	else
		setTimer(onPlayerPutInInteriorSecond, 1000, 1, dimension, interior)
	end
end

function onPlayerPutInInteriorThird()
	setGravity(0.008)
	setElementFrozen(localPlayer, false)
	inttimer = nil
end

local starttime = false
local function updateIconAlpha( )
	local time = getTickCount( ) - starttime
	-- if time > 20000 then
		-- removeIcon( )
	-- else
		time = time % 1000
		local alpha = 0
		if time < 500 then
			alpha = time / 500
		else
			alpha = 1 - ( time - 500 ) / 500
		end

		dgsSetAlpha(help_icon, alpha)
		dgsSetAlpha(icon_label_shadow, alpha)
		dgsSetAlpha(icon_label, alpha)
	--end
end

function showLoadingProgress(stats_numberOfInts, delayTime)
	if help_icon then
		removeIcon()
	end
	local title = stats_numberOfInts.." interiores (ETA: "..string.sub(tostring((tonumber(delayTime)-5000)/(60*1000)), 1, 3).." minutos) están siendo cargados. No entres en pánico si tu casa aún no ha aparecido. "
	local screenwidth, screenheight = dgsGetScreenSize()
	help_icon = dgsCreateStaticImage(screenwidth-25,6,20,20,"icon.png",false)
	icon_label_shadow = dgsCreateLabel(screenwidth-829,11,800,20,title,false)
	dgsSetFont(icon_label_shadow,"default-bold")
	dgsLabelSetColor(icon_label_shadow,0,0,0)
	dgsLabelSetHorizontalAlign(icon_label_shadow,"right",true)

	icon_label = dgsCreateLabel(screenwidth-830,10,800,20,title,false)
	dgsSetFont(icon_label,"default-bold")
	dgsLabelSetHorizontalAlign(icon_label,"right",true)

	starttime = getTickCount( )
	updateIconAlpha( )
	addEventHandler( "onClientRender", getRootElement( ), updateIconAlpha )

	setTimer(function ()
		if help_icon then
			removeIcon()
		end
	end, delayTime+10000 , 1)
end
addEvent("interior:showLoadingProgress",true)
addEventHandler("interior:showLoadingProgress",root,showLoadingProgress)
--addCommandHandler("fu",showLoadingProgress)

function removeIcon()
	removeEventHandler( "onClientRender", getRootElement( ), updateIconAlpha )
	destroyElement(icon_label_shadow)
	destroyElement(icon_label)
	destroyElement(help_icon)
	icon_label_shadow, icon_label, help_icon = nil
end

local incompatibleForFurniture = {
	[66] = true,
}

local sx, sy = dgsGetScreenSize()
function purchasePropertyGUI(interior, cost, isHouse, isRentable, neighborhood)
	if isElement(purchaseProperty.window[1]) then
		closePropertyGUI()
	end

	if getElementData(localPlayer, "exclusiveGUI") then
		return false
	end

	local intID = getElementData(interior, "dbid")
	local viewstate = getElementData( localPlayer, "viewingInterior" )
	if viewstate then
		triggerServerEvent("endViewPropertyInterior", localPlayer, localPlayer)
		return
	end
	showCursor(true)

	setElementData(localPlayer, "exclusiveGUI", true, false)

	purchaseProperty.window[1] = dgsCreateWindow(sx/2-499/2, sy/2-210/2, 499, 210, "Compra de Propiedad", false)
	dgsWindowSetSizable(purchaseProperty.window[1], false)
	dgsWindowSetCloseButtonEnabled(purchaseProperty.window[1], false)
	--dgsSetAlpha(purchaseProperty.window[1], 0.89)
	--exports.global:centerWindow(purchaseProperty.window[1])

	local margin = 13
	local btnW = 113
	local btnPosX = margin
	local fTable = {}
	for k,v in pairs(getElementData(localPlayer, "faction")) do
		if exports.factions:hasMemberPermissionTo(localPlayer, k, "manage_interiors") then
			fTable[k] = v
		end
	end


	local btnTextSet = {"Comprar con Efectivo", "Comprar por Banco"}
	if exports.global:hasItem(localPlayer, 262) and (cost <= 40000) and isHouse and not isRentable then
		btnTextSet = {"Comprar con Token", "Comprar por Banco"}
		exports.hud:sendBottomNotification(localPlayer, "Consejo", "Estás usando un nuevo personaje, por lo tanto tienes un token de casa en tu personaje que puede usarse para comprar esta casa.")
	end
	if exports.global:countTable(fTable) > 0 then
		btnTextSet = {"Comprar \npara personal", "Comprar \npara facción"}
	end
	
	purchaseProperty.button[1] = dgsCreateButton(btnPosX, 135, btnW, 43, btnTextSet[1], false, purchaseProperty.window[1])
	--dgsSetProperty(purchaseProperty.button[1], "NormalTextColour", "FFAAAAAA")
	btnPosX = btnPosX + btnW + margin/2
	purchaseProperty.button[2] = dgsCreateButton(btnPosX, 135, btnW, 43, btnTextSet[2], false, purchaseProperty.window[1])
	--dgsSetProperty(purchaseProperty.button[2], "NormalTextColour", "FFAAAAAA")
	btnPosX = btnPosX + btnW + margin/2
	purchaseProperty.button[4] = dgsCreateButton(btnPosX, 135, btnW, 43, "Previsualizar Interior", false, purchaseProperty.window[1])
	--dgsSetProperty(purchaseProperty.button[4], "NormalTextColour", "FFAAAAAA")
	btnPosX = btnPosX + btnW + margin/2
	purchaseProperty.button[3] = dgsCreateButton(btnPosX, 135, btnW, 43, "Cerrar", false, purchaseProperty.window[1])
	--dgsSetProperty(purchaseProperty.button[3], "NormalTextColour", "FFAAAAAA")

	purchaseProperty.label[2] = dgsCreateLabel(110, 21, 315, 20, "Luego puedes seleccionar tu método de pago.", false, purchaseProperty.window[1])
	purchaseProperty.label[3] = dgsCreateLabel(20, 49, 88, 15, "Nombre del Interior:", false, purchaseProperty.window[1])
	purchaseProperty.label[6] = dgsCreateLabel(20, 69, 93, 15, "Vecindario:", false, purchaseProperty.window[1])
	purchaseProperty.label[4] = dgsCreateLabel(20, 89, 100, 15, "Costo:", false, purchaseProperty.window[1])
	purchaseProperty.label[5] = dgsCreateLabel(250, 89, 73, 15, "Impuesto:", false, purchaseProperty.window[1])
	purchaseProperty.label[11] = dgsCreateLabel(20, 109, 315, 15, "¿Deseas que se habiliten muebles?", false, purchaseProperty.window[1]) -- Muebles

	purchaseProperty.label[7] = dgsCreateLabel(117, 49, 400, 15, "", false, purchaseProperty.window[1]) -- Nombre
	purchaseProperty.label[9] = dgsCreateLabel(117, 69, 400, 15, "", false, purchaseProperty.window[1]) -- Área
    purchaseProperty.label[8] = dgsCreateLabel(117, 89, 91, 15, "", false, purchaseProperty.window[1]) -- Costo
    purchaseProperty.label[10] = dgsCreateLabel(323, 89, 98, 15, "", false, purchaseProperty.window[1]) -- Impuesto

    purchaseProperty.rad[1] = dgsCreateRadioButton(245, 107, 50, 20, "Sí", false, purchaseProperty.window[1])
    purchaseProperty.rad[2] = dgsCreateRadioButton(295, 107, 50, 20, "No", false, purchaseProperty.window[1])
    dgsRadioButtonSetSelected(purchaseProperty.rad[1], true)

    if incompatibleForFurniture[getElementData(interior, "exit")[4]] then
    	dgsSetEnabled(purchaseProperty.rad[1], false)
    	dgsSetEnabled(purchaseProperty.rad[2], false)
    end

	--dgsSetFont(purchaseProperty.label[1], "default-bold")
	dgsSetFont(purchaseProperty.label[2], "default-bold")
	dgsSetFont(purchaseProperty.label[3], "default-bold")
	dgsSetFont(purchaseProperty.label[4], "default-bold")
	dgsSetFont(purchaseProperty.label[5], "default-bold")
	dgsSetFont(purchaseProperty.label[6], "default-bold")

	addEventHandler("onDgsMouseClickDown", purchaseProperty.button[3], closePropertyGUI, false)

	addEventHandler( "onDgsMouseClickDown" ,purchaseProperty.button[1],
	function()
		local btnText = dgsGetText(purchaseProperty.button[1])
		if btnText == "Comprar con Efectivo" then
			triggerServerEvent("buypropertywithcash", localPlayer, interior, cost, isHouse, isRentable, dgsRadioButtonGetSelected(purchaseProperty.rad[1]))
			closePropertyGUI()
		elseif btnText == "Comprar con Token" then
			triggerServerEvent("buypropertywithtoken", localPlayer, interior, dgsRadioButtonGetSelected(purchaseProperty.rad[1]))
			closePropertyGUI()
		else
			btnTextSet = {"Comprar con Efectivo", "Comprar por Banco", "Comprar con Token"}
			dgsSetText(purchaseProperty.button[1], btnTextSet[1])
			dgsSetText(purchaseProperty.button[2], btnTextSet[2])
			dgsSetText(purchaseProperty.button[4], btnTextSet[3])
			dgsSetEnabled(purchaseProperty.button[4], false)
			dgsSetProperty(purchaseProperty.button[4], "NormalTextColour", "FF00FF00")
			if exports.global:hasItem(localPlayer, 262) and (cost <= 40000) and isHouse and not isRentable then
				exports.hud:sendBottomNotification(localPlayer, "Consejo", "Estás usando un nuevo personaje, por lo tanto tienes un token de casa en tu personaje que puede usarse para comprar esta casa.")
				dgsSetEnabled(purchaseProperty.button[4], true)
			end
		end
	end, false)

	addEventHandler( "onDgsMouseClickDown" ,purchaseProperty.button[2],
	function()
		local btnText = dgsGetText(purchaseProperty.button[2])
		if btnText == "Comprar por Banco" then
			triggerServerEvent("buypropertywithbank", localPlayer, interior, cost, isHouse, isRentable, dgsRadioButtonGetSelected(purchaseProperty.rad[1]))
			closePropertyGUI()
		else
			if isRentable then
				outputChatBox("Las facciones no pueden poseer propiedades alquilables en este momento.", 255, 0, 0)
			else
				startBuyingForFaction(interior, cost, isHouse, dgsRadioButtonGetSelected(purchaseProperty.rad[1]))
				--triggerServerEvent("buypropertyForFaction", localPlayer, interior, cost, isHouse, dgsRadioButtonGetSelected(purchaseProperty.rad[1]), selectedFaction)
				--closePropertyGUI()
			end
		end
	end, false)

	addEventHandler( "onDgsMouseClickDown" ,purchaseProperty.button[4],
	function()
		local btnText = dgsGetText(purchaseProperty.button[4])
		if btnText == "Previsualizar Interior" then
			triggerServerEvent("viewPropertyInterior", localPlayer, intID)
			closePropertyGUI()
		else
			triggerServerEvent("buypropertywithtoken", localPlayer, interior, dgsRadioButtonGetSelected(purchaseProperty.rad[1]))
			closePropertyGUI()
		end
	end, false)

    local interiorName = getElementData(interior, "name")
	if isHouse then
		local theTax = exports.payday:getPropertyTaxRate(0)
		purchaseProperty.label[1] = dgsCreateLabel(50, 5, 419, 18, "Por favor confirma la siguiente información sobre esta propiedad.", false, purchaseProperty.window[1])
		dgsLabelSetHorizontalAlign(purchaseProperty.label[1], "center", false)
		taxtax = cost * theTax
		dgsSetText(purchaseProperty.label[10], ""..currencyCharacter..""..exports.global:formatMoney(taxtax).."")
	elseif isRentable then
		dgsSetText(purchaseProperty.window[1], "Alquilar Propiedad")
		purchaseProperty.label[1] = dgsCreateLabel(50, 5, 419, 18, "Por favor confirma la siguiente información sobre esta propiedad alquilable.", false, purchaseProperty.window[1])
		dgsLabelSetHorizontalAlign(purchaseProperty.label[1], "center", false)
		dgsSetVisible(purchaseProperty.label[5], false)
		dgsSetText(purchaseProperty.label[4], "Costo por Pago:")
	else
		local theTax = exports.payday:getPropertyTaxRate(1)
		dgsSetText(purchaseProperty.window[1], "Compra de Negocio")
		purchaseProperty.label[1] = dgsCreateLabel(50, 5, 419, 18, "Por favor confirma la siguiente información sobre esta propiedad de negocio.", false, purchaseProperty.window[1])
		dgsLabelSetHorizontalAlign(purchaseProperty.label[1], "center", false)
		taxtax = cost * theTax
		dgsSetText(purchaseProperty.label[10], ""..currencyCharacter..""..exports.global:formatMoney(taxtax).."")
	end
	dgsSetText(purchaseProperty.label[9], neighborhood)
	dgsSetText(purchaseProperty.label[7], tostring(interiorName))
	dgsSetText(purchaseProperty.label[8], ""..currencyCharacter..""..exports.global:formatMoney(cost).."")
end
addEvent( "openPropertyGUI", true )
addEventHandler( "openPropertyGUI", getRootElement( ), purchasePropertyGUI)


function closePropertyGUI()
	destroyElement(purchaseProperty.window[1])
	showCursor(false)
	setElementData(localPlayer, "exclusiveGUI", false, false)
	closeStartBuying()
end

local factionBuyGUI = {
    button = {},
    window = {},
    combobox = {}
}
function startBuyingForFaction(interior, cost, isHouse, furniture)
	closeStartBuying()

    factionBuyGUI.window[1] = dgsCreateWindow(sx/2-399/2, sy/2-121/2, 399, 121, "Selecciona la facción para este interior", false)
    dgsWindowSetSizable(factionBuyGUI.window[1], false)
	dgsWindowSetCloseButtonEnabled(factionBuyGUI.window[1], false)
	dgsSetAlpha(factionBuyGUI.window[1], 0.89)
	dgsSetEnabled(purchaseProperty.window[1], false)

    factionBuyGUI.button[1] = dgsCreateButton(13, 40, 111, 42, "Cancelar", false, factionBuyGUI.window[1])
    dgsSetProperty(factionBuyGUI.button[1], "NormalTextColour", "FFAAAAAA")
    factionBuyGUI.combobox[1] = dgsCreateComboBox(13, 5, 366, 30, "Selecciona una facción para comprar", false, factionBuyGUI.window[1])
    factionBuyGUI.button[2] = dgsCreateButton(268, 40, 111, 42, "Aceptar", false, factionBuyGUI.window[1])
    dgsSetProperty(factionBuyGUI.button[2], "NormalTextColour", "FFAAAAAA")

    for k,v in pairs(getElementData(localPlayer, "faction")) do
    	if exports.factions:hasMemberPermissionTo(localPlayer, k, "manage_interiors") then
    		dgsComboBoxAddItem(factionBuyGUI.combobox[1], exports.factions:getFactionName(k))
    	end
    end

    addEventHandler("onDgsMouseClickDown", factionBuyGUI.button[2], function()
    	local name = dgsComboBoxGetItemText(factionBuyGUI.combobox[1], dgsComboBoxGetSelectedItem(factionBuyGUI.combobox[1]))

    	if name ~= "Selecciona una facción para comprar" then
			triggerServerEvent("buypropertyForFaction", localPlayer, interior, cost, isHouse, dgsRadioButtonGetSelected(purchaseProperty.rad[1]), name)
    		closePropertyGUI()
    	else
    		outputChatBox("Por favor selecciona una facción.", 255, 0, 0)
    	end
    end, false)

    addEventHandler("onDgsMouseClickDown", factionBuyGUI.button[1], closeStartBuying, false)
end

function closeStartBuying()
	if factionBuyGUI.window[1] and isElement(factionBuyGUI.window[1]) then
		destroyElement(factionBuyGUI.window[1])
		factionBuyGUI.window[1] = nil
		if purchaseProperty.window[1] and isElement(purchaseProperty.window[1]) then
			dgsSetEnabled(purchaseProperty.window[1], true)
		end
	end
end
