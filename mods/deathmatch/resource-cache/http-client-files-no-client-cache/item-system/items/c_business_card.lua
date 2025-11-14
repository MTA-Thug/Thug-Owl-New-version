local printshopped = createPed(17, -2136.0244140625, 648.6357421875, 1206.4937744141) -- 1474.1, 1567.90234375, 50.618751525879)
setElementRotation(printshopped, 0, 0, 90)
setElementDimension(printshopped, 18)
setElementInterior(printshopped, 42)
setElementData(printshopped, "talk", 1, true)
setElementData(printshopped, "name", "Sr. de la Imprenta", true)
setElementData(printshopped, "rpp.npc.type", "printshop")
setElementFrozen(printshopped, true)
--setPedAnimation(printshopped, "INT_OFFICE", "OFF_Sit_Idle_Loop", -1, true, true, false, false)

loadstring(exports.dgs:dgsImportFunction())() --Import functions before

local sx, sy = guiGetScreenSize( )

businessCardGUI = {
    edit = {},
    button = {},
    window = {},
    label = {},
    memo = {}
}

function showBusinessCardItemGUIFunction(businessDetails)
	if businessCardGUI.window[1] then
		return
	end
	
	if businessDetails then	
		showCursor(true)
		
		local screenW, screenH = dgsGetScreenSize()
		businessCardGUI.window[1] = dgsCreateWindow(0, 0, 300, 200, "Tarjeta de Negocio", false)
		dgsWindowSetSizable(businessCardGUI.window[1], false)
		dgsCenterElement(businessCardGUI.window[1])
		dgsSetProperty(businessCardGUI.window[1], "titleHeight", 25)
		dgsSetProperty(businessCardGUI.window[1], "titleColor", tocolor(0,0,0,255))
		dgsSetProperty(businessCardGUI.window[1], "titleColorBlur", tocolor(0,0,0,230))
		
		local y = 30
		businessCardGUI.label[1] = dgsCreateLabel(10, y, 280, 15, businessDetails.business_name, false, businessCardGUI.window[1])
		dgsSetFont(businessCardGUI.label[1], "default-bold")
		y=y+30
		businessCardGUI.label[2] = dgsCreateLabel(10, y, 280, 15, "Celular #: "..(businessDetails.business_number or ""), false, businessCardGUI.window[1])
		dgsSetFont(businessCardGUI.label[2], "default-bold")
		y=y+30
		businessCardGUI.label[3] = dgsCreateLabel(10, y, 280, 15, businessDetails.business_slogan or "", false, businessCardGUI.window[1])
		dgsSetProperty(businessCardGUI.label[3],"wordBreak",true)
		
		if businessDetails.hide_text then
			dgsLabelSetColor(businessCardGUI.label[1], 0, 0, 0, 0)
			dgsLabelSetColor(businessCardGUI.label[2], 0, 0, 0, 0)
			dgsLabelSetColor(businessCardGUI.label[3], 0, 0, 0, 0)
		end
		
		if businessDetails.bg_image then
			local texture = dgsCreateRemoteImage(businessDetails.bg_image)
			if texture then			
				local tex = dgsRemoteImageGetTexture(texture)
				
				addEventHandler("onDgsRemoteImageLoad", texture, function()
					local tex = dgsRemoteImageGetTexture(texture) --Get the texture from remote image
					dgsSetProperty(businessCardGUI.window[1], "image", tex)
					dgsSetProperty(businessCardGUI.window[1],"color", tocolor(255, 255, 255, 255))
				end, false)
			end
		end

		addEventHandler("onDgsWindowClose", root, function()
			if source == businessCardGUI.window[1] then
				showCursor(false)
				businessCardGUI.window[1] = nil
			end
		end)
	end
end
addEvent("showBusinessCardItemGUI", true)
addEventHandler("showBusinessCardItemGUI", getRootElement(), showBusinessCardItemGUIFunction)

