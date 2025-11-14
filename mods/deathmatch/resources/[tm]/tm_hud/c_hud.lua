local sx, sy = guiGetScreenSize()
local scaleFactor = 1

local hudFontElement = dxCreateFont("fonts/"..fontFileName.."", defaultControlFontSize * scaleFactor, false, "cleartype")
local mouseInTopHUD = false
local topHUDScroll = 0

local hiddenNametags = false

local hudActive = true

function drawMyHUDs()
	local exclusiveGUI = getElementData(localPlayer, "exclusiveGUI") 
	if exclusiveGUI then return end
	local loggedin = getElementData(localPlayer, "loggedin") 
	if not loggedin or loggedin and loggedin ~= 1 then return end
	if exports["social"]:isFriendsShowing() then return end
	
	drawTopHUD()
	
	drawBottomHUD()
	
	if isPlayerMapVisible() then
		hideNametags()
		
		hiddenNametags = true
	else
		if hiddenNametags then
			hiddenNametags = false
			
			showNametags()
		end
	end
end
addEventHandler("onClientRender", root, drawMyHUDs)

function drawBottomHUD()
	local topRightDisplayingOrNot = getElementData(localPlayer, "hud:overlayTopRight")
	if topRightDisplayingOrNot and topRightDisplayingOrNot ~= 0 then return end
	local drawBottomHUDOrNot = getElementData(localPlayer, "new_hud")
	if drawBottomHUDOrNot and drawBottomHUDOrNot == "1" then return end
	if exports["item-system"]:isInventoryShowing() then return end
	
	local ogX, ogY = 1280, 720
	local scaleRatioX, scaleRatioY = 1280/sx, 720/sy
	
	local barOffset = 0 + topHUDScroll
	
	local hours, minutes = getTime()
	local overlayString = ""
	overlayString = overlayString.."#FFFFFF Hora: "..("%02d"):format(hours)..":"..("%02d"):format(minutes).." "..serverColourHEX.."|#FFFFFF"
	
	local currentPing = getPlayerPing(localPlayer)
	overlayString = overlayString.." Ping: "..currentPing.." "..serverColourHEX.."|#FFFFFF"
	
	local currentFPS = getCurrentFPS()
	overlayString = overlayString.." FPS: "..math.floor(currentFPS).." "..serverColourHEX..""
	
	dxDrawLine(sx-225*scaleRatioX-10*scaleRatioX*scaleRatioX, 25*scaleRatioY-1*scaleRatioY + barOffset, sx-10*scaleRatioX*scaleRatioX, 25*scaleRatioY-1*scaleRatioY + barOffset, tocolor(serverColour[1], serverColour[2], serverColour[3]), 1*scaleRatioY)
	dxDrawRectangle(sx-225*scaleRatioX-10*scaleRatioX, 25*scaleRatioY + barOffset, 225*scaleRatioX, 25*scaleRatioY, tooltipBoxColour, true)
	dxDrawText(overlayString, sx-225*scaleRatioX-10*scaleRatioX, 25*scaleRatioY + barOffset, sx-225*scaleRatioX-10*scaleRatioX + 225*scaleRatioX, 25*scaleRatioY + barOffset + 25*scaleRatioY, tocolor(255, 255, 255), 1, "default-bold", "center", "center", false, false, true, true)
	
	local barOffset = 0 + topHUDScroll + 35
	dxDrawLine(sx-225*scaleRatioX-10*scaleRatioX*scaleRatioX, 25*scaleRatioY-1*scaleRatioY + barOffset, sx-10*scaleRatioX*scaleRatioX, 25*scaleRatioY-1*scaleRatioY + barOffset, tocolor(serverColour[1], serverColour[2], serverColour[3]), 1*scaleRatioY)
	
	-- health bar
	local healthAmount = getElementHealth(localPlayer)
	if healthAmount > 100 then
		healthAmount = 100
	end
	dxDrawRectangle(sx-225*scaleRatioX-10*scaleRatioX, 25*scaleRatioY + barOffset, 225*scaleRatioX, 25*scaleRatioY, tooltipBoxColour, true)
	dxDrawImage(sx-230*scaleRatioX, 30*scaleRatioY + barOffset, 15*scaleRatioX, 15*scaleRatioX, "images/health.png", 0, 0, 0, tocolor(255, 0, 0, 200), true)
	dxDrawRectangle(sx-210*scaleRatioX, 30*scaleRatioY + barOffset, ((195*scaleRatioX)/100)*healthAmount, 15*scaleRatioY, tocolor(255, 0, 0, 200), true)	
	
	-- armor bar
	local armorAmount = getPedArmor(localPlayer)
	if armorAmount > 0 then
		barOffset = barOffset + 25
			
		if armorAmount > 100 then
			armorAmount = 100
		end
		
		dxDrawRectangle(sx-225*scaleRatioX-10*scaleRatioX, 25*scaleRatioY + barOffset, 225*scaleRatioX, 25*scaleRatioY, tooltipBoxColour, true)
		dxDrawImage(sx-230*scaleRatioX, 30*scaleRatioY + barOffset, 15*scaleRatioX, 15*scaleRatioX, "images/armour.png", 0, 0, 0, tocolor(67, 156, 8, 200), true)
		dxDrawRectangle(sx-210*scaleRatioX, 30*scaleRatioY + barOffset, ((195*scaleRatioX)/100)*armorAmount, 15*scaleRatioY, tocolor(67, 156, 8, 200), true)
	end
	
	local healthStats = getElementData(localPlayer, "character:health")
	if healthStats then
		barOffset = barOffset + 25
			
		-- hunger bar
		if healthStats.hunger then
			dxDrawRectangle(sx-225*scaleRatioX-10*scaleRatioX, 25*scaleRatioY + barOffset, 225*scaleRatioX, 25*scaleRatioY, tooltipBoxColour, true)
			dxDrawImage(sx-230*scaleRatioX, 30*scaleRatioY + barOffset, 15*scaleRatioX, 15*scaleRatioX, "images/food.png", 0, 0, 0, tocolor(213, 90, 14, 200), true)
			dxDrawRectangle(sx-210*scaleRatioX, 30*scaleRatioY + barOffset, ((195*scaleRatioX)/100)*healthStats.hunger, 15*scaleRatioY, tocolor(213, 90, 14, 200), true)
		end
		
		if healthStats.thirst then
			barOffset = barOffset + 25
			
			-- thirst bar
			dxDrawRectangle(sx-225*scaleRatioX-10*scaleRatioX, 25*scaleRatioY + barOffset, 225*scaleRatioX, 25*scaleRatioY, tooltipBoxColour, true)
			dxDrawImage(sx-230*scaleRatioX, 30*scaleRatioY + barOffset, 15*scaleRatioX, 15*scaleRatioX, "images/drink.png", 0, 0, 0, tocolor(14, 179, 213, 200), true)
			dxDrawRectangle(sx-210*scaleRatioX, 30*scaleRatioY + barOffset, ((195*scaleRatioX)/100)*healthStats.thirst, 15*scaleRatioY, tocolor(14, 179, 213, 200), true)
		end
		
		if healthStats.stamina then
			barOffset = barOffset + 25
			
			-- stamina bar
			dxDrawRectangle(sx-225*scaleRatioX-10*scaleRatioX, 25*scaleRatioY + barOffset, 225*scaleRatioX, 25*scaleRatioY, tooltipBoxColour, true)
			dxDrawImage(sx-230*scaleRatioX, 30*scaleRatioY + barOffset, 15*scaleRatioX, 15*scaleRatioX, "images/stamina.png", 0, 0, 0, tocolor(255, 255, 255, 200), true)
			dxDrawRectangle(sx-210*scaleRatioX, 30*scaleRatioY + barOffset, ((195*scaleRatioX)/100)*healthStats.stamina, 15*scaleRatioY, tocolor(255, 255, 255, 200), true)
		end
	end
	
	if isElementInWater(localPlayer) then
		barOffset = barOffset + 25
		
		-- oxygen bar
		dxDrawRectangle(sx-225*scaleRatioX-10*scaleRatioX, 25*scaleRatioY + barOffset, 225*scaleRatioX, 25*scaleRatioY, tooltipBoxColour, true)
		dxDrawImage(sx-230*scaleRatioX, 30*scaleRatioY + barOffset, 15*scaleRatioX, 15*scaleRatioX, "images/oxygen.png", 0, 0, 0, tocolor(14, 213, 211, 200), true)
		dxDrawRectangle(sx-210*scaleRatioX, 30*scaleRatioY + barOffset, 195*scaleRatioX, 15*scaleRatioY, tocolor(14, 213, 211, 200), true)
	end
