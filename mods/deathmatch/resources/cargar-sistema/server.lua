-- Animación
function setanim(player)
    if getElementData(player , "carryed") then
        setPedAnimationProgress(player , "drown" , 0.999)
        setTimer(setanim , 50 , 1, player)
    end
end

function anim(player)
    setPedAnimation(player , "ped" , "drown" , -1 , false , false , false)
    setanim(player)
end

-- Comando "carry"
function carry(player , command , player2)
    if not player2 then
        outputChatBox("#FF0000/Cargar id/nombre" , player , 255 ,255 ,255 , true)
        return false
    end

    if getElementData(player , "loggedin") ~= 1 then
        outputChatBox("#FF0000¡Debes estar dentro de tu personaje!" , player , 255 ,255 ,255 , true)
        return false
    end

    player2 = exports.global:findPlayerByPartialNick(player , tostring(player2))
    if player2 then
        if player2 == player then
            outputChatBox("#FF0000¡No puedes llevarte a ti mismo!" , player , 255 ,255 ,255 , true)
            return false
        end

        x, y, z = getElementPosition(player)
        xx, yy, zz = getElementPosition(player2)

        if getDistanceBetweenPoints3D(x, y, z, xx, yy, zz) < 5 then
            if not getElementData(player , "carryed") and not getElementData(player2 , "carryed") then
                if not isPedDead(player) and not isPedInVehicle(player) and not isPedInVehicle(player2) then
                    attachElements(player2 , player , 0.2 , -0.2 , 0.7)
                    setElementData(player , "carryed" , player2)
                    setElementData(player2 , "carryed" , player)
                    anim(player2)
                    setElementCollisionsEnabled(player2 , false)
                    setElementData(player2 , "animcarry" , true)
                    outputChatBox("#00FF00¡Usa /liberar para liberarte!" , player2 , 255 ,255 ,255 , true)
                    outputChatBox("#00FF00¡Usa /liberar para liberar al jugador!" , player , 255 ,255 ,255 , true)
                else
                    outputChatBox("#FF0000¡No puedes hacerlo!" , player , 255 ,255 ,255 , true)
                end
            else
                outputChatBox("#FF0000¡Este jugador ya está siendo llevado!" , player , 255 ,255 ,255 , true)
            end
        else
            outputChatBox("#FF0000¡Este jugador está muy lejos de ti!" , player , 255 ,255 ,255 , true)
        end
    end
end
addCommandHandler("cargar" , carry)

-- Comando "free"
function free(player , command)
    if getElementData(player , "carryed") then
        player2 = getElementData(player , "carryed")
        detachElements(player , player2)
        detachElements(player2 , player)
        setPedAnimation(player)
        setPedAnimation(player2)
        setElementCollisionsEnabled(player2 , true)
        setElementCollisionsEnabled(player , true)
        removeElementData(player , "carryed")
        removeElementData(player2 , "carryed")
        removeElementData(player , "animcarry")
        removeElementData(player2 , "animcarry")
    end
end
addCommandHandler("liberar" , free)

-- Remover carry si el jugador cierra sesión o muere
function removecarry(theKey, oldValue, newValue)
    if theKey == "loggedin" and newValue == 0 and getElementData(source , "carryed") then
        player2 = getElementData(source , "carryed")
        removeElementData(source , "carryed")
        removeElementData(player2 , "carryed")
        removeElementData(source , "animcarry")
        removeElementData(player2 , "animcarry")
        detachElements(source , player2)
        detachElements(player2 , source)
        setPedAnimation(player2)
        setElementCollisionsEnabled(player2 , true)
        setElementCollisionsEnabled(source , true)
        setPedAnimation(source)
    end
end
addEventHandler("onElementDataChange" , getRootElement() , removecarry)

function removecarry2()
    if getElementData(source , "carryed") then
        player2 = getElementData(source , "carryed")
        removeElementData(source , "carryed")
        removeElementData(player2 , "carryed")
        removeElementData(source , "animcarry")
        removeElementData(player2 , "animcarry")
        detachElements(source , player2)
        detachElements(player2 , source)
        setElementCollisionsEnabled(player2 , true)
        setElementCollisionsEnabled(source , true)
        setPedAnimation(player2)
        setPedAnimation(source)
    end
end
addEventHandler("onPlayerQuit" , getRootElement() , removecarry2)
addEventHandler("onPlayerWasted" , getRootElement() , removecarry2)
