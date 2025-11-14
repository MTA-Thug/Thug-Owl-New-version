local LCDFont = dxCreateFont("shaders/lcdfont.ttf", 52, false, "cleartype") or "default"
local dragTimeRT = false
local textureShader = false

dragTimeData = {
	["Left"] = false,
	["Right"] = false,
}

function receiveDragTimesData(dragTimeDataReceived, side)
	if not dragTimeRT or dragTimeRT and not isElement(dragTimeRT) then
		dragTimeRT = dxCreateRenderTarget(512*2, 64*2, true)
	end
	
	if not textureShader or textureShader and not isElement(textureShader) then
		textureShader = dxCreateShader("shaders/texshader.fx", 0, 0, true)
		
		engineApplyShaderToWorldTexture(textureShader, "racewaytimer")
		dxSetShaderValue(textureShader, "gTexture", dragTimeRT)
	end
	
	dragTimeData[""..side..""] = dragTimeDataReceived
	
	setTimer(function(side)
		dragTimeData[""..side..""] = false
		
		processDragTimeBoard()
	end, 5000, 1, side)
	
	processDragTimeBoard()
end
addEvent("sendDragTimesData", true)
addEventHandler("sendDragTimesData", root, receiveDragTimesData)

function processDragTimeBoard()
	if dragTimeRT and isElement(dragTimeRT) then
		dxSetBlendMode("modulate_add")

		dxSetRenderTarget(dragTimeRT, true)
		
		local leftText = "********"
		local rightText = "********"
		local speedType = exports["global"]:getGlobalSpeedType()
		
		if dragTimeData["Left"] then
			leftText = string.gsub(dragTimeData["Left"].raceTime, "s", "").." "..string.gsub(dragTimeData["Left"].lineSpeed, speedType, "")
		end
		
		if dragTimeData["Right"] then
			rightText = string.gsub(dragTimeData["Right"].raceTime, "s", "").." "..string.gsub(dragTimeData["Right"].lineSpeed, speedType, "")
		end
		
		-- draw stuff
		dxDrawText(leftText.." - "..rightText, 100, 0, 512*2, 64*2, tocolor(255, 0, 0, 255), 0.2, 12, LCDFont, "center", "center", false, true, false, false, false, 90)
		
		dxSetBlendMode("blend")  -- Restore default blending
		dxSetRenderTarget()
	end
end

--[[receiveDragTimesData({raceTime="5.2s", lineSpeed="100mph"}, "Left")

setTimer(function()
	receiveDragTimesData({raceTime="6.2s", lineSpeed="88mph"}, "Right")
end, 1000, 1)]]