end

function isActive()
	return hudActive
end

function getAdminTitle(thePlayer)
	return exports.global:getPlayerAdminTitle(thePlayer)
end

function getMyIcons()
	local icons = {}
		
	local isAdmin = exports.integration:isPlayerTrialAdmin(localPlayer)
	local isUAT = exports.integration:isPlayerLeadAdmin(localPlayer)
	if isUAT then
		if getElementData( localPlayer,"duty_admin" )  == 1  then
			table.insert(icons, {"uat_off", "OffDuty Admin"})
		else
			table.insert(icons, {"uat_on", "OnDuty Admin"})
		end
	elseif isAdmin then
		if getElementData( localPlayer,"duty_admin" )  == 1  then
			table.insert(icons, {"adm_on", "OffDuty Admin"})
		else
			table.insert(icons, {"adm_off", "OnDuty Admin"})
		end
	end
	
	-- REPORT PANEL TAG 
	if (isGM or isAdmin)then
		if getElementData( localPlayer,"report_panel_mod" ) == "1" then
			table.insert(icons, {"reportpanel_on", "Alternar Panel de Reportes 1"})
		elseif getElementData( localPlayer,"report_panel_mod" ) == "2" then
			table.insert(icons, {"reportpanel_on", "Alternar Panel de Reportes 2"})
		else
			table.insert(icons, {"reportpanel_on", "Alternar Panel de Reportes 0"})
		end
	end
	
	-- TOGGLE PMS 
	local hasTogPM, togPMState = exports.donators:hasPlayerPerk(localPlayer, 1)
	if hasTogPM then
		if tonumber(togPMState) == 1 then
			table.insert(icons, {"togpm", "Desactivar PM's"})
		else
			table.insert(icons, {"togpm", "Desactivar PM's"})
		end
	end
	
	-- TOGGLE DON CHAT 
	local hasTogDon, togDonState = exports.donators:hasPlayerPerk(localPlayer, 10)
	if hasTogDon then
		if tonumber(togDonState) ~= 0 then
			table.insert(icons, {"togdonoff", "Desactivar chat /don"})
		else
			table.insert(icons, {"togdonon", "Activar chat /don"})
		end
	end
	
	if getElementData(localPlayer, "donation:nametag") then -- Golden nametag
		if getElementData(localPlayer, "nametag_on") then
			table.insert(icons, {"nametag_on", "Alternar tag de donador"})
		else
			table.insert(icons, {"nametag_off", "Alternar tag de donador"})
		end
	else
		if getElementData(localPlayer, "donation:lifeTimeNameTag") then
			if getElementData(localPlayer, "lifeTimeNameTag_on") then
				table.insert(icons, {"lifeTimeNameTag_on", "Alternar tag de donador"})
			else
				table.insert(icons, {"lifeTimeNameTag_off", "Alternar tag de donador"})
			end
		end
	end
	
	-- WALKING STYLE
	if not getElementData( localPlayer, 'old_walkstyle' ) then
		table.insert(icons, {"walkingstyle", "Estilo de caminar ("..getPedWalkingStyle(localPlayer)..")"})
	end
	
	-- HEAD TURNING STYLE
	if getElementData( localPlayer,"head_turning" ) == "1" then
		table.insert(icons, "head_turning")
	elseif getElementData( localPlayer,"head_turning" ) == "2" then
		table.insert(icons, "head_turning")
	else
		table.insert(icons, "head_turning")
	end
	
	-- toggle hidden scoreboard 
	local hasHidSco, hidScoState = exports.donators:hasPlayerPerk(localPlayer, 12)
	if hasHidSco then
		if tonumber(hidScoState) == 1 then
			table.insert(icons, "hidden_scoreboard_off")
		else
			table.insert(icons, "hidden_scoreboard_on")
		end
	end
	
	-- toggle hidden username 
	local hasHidUser, hidUser = exports.donators:hasPlayerPerk(localPlayer, 9)
	if hasHidUser then
		if tonumber(hidUser) == 1 then
			table.insert(icons, {"hide_username_off", "Show Username"})
		else
			table.insert(icons, {"hide_username_on", "Hide Username"})
		end
	end
	
	-- TOGGLE ADVERTS 
	local hasTogAd, togAdState = exports.donators:hasPlayerPerk(localPlayer, 2)
	if hasTogAd then
		if tonumber(togAdState) == 1 then
			table.insert(icons, {"togad", "Toggle Adverts On"})
		else
			table.insert(icons, {"togad", "Toggle Adverts Off"})
		end
	end
	
	if getElementData(localPlayer, "restrain") == 1 then
		table.insert(icons, {"handcuffs", "Has sido esposado."})
	end

	if getElementData(localPlayer, "blindfold") == 1 then
		table.insert(icons, {"blindfold", "Has sido vendado."})
	end
	
	--DEAGLE MODE 
	-- finish this
	--[[if not isIn or getTickCount()-10000 >= last_tick then
		isIn = exports.factions:isInFactionType(localPlayer, 2) 
		last_tick = getTickCount()
	end
	if (getPedWeapon(localPlayer) == 24) and (getPedTotalAmmo(localPlayer) > 0) and isIn then
		local deagleMode = getElementData(localPlayer, "deaglemode")
		if (deagleMode == 0) then -- tazer
			dxDrawImage(ax,ay,iconH,iconH,"images/hud/dtazer.png")
		elseif (deagleMode == 1) then-- lethal
			dxDrawImage(ax,ay,iconH,iconH,"images/hud/dglock.png")
		elseif (deagleMode == 2) then-- radar
			dxDrawImage(ax,ay,iconH,iconH,"images/hud/dradar.png")
		end
		ax = ax - iconW
		table.insert(icons, {"deaglemode", deagleMode})
	end]]
	
	--[[
	if (getPedWeapon(localPlayer)==31) or (getPedWeapon(localPlayer)==30) or (getPedWeapon(localPlayer)==29) or (getPedWeapon(localPlayer)==28) or (getPedWeapon(localPlayer)==32) and (getPedTotalAmmo(localPlayer) > 0) then
		local fireMode = getElementData(localPlayer, "firemode")
		if (fireMode == 0) then -- auto
			dxDrawImage(ax,ay,iconH,iconH,"images/hud/auto.png")
			table.insert(icons, "firemode:auto")
		elseif (fireMode == 1) then-- semi-auto
			dxDrawImage(ax,ay,iconH,iconH,"images/hud/semiauto.png")
			table.insert(icons, "firemode:semi")
		end
		ax = ax - iconW
	end]]
	
	table.insert(icons, {"opm", "Enviar PM offline"})
	table.insert(icons, {"owl_noti", "Centro de notificaciones"})

	table.insert(icons, {"ads", "Ver anuncios"})

	local armor = getPedArmor( localPlayer )
	if armor > 0 then
		table.insert(icons, {"armour2", "Chaleco: "..math.floor(armor).."%"})
	end	
	
	--HEATH 
	local health = getElementHealth( localPlayer )
	table.insert(icons, {"health2", "Vida: "..math.floor(health).."%"})
	
	return icons
