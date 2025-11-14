local currencyCharacter = exports["global"]:getCurrencyCharacter()
loadstring(exports.dgs:dgsImportFunction())() --Import functions before

local blipImports = exports.customblips:createCustomBlip(463.27947998047, -1570.4846191406, 20, 20, "files/blip.png")

function importStartup()
	local importNPC = createPed(57, 517.484375, -1294.724609375, 17.2421875)
	setElementRotation(importNPC, 0, 0, 77)
	setElementDimension(importNPC, 0)
	setElementInterior(importNPC, 0)
	setElementData(importNPC, "talk", 1, true)
	setElementData(importNPC, "name", "Ming Lao", true)
	setElementData(importNPC, "rpp.npc.type", "imports.dealer", true)
	setElementFrozen(importNPC, true)
	--setPedAnimation(importNPC, "INT_OFFICE", "OFF_Sit_Idle_Loop", -1, true, true, false, false)
end
addEventHandler("onClientResourceStart", resourceRoot, importStartup)

importsGUI = {
	window = {},
	button = {},
	label = {},
}

local importsShowing = false
local shader = false
local texture = false

setCameraTarget(localPlayer)

function welcomeToImportsGUIFunction()
	if not importsShowing then
		showCursor(true)
		
		local screenW, screenH = dgsGetScreenSize()
		importsGUI.window["welcome"] = dgsCreateWindow((screenW - 300) / 2, (screenH - 160) / 2, 300, 160, "Importaciones", false)
		dgsWindowSetCloseButtonEnabled(importsGUI.window["welcome"], false)
		dgsWindowSetSizable(importsGUI.window["welcome"], false)
		
		local y = 10
		importsGUI.label[1] = dgsCreateLabel(10, y, 280, 15, "Me gustaría...", false, importsGUI.window["welcome"])
		dgsLabelSetHorizontalAlign(importsGUI.label[1], "center", false)
		y = y + 25
		
		importsGUI.button["buycar"] = dgsCreateButton(10, y, 280, 35, "Comprar un vehículo", false, importsGUI.window["welcome"])
		addEventHandler("onDgsMouseClickDown", importsGUI.button["buycar"], function()
			if source == importsGUI.button["buycar"] then
				destroyElement(importsGUI.window["welcome"])
				importsGUI = {
					button = {},
					window = {},
					label = {}
				}
				showCursor(false)
				
				importsShowing = false
				
				goToImportSelectionGUI()
			end
		end)
		y = y + 45
		
		importsGUI.button["close"] = dgsCreateButton(10, y, 280, 35, "Cerrar", false, importsGUI.window["welcome"])
		y = y + 45
		addEventHandler("onDgsMouseClickDown", 	importsGUI.button["close"], function()
			if (source==	importsGUI.button["close"]) then
				destroyElement(importsGUI.window["welcome"])
				importsGUI = {
					button = {},
					window = {},
					label = {}
				}
				
				importsShowing = false
				
				showCursor(false)
			end
		end)
	end
end
addEvent("welcomeToImportsGUI", true)
addEventHandler("welcomeToImportsGUI", root, welcomeToImportsGUIFunction)