printShopGUI = {
    edit = {},
    button = {},
    window = {},
    label = {},
    memo = {},
    combobox = {},
    checkbox = {},
}
local printShopShowing = false

function openPrintPedGUIFunction()
    if not printShopShowing then
        printShopShowing = true
        showCursor(true)
        
        printShopGUI.window["main"] = dgsCreateWindow(0, 0, 250, 200, "Imprenta", false)
        dgsWindowSetSizable(printShopGUI.window["main"], false)
        dgsCenterElement(printShopGUI.window["main"])
        
        local y = 10
        printShopGUI.label[1] = dgsCreateLabel(10, y, 230, 35, "Hola, bienvenido a la Imprenta. ¿Qué podemos hacer por ti?", false, printShopGUI.window["main"])
        dgsSetProperty(printShopGUI.label[1],"wordBreak",true)
        dgsLabelSetHorizontalAlign(printShopGUI.label[1], "center", true)
        y = y + 45
        
        printShopGUI.button[1] = dgsCreateButton(10, y, 230, 30, "Tarjetas de Negocio", false, printShopGUI.window["main"])
        addEventHandler("onDgsMouseClickDown", printShopGUI.button[1], function()
            local hoursplayed = tonumber(getElementData(localPlayer, "hoursplayed"))
            if hoursplayed and hoursplayed < 10 then 
                exports.hud:sendBottomNotification(localPlayer, "Imprenta", "Hay un límite de 10 horas para usar esto, actualmente tienes "..hoursplayed..".")
                return
            end
            
            dgsCloseWindow(printShopGUI.window["main"])
            
            openCreateBusinessCardGUI()
        end)
        y = y + 40
        
        printShopGUI.button[2] = dgsCreateButton(10, y, 230, 30, "Copiar un Contrato", false, printShopGUI.window["main"])
        addEventHandler("onDgsMouseClickDown", printShopGUI.button[2], function()
            --[[dgsCloseWindow(printShopGUI.window["main"])
            
            openCreateBusinessCardGUI()]]
        end)
        dgsSetEnabled(printShopGUI.button[2], false)
        y = y + 40
        
        addEventHandler("onDgsWindowClose", root, function()
            if source == printShopGUI.window["main"] then
                showCursor(false)
                printShopGUI.window["main"] = nil
                printShopShowing = false
            end
        end)
    end
end
addEvent("openPrintPedGUI", true)
addEventHandler("openPrintPedGUI", getRootElement(), openPrintPedGUIFunction)


local extensions = { 
	[".jpg"] = true,
	[".png"] = true,
}

function isURLValid ( url )
	local url = url:lower()
	local _extensions = ""
	
	for extension, _ in pairs ( extensions ) do
		if _extensions ~= "" then
			_extensions = _extensions .. ", " .. extension
		else
			_extensions = extension
		end
		
		if string.find ( url, extension, 1, true ) then
			return true
		end
	end
	
	return false, "Extensión de imagen invalida. Extensiones validas: " .. _extensions
end