end

local currentTooltip = false

function drawTooltip()	
	if currentTooltip and isCursorShowing() then
		local x, y = getCursorPosition()
		local x, y = x * sx, y * sy
		
		local text = tostring(currentTooltip[2])

		local width = dxGetTextWidth(text, 1, "default", true) + 20
		
		local height = 30
		
		local x = math.max(0, math.min(x, sx))
		local y = math.max(0, math.min(y, sy - height))
		
		y = y + 32
		
		dxDrawRectangle(x+15, y + - height/2, width, height, tooltipBoxColour, true)
		dxDrawText(text, x+15, y- height/2, x+15 + width, y + height - height/2, tooltipTextColour, 1, "default", "center", "center", false, false, true, true)
	end
end

local openReports = 0
local handledReports = 0
local ckAmount = 0
local unansweredReports = {}
local ownReports = {}

addEvent( "updateReportsCount", true )
addEventHandler( "updateReportsCount", localPlayer,
	function( open, handled, unanswered, own, admst )
		openReports = open
		handledReports = handled
		unansweredReports = unanswered
		admstr = admst
		ownReports = own or {}
	end, false
)


addEvent( "addOneToCKCount", true )
addEventHandler("addOneToCKCount", localPlayer,
	function( )
		ckAmount = ckAmount + 1
	end, false
)

