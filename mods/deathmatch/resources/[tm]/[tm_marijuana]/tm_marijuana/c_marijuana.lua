-- SHADERS and MODELS

deadShaders = {
	["bud"] = {
		shader = dxCreateShader("files/texreplace.fx", 0, 0, false, "object"),
		tex = dxCreateTexture("files/buddead.png", "argb")
	},
	
	["leaf"] = {
		shader = dxCreateShader("files/texreplace.fx", 0, 0, false, "object"),
		tex = dxCreateTexture("files/leafdead.png", "argb")
	},
}

function replacePlants()	
	dxSetShaderValue(deadShaders.bud.shader, "gTexture", deadShaders.bud.tex)
	dxSetShaderValue(deadShaders.leaf.shader, "gTexture", deadShaders.leaf.tex)
end
addEventHandler("onClientResourceStart", resourceRoot, replacePlants)

function onStreamIn()
	if getElementType(source) == "object" and getElementData(source, "dead") == 1 then
		engineApplyShaderToWorldTexture(deadShaders.leaf.shader, "leaf", source)
		engineApplyShaderToWorldTexture(deadShaders.bud.shader, "bud", source)
	end
end
addEventHandler("onClientElementStreamIn", root, onStreamIn)

function onStreamOut()
	if getElementType(source) == "object" and getElementData(source, "dead") == 1 then
		engineRemoveShaderFromWorldTexture(deadShaders.leaf.shader, "leaf", source)
		engineRemoveShaderFromWorldTexture(deadShaders.bud.shader, "bud", source)
	end
end
addEventHandler("onClientElementStreamOut", root, onStreamOut)

function onDataChange(theKey, oldValue, newValue)
	if getElementType(source) == "object" and theKey == "dead" then
		if newValue == 1 then
			engineApplyShaderToWorldTexture(deadShaders.leaf.shader, "leaf", source)
			engineApplyShaderToWorldTexture(deadShaders.bud.shader, "bud", source)
		end
	end
end
addEventHandler("onClientElementDataChange", root, onDataChange)

-- GUI

DGS = exports["dgs"]

local stage = false
local harvest = false
local water = false
local dbid = false
local dead = false

function clickPlant(button, state, absoluteX, absoluteY, worldX, worldY, worldZ, clickedElement)
    if button == 'right' and state == 'down' then
		--print("1")
		if getElementData(localPlayer, "exclusiveGUI") or getElementData(localPlayer, "showinv") == 1 then return end
		--print("2")
		local px, py, pz = getElementPosition(localPlayer)
		if clickedElement and isElement(clickedElement) then
			--print("3")
			
			if getElementData(clickedElement, "dbid") then
				--print("4")
				if getElementData(clickedElement, "hours") then
					--print("5")
					local x, y, z = getElementPosition(clickedElement)
					local distance = getDistanceBetweenPoints3D(x, y, z, px, py, pz)
					if distance <= 1.5 then
						--print("6")
						stage = getElementData(clickedElement, "stage")
						harvest = getElementData(clickedElement, "harvest")
						water = getElementData(clickedElement, "water")
						dbid = getElementData(clickedElement, "dbid")
						dead = getElementData(clickedElement, "dead")
						
						local light = false
						
						local px, py, pz = getElementPosition(clickedElement)
						local nearbyObjs = getElementsWithinRange(px, py, pz, growLightDistance, "object", getElementInterior(clickedElement), getElementDimension(clickedElement))
						if nearbyObjs then
							for k, p in pairs(nearbyObjs) do
								if getElementData(p, "objectID") and getElementData(p, "objectID") == growLightModelID then
									light = true
								end
							end
						end
						
						cCheckPlant(light)
					end

				end
			end
		end
    end
end
addEventHandler('onClientClick', root, clickPlant)

local checkPlantGUI = false