local libraryCache = false
local dummyVeh = false
local guiTimer = false
local selectedGTAID = false
local selectedVehicleNumber = 1
local selectedVehData = false

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function goToImportSelectionGUI()
	libraryCache = exports["vehicle_manager"]:retrieveLibraryFromCache()
	
	if libraryCache then
		local selectedVehLibID = vehsInDealer[selectedVehicleNumber].id
		selectedVehData = libraryCache[selectedVehLibID]
		
		if selectedVehData then
			setCameraMatrix(511.384765625, -1305.3037109375, 19.601886749268, 505.3095703125, -1308.5966796875, 17.2421875, 0, 120)
			
			showCursor(true)
			
			--VEHICLE SETUP
			local gtaid = 522
			
			dummyVeh = createVehicle(gtaid, 507.791015625, -1309.7626953125, 17.2421875, 0, 0, 30)
			setElementData(dummyVeh, "dbid", -1)
			setVehiclePlateText(dummyVeh, "VIP")
			--[[setElementInterior(dummyVeh, 179)
			setElementDimension(dummyVeh, 515)]]
			setElementFrozen(dummyVeh, true)
			setElementCollisionsEnabled(dummyVeh, false)
			
			--WINDOW
			local screenW, screenH = dgsGetScreenSize()
			setElementData(localPlayer, "exclusiveGUI", true)
			importsGUI.window["purchase"] = dgsCreateWindow(screenW-400, 0, 400, screenH, "Comprar importaciones", false)
			dgsWindowSetCloseButtonEnabled(importsGUI.window["purchase"], false)
			dgsWindowSetSizable(importsGUI.window["purchase"], false)
			
			local y = 10
			--NAME, STATS ETC
			importsGUI.label["vehname"] = dgsCreateLabel(10, y, 380, 15, selectedVehData.vehyear.. " "..selectedVehData.vehbrand.." "..selectedVehData.vehmodel, false, importsGUI.window["purchase"])
			dgsSetFont(importsGUI.label["vehname"], "default-bold")
			dgsLabelSetHorizontalAlign(importsGUI.label["vehname"], "center", false)
			y = y + 25
			
			local left = 10
			importsGUI.label["doortype"] = dgsCreateLabel(left, y, 380, 15, "Door Type: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			--[[importsGUI.label["fueltype"] = dgsCreateLabel(left, y, 380, 15, "Fuel Type: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			importsGUI.label["fueltank"] = dgsCreateLabel(left, y, 380, 15, "Fuel Tank: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			importsGUI.label["mpg"] = dgsCreateLabel(left, y, 380, 15, "MPG: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			importsGUI.label["ohv"] = dgsCreateLabel(left, y, 380, 15, "OHV: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			importsGUI.label["showdisplay"] = dgsCreateLabel(left, y, 380, 15, "Show or Display: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			importsGUI.label["alarm"] = dgsCreateLabel(left, y, 380, 15, "Alarm System: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			importsGUI.label["immobiliser"] = dgsCreateLabel(left, y, 380, 15, "Immobilser: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			importsGUI.label["speedo"] = dgsCreateLabel(left, y, 380, 15, "Dash Clocks: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			importsGUI.label["lights"] = dgsCreateLabel(left, y, 380, 15, "Lights: Test", false, importsGUI.window["purchase"])
			y =y + 20
			
			importsGUI.label["windows"] = dgsCreateLabel(left, y, 380, 15, "Windows: Test", false, importsGUI.window["purchase"])
			y =y + 40
			
			importsGUI.label["import"] = dgsCreateLabel(left, y, 380, 15, "Import: Test", false, importsGUI.window["purchase"])
			y =y + 40]]
			
			local right = 230
			local rightY = 35
			--[[importsGUI.label["keyfob"] = dgsCreateLabel(right, rightY, 380, 15, "Remote Locks: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["haskeys"] = dgsCreateLabel(right, rightY, 380, 15, "Key Ignition: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["haslocks"] = dgsCreateLabel(right, rightY, 380, 15, "Locking Mech.: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["hasinvent"] = dgsCreateLabel(right, rightY, 380, 15, "Invent Space.: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["passengerseats"] = dgsCreateLabel(right, rightY, 380, 15, "Passenger Seats: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["hashorn"] = dgsCreateLabel(right, rightY, 380, 15, "Horn Button: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["seatbelts"] = dgsCreateLabel(right, rightY, 380, 15, "Seatbelt(s): Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["hasradio"] = dgsCreateLabel(right, rightY, 380, 15, "FM Radio: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["tuneable"] = dgsCreateLabel(right, rightY, 380, 15, "Tuneable: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["plate"] = dgsCreateLabel(right, rightY, 380, 15, "Plates: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 20
			
			importsGUI.label["tax"] = dgsCreateLabel(right, rightY, 380, 15, "Tax: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 40
			
			importsGUI.label["tradeable"] = dgsCreateLabel(right, rightY, 380, 15, "Tradeable: Test", false, importsGUI.window["purchase"])
			rightY = rightY + 40]]
			
			importsGUI.label["description"] = dgsCreateLabel(10, y, 380, 15, vehsInDealer[selectedVehicleNumber].description, false, importsGUI.window["purchase"])
			dgsSetFont(importsGUI.label["description"], "default-bold")
			dgsLabelSetHorizontalAlign(importsGUI.label["description"], "center", false)
			dgsSetProperty(importsGUI.label["description"], "wordBreak", true)
			y = y + 60
			
			importsGUI.label["remainingstock"] = dgsCreateLabel(10, y, 380, 15, "Stock restante:", false, importsGUI.window["purchase"])
			dgsSetFont(importsGUI.label["remainingstock"], "default-bold")
			dgsLabelSetHorizontalAlign(importsGUI.label["remainingstock"], "center", false)
			dgsSetProperty(importsGUI.label["remainingstock"], "wordBreak", true)
			y =y + 40
			
			importsGUI.label["price"] = dgsCreateLabel(10, y, 380, 15, "Precio:", false, importsGUI.window["purchase"])
			dgsSetFont(importsGUI.label["price"], "default-bold")
			dgsLabelSetHorizontalAlign(importsGUI.label["price"], "center", false)
			dgsSetProperty(importsGUI.label["price"], "wordBreak", true)
			y =y + 20
			
			importsGUI.label["pricetag"] = dgsCreateLabel(10, y, 380, 15, ""..currencyCharacter..""..exports["global"]:formatMoney(vehsInDealer[selectedVehicleNumber].icmoney).." + "..vehsInDealer[selectedVehicleNumber].doncoins.." GC's", false, importsGUI.window["purchase"])
			dgsLabelSetHorizontalAlign(importsGUI.label["pricetag"], "center", false)
			dgsSetProperty(importsGUI.label["pricetag"], "wordBreak", true)
			y =y + 20
			
			importsGUI.button["purchasevehicle"] = dgsCreateButton(10, y, 380, 40, "Comprar vehiculo", false, importsGUI.window["purchase"])
			addEventHandler("onDgsMouseClickDown", importsGUI.button["purchasevehicle"], function()
				if source == importsGUI.button["purchasevehicle"] then
					local col = { getVehicleColor(dummyVeh) }
					local color1 = toJSON( {col[1], col[2], col[3]} )
					local color2 = toJSON( {col[4], col[5], col[6]} )
					local color3 = toJSON( {col[7], col[8], col[9]} )
					local color4 = toJSON( {col[10], col[11], col[12]} )
				
					triggerServerEvent("buyImportVehicle", localPlayer, localPlayer, selectedVehicleNumber, vehsInDealer[selectedVehicleNumber].id, selectedVehData, vehsInDealer[selectedVehicleNumber].icmoney, vehsInDealer[selectedVehicleNumber].doncoins, color1, color2, color3, color4, selectedGTAID)
					
					setCameraTarget(localPlayer)
					destroyElement(importsGUI.window["purchase"])
					
					importsGUI = {
						button = {},
						window = {},
						label = {}
					}
					
					importsShowing = false
					
					showCursor(false)
					
					destroyElement(dummyVeh)
					dummyVeh = false
					selectedGTAID = false
					
					selectedVehicleNumber = 1
					
					if guiTimer and isTimer(guiTimer) then killTimer(guiTimer) end
				end
			end)
			
			if selectedVehData.stock and tonumber(selectedVehData.stock) > 0 then
				dgsSetEnabled(importsGUI.button["purchasevehicle"], true)
			else
				dgsSetEnabled(importsGUI.button["purchasevehicle"], false)
			end
			y = y + 50
			
			importsGUI.button["randomcolour"] = dgsCreateButton(10, screenH-230, 380, 40, "Randomizar color", false, importsGUI.window["purchase"])
			addEventHandler("onDgsMouseClickDown", importsGUI.button["randomcolour"], function()
				if source == importsGUI.button["randomcolour"] then
					local color = {}
					color[1] = math.random(0, 126) 
                    color[2] = math.random(0, 126) 
                    color[3] = math.random(0, 126) 
                    color[4] = math.random(0, 126) 
                    setVehicleColor ( dummyVeh, color[1], color[2], color[3], color[4] ) 
				end
			end)
			
			importsGUI.button["cameravehicle"] = dgsCreateButton(10, screenH-180, 180, 40, "Vista 360°", false, importsGUI.window["purchase"])
			addEventHandler("onDgsMouseClickDown", importsGUI.button["cameravehicle"], function()
				if source == importsGUI.button["cameravehicle"] then
					setCameraTarget(dummyVeh)
					showCursor(false)
					dgsSetVisible(importsGUI.window["purchase"], false)
					
					addEventHandler("onClientRender", root, checkStop360View)
				end
			end)
			
			importsGUI.button["doorcontrol"] = dgsCreateButton(210, screenH-180, 180, 40, "Puertas", false, importsGUI.window["purchase"])
			addEventHandler("onDgsMouseClickDown", importsGUI.button["doorcontrol"], function()
				if source == importsGUI.button["doorcontrol"] then
					for i=0,5 do
						setVehicleDoorOpenRatio (dummyVeh, i, 1 - getVehicleDoorOpenRatio ( dummyVeh, i ), 2500 )
					end
				end
			end)

			importsGUI.button["previousveh"] = dgsCreateButton(10, screenH-130, 150, 40, "Previo", false, importsGUI.window["purchase"])
			addEventHandler("onDgsMouseClickDown", importsGUI.button["previousveh"], scrollThroughImportSelection)
			dgsSetEnabled(importsGUI.button["previousveh"], false)
			importsGUI.button["nextveh"] = dgsCreateButton(240, screenH-130, 150, 40, "Siguiente", false, importsGUI.window["purchase"])
			addEventHandler("onDgsMouseClickDown", importsGUI.button["nextveh"], scrollThroughImportSelection)
			
			importsGUI.button["cancelpurchase"] = dgsCreateButton(10, screenH-80, 380, 40, "Cancelar", false, importsGUI.window["purchase"])
			addEventHandler("onDgsMouseClickDown", importsGUI.button["cancelpurchase"], function()
				if source == importsGUI.button["cancelpurchase"] then
					setCameraTarget(localPlayer)
					destroyElement(importsGUI.window["purchase"])
					
					importsGUI = {
						button = {},
						window = {},
						label = {}
					}
					
					importsShowing = false
					
					showCursor(false)
					
					destroyElement(dummyVeh)
					dummyVeh = false
					selectedGTAID = false
					
					selectedVehicleNumber = 1
					
					setElementData(localPlayer, "exclusiveGUI", false)
					
					if guiTimer and isTimer(guiTimer) then killTimer(guiTimer) end
				end
			end)
			
			setDummyToID(selectedVehicleNumber)
		end
	end
end

local serverColour = exports["global"]:getServerColour()
function checkStop360View()
	local sx, sy = guiGetScreenSize()
	if not serverColour then
		serverColour = exports["global"]:getServerColour()
	end
	
	dxDrawRectangle(10, sy-100, 250, 30, tocolor(serverColour[1], serverColour[2], serverColour[3], 255), false) -- BACKGROUND
	dxDrawRectangle(10, sy-70, 250, 40, tocolor(20, 20, 20, 150)) -- BACKGROUND
		
	dxDrawText("Animation Controls:", 20, sy-90, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	dxDrawText("MOUSE 2 - Stop 360° View", 20, sy-60, 100, 40, tocolor ( 255, 255, 255, 255 ), 1, 1, "default-bold")
	
	if getKeyState("mouse2") then
		removeEventHandler("onClientRender", root, checkStop360View)
		
		showCursor(true)
		dgsSetVisible(importsGUI.window["purchase"], true)
		setCameraMatrix(511.384765625, -1305.3037109375, 19.601886749268, 505.3095703125, -1308.5966796875, 17.2421875, 0, 95)
	end
end

function setDummyToID(vehLibID)
	local selectedVehLibID = vehsInDealer[vehLibID].id
	selectedVehData = libraryCache[selectedVehLibID]
	
	if selectedVehData then
		local result, mod, modType = exports["newmodels"]:isCustomModID(tonumber(selectedVehData.vehmtamodel))
		if mod then
			gtaid = mod.base_id
		else
			gtaid = selectedVehData.vehmtamodel
		end
		
		selectedGTAID = gtaid
		
		setElementModel(dummyVeh, gtaid)
		
		if mod then
			setElementData(dummyVeh, "vehicleID", selectedVehData.vehmtamodel)
		end
		
		if vehsInDealer[selectedVehicleNumber].customTex then
			if not shader then
				shader = dxCreateShader("shader.fx")
			end
			
			local ogTex = vehsInDealer[selectedVehicleNumber].customTex[1]
			local newTex = vehsInDealer[selectedVehicleNumber].customTex[2]
			
			if texture then 
				destroyElement(texture) 
				texture = false
			end
			texture = dxCreateTexture(newTex)
			
			engineApplyShaderToWorldTexture(shader, ogTex, dummyVeh)
			dxSetShaderValue(shader, "gTexture", texture)
			
			setVehicleColor ( dummyVeh, 1, 1, 1, 1 ) 
		else
			if shader then
				destroyElement(shader)
				shader = false
			end
			if texture then
				destroyElement(texture)
				texture = false
			end
			
			local color = {}
			color[1] = math.random(0, 126) 
			color[2] = math.random(0, 126) 
			color[3] = math.random(0, 126) 
			color[4] = math.random(0, 126) 
			setVehicleColor ( dummyVeh, color[1], color[2], color[3], color[4] ) 
		end
		
		if vehsInDealer[selectedVehicleNumber].customTex then
			dgsSetEnabled(importsGUI.button["randomcolour"], false)
		else
			dgsSetEnabled(importsGUI.button["randomcolour"], true)
		end
		
		for i=0,5 do
			setVehicleDoorOpenRatio (dummyVeh, i, 0, 0 )
		end
		
		if getVehicleType(dummyVeh) == "Automobile" then
			if selectedVehData.doortype == 0 then
				doorType = "Estándar"
			elseif selectedVehData.doortype == 1 then
				doorType = "Tijera"
			elseif selectedVehData.doortype == 2 then
				doorType = "Mariposa"
			else
				doorType = "Estándar"
			end
		else
			doorType = "Ninguno"
		end

		
		--[[local fueltypes = exports['fuel-system']:getFuelTypes()
		local fueltype = selectedVehData.fueltype
		local fuelName = fueltypes[tonumber(fueltype)]["name"]]
		
		dgsSetText(importsGUI.label["description"], vehsInDealer[vehLibID].description)
		dgsSetText(importsGUI.label["doortype"], "Tipo puertas: "..doorType.."")
		dgsSetText(importsGUI.label["remainingstock"], "Stock restante: "..selectedVehData.stock.."")
		dgsSetText(importsGUI.label["vehname"], selectedVehData.vehyear.. " "..selectedVehData.vehbrand.." "..selectedVehData.vehmodel)
		dgsSetText(importsGUI.label["pricetag"], ""..currencyCharacter..""..exports["global"]:formatMoney(vehsInDealer[vehLibID].icmoney).." + "..vehsInDealer[vehLibID].doncoins.." GC's")
		--[[dgsSetText(importsGUI.label["fueltype"], "Fuel Type: "..fuelName.."")
		dgsSetText(importsGUI.label["plate"], "Plates: "..(tonumber(selectedVehData.plate) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["windows"], "Windows: "..(tonumber(selectedVehData.windows) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["tax"], "Tax: "..currencyCharacter..""..exports["global"]:formatMoney(selectedVehData.tax).."")
		dgsSetText(importsGUI.label["lights"], "Lights: "..(tonumber(selectedVehData.lights) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["showdisplay"], "Show or Display: "..(tonumber(selectedVehData.showdisplay) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["immobiliser"], "Immobilser: "..(tonumber(selectedVehData.immobiliser) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["hasradio"], "FM Radio: "..(tonumber(selectedVehData.radio) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["passengerseats"], "Passenger Seats: "..(tonumber(selectedVehData.passengers) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["hasinvent"], "Invent. Space: "..(tonumber(selectedVehData.invent) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["seatbelts"], "Seatbelt(s): "..(tonumber(selectedVehData.seatbelt) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["ohv"], "OHV: "..(tonumber(selectedVehData.ohv) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["speedo"], "Dash Clocks: "..(tonumber(selectedVehData.speedo) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["alarm"], "Alarm System: "..(tonumber(selectedVehData.alarm) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["haskeys"], "Key Ignition: "..(tonumber(selectedVehData.haskeys) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["haslocks"], "Locking Mech: "..(tonumber(selectedVehData.locks) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["hashorn"], "Horn Button: "..(tonumber(selectedVehData.horn) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["keyfob"], "Remote Locks: "..(tonumber(selectedVehData.keyfob) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["tuneable"], "Tuneable: "..(tonumber(selectedVehData.tuneable) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["fueltank"], "Fuel Tank: "..selectedVehData.fueltank)
		dgsSetText(importsGUI.label["mpg"], "MPG: "..selectedVehData.mpg)
		dgsSetText(importsGUI.label["import"], "Import: "..(tonumber(selectedVehData.import) == 1 and "Yes" or "No").."")
		dgsSetText(importsGUI.label["tradeable"], "Tradeable: "..(tonumber(selectedVehData.tradeable) == 1 and "Yes" or "No").."")]]
		
		local credits = getElementData(localPlayer, "credits") or 0
		if not exports["global"]:hasMoney(localPlayer, vehsInDealer[vehLibID].icmoney) then
			--outputDebugString("no cash! block!")
			dgsSetEnabled(importsGUI.button["purchasevehicle"], false)
		elseif credits < vehsInDealer[vehLibID].doncoins then
			--outputDebugString("no coin! block!")
			dgsSetEnabled(importsGUI.button["purchasevehicle"], false)
		else
			dgsSetEnabled(importsGUI.button["purchasevehicle"], true)
		end
		
		dgsSetText(importsGUI.button["purchasevehicle"], "Comprar vehiculo")
		if selectedVehData.stock and tonumber(selectedVehData.stock) < 1 then
			dgsSetEnabled(importsGUI.button["purchasevehicle"], false)
			dgsSetText(importsGUI.button["purchasevehicle"], "Sin stock")
		end
		
		return true
	else
		outputDebugString("no data")
		return false
	end
end

function scrollThroughImportSelection()
	if source == importsGUI.button["nextveh"] then
		if dummyVeh then
			if selectedVehicleNumber + 1 > #vehsInDealer then
				
			else				
				selectedVehicleNumber = selectedVehicleNumber + 1
				
				if setDummyToID(selectedVehicleNumber) then					
					setElementCollisionsEnabled(dummyVeh, true)
					setElementFrozen(dummyVeh, false)
					setElementPosition(dummyVeh, 507.791015625, -1309.7626953125, 17.2421875)
					dgsSetEnabled(importsGUI.button["nextveh"], false)
					dgsSetEnabled(importsGUI.button["previousveh"], false)
					
					guiTimer = setTimer(function()
						setElementCollisionsEnabled(dummyVeh, false)
						setElementFrozen(dummyVeh, true)
						
						if selectedVehicleNumber == #vehsInDealer then
							dgsSetEnabled(importsGUI.button["nextveh"], false)
						else
							dgsSetEnabled(importsGUI.button["nextveh"], true)
						end
						dgsSetEnabled(importsGUI.button["previousveh"], true)
					end, 750, 1)
				end
			end
		end
	elseif source == importsGUI.button["previousveh"] then
		if dummyVeh then
			if selectedVehicleNumber - 1 == 0 then
			
			else				
				selectedVehicleNumber = selectedVehicleNumber - 1

				if setDummyToID(selectedVehicleNumber) then
					setElementCollisionsEnabled(dummyVeh, true)
					setElementFrozen(dummyVeh, false)
					setElementPosition(dummyVeh, 507.791015625, -1309.7626953125, 17.2421875)
					dgsSetEnabled(importsGUI.button["nextveh"], false)
					dgsSetEnabled(importsGUI.button["previousveh"], false)
					
					guiTimer = setTimer(function()
						setElementCollisionsEnabled(dummyVeh, false)
						setElementFrozen(dummyVeh, true)
						
						dgsSetEnabled(importsGUI.button["nextveh"], true)
						if selectedVehicleNumber - 1 == 0 then
							dgsSetEnabled(importsGUI.button["previousveh"], false)
						else
							dgsSetEnabled(importsGUI.button["previousveh"], true)
						end
					end, 750, 1)
				end
			end
		end
	end
end