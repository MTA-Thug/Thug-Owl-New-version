setDevelopmentMode(true)
setWorldSpecialPropertyEnabled("randomfoliage", false)

dragLight = false

lightShaders = {
	shaders = {
		prestage = dxCreateShader("shaders/lightshader.fx"),
		stage = dxCreateShader("shaders/lightshader.fx"),
		orange = dxCreateShader("shaders/lightshader.fx"),
		green = dxCreateShader("shaders/lightshader.fx"),
		red = dxCreateShader("shaders/lightshader.fx"),
	},
	textures = {
		prestage = dxCreateTexture("lights/prestagelight.png"),
		stage = dxCreateTexture("lights/stagelight.png"),
		orange = dxCreateTexture("lights/orangelight.png"),
		green = dxCreateTexture("lights/greenlight.png"),
		red = dxCreateTexture("lights/redlight.png"),
	}
}

function receiveDragLightsData(dragLightData)
	dragLight = dragLightData
	
	processDragLightTable()
end
addEvent("sendPlayersDragLights", true)
addEventHandler("sendPlayersDragLights", root, receiveDragLightsData)

function processDragLightTable()
	if dragLight and type(dragLight) == "table" then
		if dragLight.left then
			local object = dragLight.objects.left
			local state = dragLight.left.state
			
			setDragLighting(object, state)
		end
		
		if dragLight.right then
			local object = dragLight.objects.right
			local state = dragLight.right.state
			
			setDragLighting(object, state)
		end
	end
end

local lightFlashTimer = false

function removeAllShaders(object)
	engineRemoveShaderFromWorldTexture(lightShaders.shaders.orange, "orangelight", object)
	engineRemoveShaderFromWorldTexture(lightShaders.shaders.green, "greenlight", object)
	engineRemoveShaderFromWorldTexture(lightShaders.shaders.red, "redlight", object)
	engineRemoveShaderFromWorldTexture(lightShaders.shaders.prestage, "prestagelight", object)
	engineRemoveShaderFromWorldTexture(lightShaders.shaders.stage, "stagelight", object)
end

local hornSounds = {}

function playHornSound(object, sound)
	if hornSounds[object] and isElement(hornSounds[object]) then destroyElement(hornSounds[object]) end
	
	hornSounds[object] = playSound3D("sounds/"..sound..".mp3", -1053.5999755859, -943.09997558594, 128.24, false)
	setSoundVolume(hornSounds[object], 0.5)
	setSoundMaxDistance(hornSounds[object], 100)
end

function setDragLighting(object, state)
	if state == 0 then
		-- make sure there's no lights
		removeAllShaders(object)
	elseif state == 1 then
		removeAllShaders(object)
		
		-- pre stage - light up
		engineApplyShaderToWorldTexture(lightShaders.shaders.prestage, "prestagelight", object)
		dxSetShaderValue(lightShaders.shaders.prestage, "gTexture", lightShaders.textures.prestage)
	elseif state == 2 then
		removeAllShaders(object)
		
		-- stage - light up
		engineApplyShaderToWorldTexture(lightShaders.shaders.prestage, "prestagelight", object)
		dxSetShaderValue(lightShaders.shaders.prestage, "gTexture", lightShaders.textures.prestage)
		
		engineApplyShaderToWorldTexture(lightShaders.shaders.stage, "stagelight", object)
		dxSetShaderValue(lightShaders.shaders.stage, "gTexture", lightShaders.textures.stage)
	elseif state == 3 then
		removeAllShaders(object)
		
		-- get ready 1 - flash orange		
		engineApplyShaderToWorldTexture(lightShaders.shaders.orange, "orangelight", object)
		dxSetShaderValue(lightShaders.shaders.orange, "gTexture", lightShaders.textures.orange)
		
		playHornSound(object, "honk")
		
		lightFlashTimer = setTimer(function()
			engineRemoveShaderFromWorldTexture(lightShaders.shaders.orange, "orangelight", object)
		end, 500, 1)
	elseif state == 4 then
		removeAllShaders(object)
		
		-- get ready 2 - flash orange
		engineApplyShaderToWorldTexture(lightShaders.shaders.orange, "orangelight", object)
		dxSetShaderValue(lightShaders.shaders.orange, "gTexture", lightShaders.textures.orange)
		
		playHornSound(object, "honk")
		
		lightFlashTimer = setTimer(function()
			engineRemoveShaderFromWorldTexture(lightShaders.shaders.orange, "orangelight", object)
		end, 500, 1)
	elseif state == 5 then
		removeAllShaders(object)
		
		-- get ready 3 - flash orange
		engineApplyShaderToWorldTexture(lightShaders.shaders.orange, "orangelight", object)
		dxSetShaderValue(lightShaders.shaders.orange, "gTexture", lightShaders.textures.orange)
		
		playHornSound(object, "honk")
		
		lightFlashTimer = setTimer(function()
			engineRemoveShaderFromWorldTexture(lightShaders.shaders.orange, "orangelight", object)
		end, 500, 1)
	elseif state == 6 then
		removeAllShaders(object)
		
		playHornSound(object, "go")
		
		-- gooooo, green light
		engineApplyShaderToWorldTexture(lightShaders.shaders.green, "greenlight", object)
		dxSetShaderValue(lightShaders.shaders.green, "gTexture", lightShaders.textures.green)
	elseif state == 7 then
		removeAllShaders(object)
		
		playHornSound(object, "dq")
		
		-- disqual, red light
		engineApplyShaderToWorldTexture(lightShaders.shaders.red, "redlight", object)
		dxSetShaderValue(lightShaders.shaders.red, "gTexture", lightShaders.textures.red)
	end
end