function openCreateBusinessCardGUI(name, number, slogan, url)
    if not printShopShowing then
        printShopShowing = true
        showCursor(true)
        
        printShopGUI.window["createbusinesscards"] = dgsCreateWindow(0, 0, 350, 300, "Imprenta - Crear Tarjetas de Negocio", false)
        dgsWindowSetSizable(printShopGUI.window["createbusinesscards"], false)
        dgsCenterElement(printShopGUI.window["createbusinesscards"])
        
        local y = 5
        printShopGUI.label["businessnamelabel"] = dgsCreateLabel(10, y, 330, 15, "Nombre del Negocio:", false, printShopGUI.window["createbusinesscards"])
        dgsSetFont(printShopGUI.label["businessnamelabel"], "default-bold")
        y = y + 20
        printShopGUI.edit["businessnamelabel"] = dgsCreateEdit(10, y, 330, 30, name or "", false, printShopGUI.window["createbusinesscards"])
        y = y + 35
        
        printShopGUI.label["businessnumberlabel"] = dgsCreateLabel(10, y, 330, 15, "Número de Teléfono:", false, printShopGUI.window["createbusinesscards"])
        dgsSetFont(printShopGUI.label["businessnumberlabel"], "default-bold")
        y = y + 20
        printShopGUI.edit["businessnumberlabel"] = dgsCreateEdit(10, y, 330, 30, number or "", false, printShopGUI.window["createbusinesscards"])
        y = y + 35
        
        printShopGUI.label["businesssloganlabel"] = dgsCreateLabel(10, y, 330, 15, "Slogan: (Máx. 60 caracteres)", false, printShopGUI.window["createbusinesscards"])
        dgsSetFont(printShopGUI.label["businesssloganlabel"], "default-bold")
        y = y + 20
        printShopGUI.edit["businesssloganlabel"] = dgsCreateEdit(10, y, 330, 30, slogan or "", false, printShopGUI.window["createbusinesscards"])
        y = y + 35
        
        printShopGUI.label["businessbgurl"] = dgsCreateLabel(10, y, 330, 15, "URL de Fondo: (300x175px)", false, printShopGUI.window["createbusinesscards"])
        dgsSetFont(printShopGUI.label["businessbgurl"], "default-bold")
        y = y + 20
        printShopGUI.edit["businessbgurl"] = dgsCreateEdit(10, y, 330, 30, url or "", false, printShopGUI.window["createbusinesscards"])
        y = y + 45
        
        printShopGUI.button["previewcard"] = dgsCreateButton(10, y, 330, 30, "Previsualizar Tarjeta", false, printShopGUI.window["createbusinesscards"])
        addEventHandler("onDgsMouseClickDown", printShopGUI.button["previewcard"], function()
            if source == printShopGUI.button["previewcard"] then
                local name = dgsGetText(printShopGUI.edit["businessnamelabel"])
                local number = dgsGetText(printShopGUI.edit["businessnumberlabel"])
                local slogan = dgsGetText(printShopGUI.edit["businesssloganlabel"])
                local url = dgsGetText(printShopGUI.edit["businessbgurl"])
                
                if string.len(name) < 6 then
                    dgsSetText(printShopGUI.label["businessnamelabel"], "Nombre del Negocio: (Inválido, demasiado corto)")
                    setTimer(function()
                        if printShopGUI.label["businessnamelabel"] and isElement(printShopGUI.label["businessnamelabel"]) then
                            dgsSetText(printShopGUI.label["businessnamelabel"], "Nombre del Negocio:")
                        end
                    end, 2000, 1)
                    return
                elseif string.len(number) < 5 then
                    dgsSetText(printShopGUI.label["businessnumberlabel"], "Número de Teléfono: (Inválido, demasiado corto)")
                    setTimer(function()
                        if printShopGUI.label["businessnumberlabel"] and isElement(printShopGUI.label["businessnumberlabel"]) then
                            dgsSetText(printShopGUI.label["businessnumberlabel"], "Número de Teléfono:")
                        end
                    end, 2000, 1)
                    return
                elseif string.len(slogan) < 10 then
                    dgsSetText(printShopGUI.label["businesssloganlabel"], "Slogan: (Inválido, demasiado corto)")
                    setTimer(function()
                        if printShopGUI.label["businesssloganlabel"] and isElement(printShopGUI.label["businesssloganlabel"]) then
                            dgsSetText(printShopGUI.label["businesssloganlabel"], "Slogan: (Máx. 60 caracteres)")
                        end
                    end, 2000, 1)
                    return
                end
                
                if string.len(url) > 1 and isURLValid(url) or url == "" then
                    dgsCloseWindow(printShopGUI.window["createbusinesscards"])
                    
                    openBusinessCardPreview(name, number, slogan, url)
                else
                    dgsSetText(printShopGUI.label["businessbgurl"], "URL de Fondo: (URL Inválida)")
                    setTimer(function()
                        if printShopGUI.label["businessbgurl"] and isElement(printShopGUI.label["businessbgurl"]) then
                            dgsSetText(printShopGUI.label["businessbgurl"], "URL de Fondo: (300x175px)")
                        end
                    end, 2000, 1)
                    return
                end
            end
        end)
        
        addEventHandler("onDgsWindowClose", root, function()
            if source == printShopGUI.window["createbusinesscards"] then
                showCursor(false)
                printShopGUI.window["createbusinesscards"] = nil
                printShopShowing = false
            end
        end)
    end
