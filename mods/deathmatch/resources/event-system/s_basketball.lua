local balls = {} -- Table
local baskets = {} -- Table
local boundries = {} -- Table

function newBall(x, y, z)
	local basketball = createObject(3065, x, y, z)
	local ballid = #balls + 1
	setElementData(basketball, "id", ballid, false)
    setElementData(basketball, "spawnposX", x, false)
    setElementData(basketball, "spawnposY", y, false)
    setElementData(basketball, "spawnposZ", z, false)
	balls[ ballid ] = basketball
	triggerClientEvent("basketball:announceball", basketball, ballid)
end

function requestBalls()
	for ballID, ballObject in pairs(balls) do
		triggerClientEvent(client, "basketball:announceball", ballObject, ballID)
	end
end
addEvent("basketball:announceball", true)
addEventHandler("basketball:announceball", root, requestBalls)

function updateBallStatus(isBallInHand, fakeClient, fakeSource, doDropball)
	if fakeClient then -- not only females fake things!
		client = fakeClient
	end
	if fakeSource then
		source = fakeSource
	end
	if not doDropball then
		doDropball = true
	end

	setElementData(source, "heldby", isBallInHand and client or false, true)
	triggerClientEvent("basketball:cstatus", client, source, isBallInHand, doDropball)
end
addEvent("basketball:status", true)
addEventHandler("basketball:status", root, updateBallStatus)

function isPlayerHoldingBall(thePlayer, theBall)
	for ballID,ballObject in pairs(balls) do
		local beingHeldBy = getElementData(ballObject, "heldby")
		if (beingHeldBy) and (isElement(beingHeldBy)) then
			if (beingHeldBy == thePlayer) then
				if not theBall then
					return true, ballObject
				else
					if theBall == ballObject then
						return true, ballObject
					end
				end
			end
		end
	end
	return false
end

function getClosestBasket(thePlayer)
	local pX, pY, pZ = getElementPosition(thePlayer)
	local current = 12
	local foundElement = false
	
	for basketID,basketShape in pairs(baskets) do
		local basketX, basketY, basketZ = getElementPosition(basketShape)
		local distance2D = getDistanceBetweenPoints2D(pX,pY,basketX,basketY)
		if distance2D < current then
			foundElement = basketShape
			current = distance2D
		end
	end
	return foundElement, current
end
function checkDunkThing(thePlayer)
    if isElement(thePlayer) and getElementType(thePlayer) == "player" and isPedOnGround(thePlayer) then
        local theBasket = source
        local isHoldingBall, ballElement = isPlayerHoldingBall(thePlayer)
        if isHoldingBall then
            local px, py, pz = getElementPosition(thePlayer)
            local basketX, basketY, basketZ = getElementPosition(theBasket)
            updateBallStatus(false, thePlayer, ballElement, false)
            setElementPosition(thePlayer, basketX, basketY, pz)
            setElementPosition(ballElement, basketX, basketY, pz+2)
            setPedAnimation(thePlayer,"BSKTBALL", "BBALL_Dnk_Gli", 1000, false, false, false)
            setTimer(setPedAnimation,500, 1, thePlayer,"BSKTBALL", "BBALL_Dnk",2000,false,false,false)
            setTimer(setPedAnimation,2000, 1, thePlayer,"BSKTBALL", "BBALL_Dnk_Lnd",5000,false,false,false)
            
            setTimer(function()
                setPedAnimation(thePlayer)
            end, 3000, 1)
            
            exports.global:sendLocalMeAction(thePlayer, "salta y se agarra del aro, clavando el balón a través de la red.")
        
            setTimer(triggerClientEvent,300,1,"bball:soundBoard",root,1,theBasket) -- Reproducir el sonido
            setTimer(triggerClientEvent,300,1,"bball:soundBoard",root,3,theBasket) -- Reproducir el sonido
            setTimer(moveObject,200,1,ballElement,400,basketX, basketY,pz-0.9)
            setTimer(moveObject,600,1,ballElement,200,basketX, basketY,pz-0.4)
            setTimer(moveObject,800,1,ballElement,200,basketX, basketY,pz-0.9)
            setTimer(moveObject,1000,1,ballElement,200,basketX, basketY,pz-0.7)
            setTimer(moveObject,1200,1,ballElement,200,basketX, basketY,pz-0.85)
        end
    end
end

