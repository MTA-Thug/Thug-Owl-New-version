function buyBusinessCardsShopFunction(thePlayer, amount, price, name, number, slogan, url, hidetext)
    if thePlayer and amount and price and name and number and slogan and url then
        if exports["global"]:hasMoney(thePlayer, price) then
            local metadata = {
                business_name = name,
                business_number = number,
                business_slogan = slogan,
                bg_image = url,
                hide_text = hidetext,
            }
            
            if exports["item-system"]:giveItem(thePlayer, 327, amount, false, false, metadata) and exports["global"]:takeMoney(thePlayer, price) then
                exports.hud:sendBottomNotification(thePlayer, "Imprenta", "Has comprado "..amount.." tarjetas de presentación por $"..price..".")
                
                triggerEvent('sendAme', thePlayer, "compra algunas tarjetas de presentación.")
                --exports.logs:dbLog(thePlayer, 26, thePlayer, "COMPRATARJETAS "..name.." "..url.."")--reasonStr)
            else
                exports.hud:sendBottomNotification(thePlayer, "Imprenta", "No tienes suficiente espacio para estas tarjetas.")
                return
            end
        end
    end
end
addEvent("buyBusinessCardsShop", true)
addEventHandler("buyBusinessCardsShop", root, buyBusinessCardsShopFunction)
