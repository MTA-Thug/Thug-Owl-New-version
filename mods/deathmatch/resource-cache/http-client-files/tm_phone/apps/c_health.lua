local stepGoal = 10000
local stepCount = 0

addEventHandler("onClientPedStep", localPlayer,
 function(leftFoot)
	if source == localPlayer then
		stepCount = stepCount + 1
		
		if stepCount == stepGoal then
			if phoneShowing then
				--sendPhoneNotification(8, currentPhoneNumber, {amount=stepCount})
			else
			
			end
		end
		
		if isElement(phoneGUI.label["stepslabel"]) then
			dgsSetText(phoneGUI.label["stepslabel"], exports["global"]:formatMoney(stepCount).. " Pasos")
		end
	end
 end
)

--HEALTH APP START
function phoneAppHealth()
	setupPhoneApp("health")

	phoneGUI.label["titlelabel"] = dgsCreateLabel(20*scaleRatio, 125*scaleRatio, dxGetTextWidth(healthTitleText, 0.8, phoneBigBoldFont), 10, healthTitleText, false, phoneGUI.image["phonewallpaper"], false, 0.8, 0.8)
	dgsSetProperty(phoneGUI.label["titlelabel"], "textColor", pageTitleColor)
	dgsSetFont(phoneGUI.label["titlelabel"], phoneBigBoldFont)
	
	local healthOffset = 150
	phoneGUI.image["hpicon"] = dgsCreateImage(0, healthOffset*scaleRatio, 80*scaleRatio, 80*scaleRatio, "files/icons/hp.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["hpicon"], false, true)
	
	healthOffset = healthOffset + 85
	
	phoneGUI.label["hplabel"] = dgsCreateLabel(10, healthOffset*scaleRatio, dxGetTextWidth(hitpointsText, 1, phoneSmallFont), 10, hitpointsText, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.label["hplabel"], "textColor", tocolor(0, 0, 0))
	dgsSetFont(phoneGUI.label["hplabel"], phoneSmallFont)
	dgsCenterElement(phoneGUI.label["hplabel"], false, true)
	
	healthOffset = healthOffset + 60
	
	phoneGUI.label["currenthplabel"] = dgsCreateLabel(10, healthOffset*scaleRatio, dxGetTextWidth(math.floor(getElementHealth(localPlayer)), 1, phoneBigBoldFont), 10, math.floor(getElementHealth(localPlayer)), false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.label["currenthplabel"], "textColor", tocolor(100, 100, 100))
	dgsSetFont(phoneGUI.label["currenthplabel"], phoneBigBoldFont)
	dgsCenterElement(phoneGUI.label["currenthplabel"], false, true)
	
	healthOffset = healthOffset + 60
	
	phoneGUI.image["armoricon"] = dgsCreateImage(0, healthOffset*scaleRatio, 80*scaleRatio, 80*scaleRatio, "files/icons/armor.png", false, phoneGUI.image["phonewallpaper"], tocolor(255,255,255,255))
	dgsCenterElement(phoneGUI.image["armoricon"], false, true)
	
	healthOffset = healthOffset + 85
	
	phoneGUI.label["armorlabel"] = dgsCreateLabel(10, healthOffset*scaleRatio, dxGetTextWidth(armorText, 1, phoneSmallFont), 10, armorText, false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.label["armorlabel"], "textColor", tocolor(0, 0, 0))
	dgsSetFont(phoneGUI.label["armorlabel"], phoneSmallFont)
	dgsCenterElement(phoneGUI.label["armorlabel"], false, true)
	
	healthOffset = healthOffset + 60
	
	phoneGUI.label["currentarmorlabel"] = dgsCreateLabel(10, healthOffset*scaleRatio, dxGetTextWidth(getPedArmor(localPlayer), 1, phoneBigBoldFont), 10, getPedArmor(localPlayer), false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.label["currentarmorlabel"], "textColor", tocolor(100, 100, 100))
	dgsSetFont(phoneGUI.label["currentarmorlabel"], phoneBigBoldFont)
	dgsCenterElement(phoneGUI.label["currentarmorlabel"], false, true)
	
	healthOffset = healthOffset + 60
	
	phoneGUI.label["stepslabel"] = dgsCreateLabel(10, healthOffset*scaleRatio, dxGetTextWidth(exports["global"]:formatMoney(stepCount).. " Steps", 1, phoneSmallFont), 10, exports["global"]:formatMoney(stepCount).. " Steps", false, phoneGUI.image["phonewallpaper"])
	dgsSetProperty(phoneGUI.label["stepslabel"], "textColor", tocolor(0, 0, 0))
	dgsSetFont(phoneGUI.label["stepslabel"], phoneSmallFont)
	dgsCenterElement(phoneGUI.label["stepslabel"], false, true)
end
--HEALTH APP END