local mysql = exports["mysql"]
local basketballs = {}
local basketballHoopCols = {}

function resourceStart()
	local playerOffset = 1.4
	local x, y, z = 358, -2026.2321777344, 7.8359375-playerOffset
	local bballhoop = createObject(3496, x, y, z, 0, 0, 270)
	
	for k, v in pairs(getElementsByType("player")) do
		setElementData(v, "bball:holding", false, true)
	end
	
	if bballhoop then
		setElementData(bballhoop, "bball:hoop", true, true)
		
		basketballHoopCols[bballhoop] = createColSphere(x, y, z, 0.6)
		
		attachElements(basketballHoopCols[bballhoop], bballhoop, 0, 1.3, 3.6)
	end
end
addEventHandler("onResourceStart", resourceRoot, resourceStart)

function playBasketballGameStartFunction(thePlayer, machine)
	if thePlayer and machine then
		local newx, newy, newz = getPositionFromElementOffset(machine, 0, 4.5, 0)
		local _, _, rz = getElementRotation(machine)
		local x, y, z = getElementPosition(thePlayer)
		
		setElementPosition(thePlayer, newx, newy, z)
		setElementRotation(thePlayer, 0, 0, rz-180)
		
		givePlayerBasketBall(thePlayer)
		
		setElementData(thePlayer, "bball:machine", machine, true)
		setElementData(thePlayer, "bball:thrown", 0, true)
		setElementData(thePlayer, "bball:goals", 0, true)
	end
end
addEvent("playBasketballGameStart", true)
addEventHandler("playBasketballGameStart", root, playBasketballGameStartFunction)

function leaveBasketBallGame(thePlayer)
	if thePlayer then
		local machine = getElementData(thePlayer, "bball:machine")

		if machine then			 
			if basketballs[thePlayer] and isElement(basketballs[thePlayer]) then
				destroyElement(basketballs[thePlayer])
				basketballs[thePlayer] = nil
			end
			
			local thrownBalls = getElementData(thePlayer, "bball:thrown")
			local goalBalls = getElementData(thePlayer, "bball:goals")
			
			outputChatBox("You scored "..goalBalls.."/"..thrownBalls.." of your shots!", thePlayer, 0, 255, 0)
			
			 setElementData(thePlayer, "bball:machine", false, true)
			 setElementData(thePlayer, "bball:holding", false, true)
		end	
	end
end

function givePlayerBasketBall(thePlayer)
	if thePlayer then
		if basketballs[thePlayer] and isElement(basketballs[thePlayer]) then
			destroyElement(basketballs[thePlayer])
		end
		
		basketballs[thePlayer] = createObject(2114, 0, 0, 0)
		exports.pAttach:attach(basketballs[thePlayer], thePlayer, "weapon", 0, 0.25, -0.05)
		
		setElementData(thePlayer, "bball:holding", true, true)
	end
end

function shootBasketBall(thePlayer, power)
	if thePlayer then
		if basketballs[thePlayer] then
			local machine = getElementData(thePlayer, "bball:machine")
			local power = tonumber(power)
			
			if machine then
				setElementData(thePlayer, "bball:holding", false, true)
				
				local bx, by, bz = getPositionFromElementOffset(thePlayer, 0, 0.5, 0)
				local hx, hy, hz = getElementPosition(basketballHoopCols[machine])
				local distance = getDistanceBetweenPoints3D(0, 0, bz, 0, 0, hz)
				local x, y, z = getPositionFromElementOffset(thePlayer, 0, 4, 0)

				setPedAnimation(thePlayer, "BSKTBALL", "BBALL_Jump_Shot", 1000, false, false, true, false)
				
				local thrownBalls = getElementData(thePlayer, "bball:thrown") + 1
				setElementData(thePlayer, "bball:thrown", thrownBalls, true)
				
				setTimer(function()
					exports.pAttach:detach(basketballs[thePlayer], thePlayer)
					destroyElement(basketballs[thePlayer])
					basketballs[thePlayer] = createObject(2114, bx, by, bz+1)
					moveBallSequence(thePlayer, hx, hy, z, power, distance, thrownBalls)
				end, 500, 1)
			end
		end
	end