addEvent( "addOneToCKCountFromSpawn", true )
addEventHandler("addOneToCKCountFromSpawn", localPlayer,
	function( )
		if (ckAmount>=1) then
			return
		else
		ckAmount = ckAmount + 1
		end
	end, false
)

addEvent( "subtractOneFromCKCount", true )
addEventHandler("subtractOneFromCKCount", localPlayer,
	function( )
	if (ckAmount~=0) then
		ckAmount = ckAmount - 1
	else
		ckAmount = 0
	end
	end, false
)

function drawTopHUD()
	local annHeight = getElementData(localPlayer, "annHeight")
	if annHeight and annHeight > 0 then return end
	
	local topHUDHeight = dxGetFontHeight(topHUDSize, hudFontElement)
	local topHUDDrawHeight = topHUDHeight + topHUDScroll
	
	-- drop down arrow
	local dropArrowHeight = 20
	dxDrawRectangle(sx/2-75/2, topHUDScroll or 0, 75, dropArrowHeight, hudBackgroundColour, false)
	dxDrawImage(sx/2-75/2, topHUDScroll or 0, 75, dropArrowHeight, "images/droparrow.png", 0, 0, 0, mouseInTopHUD and hudDropArrowColourHover or hudDropArrowColourInactive)
	
	-- mouse controls
	if isMouseInPosition(sx/2-75/2, mouseInTopHUD and topHUDScroll or 0, 75, dropArrowHeight) or mouseInTopHUD and isMouseInPosition(0, 0, sx, topHUDHeight) then
		mouseInTopHUD = true
		
		if topHUDScroll < topHUDHeight then
			topHUDScroll = topHUDScroll + 1
		end	
	else
		mouseInTopHUD = false
		
		if topHUDScroll > 0 then
			topHUDScroll = topHUDScroll - 1
		else
			return
		end
	end
	
	-- top bar main
	dxDrawRectangle(0, -topHUDHeight, sx, topHUDDrawHeight, hudBackgroundColour, false)
	
	currentTooltip = false
	local icons = getMyIcons()
	if icons then
		local xOffset = 0
		for k, v in pairs(icons) do
			if v and v[1] and fileExists("images/hud/"..v[1]..".png") then
				local alpha = 255
				
				if isMouseInPosition(xOffset, topHUDScroll-35 or 0, 25, 25) then
					alpha = 150
					
					currentTooltip = v
					
					drawTooltip()
				else
					if currentTooltip and currentTooltip[2] == v[2] then
						currentTooltip = false
					end
				end
				
				local r, g, b = 255, 255, 255
				if string.find(v[1], "adm") or string.find(v[1], "uat") then
					r, g, b = serverColour[1], serverColour[2], serverColour[3]
				end
				
				dxDrawImage(xOffset, topHUDScroll-32.5 or 0, 50, 50, "images/hud/"..v[1]..".png", 0, 0, 0, tocolor(r, g, b, alpha))
				
				xOffset = xOffset + 25
			end
		end
	end
	
	-- fps, ping, time etc text
	local overlayString = ""
	
	if exports["integration"]:isPlayerTrialAdmin(localPlayer) then
		overlayString = "#ffffff"..getAdminTitle(localPlayer).." "..serverColourHEX.."|#FFFFFF "
		
		local reporttext = ""
		if #unansweredReports > 0 then
			reporttext = ": #" .. table.concat(unansweredReports, ", #")
		end
		
		local ownreporttext = ""
		if #ownReports > 0 then
			ownreporttext = ": #" .. table.concat(ownReports, ", #")
		end
		
		overlayString = overlayString.."" .. ( openReports - handledReports ) .. " Reportes sin respuesta" .. reporttext .. " "..serverColourHEX.."|#FFFFFF " .. handledReports .. " Reportes en revisión " .. ownreporttext .. " "..serverColourHEX.."|#FFFFFF " .. ckAmount .. " Solicitudes de CK "
	end
	
	--|#FFFFFF
	
	dxDrawText(overlayString, 0, -topHUDHeight+topHUDScroll, sx, -topHUDHeight+topHUDDrawHeight, titleTextColour, topHUDTextSize, hudFontElement, "right", "center", false, false, false, true)