function passBall(thePlayer)
    if getPedOccupiedVehicle(thePlayer) then
        return
    end
    if isPedOnGround(thePlayer) then
        local theBasket = source
        local isHoldingBall, ballElement = isPlayerHoldingBall(thePlayer)
        local reachedBoundries = checkBoundries(thePlayer)
        if isHoldingBall then
            if reachedBoundries then
                outputChatBox("No lances el balón fuera de la cancha.", thePlayer, 255,0,0)
            else
                local px, py, pz = getElementPosition(thePlayer)
                local pr = getPedRotation(thePlayer)
                setTimer(updateBallStatus,100,1,false, thePlayer, ballElement, false)
                local hx, hy = findPosition(px, py, pr, 1)
                setTimer(setElementPosition,101,1,ballElement, px, py, pz+0.3)
                local hx, hy = findPosition(px, py, pr, 2)
                setTimer(moveObject,150,1,ballElement,100,hx,hy,pz+0.5)
                local hx, hy = findPosition(px, py, pr, 3)
                setTimer(moveObject,250,1,ballElement,100,hx,hy,pz+0.2)
                local hx, hy = findPosition(px, py, pr, 4)
                setTimer(moveObject,350,1,ballElement,100,hx,hy,pz-0.4)
                local hx, hy = findPosition(px, py, pr, 5)
                setTimer(moveObject,450,1,ballElement,100,hx,hy,pz-0.85)

                exports.global:sendLocalMeAction(thePlayer, "pasa el balón.")
            end
        end
    end
end
addCommandHandler("passball", passBall)

function dropBall(thePlayer)
    if getPedOccupiedVehicle(thePlayer) then
        return
    end
    if isPedOnGround(thePlayer) then
        local theBasket = source
        local isHoldingBall, ballElement = isPlayerHoldingBall(thePlayer)
        if isHoldingBall then
            local px, py, pz = getElementPosition(thePlayer)
            setTimer(updateBallStatus,100,1,false, thePlayer, ballElement, false)
            setTimer(setElementPosition,101,1,ballElement, px, py, pz)
            setTimer(moveObject,150,1,ballElement,100,px, py, pz-0.85)
            
            exports.global:sendLocalMeAction(thePlayer, "deja caer el balón.")
        end
    end
end
addCommandHandler("dropball", dropBall)

function makeBasket(x, y)
    local basket = createColCircle(x, y ,1)
    local basketid = #baskets + 1
    setElementData(basket, "id", basketid, false)
    baskets[basketid] = basket
    addEventHandler("onColShapeHit", basket, checkDunkThing)
end

function makeBoundry(x, y, hx, hy, int, dim)
    local boundry = createColRectangle(x, y, hx, hy)
    setElementData(boundry, "posx", x)
    setElementData(boundry, "posy", y)
    setElementData(boundry, "sizex", hx)
    setElementData(boundry, "sizey", hy)
    setElementInterior(boundry, int)
    setElementDimension(boundry, dim)
    local boundryid = #boundries + 1
    setElementData(boundry, "id", boundryid, false)
    boundries[boundryid] = boundry
    addEventHandler("onColShapeHit", boundry, enterBoundries)
    addEventHandler("onColShapeLeave", boundry, leaveBoundries)
end

