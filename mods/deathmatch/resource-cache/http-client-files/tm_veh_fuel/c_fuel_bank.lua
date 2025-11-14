usingCard = false

local wPIN, Label_Keypad_Number, Label_Error, bEnter = nil
local enteredCode = "0000"

function requestATMInterfacePIN(theATM, atmLocationName, thePump)
	selectedElement = source
	
	if getElementData(localPlayer, "exclusiveGUI") or isPedDead(localPlayer) then
		return false
	end
	
	usingCard = getATMCardFromPlayer(localPlayer)
	if not usingCard then
		exports.hud:sendBottomNotification(localPlayer,"Requieres una tarjeta", "¡Parece que no tienes una tarjeta bancaria!")
		return false
	end
	
	local cardOwner, cardNumber, cardOwnerCharID = getCardInfo(usingCard)
	if not (wPIN) then
		setElementData(localPlayer, "exclusiveGUI", true, false)
		local width, height = 600, 400
		local scrWidth, scrHeight = guiGetScreenSize()
		local x = scrWidth/2 - (width/2)
		local y = scrHeight/2 - (height/2)

		wPIN = guiCreateWindow(x, y, width, height, "Máquina en "..(atmLocationName or "Unknown Area").." - Tarjeta #: "..cardNumber, false)
		guiWindowSetSizable(wPIN, false)

		local tabPanel = guiCreateTabPanel(0.05, 0.05, 0.9, 0.85, true, wPIN)
		local tabPersonal = guiCreateTab("Por favor, introduzca su código PIN", tabPanel)

		local posXOffset = 265
		local posYOffset = -105
		local soundID = 33
		enteredCode = "0000"

        Label_Keypad_Number = guiCreateLabel(20,30,220,80,enteredCode,false,tabPersonal)
            guiSetFont(Label_Keypad_Number,"sa-gothic")
            guiLabelSetVerticalAlign(Label_Keypad_Number,"center")
            guiLabelSetHorizontalAlign(Label_Keypad_Number,"center",false)
		Label_Error = guiCreateLabel(20,90,220,30,"Por favor ingrese su código PIN de 4 dígitos",false,tabPersonal)
			guiLabelSetVerticalAlign(Label_Error,"center")
            guiLabelSetHorizontalAlign(Label_Error,"center",false)
        local Button_1 = guiCreateButton(0+posXOffset,116+posYOffset,78,66,"1",false,tabPersonal)
            guiSetFont(Button_1,"sa-header")
		addEventHandler( "onClientGUIClick", Button_1, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_1))
		end, false )

        local Button_2 = guiCreateButton(88+posXOffset,116+posYOffset,78,66,"2",false,tabPersonal)
            guiSetFont(Button_2,"sa-header")
		addEventHandler( "onClientGUIClick", Button_2, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_2))
		end, false )

        local Button_3 = guiCreateButton(176+posXOffset,116+posYOffset,78,66,"3",false,tabPersonal)
            guiSetFont(Button_3,"sa-header")
		addEventHandler( "onClientGUIClick", Button_3, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_3))
		end, false )

        local Button_4 = guiCreateButton(0+posXOffset,192+posYOffset,78,66,"4",false,tabPersonal)
            guiSetFont(Button_4,"sa-header")
		addEventHandler( "onClientGUIClick", Button_4, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_4))
		end, false )

        local Button_5 = guiCreateButton(88+posXOffset,192+posYOffset,78,66,"5",false,tabPersonal)
            guiSetFont(Button_5,"sa-header")
		addEventHandler( "onClientGUIClick", Button_5, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_5))
		end, false )

        local Button_6 = guiCreateButton(176+posXOffset,192+posYOffset,78,66,"6",false,tabPersonal)
            guiSetFont(Button_6,"sa-header")
		addEventHandler( "onClientGUIClick", Button_6, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_6))
		end, false )

        local Button_7 = guiCreateButton(0+posXOffset,268+posYOffset,78,66,"7",false,tabPersonal)
            guiSetFont(Button_7,"sa-header")
		addEventHandler( "onClientGUIClick", Button_7, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_7))
		end, false )

        local Button_8 = guiCreateButton(88+posXOffset,268+posYOffset,78,66,"8",false,tabPersonal)
            guiSetFont(Button_8,"sa-header")
		addEventHandler( "onClientGUIClick", Button_8, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_8))
		end, false )

        local Button_9 = guiCreateButton(176+posXOffset,268+posYOffset,78,66,"9",false,tabPersonal)
            guiSetFont(Button_9,"sa-header")
		addEventHandler( "onClientGUIClick", Button_9, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_9))
		end, false )

		local Button_0 = guiCreateButton(88+posXOffset,344+posYOffset,78,66,"0",false,tabPersonal)
            guiSetFont(Button_0,"sa-header")
		addEventHandler( "onClientGUIClick", Button_0, function ()
			playSoundFrontEnd ( soundID )
			updateCode(guiGetText(Button_0))
		end, false )

        local Button_star = guiCreateButton(0+posXOffset,344+posYOffset,78,66,"*",false,tabPersonal)
            guiSetFont(Button_star,"sa-header")
		addEventHandler( "onClientGUIClick", Button_star, function ()
			playSoundFrontEnd ( soundID )
		end, false )

        local Button_sharp = guiCreateButton(176+posXOffset,344+posYOffset,78,66,"#",false,tabPersonal)
            guiSetFont(Button_sharp,"sa-header")
		addEventHandler( "onClientGUIClick", Button_sharp, function ()
			playSoundFrontEnd ( soundID )
		end, false )

		bEnter = guiCreateButton(20,268+posYOffset,225,66,"Enter",false,tabPersonal)
		addEventHandler( "onClientGUIClick", bEnter, function ()
			guiSetEnabled(bEnter, false)
			triggerServerEvent("fuel:checkPINCode", localPlayer, enteredCode, thePump)
		end, false )

        local bClose = guiCreateButton(20,344+posYOffset,225,66,"Exit",false,tabPersonal)
		addEventHandler( "onClientGUIClick", bClose, function ()
			closeATMInterfacePIN()
			
			usingCard = false
		end, false )

		function updateCode(digital)
			enteredCode = enteredCode..digital
			local len = string.len(enteredCode)
			enteredCode = string.sub(enteredCode, len-3, len)
			guiSetText(Label_Keypad_Number, enteredCode)
		end
	end