end

--- functions ---

function isMouseInPosition(x, y, width, height)
	if (not isCursorShowing()) then
		return false
	end
	
	local sx, sy = guiGetScreenSize()
	local cx, cy = getCursorPosition()
	local cx, cy = (cx * sx), (cy * sy)
	
	return ((cx >= x and cx <= x + width) and (cy >= y and cy <= y + height))
end

local fps = 0
local nextTick = 0
function getCurrentFPS() -- Setup the useful function
    return fps
end

local function updateFPS(msSinceLastFrame)
    -- FPS are the frames per second, so count the frames rendered per milisecond using frame delta time and then convert that to frames per second.
    local now = getTickCount()
    if (now >= nextTick) then
        fps = (1 / msSinceLastFrame) * 1000
        nextTick = now + 1000
    end
end
addEventHandler("onClientPreRender", root, updateFPS)

local clickCooldown = false
function clickOnHUDIcon(button, press)
	if clickCooldown then return end
	
	if currentTooltip and button == "left" and press then
		local buttonName = currentTooltip[1]
		local buttonText = currentTooltip[2]
		
		if not buttonName then return end
		
		if buttonName == "uat_on" or buttonName == "adm_on" then
			triggerServerEvent("admin-system:adminduty", localPlayer, localPlayer)
		elseif buttonName == "uat_off" or buttonName == "adm_off" then
			triggerServerEvent("admin-system:adminduty", localPlayer, localPlayer, "aduty")
		elseif buttonName == "nametag_on" or buttonName == "nametag_off" or buttonName == "lifeTimeNameTag_on" or buttonName == "lifeTimeNameTag_off" then
			triggerServerEvent("global:toggleGoldenNametag", localPlayer)
		elseif buttonName == "walkingstyle" then
			triggerServerEvent("realism:switchWalkingStyle", localPlayer)
		elseif buttonName == "togad" then
			triggerServerEvent("chat:togad", localPlayer,localPlayer)
		elseif buttonName == "togpm" then
			triggerServerEvent("chat:togpm", localPlayer,localPlayer)
		elseif buttonName == "togdonoff" then
			exports.donators:updatePerkValue(localPlayer, 10, 0)
		elseif buttonName == "togdonon" then
			exports.donators:updatePerkValue(localPlayer, 10, 1)
		elseif buttonName == "opm" then
			executeCommandHandler("opm")
		elseif buttonName == "owl_noti" then
			exports["announcement"]:togglePMPreview()
		elseif buttonName == "reportpanel_on" then
			if string.find(buttonText, "0") then
				triggerEvent("accounts:settings:updateAccountSettings", localPlayer, "report_panel_mod", "1")
			elseif string.find(buttonText, "1") then
				triggerEvent("accounts:settings:updateAccountSettings", localPlayer, "report_panel_mod", "2")
			elseif string.find(buttonText, "2") then
				triggerEvent("accounts:settings:updateAccountSettings", localPlayer, "report_panel_mod", "3")
			elseif string.find(buttonText, "3") then
				triggerEvent("accounts:settings:updateAccountSettings", localPlayer, "report_panel_mod", "0")
			end
		elseif buttonName == "ads" then
			executeCommandHandler("ads")
		end
		
		clickCooldown = setTimer(function()
			clickCooldown = false
		end, 250, 1)
	end
