loadstring(exports.dgs:dgsG2DLoadHooker())()  --Load G2D Hooker
local sx, sy = guiGetScreenSize()

function showInvoiceWindow(estimatedCosts)
    if isElement(invoiceWindow) then
        destroyElement(invoiceWindow)
    end

    invoiceWindow = guiCreateWindow(sx/2-255/2, sy/2-155/2, 255, 155, "Factura Pay N Spray", false)
    guiWindowSetSizable(invoiceWindow, false)
    showCursor(true)

    local invoiceLabel = guiCreateLabel(3, 21, 247, 34, "El costo total de reparación de su vehículo es:\n"..exports["global"]:getCurrencyCharacter()..""..estimatedCosts.."", false, invoiceWindow)
    guiSetFont(invoiceLabel, "default-bold-small")
    guiLabelSetHorizontalAlign(invoiceLabel, "center", true)

    local payCash = guiCreateButton(10, 60, 234, 25, "Pagar en efectivo", false, invoiceWindow)
    local payCard = guiCreateButton(10, 90, 234, 25, "Pagar con tarjeta de débito", false, invoiceWindow)
    local cancelInvoiceButton = guiCreateButton(10, 120, 234, 25, "Cancelar", false, invoiceWindow) 

    if exports.global:getMoney(localPlayer, true) < estimatedCosts then
        guiSetEnabled(payCash, false)
    end
    
    if not exports.bank:hasBankMoney(localPlayer, estimatedCosts) then 
        guiSetEnabled(payCard, false)
    end

    addEventHandler("onClientGUIClick", root, function(button, state)
        if button ~= "left" and state ~= "up" then 
            return false
        end

        if source == payCash then         
            triggerServerEvent("pns:PayInvoice", localPlayer, PAY_BY_CASH)
            destroyInvoiceWindow()
        elseif source == payCard then 
            triggerServerEvent("pns:PayInvoice", localPlayer, PAY_BY_CARD)
            destroyInvoiceWindow()
        elseif source == cancelInvoiceButton then
            outputChatBox("Por favor regrese cuando esté dispuesto a pagar la factura.", 255, 194, 14) 
            destroyInvoiceWindow()
        end
    end)
end
addEvent("paynspray:Invoice", true)
addEventHandler("paynspray:Invoice", root, showInvoiceWindow)

function destroyInvoiceWindow()
    if isElement(invoiceWindow) then
        destroyElement(invoiceWindow)
        showCursor(false)
    end
end
addEvent("paynspray:destroyInvoice", true)
addEventHandler("paynspray:destroyInvoice", root, destroyInvoiceWindow)
addEventHandler("onClientChangeChar", root, destroyInvoiceWindow)