end


function openBusinessCardPreview(name, number, slogan, url)
    if not printShopShowing then
        printShopShowing = true
        showCursor(true)
        
        local screenW, screenH = dgsGetScreenSize()
        printShopGUI.window["previewwindow"] = dgsCreateWindow(0, 0, 300, 175, "Tarjeta de Negocio - Vista Previa", false)
        dgsWindowSetSizable(printShopGUI.window["previewwindow"], false)
        dgsWindowSetCloseButtonEnabled(printShopGUI.window["previewwindow"], false)
        dgsCenterElement(printShopGUI.window["previewwindow"])
        dgsSetProperty(printShopGUI.window["previewwindow"], "titleHeight", 0)
        
        local y = 30
        printShopGUI.label[1] = dgsCreateLabel(10, y, 280, 15, name, false, printShopGUI.window["previewwindow"])
        dgsSetFont(printShopGUI.label[1], "default-bold")
        y = y + 30
        printShopGUI.label[2] = dgsCreateLabel(10, y, 280, 15, "Teléfono #: " .. number, false, printShopGUI.window["previewwindow"])
        dgsSetFont(printShopGUI.label[2], "default-bold")
        y = y + 30
        printShopGUI.label[3] = dgsCreateLabel(10, y, 280, 15, slogan or "", false, printShopGUI.window["previewwindow"])
        dgsSetProperty(printShopGUI.label[3], "wordBreak", true)
        
        local screenW, screenH = dgsGetScreenSize()
        printShopGUI.window["previewwindowcontrols"] = dgsCreateWindow(0, 0, 300, 200, "Tarjeta de Negocio - Vista Previa", false)
        dgsAttachToAutoDestroy(printShopGUI.window["previewwindowcontrols"], printShopGUI.window["previewwindow"])
        dgsWindowSetSizable(printShopGUI.window["previewwindowcontrols"], false)
        dgsWindowSetCloseButtonEnabled(printShopGUI.window["previewwindowcontrols"], false)
        dgsCenterElement(printShopGUI.window["previewwindowcontrols"])
        local sxp, syp = dgsGetPosition(printShopGUI.window["previewwindow"])
        dgsSetPosition(printShopGUI.window["previewwindowcontrols"], sxp, syp + 175)
        dgsSetProperty(printShopGUI.window["previewwindowcontrols"], "titleHeight", 0)
        
        if url and string.len(url) > 5 then
            local texture = dgsCreateRemoteImage(url)
            if texture then            
                local tex = dgsRemoteImageGetTexture(texture)
                
                addEventHandler("onDgsRemoteImageLoad", texture, function()
                    local tex = dgsRemoteImageGetTexture(texture) -- Obtener la textura de la imagen remota
                    dgsSetProperty(printShopGUI.window["previewwindow"], "image", tex)
                    dgsSetProperty(printShopGUI.window["previewwindow"], "color", tocolor(255, 255, 255, 255))
                    
                    printShopGUI.checkbox["hidetext"] = dgsCreateCheckBox(10, 10, 280, 30, "Ocultar Texto - Solo Fondo", false, false, printShopGUI.window["previewwindowcontrols"])
                    addEventHandler("onDgsMouseClickDown", printShopGUI.checkbox["hidetext"], function()
                        if source == printShopGUI.checkbox["hidetext"] then
                            if dgsCheckBoxGetSelected(printShopGUI.checkbox["hidetext"]) then
                                dgsLabelSetColor(printShopGUI.label[1], 0, 0, 0, 0)
                                dgsLabelSetColor(printShopGUI.label[2], 0, 0, 0, 0)
                                dgsLabelSetColor(printShopGUI.label[3], 0, 0, 0, 0)
                            else
                                dgsLabelSetColor(printShopGUI.label[1], 255, 255, 255, 255)
                                dgsLabelSetColor(printShopGUI.label[2], 255, 255, 255, 255)
                                dgsLabelSetColor(printShopGUI.label[3], 255, 255, 255, 255)
                            end
                        end
                    end)
                end, false)
            end
        end
        
        local y = 40
        printShopGUI.combobox["amount"] = dgsCreateComboBox(10, y, 280, 30, "", false, printShopGUI.window["previewwindowcontrols"])
        dgsComboBoxAddItem(printShopGUI.combobox["amount"], "25 - $20")
        dgsComboBoxAddItem(printShopGUI.combobox["amount"], "50 - $35")
        dgsComboBoxAddItem(printShopGUI.combobox["amount"], "100 - $50")
        
        dgsComboBoxSetSelectedItem(printShopGUI.combobox["amount"], 1)
        y = y + 40
        
        printShopGUI.button["buycards"] = dgsCreateButton(10, y, 280, 30, "Comprar Tarjetas de Negocio", false, printShopGUI.window["previewwindowcontrols"])
        addEventHandler("onDgsMouseClickDown", printShopGUI.button["buycards"], function()
            if source == printShopGUI.button["buycards"] then
                local selectedAmount = dgsComboBoxGetSelectedItem(printShopGUI.combobox["amount"])
                if selectedAmount ~= -1 then
                    local amount = 0
                    local price = 0
                    if selectedAmount == 1 then
                        amount = 25
                        price = 20
                    elseif selectedAmount == 2 then
                        amount = 50
                        price = 35
                    elseif selectedAmount == 3 then
                        amount = 100
                        price = 50
                    end
                    
                    local hidetext = false
                    if printShopGUI.checkbox["hidetext"] and dgsCheckBoxGetSelected(printShopGUI.checkbox["hidetext"]) then
                        hidetext = true
                    end
                    
                    if not exports["global"]:hasMoney(localPlayer, price) then
                        exports["notifications"]:addNotification("No tienes suficiente dinero para esto.")
                        return
                    end
                    
                    if amount > 0 and price > 0 then
                        triggerServerEvent("buyBusinessCardsShop", localPlayer, localPlayer, amount, price, name, number, slogan, url, hidetext)
                        dgsCloseWindow(printShopGUI.window["previewwindow"])
                
                        showCursor(false)
                        printShopGUI.window["previewwindow"] = nil
                        printShopShowing = false
                    end
                end
            end
        end)
        
        y = y + 40
        printShopGUI.button["back"] = dgsCreateButton(10, y, 280, 30, "Volver", false, printShopGUI.window["previewwindowcontrols"])
        addEventHandler("onDgsMouseClickDown", printShopGUI.button["back"], function()
            if source == printShopGUI.button["back"] then
                dgsCloseWindow(printShopGUI.window["previewwindow"])
                
                showCursor(false)
                printShopGUI.window["previewwindow"] = nil
                printShopShowing = false
                
                openCreateBusinessCardGUI(name, number, slogan, url)
            end
        end)
        
        y = y + 40
        printShopGUI.button["cancel"] = dgsCreateButton(10, y, 280, 30, "Cancelar", false, printShopGUI.window["previewwindowcontrols"])
        addEventHandler("onDgsMouseClickDown", printShopGUI.button["cancel"], function()
            if source == printShopGUI.button["cancel"] then
                dgsCloseWindow(printShopGUI.window["previewwindow"])
                
                showCursor(false)
                printShopGUI.window["previewwindow"] = nil
                printShopShowing = false
            end
        end)
    end
end
