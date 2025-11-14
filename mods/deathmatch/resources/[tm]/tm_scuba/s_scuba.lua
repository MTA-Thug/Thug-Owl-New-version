scubaGearSets = {}

function equipScubaGearFunction(theKey, oldValue, newValue)
	if getElementType(source) == "player" then
		if theKey == "scubagear" and newValue == true then			
			scubaGearSets[source] = {
				[1] = createObject(1337, 0, 0, 0), -- tank
				[2] = createObject(1337, 0, 0, 0), -- goggles
				[3] = createObject(1337, 0, 0, 0), -- snorkel
				[4] = createObject(1337, 0, 0, 0), -- left flipper
				[5] = createObject(1337, 0, 0, 0), -- right flipper
			}
			
			if scubaGearSets[source] and #scubaGearSets[source] == 5 then
				exports.pAttach:attach(scubaGearSets[source][1], source, "backpack", 0, -0.2, 0, 0, 90, -90)
				exports.pAttach:attach(scubaGearSets[source][2], source, "head", 0.15, 0.035, 0, 0, 0, 90)
				exports.pAttach:attach(scubaGearSets[source][3], source, "head", 0.15, 0.035, 0, 0, 0, 90)
				exports.pAttach:attach(scubaGearSets[source][4], source, "left-foot", 0, 0, 0, 0, 0, 0)
				exports.pAttach:attach(scubaGearSets[source][5], source, "right-foot", 0, 0, 0, 0, 0, 0)
				
				setElementData(scubaGearSets[source][4], "objectID", 50030, true)
				setElementData(scubaGearSets[source][5], "objectID", 50031, true)
				
				setElementData(scubaGearSets[source][2], "objectID", 50032, true)
				setElementData(scubaGearSets[source][3], "objectID", 50033, true)
				
				setElementData(scubaGearSets[source][1], "objectID", 50034, true)
			end
		elseif theKey == "scubagear" and newValue ~= true then
			if scubaGearSets[source] then
				for k, v in pairs(scubaGearSets[source]) do
					destroyElement(v)
				end
				
				scubaGearSets[source] = nil
			end
		end
	end
end
addEventHandler("onElementDataChange", root, equipScubaGearFunction)

function checkResourceStart()
	setTimer(function()
		for k, v in pairs(getElementsByType("player")) do 
			if getElementData(v, "scubagear") then
				processPlayerScuba(v)
			end
		end
	end, 1000, 1)
end
addEventHandler("onResourceStart", resourceRoot, checkResourceStart)

function processPlayerScuba(thePlayer)
	if thePlayer and isElement(thePlayer) then
		scubaGearSets[thePlayer] = {
			[1] = createObject(1337, 0, 0, 0), -- tank
			[2] = createObject(1337, 0, 0, 0), -- goggles
			[3] = createObject(1337, 0, 0, 0), -- snorkel
			[4] = createObject(1337, 0, 0, 0), -- left flipper
			[5] = createObject(1337, 0, 0, 0), -- right flipper
		}
		
		if scubaGearSets[thePlayer] and #scubaGearSets[thePlayer] == 5 then
			exports.pAttach:attach(scubaGearSets[thePlayer][1], thePlayer, "backpack", 0, -0.2, 0, 0, 90, -90)
			exports.pAttach:attach(scubaGearSets[thePlayer][2], thePlayer, "head", 0.15, 0.035, 0, 0, 0, 90)
			exports.pAttach:attach(scubaGearSets[thePlayer][3], thePlayer, "head", 0.15, 0.035, 0, 0, 0, 90)
			exports.pAttach:attach(scubaGearSets[thePlayer][4], thePlayer, "left-foot", 0, 0, 0, 0, 0, 0)
			exports.pAttach:attach(scubaGearSets[thePlayer][5], thePlayer, "right-foot", 0, 0, 0, 0, 0, 0)
			
			setElementData(scubaGearSets[thePlayer][4], "objectID", 50030, true)
			setElementData(scubaGearSets[thePlayer][5], "objectID", 50031, true)
			
			setElementData(scubaGearSets[thePlayer][2], "objectID", 50032, true)
			setElementData(scubaGearSets[thePlayer][3], "objectID", 50033, true)
			
			setElementData(scubaGearSets[thePlayer][1], "objectID", 50034, true)
		end
	end
end

function onPlayerDisconnectScuba()
	if scubaGearSets[source] then
		for k, v in pairs(scubaGearSets[source]) do
			destroyElement(scubaGearSets[source])
		end
		
		scubaGearSets[source] = nil
	end
end
addEventHandler("onPlayerQuit", root, onPlayerDisconnectScuba)
addEventHandler("account:character:select", root, onPlayerDisconnectScuba)