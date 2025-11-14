--[[
    https://discord.com/developers/applications <- LINK DISCORD DEVELOPERS PAGE
    CREATE APPLICATION (WITH YOUR SERVER NAME)
    INSERT YOUR SERVER LOGO
    COPY THIS APPLICATION ID
	
	real creds for this go to RomanDev, top man cheers
]]

addEventHandler("onPlayerResourceStart", root, function(theResource)
		if (theResource == resource) then
			local application = {
				id = "1261365038820884573", -- Application ID
				state = "Conectados:",
				max_slots = tonumber(getServerConfigSetting("maxplayers")),
				logo = "https://imgur.com/OLMlWAL.png",
				logo_name = "H:RP",
				details = "Servidor MTA SA...",

				buttons = {
					[1] = {
						use = true,
						name = "Discord",
						link = "https://discord.gg/cxuzGbnhTX"
					},

					[2] = {
						use = true,
						name = "Unirse",
						link = "mtasa://102.129.137.235:22003"
					}
				}
			}
           
			triggerClientEvent(source, "addPlayerRichPresence", source, application);
        end
    end
)