function resourceStart(source)
    makeBasket(2316.8637695313, -1514.7546386719) -- Canchas del Este Jefferson, parte norte
    makeBasket(2317.123046875, -1541.1435546875) -- Canchas del Este Jefferson, parte sur
    
    makeBasket(2290.5463867188, -1514.7840576172) -- Canchas del Oeste Jefferson, parte norte
    makeBasket(2290.6381835938, -1541.1708984375) -- Canchas del Oeste Jefferson, parte sur
    
    makeBasket(2795.009765625, -2019.5705566406) -- Parte este de las canchas de Seville
    makeBasket(2768.6613769531, -2019.6684570313) -- Parte oeste de las canchas de Seville
    
    makeBasket(2533.4284667969, -1667.4903564453) -- Calle Grove
    
    makeBasket(1883.060546875, -2045.603515625) -- Aro de El Corona #1
    makeBasket(1882.9990234375, -2019.279296875) -- Aro de El Corona #2
    
    makeBasket(-1066.59765625, -734.267578125) -- Cancha oeste del Centro de Detención de San Andreas
    makeBasket(-1089.1728515625, -734.5029296875) -- Cancha oeste del Centro de Detención de San Andreas
    
    makeBasket(-1009.2783203125, -735.5224609375) -- Cancha este del Centro de Detención de San Andreas
    makeBasket(-1031.3330078125, -735.64453125) -- Cancha este del Centro de Detención de San Andreas
    
    makeBasket(1916.3736572266, -1809.603515625) -- IGS Oeste
    makeBasket(1941.6259765625, -1809.4384765625) -- IGS Este
    
    makeBasket(2310.3525390625, -1775.951171875) -- Liverpool, inicio
    makeBasket(2316.048828125, -1775.82421875)
    makeBasket(2320.64453125, -1775.6865234375)
    makeBasket(2326.0576171875, -1775.73046875)
    makeBasket(2326.0234375, -1791.802734375)
    makeBasket(2320.40625, -1791.7666015625)
    makeBasket(2315.822265625, -1791.681640625)
    makeBasket(2310.4755859375, -1791.521484375) -- Liverpool, fin
    makeBoundry(2308.06640625, -1792.985351562, 21, 20, 0, 0) -- Canchas de Liverpool
    
    makeBoundry(2305.998046875, -1543.10546875, 21.46, 27, 0, 0) -- Canchas del Este Jefferson
    makeBoundry(2292.2133789063, -1543.2900390625, 21.46, 27, 0, 0) -- Canchas del Oeste Jefferson
    
    makeBoundry(2530.1181640625, -1667.3051757813, 17, 24, 0, 0) -- Calle Grove
    
    makeBoundry(1884.3125, -2047.8076171875, 9.6, 23, 0, 0) -- Aro de El Corona #1
    makeBoundry(1884.4169921875, -2016.8486328125, 9.6, 23, 0, 0) -- Aro de El Corona #2
    
    makeBoundry(-1068.7744140625, -735.55859375, 7.6, 15.4, 0, 0) -- Centro de Detención de San Andreas
    makeBoundry(-1008.265625, -735.283203125, 7.6, 15.4, 0, 0) -- Centro de Detención de San Andreas
    
    makeBoundry(1917.2158203125, -1807.8359375, 10, 17, 0, 0) -- IGS Oeste
    makeBoundry(1942.1328125, -1807.8603515625, 10, 17, 0, 0) -- IGS Este
    
    makeBoundry(2308.06640625, -1778.509765625, 18, 18, 0, 0) -- Liverpool
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), resourceStart)

function newBallPls()
    createNewBall(2322.048828125, -1540.7882080078)
    createNewBall(2294.5559082031, -1540.74609375)
    createNewBall(2798.8522949219, -2019.6573486328)
    createNewBall(2769.7216796875, -2019.6647949219)
    createNewBall(2536.5444335938, -1667.7595214844)
    createNewBall(1882.9506835938, -2018.9632568359)
    createNewBall(1914.7734375, -1806.8974609375)
    createNewBall(2320.4877929688, -1775.6896972656)
    createNewBall(-1067.8188476563, -734.0217285156)
    createNewBall(-1008.6137695313, -734.0209960938)
end
addEventHandler("onResourceStart", getResourceRootElement(getThisResource()), newBallPls)

function shootBall(thePlayer)
    if getPedOccupiedVehicle(thePlayer) then
        return
    end
    if isPedOnGround(thePlayer) then
        local isHoldingBall, ballElement = isPlayerHoldingBall(thePlayer)
        local reachedBoundries = checkBoundries(thePlayer)
        if isHoldingBall then
            if reachedBoundries then
                outputChatBox("No lances el balón fuera de la cancha.", thePlayer, 255,0,0)
            else
                local px, py, pz = getElementPosition(thePlayer)
                local pr = getPedRotation(thePlayer)
                local basket = source
                local basketX, basketY, basketZ = getElementPosition(basket)
                local dist = getDistanceBetweenPoints3D(px, py, pz, basketX, basketY, basketZ)
                local pxs = 0.3
                local pzs = 0.3
                local py1 = 1.5
                local py2 = 0.7
                if dist < 50 then
                    pxs = 0.5
                    pzs = 0.2
                    py1 = 2
                    py2 = 0.6
                end
                setTimer(function()
                    moveObject(ballElement, 1000, basketX, basketY, basketZ+0.2)
                end, 100, 1)
                
                local angle = (pr+90) * math.pi / 180
                local dirX = math.cos(angle) * pxs
                local dirY = math.sin(angle) * pxs
                
                local moveX = basketX + dirX
                local moveY = basketY + dirY
                local moveZ = pz + py1
                local shoot = false
                local t = 1
                if dist < 50 then
                    t = 1
                end
                if dist < 20 then
                    t = 0.5
                end
                local startMove = t*500
                local stopMove = t*1500
                if not isBallInBasket(ballElement, basket) then
                    setTimer(function()
                        setElementPosition(ballElement, moveX, moveY, moveZ)
                    end, startMove, 1)
                    setTimer(function()
                        setElementPosition(ballElement, moveX, moveY, moveZ-0.4)
                    end, stopMove, 1)
                    setTimer(function()
                        setElementPosition(ballElement, moveX, moveY, moveZ-0.9)
                    end, stopMove+500, 1)
                end
                if isBallInBasket(ballElement, basket) then
                    exports.global:sendLocalMeAction(thePlayer, "lanza el balón hacia el aro, anotando un impresionante tiro.")
                    setTimer(triggerClientEvent, 500, 1, "bball:soundBoard", root, 2, basket)
                else
                    exports.global:sendLocalMeAction(thePlayer, "lanza el balón, pero falla el tiro.")
                    setTimer(triggerClientEvent, 500, 1, "bball:soundBoard", root, 4, basket)
                end
                setTimer(updateBallStatus, 100, 1, false, thePlayer, ballElement, false)
            end
        end
    end