end
addEventHandler("onClientClick", root, clickOnHUDIcon)

local moneyFont = "default-bold"
local moneyFloat = {}

local currencyCharacter = exports["global"]:getCurrencyCharacter()
function moneyUpdateFX(state, amount)
	if amount and tonumber(amount) and tonumber(amount) > 0  then
		if state then
			triggerEvent("shop:playCollectMoneySound", localPlayer)
			moneyFloat["mR"] = 20
			moneyFloat["mG"] = 255
			moneyFloat["mB"] = 20
			moneyFloat["mAlpha"] = 255
			moneyFloat["direction"] = 1
			moneyFloat["moneyYOffset"] = 60
			moneyFloat["text"] = "+"..currencyCharacter..""..exports.global:formatMoney(amount)
		else
			triggerEvent("shop:playPayWageSound", localPlayer)
			moneyFloat["mR"] = 255
			moneyFloat["mG"] = 20
			moneyFloat["mB"] = 20
			moneyFloat["mAlpha"] = 255
			moneyFloat["direction"] = -1
			moneyFloat["moneyYOffset"] = 180
			moneyFloat["text"] = "-"..currencyCharacter..""..exports.global:formatMoney(amount)
		end
		local money = getElementData(localPlayer, "money") or 0
		local bankmoney = getElementData(localPlayer, "bankmoney") or 0
		local info = {{"Actualización Financiera"},{""}}
		table.insert(info, {"Dinero en efectivo: "..currencyCharacter..""..exports.global:formatMoney(money).." ("..moneyFloat["text"]..")"})
		table.insert(info, {"Saldo bancario: "..currencyCharacter..""..exports.global:formatMoney(bankmoney)})
		triggerEvent("hudOverlay:drawOverlayTopRight", localPlayer, info )
	end
