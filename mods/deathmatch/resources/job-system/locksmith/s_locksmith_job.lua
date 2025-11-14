local currencyCharacter = exports["global"]:getCurrencyCharacter()

function makeKey(thePlayer, commandName, keyType, keyID)
    local logged = getElementData(thePlayer, "loggedin")
    
    if (logged == 1) then
        if(getElementData(thePlayer, "job") == 6) then
            if not (keyType) or not (keyID) then
                outputChatBox("SINTAXIS: /" .. commandName .. " [Tipo de Llave: 1=Casa 2=Negocio 3=Vehículo] [ID de Llave]", thePlayer, 255, 194, 14)
            else
                if not exports.global:hasMoney(thePlayer, 25) then
                    outputChatBox("No tienes suficiente dinero para duplicar una llave.", thePlayer, 255, 0, 0)
                else
                    -- Traducir el tipo de llave a los IDs de ítem.
                    if (tonumber(keyType) == 1) then
                        itemID = 4 -- Llave de Casa
                        keyname = "llave de casa"
                    elseif(tonumber(keyType) == 2) then
                        itemID = 5 -- Llave de Negocio
                        keyname = "llave de negocio"
                    elseif(tonumber(keyType) == 3) then
                        itemID = 3 -- Llave de Vehículo
                        keyname = "llave de vehículo"
                    end
                    local success = exports.global:hasItem(thePlayer, tonumber(itemID), tonumber(keyID))
                    if(success) then -- ¿tiene el jugador la llave?
                        exports.global:giveItem(thePlayer, tonumber(itemID), tonumber(keyID)) -- crea una llave para el cerrajero.
                        exports.global:takeMoney(thePlayer, 25) -- cobra el costo de hacer la llave al cerrajero.
                        outputChatBox("Has duplicado una ".. keyname .." ".. keyID .." a un costo de "..currencyCharacter.."15.", thePlayer)
                        exports.global:sendLocalMeAction(thePlayer, "duplica una ".. keyname ..".")
                    else
                        outputChatBox("No tienes esa llave.", thePlayer, 255, 0, 0)
                    end
                end
            end
        end
    end
end
addCommandHandler("copiarllave", makeKey, false, false)
addCommandHandler("copykey", makeKey, false, false)
