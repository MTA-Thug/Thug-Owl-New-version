local customBlockName = "fishingmod"
local IFP = engineLoadIFP( "Fishingmod2.ifp", customBlockName )

function setFishingAnimations(player, state)
	if player and state then
		test = engineReplaceAnimation(localPlayer, "SWORD", "sword_IDLE", customBlockName, "gg_fih_idle")
		setPedAnimation(localPlayer, customBlockName, "gg_fih_idle")
	else
	
	end
end

function setFishingAnimationData(theKey, oldValue, newValue)
    if (getElementType(source) == "player") and (theKey == "fishing:state") then
        if newValue == 2 then
			test = engineReplaceAnimation(source, "SWORD", "sword_IDLE", customBlockName, "gg_fih_idle")
			setPedAnimation(source, customBlockName, "gg_fih_idle", -1)
		elseif newValue == 3 then
			test = engineReplaceAnimation(source, "SWORD", "sword_IDLE", customBlockName, "gg_zaceilas_riba")
			setPedAnimation(source, customBlockName, "gg_zabros", -1)
		elseif newValue == 4 then
			test = engineReplaceAnimation(source, "SWORD", "sword_IDLE", customBlockName, "gg_katushka_idle")
			--setPedAnimation(source, customBlockName, "gg_zabral_fish", -1) -- reload bait
			--setPedAnimation(source, customBlockName, "gg_otpustil_fish", -1) -- put it back
			--setPedAnimation(source, customBlockName, "gg_zacepilas_riba", -1) -- pull rod
			--setPedAnimation(source, customBlockName, "gg_mycop", -1) -- rod problems
			
			setPedAnimation(source, customBlockName, "gg_katushka_idle", -1)
		--[[elseif newValue == 5 then
			test = engineReplaceAnimation(source, "SWORD", "sword_IDLE", customBlockName, "gg_pick_fish")
			setPedAnimation(source, customBlockName, "gg_pick_fish", -1)]]
		else
			
		end
    end
end
addEventHandler("onClientElementDataChange", root, setFishingAnimationData)