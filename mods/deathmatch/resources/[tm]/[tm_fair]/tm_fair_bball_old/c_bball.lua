loadstring(exports.dgs:dgsImportFunction())()

local scrWidth, scrHeight = dgsGetScreenSize()

function clickBasketBallGame(button, state, absX, absY, wx, wy, wz, element)
	if button == "right" then
		if element and getElementType(element) =="object" and state=="up" and getElementParent(getElementParent(element)) == getResourceRootElement() and getElementData(element, "bball:hoop") then
			local px, py, pz = getElementPosition( localPlayer )
			local ax, ay, az = getElementPosition( element )
			if getDistanceBetweenPoints3D( px, py, pz, ax, ay, az ) < 3 then
				if getElementData(localPlayer, "exclusiveGUI") then
					return false
				end
				
				currentMachine = element
				
				enterBasketBallGameWindow()
			end
		end
	end
end
addEventHandler( "onClientClick", root, clickBasketBallGame)

basketBallGameWindow = nil
function enterBasketBallGameWindow()
	if ( basketBallGameWindow == nil ) then		
		local width, height = 300, 120
		local x = scrWidth/2 - (width/2)
		local y = scrHeight/2 - (height/2)

		basketBallGameWindow = dgsCreateWindow(x, y, width, height, machineNameText, false)
		dgsWindowSetCloseButtonEnabled(basketBallGameWindow, false)

		ticketLabel = dgsCreateLabel(10, 10, 280, 50, insertMoney, false, basketBallGameWindow)
		dgsLabelSetHorizontalAlign (ticketLabel, "center", true)
		
		closeB = dgsCreateButton(10, 55, 100, 30, noText, false, basketBallGameWindow)
		addEventHandler("onDgsMouseClickDown", closeB, function()
			closeBasketBallGameWindow()
			
			currentMachine = false
		end)
		
		yesB = dgsCreateButton(190, 55, 100, 30, yesText, false, basketBallGameWindow)
		addEventHandler("onDgsMouseClickDown", yesB, function()
			triggerServerEvent("playBasketballGameStart", localPlayer, localPlayer, currentMachine)
			
			closeBasketBallGameWindow()
		end)
		
		showCursor(true)
	end
end

function closeBasketBallGameWindow()
	if isTimer(dgsTimer) then
		killTimer(dgsTimer)
		dgsTimer = nil
	end
	
	destroyElement(basketBallGameWindow)
	showCursor(false)
	basketBallGameWindow = nil
end