end
addEvent("moneyUpdateFX", true)
addEventHandler("moneyUpdateFX", root, moneyUpdateFX)

function bankMoneyUpdateFX(state, amount)
	if amount and tonumber(amount) and tonumber(amount) > 0  then
		if state then
			triggerEvent("shop:playCollectMoneySound", localPlayer)
			moneyFloat["mR"] = 20
			moneyFloat["mG"] = 255
			moneyFloat["mB"] = 20
			moneyFloat["mAlpha"] = 255
			moneyFloat["direction"] = 1
			moneyFloat["moneyYOffset"] = 60
			moneyFloat["text"] = "+"..currencyCharacter..""..exports.global:formatMoney(amount)
		else
			triggerEvent("shop:playPayWageSound", localPlayer)
			moneyFloat["mR"] = 255
			moneyFloat["mG"] = 20
			moneyFloat["mB"] = 20
			moneyFloat["mAlpha"] = 255
			moneyFloat["direction"] = -1
			moneyFloat["moneyYOffset"] = 180
			moneyFloat["text"] = "-"..currencyCharacter..""..exports.global:formatMoney(amount)
		end
		local money = getElementData(localPlayer, "money") or 0
		local bankmoney = getElementData(localPlayer, "bankmoney") or 0
		local info = {{"Actualización Financiera"},{""}}
		table.insert(info, {"Dinero en efectivo: "..currencyCharacter..""..exports.global:formatMoney(money).." ("..moneyFloat["text"]..")"})
		table.insert(info, {"Saldo bancario: "..currencyCharacter..""..exports.global:formatMoney(bankmoney)})
		triggerEvent("hudOverlay:drawOverlayTopRight", localPlayer, info )
	end
end
addEvent("bankMoneyUpdateFX", true)
addEventHandler("bankMoneyUpdateFX", root, bankMoneyUpdateFX)

function bindSomeHotKey()
	bindKey("z", "down", function()
		if getElementData(localPlayer, "vehicle_hotkey") == "0" then 
			return false
		end
		triggerServerEvent('realism:seatbelt:toggle', localPlayer, localPlayer)
	end) 

	bindKey("x", "down", function() 
		if getElementData(localPlayer, "vehicle_hotkey") == "0" then 
			return false
		end
		triggerServerEvent('vehicle:togWindow', localPlayer)
	end)
end
addEventHandler("onClientResourceStart", resourceRoot, bindSomeHotKey)