end
addEvent("shootBasketBallServer", true)
addEventHandler("shootBasketBallServer", root, shootBasketBall)

local movementTime = 2000

function moveBallSequence(thePlayer, destX, destY, destZ, power, distance, thrownBalls)
	if thePlayer and basketballs[thePlayer] then
		local movementIncrement = (movementTime - (power * 10)) / 5
		
		local newDestZ = destZ + (power * (distance/100)) + 1
		
		local px, py, pz = getElementPosition(thePlayer)
		local basketX, basketY, basketZ = getElementPosition(basketballHoopCols[getElementData(thePlayer, "bball:machine")])
		
		local hxc=(px+basketX)/2   --x center of player and basket 
		local hyc=(py+basketY)/2   --y center of player and basket 
		local hzc=pz+4             --z center of player and basket 

		local hxs=(px+hxc)/2               --x center of player and hxc
		local hys=(py+hyc)/2               --y center of player and hyc
		local hzs=pz+3                     --z center of player and hzc

		local hxe=(hxc+basketX)/2  --x center of hxc and basket
		local hye=(hyc+basketY)/2  --y center of hyc and basket
		local hze=pz+3                     --z center of hzc and basket

		local hxb=(hxe+basketX)/2 --x center of hxe and basket
		local hyb=(hye+basketY)/2 --y center of hye and basket

		local hxf=(hxc+hxb)/2 
		local hyf=(hyc+hyb)/2

		moveObject(basketballs[thePlayer],movementIncrement,hxs,hys,newDestZ-1, 0, math.random(1, 15) * power, math.random(1, 15) * power)
		setTimer(moveObject,movementIncrement,1,basketballs[thePlayer],movementIncrement * 5,hxc,hyc,newDestZ-0.9, 0, math.random(1, 15) * power, math.random(1, 15) * power)
		setTimer(moveObject,movementIncrement * 2,1,basketballs[thePlayer],movementIncrement * 5,hxe,hye,newDestZ-0.7, 0, math.random(1, 15) * power, math.random(1, 15) * power)
		setTimer(moveObject,movementIncrement * 3,1,basketballs[thePlayer],movementIncrement * 5,hxb,hyb,newDestZ-0.3, 0, math.random(1, 15) * power, math.random(1, 15) * power)
		setTimer(moveObject,movementIncrement * 4,1,basketballs[thePlayer],movementIncrement * 5,destX,destY,newDestZ, 0, math.random(1, 15) * power, math.random(1, 15) * power)
		setTimer(moveObject,movementIncrement * 5,1,basketballs[thePlayer],movementIncrement * 5,destX,destY,newDestZ-1, 0, math.random(1, 15) * power, math.random(1, 15) * power)
		
		--moveObject(basketballs[thePlayer], movementTime - (power * 10), destX, destY, destZ + (power * (distance/100)), 0, math.random(1, 15) * power, math.random(1, 15) * power)
		
		-- timer 1
		--[[setTimer(function()
			moveObject(basketballs[thePlayer], 500, destX, destY, destZ-0.9, 0, 0, 0)
			
			-- timer 2
			setTimer(function()
				outputDebugString("Thrown: "..thrownBalls)
				outputDebugString("Max: "..amountOfBalls)
				outputDebugString("Power: "..power)
				
				if power > 86 then
					local goalsScored = getElementData(thePlayer, "bball:goals") + 1
					setElementData(thePlayer, "bball:goals", goalsScored, true)
				end
				
				if tonumber(thrownBalls) == tonumber(amountOfBalls) then
					-- end players turn, output amount landed
					leaveBasketBallGame(thePlayer)
				else
					givePlayerBasketBall(thePlayer)
				end
			end, 600, 1)
		end, (movementTime - (power * 10)), 1)]]
	end
end	