end
addEvent("fuel:requestATMInterfacePIN", true)
addEventHandler("fuel:requestATMInterfacePIN", root, requestATMInterfacePIN)

function respondToATMInterfacePIN(Label_Error_Msg, r,g,b, action, otherInfo)
	enteredCode = "0000"
	if Label_Keypad_Number and Label_Error then
		guiSetText(Label_Keypad_Number, enteredCode)
		guiSetText(Label_Error, Label_Error_Msg)
		guiLabelSetColor(Label_Error, r,g,b)
	end

	if action == "cardRemoved" then
		exports.hud:sendBottomNotification(localPlayer, "Máquina de punto de venta", "La máquina no funciona correctamente debido a que se extrajo la tarjeta ATM.")
		setTimer(closeATMInterfacePIN, 2000, 1)
	elseif action == "failedLessThan3" then
		exports.hud:sendBottomNotification(localPlayer, "Máquina de punto de venta", "Acceso denegado. PIN introducido incorrecto.")
		guiSetEnabled(bEnter, true)
	elseif action == "locked" then
		exports.hud:sendBottomNotification(localPlayer, "Máquina de punto de venta", "Número de tarjeta ATM '"..otherInfo.."' está bloqueado y no se puede utilizar, comuníquese con el Banco.")
		guiSetEnabled(bEnter, true)
	elseif action == "success" then
		exports.hud:sendBottomNotification(localPlayer, "Máquina de punto de venta", "Acceso concedido!")
		closeATMInterfacePIN()
		
		if otherInfo and isElement(otherInfo) then
			triggerServerEvent("takeFuelPump", localPlayer, localPlayer, otherInfo)
		end
		
		if pumpSound and isElement(pumpSound) then destroyElement(pumpSound) end
		pumpSound = playSound("files/takepump.mp3", false)
		--[[local option = 2
		local optionstr = "accepted"
		triggerServerEvent("fuel:convo", selectedElement, option, optionstr)]]
	end
end
addEvent("fuel:respondToATMInterfacePIN", true)
addEventHandler("fuel:respondToATMInterfacePIN", root, respondToATMInterfacePIN)

function closeATMInterfacePIN()
	setElementData(localPlayer, "exclusiveGUI", false, false)
	showCursor(false)
	--playSoundFrontEnd ( 32 )
	if wPIN then
		destroyElement(wPIN)
		wPIN = nil
	end
end
--PREVENT ABUSER TO CHANGE CHAR
addEventHandler ( "account:changingchar", root, closeATMInterfacePIN )
addEventHandler("onClientChangeChar", root, closeATMInterfacePIN)