function cCheckPlant(light)
	if not checkPlantGUI then
		checkPlantGUI = true
		
		local width, height = 200, 320
		local scrWidth, scrHeight = DGS:dgsGetScreenSize()
		local x = scrWidth/2 - (width/2)
		local y = scrHeight/2 - (height/2)

		plantWindow = DGS:dgsCreateWindow(x, y, width, height, titleWindowText.." ".. stage .. "", false)
		DGS:dgsWindowSetCloseButtonEnabled(plantWindow, false)
		
		local width2, height2 = 10, 10
		local x = scrWidth/2 - (width2/2)
		local y = scrHeight/2 - (height2/2)
		
		local y = 5
		
		currentStateLabel = DGS:dgsCreateLabel(10, y, 180, 15, ""..currentStateText.."", false, plantWindow)
		y = y + 20
		harvestLabel = DGS:dgsCreateLabel(10, y, 180, 15, ""..currentHarvestText.." ".. harvest .." "..gramsText.."", false, plantWindow)
		DGS:dgsLabelSetHorizontalAlign(harvestLabel, "center", true)
		y = y + 20
		
		if tonumber(harvest) == 0 then
			DGS:dgsSetText(harvestLabel, growingText)
		end
		
		if tonumber(stage) == 5 and tonumber(harvest) == 0 then
			DGS:dgsSetText(harvestLabel, almostReadyText)
		end
		
		local plantDead = dead == 1
		if plantDead then
			DGS:dgsSetText(harvestLabel, deadPlantText)
		end
		
		if not plantDead then -- it's not dead
			hydrationStateLabel = DGS:dgsCreateLabel(10, y, 180, 15, hydrationText, false, plantWindow)
			y = y + 20
			hydrationLabel = DGS:dgsCreateLabel(10, y, 180, 15, water * 10 .."ml", false, plantWindow)
			DGS:dgsLabelSetHorizontalAlign(hydrationLabel, "center", true)
			y = y + 20
			
			lightStateLabel = DGS:dgsCreateLabel(10, y, 180, 15, uvLightText, false, plantWindow)
			y = y + 20
			if light then
				lightLabel = DGS:dgsCreateLabel(10, y, 180, 15, yesText, false, plantWindow)
			else
				lightLabel = DGS:dgsCreateLabel(10, y, 180, 15, noText, false, plantWindow)
			end
			DGS:dgsLabelSetHorizontalAlign(lightLabel, "center", true)
			y = y + 35
			
			--Buttons
			pick = DGS:dgsCreateButton(10, y, 180, 25, pickBudsText, false, plantWindow)
			addEventHandler("onDgsMouseClickDown", pick, harvestBud)
			if tonumber(harvest) == 0 then
				DGS:dgsSetEnabled(pick, false)
			end
			y = y + 35
			
			waterb = DGS:dgsCreateButton(10, y, 180, 25, waterPlantText, false, plantWindow)
			addEventHandler("onDgsMouseClickDown", waterb, waterPlant)
			if tonumber(water) == 5 then
				DGS:dgsSetEnabled(waterb, false)
			end	
			y = y + 35
			
			pickupb = DGS:dgsCreateButton(10, y, 180, 25, pickupPlantText, false, plantWindow)
			addEventHandler("onDgsMouseClickDown", pickupb, pickupPlant)
			y = y + 35
		else
			--Buttons
			clear = DGS:dgsCreateButton(10, y, 180, 25, clearPlantText, false, plantWindow)
			addEventHandler("onDgsMouseClickDown", clear, function()
				triggerServerEvent("clearPlantEvent", localPlayer, localPlayer, dbid)
				
				closeWindow()
			end, false)
			
			y = y + 35
			
			DGS:dgsSetSize(plantWindow, width, 60+y)
			DGS:dgsCenterElement(plantWindow)
		end
		
		closeGui = DGS:dgsCreateButton(10, y, 180, 25, closeText, false, plantWindow)
		addEventHandler("onDgsMouseClickDown", closeGui, closeWindow, false)
		
		--Quick Settings
		DGS:dgsWindowSetSizable(plantWindow, false)
		DGS:dgsWindowSetMovable(plantWindow, true)
		DGS:dgsSetVisible(plantWindow, true)
		showCursor(true)	
	end
end

function harvestBud()
	if (source==pick) then
		triggerServerEvent("harvestPlant", localPlayer, localPlayer, dbid)
		showCursor(false)
		executeCommandHandler("togglecursor")
		destroyElement(plantWindow)
		checkPlantGUI = false
	end
end

function waterPlant()
	if (source==waterb) then
		triggerServerEvent("waterPlantEvent", localPlayer, localPlayer, dbid)
		showCursor(false)
		executeCommandHandler("togglecursor")
		destroyElement(plantWindow)
		checkPlantGUI = false
	end
end

function pickupPlant()
	if (source==pickupb) then
		triggerServerEvent("pickupPlantServer", localPlayer, localPlayer, dbid)
		showCursor(false)
		executeCommandHandler("togglecursor")
		destroyElement(plantWindow)
		checkPlantGUI = false
	end
end

function closeWindow()
	--if (source==closeGui) then
		showCursor(false)
		destroyElement(plantWindow)
		executeCommandHandler("togglecursor")
		checkPlantGUI = false
		
		stage = false
		harvest = false
		water = false
		dbid = false
		dead = false
	--end
end

local spraySound
local sprayEffect
local sprayTimer
function marijuanaSpraySoundFunction(plant)
	if spraySound and isElement(spraySound) then destroyElement(spraySound) end
	
	spraySound = playSound("files/spray.mp3", false)
	setSoundVolume(spraySound, 0.5)
	
	if plant then
		if sprayEffect and isElement(sprayEffect) then destroyElement(sprayEffect) end
		local x, y, z = getElementPosition(plant)
		
		local stage = getElementData(plant, "stage")
		sprayEffect = createEffect("spraycan", x, y, z+0.3+(0.35*stage), 0, 180, 0)
		
		if tonumber(stage) == 0 then stage = 0.3 end
		setEffectDensity(sprayEffect, 0.3 * stage)
		
		if sprayTimer and isTimer(sprayTimer) then killTimer(sprayTimer) end
		sprayTimer = setTimer(function()
			if sprayEffect and isElement(sprayEffect) then destroyElement(sprayEffect) end
		end, 2000, 1)
	end
end
addEvent("marijuanaSpraySound", true)
addEventHandler("marijuanaSpraySound", root, marijuanaSpraySoundFunction)