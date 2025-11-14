local serverColour = getServerColour()

function updateNametagColor(thePlayer)
	if source then thePlayer = source end
	if getElementData(thePlayer, "loggedin") ~= 1 then -- Not logged in
		setPlayerNametagColor(thePlayer, 127, 127, 127)
	elseif (exports.integration:isPlayerHeadScripter(thePlayer)) and getElementData(thePlayer, "duty_admin") == 1 and getElementData(thePlayer, "hiddenadmin") == 0 then -- Scripter Duty
		setPlayerNametagColor(thePlayer, serverColour[1], serverColour[2], serverColour[3])
	elseif (exports.integration:isPlayerLeadAdmin(thePlayer)) and getElementData(thePlayer, "duty_admin") == 1 and getElementData(thePlayer, "hiddenadmin") == 0 then -- UAT Duty
		setPlayerNametagColor(thePlayer, serverColour[1], serverColour[2], serverColour[3])
	elseif (exports.integration:isPlayerTrialAdmin(thePlayer)) and getElementData(thePlayer, "duty_admin") == 1 and getElementData(thePlayer, "hiddenadmin") == 0 then -- Admin on duty
		setPlayerNametagColor(thePlayer, 255, 194, 14)
	elseif exports.donators:hasPlayerPerk(thePlayer, 11) then
		setElementData(thePlayer, "donation:nametag", true, true)
		if getElementData(thePlayer, "nametag_on") then
			setPlayerNametagColor(thePlayer, 167, 133, 63)
		else
			setPlayerNametagColor(thePlayer, 255, 255, 255)
		end
	else
		setPlayerNametagColor(thePlayer, 255, 255, 255)
	end
	
	triggerClientEvent("createElementNametagEvent", thePlayer, thePlayer)
end
addEvent("updateNametagColor", true)
addEventHandler("updateNametagColor", root, updateNametagColor)

for key, value in ipairs( getElementsByType( "player" ) ) do
	updateNametagColor( value )
end

function toggleGoldenNametag()
	if not getElementData(client, "donation:nametag") and not getElementData(client, "donation:lifeTimeNameTag") then
		return
	end

	setElementData(client, "lifeTimeNameTag_on", not getElementData(client, "lifeTimeNameTag_on"), true)
	setElementData(client, "nametag_on", not getElementData(client, "nametag_on"), true)
	updateNametagColor(client)
end
addEvent("global:toggleGoldenNametag", true)
addEventHandler("global:toggleGoldenNametag", root, toggleGoldenNametag)
