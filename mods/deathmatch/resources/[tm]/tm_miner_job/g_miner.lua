rockRespawnMinutesInterval = 5 -- how often the rocks attempt to respawn
parkingFeePerHour = 50 -- how much to charge palyers per hour
pickaxeObjectID = 50040 -- object id of the pickaxe
maximumPayload = 1080 -- max payload
minimumPayload = 180 -- the minimum amount you can drop off
maximumPayout = 3600 -- the max amount for 100% payload
maximumBonus = 1080 -- the bonus you get for delivering 100%
minerJobID = 8 -- job id in job system
chanceIn10RockRespawn = 3 -- % from 0-10 of luck that a rock will respawn when cycled
crashRecoveryMinutes = 20 -- how many minutes you have to reconnect after crashing
distanceFromTruckToMine = 10 -- how many units away from your truck you can mine
nonReturnFineAmount = 100 -- get a fine for not returnign the truck

pickaxeItemID = 337 -- item id for the pickaxe

rockObjects = {
	{model=3931, minWeight=5, maxWeight=10},
	{model=3930, minWeight=5, maxWeight=10},
	{model=3929, minWeight=5, maxWeight=15},
	{model=828, minWeight=5, maxWeight=10},
	{model=905, minWeight=5, maxWeight=15},
	{model=1303, minWeight=10, maxWeight=30},
	{model=1304, minWeight=5, maxWeight=25},
	{model=1305, minWeight=15, maxWeight=50},
}

function getRandomRockType()
	return rockObjects[math.random(1, #rockObjects)]
end

function table.copy(tab, recursive)
    assert(type(tab) == "table", "Bad argument @ 'table.copy' [Expected table at argument 1, got "..(type(theTable)).."]")
    local ret = {}
    for key, value in pairs(tab) do
        if (type(value) == "table") and (type(recursive) == "boolean") and (recursive == true) then
            ret[key] = table.copy(value)
        else
            ret[key] = value
        end
    end
    return ret
end

function findRotation(x1, y1, x2, y2) 
    local t = -math.deg( math.atan2( x2 - x1, y2 - y1 ) )
    return t < 0 and t + 360 or t
end

function calculatePayment(payload, maximumPayload, maximumPay)
    -- Ensure payload is within the valid range
    payload = math.min(math.max(payload, 0), maximumPayload)
    
    -- Calculate the percentage of payload relative to maximumPayload
    local percentage = payload / maximumPayload
    
    -- Calculate the payment based on the percentage and maximumPay
    local payment = percentage * maximumPay
    
    return payment
end