end
addCommandHandler("shootball", shootBall)

function leaveBoundries(thePlayer)
    if getElementType(thePlayer) == "player" then 
        local isHoldingBall, ballElement = isPlayerHoldingBall(thePlayer)
        if isHoldingBall then
            local x = getElementData(ballElement, "spawnposX")
            local y = getElementData(ballElement, "spawnposY")
            local z = getElementData(ballElement, "spawnposZ")
            updateBallStatus(false, thePlayer, ballElement, false)
            setTimer(setElementPosition, 200, 1, ballElement, x, y, z)
        end
    end
end

function basketHelp(thePlayer, commandName)
    for _, boundryShape in pairs(boundries) do
        if isElementWithinColShape(thePlayer, boundryShape) then
            outputChatBox("/pickball: Para recoger el balón. Debes estar cerca del balón.", thePlayer)
            outputChatBox("/shootball: Para lanzar el balón al aro más cercano.", thePlayer)
            outputChatBox("/passball: Para pasar el balón en la dirección en la que estás mirando.", thePlayer)
            outputChatBox("Para clavar: simplemente corre hacia el aro mientras sostienes el balón.", thePlayer)
            outputChatBox("No es necesario que interpretes tus acciones, puedes hacer atajos y jugar como un mini-juego.", thePlayer)
        end
    end
end
addCommandHandler("baskethelp", basketHelp)

function enterBoundries(thePlayer, matchingDimension)
    if getElementType(thePlayer) == "player" and matchingDimension and not getPedOccupiedVehicle(thePlayer) and not getElementData(thePlayer, "superman:flying") then 
        outputChatBox("Bienvenido a la cancha de baloncesto. Escribe /baskethelp para ver los comandos.", thePlayer)
    end
end

function findRotation(x1, y1, x2, y2) 
    local t = -math.deg(math.atan2(x2 - x1, y2 - y1))
    if t < 0 then t = t + 360 end
    return t
end

function findPosition(px, py, pr, pDis)
    local px = px - (math.sin(math.rad(pr)) * pDis)
    local py = py + (math.cos(math.rad(pr)) * pDis)
    return px, py
end

function checkBoundries(thePlayer)
    local reachedBoundries = false
    for boundryID, boundryShape in pairs(boundries) do
        if isElementWithinColShape(thePlayer, boundryShape) then
            local hx = getElementData(boundryShape, "sizex")
            local hy = getElementData(boundryShape, "sizey")
            local bX = getElementData(boundryShape, "posx")
            local bY = getElementData(boundryShape, "posy")
            local px, py, pz = getElementPosition(thePlayer)
            local r = getPedRotation(thePlayer)
            if (bX > (px - 5)) and (r > 0 and r < 180) then
                reachedBoundries = true
            elseif ((bX + hx) < (px + 5)) and (r > 180 and r < 360) then
                reachedBoundries = true
            elseif (bY > (py - 5)) and (r > 90 and r < 270) then
                reachedBoundries = true
            elseif ((bY + hy) < (py + 5)) and (r > 270 and r < 90) then
                reachedBoundries = true
            end
            if reachedBoundries then
                return true
            else 
                return false
            end
        end
    end
end
