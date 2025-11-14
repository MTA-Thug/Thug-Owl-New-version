local allowMultipleAccounts = false
local mysql = exports.mysql

function clientReady()
	local thePlayer = source
	local resources = getResources()
	local missingResources = false
	for key, value in ipairs(resources) do
		local resourceName = getResourceName(value)
		if resourceName == "global" or resourceName == "mysql" or resourceNmae == "pool" then
			if getResourceState(value) == "loaded" or getResourceState(value) == "stopping" or getResourceState(value) == "failed to load" then
				missingResources = true
				outputChatBox("Al servidor le falta un recurso dependiente '"..getResourceName(value).."'.", thePlayer, 255, 0, 0)
				outputChatBox("Porfavor intente nuevamente", thePlayer, 255, 0, 0)
				outputChatBox("       - Hispanos RP Administration Team", thePlayer, 255, 0, 0)
				break
			end
		end
	end
	if missingResources then return end
	local willPlayerBeBanned = false
	local bannedIPs = exports.global:fetchIPs()
	local playerIP = getPlayerIP(thePlayer)
	for key, value in ipairs(bannedIPs) do
		if playerIP == value then
			outputChatBox("Su IP esta en la blacklist del Servidor.", thePlayer, 255, 0, 0)
			setTimer(outputChatBox, 1000, 1, "Fuiste kickeado del servidor, entra en 10s.", thePlayer, 255, 0, 0)
			setTimer(kickPlayer, 10000, 1, thePlayer, "Estas en la blacklist del Servidor.")
			willPlayerBeBanned = true
			break
		end
	end
	if not willPlayerBeBanned then
		local bannedSerials = exports.global:fetchSerials()
		local playerSerial = getPlayerSerial(thePlayer)
		for key, value in ipairs(bannedSerials) do
			if playerSerial == value then
				outputChatBox("Su Serial esta en la balcklist del Servidor.", thePlayer, 255, 0, 0)
				setTimer(outputChatBox, 1000, 1, "Fue kickeado del Servidor, ingrese a los 10s", thePlayer, 255, 0, 0)
				setTimer(kickPlayer, 10000, 1, thePlayer, "Estas en la blacklista del Servidor")
				willPlayerBeBanned = true
				break
			end
		end
	end
	
	if not willPlayerBeBanned then
		triggerClientEvent(thePlayer, "beginLogin", thePlayer)
	else
		triggerClientEvent(thePlayer, "beginLogin", thePlayer, "Banned.")
	end
end
addEvent("onJoin", true)
addEventHandler("onJoin", root, clientReady)

addEventHandler("accounts:login:request", root,
	function ()
		local seamless = getElementData(client, "account:seamless:validated")
		if seamless == true then
			-- outputChatBox("-- Migrated your session after a system restart", client, 0, 200, 0)
			setElementData(client, "account:seamless:validated", false, false, true)
			triggerClientEvent(client, "accounts:options", client)
			triggerClientEvent(client, "item:updateclient", client)
			return
		end
		
		triggerClientEvent(client, "accounts:login:request", client)
	end
);

function quitPlayer(quitReason, reason)
	local accountID = tonumber(getElementData(source, "account:id"))
	if accountID then
		local affected = { "ac"..tostring(accountID) }
		local dbID = getElementData(source,"dbid")
		if dbID then
			table.insert(affected, "ch"..tostring(dbID))
		end
		exports.logs:dbLog("ac"..tostring(accountID), 27, affected, "Disconnected (".. (quitReason or "Unknown reason") ..") (Name: "..getPlayerName(source)..")" )
	end
end
addEventHandler("onPlayerQuit",root, quitPlayer)

addEvent( 'account:character:select', true )
local mysql = exports.mysql
local accountCharacters = {}
function validateCredentials(username,password,checksave)
	if not (username == "") then
		if not (password == "") then
			if checksave == true then
				triggerClientEvent(client,"saveLoginToXML",client,username,password)
			else
				triggerClientEvent(client,"resetSaveXML",client)
			end
			return true
		else
			triggerClientEvent(client,"set_authen_text",client,"Login","Please enter your password!")
		end
	else
		triggerClientEvent(client,"set_authen_text",client,"Login","Please enter your username!")
	end
	
	triggerClientEvent(client, "reactivateLoginPanelEvent", client)
	return false
end
addEvent("onRequestLogin",true)
addEventHandler("onRequestLogin",root,validateCredentials)

function getAccountDetails(id)
	data = false
	local qb = dbQuery(exports.mysql:getConn("mta_owl"), "SELECT * FROM account_details WHERE account_id=?", id)
	local result_mta = dbPoll(qb, -1)
	if not result_mta then
		outputDebugString("Magic Data connection failed!")
	elseif #result_mta == 0 then
		if dbExec(exports.mysql:getConn("mta_owl", "INSERT INTO account_details SET `account_id`=?", id)) then
			local qb = dbQuery(exports.mysql:getConn("mta_owl"), "SELECT * FROM account_details WHERE account_id=?", id)
			local result_mta = dbPoll(qb, -1)
			if result_mta and #result_mta == 1 then
				data = result_mta[1]
			end
		else
			outputDebugString("Magic Data creation failed!")
		end
	else
		data = result_mta[1]
	end
	return data
end

function playerLogin(username,password,checksave)
	local encryptionRuleData, encryptionRuleQuery, accountCheckQuery, preparedQuery, accountData,newAccountHash,safeusername,safepassword = nil

	if not validateCredentials(username,password,checksave) then
		return false
	end

	--Get Encyption Rule for user.
	preparedQuery = "SELECT * FROM `accounts` WHERE `username`=?"
	dbQuery(function(qh, username, password, checksave, client)
			local result = dbPoll(qh, 0)
			if result and client then
				if #result > 0 then
					local accountData = result[1]
					-- Check if the account is banned
					if exports.bans:checkAccountBan(accountData["id"]) then
						triggerClientEvent(client,"set_authen_text",client,"Login","Cuenta baneado apela en www."..exports["global"]:getServerWebLink().."", true)
						exports.logs:dbLog("ac"..tostring(accountData["id"]), 27, "ac"..tostring(accountData["id"]), "Rejected connection from " .. getPlayerIP(client) .. " - ".. getPlayerSerial(client) .. " la cuenta fue baneada")
						return false
					end

					--Now check if passwords are matched or the account is activated, this is to prevent user with fake emails.
					triggerClientEvent(client,"set_authen_text",client,"Login","Password Accepted! Authenticating..")
					
					local verified = passwordVerify(password, accountData["password"]) -- Take out Django's junk to verify
					if not verified then
						triggerClientEvent(client,"set_authen_text",client,"Login","La contraseña es incorrecta para el usuario '".. username .."'!")
						
						triggerClientEvent(client, "reactivateLoginPanelEvent", client)
						
						return false
					end
	
					if tonumber(accountData["activated"]) == 0 then
						--[[triggerClientEvent(client,"set_authen_text",client,"Login","Account '".. username .."' is not activated.")
						return false]]
					end

					--Validation is done, fetching some more details
					triggerClientEvent(client,"set_authen_text",client,"Login","Cuenta autenticada!")

					-- Check the account is already logged in
					local found = false
					for _, thePlayer in ipairs(exports.pool:getPoolElementsByType("player")) do
						local playerAccountID = tonumber(getElementData(thePlayer, "account:id"))
						if (playerAccountID) then
							if (playerAccountID == tonumber(accountData["id"])) and (thePlayer ~= client) then
								kickPlayer(thePlayer, thePlayer, "Otro inicio de sesión registrado para este usuario.")
								triggerClientEvent(client,"set_authen_text",client,"Login","Este usuario ya está en línea. Expulsando al jugador..")
								break
							end
						end
					end

					local qb = dbQuery(exports.mysql:getConn("mta_owl"), "SELECT * FROM account_details WHERE account_id=?", accountData.id)
					local result_mta = dbPoll(qb, -1)
					if not result_mta then
						triggerClientEvent(client,"set_authen_text",client,"Login","Magic Data connection failed!", true)
						
						triggerClientEvent(client, "reactivateLoginPanelEvent", client)
						return
					elseif #result_mta == 0 then
						if dbExec(exports.mysql:getConn("mta_owl"), "INSERT INTO account_details SET `account_id`=?", accountData.id) then
							local qb = dbQuery(exports.mysql:getConn("mta_owl"), "SELECT * FROM account_details WHERE account_id=?", accountData.id)
							local result_mta = dbPoll(qb, -1)

						else

						end
					else
						accountData_mta = result_mta[1]
					end

					local accountData_mta = getAccountDetails( accountData.id )
					if not accountData_mta then
						triggerClientEvent(client,"set_authen_text",client,"Login","Magic Data connection failed!", true)
						
						triggerClientEvent(client, "reactivateLoginPanelEvent", client)
						return
					end

					-----------------------------------------------------------------------START THE MAGIC-----------------------------------------------------------------------------------
					triggerClientEvent(client, "items:inventory:hideinv", client)
				
					-- Start the magic
					setElementDataEx(client, "account:loggedin", true, true)
					setElementDataEx(client, "account:id", tonumber(accountData["id"]), true)
					setElementDataEx(client, "account:username", accountData["username"], true)
					setElementDataEx(client, "account:email", accountData["email"], true)
					setElementDataEx(client, "electionsvoted", accountData_mta["electionsvoted"], true)
					setElementDataEx(client, "credits", tonumber(accountData["credits"]), true)
				
					--STAFF PERMISSIONS
					setElementDataEx(client, "staff_levels", {
						["admin"] = tonumber(accountData['admin']),
						["vmt"] = tonumber(accountData['vct']),
						["fmt"] = tonumber(accountData['fmt']),
						["map"] = tonumber(accountData['mapper']),
						["scripter"] = tonumber(accountData['scripter']),
						["supporter"] = tonumber(accountData['supporter']),
					}, true)
				
					-- Punishment points
					setElementDataEx(client, "punishment:points", tonumber(accountData['punishpoints']), true)
					setElementDataEx(client, "punishment:date", accountData['punishdate'], true)
				
					--exports['report']:reportLazyFix(client)
				
					setElementDataEx(client, "adminreports", tonumber(accountData_mta["adminreports"]), true)
					setElementDataEx(client, "adminreports_saved", tonumber(accountData_mta["adminreports_saved"]))
				
					if accountData['referrer'] and tonumber(accountData['referrer']) then
						setElementDataEx(client, "referrer", tonumber(accountData['referrer']), false, true)
					end
				
					if exports.integration:isPlayerLeadAdmin(client) then
						setElementDataEx(client, "hiddenadmin", accountData_mta["hiddenadmin"], true)
					else
						setElementDataEx(client, "hiddenadmin", 0, true)
					end
			
					--ADMINS
					local staffDuty = tonumber(accountData_mta["duty_admin"]) or 0
					if exports.integration:isPlayerTrialAdmin(client) then
						setElementDataEx(client, "duty_admin", staffDuty , true)
						setElementDataEx(client, "wrn:style", tonumber(accountData_mta["warn_style"]), true)
					end
				
					if tonumber(accountData_mta["adminjail"]) == 1 then
						setElementDataEx(client, "adminjailed", true, true)
					else
						setElementDataEx(client, "adminjailed", false, true)
					end
					setElementDataEx(client, "jailtime", tonumber(accountData_mta["adminjail_time"]), true)
					setElementDataEx(client, "jailadmin", accountData_mta["adminjail_by"], true)
					setElementDataEx(client, "jailreason", accountData_mta["adminjail_reason"], true)
				
					if accountData_mta["monitored"] ~= "" then
						setElementDataEx(client, "admin:monitor", accountData_mta["monitored"], true)
					end
				
					exports.logs:dbLog("ac"..tostring(accountData["id"]), 27, "ac"..tostring(accountData["id"]), "Connected from "..getPlayerIP(client) .. " - "..getPlayerSerial(client) )
					mysql:query_free("UPDATE `account_details` SET `mtaserial`='" .. mysql:escape_string(getPlayerSerial(client)) .. "' WHERE `account_id`='".. mysql:escape_string(tostring(accountData["id"])) .."'")
					dbExec(exports.mysql:getConn("mta_owl"), "UPDATE `accounts` SET `ip`=? WHERE id=?", getPlayerIP(client), accountData.id)
					
					--[[
					local dataTable = { }
					table.insert(dataTable, { "account:characters", characterList( client ) } )
					accountCharacters[tonumber(accountData["id"])] = dataTable
					]]
					
					local sum = mysql:query_fetch_assoc("SELECT SUM(hoursPlayed) AS hours FROM `characters` WHERE account = " .. mysql:escape_string(accountData["id"]))
					if sum then
						setElementData(client, "account:hours", sum.hours)
					else
						setElementData(client, "account:hours", 0)
					end
				
					setElementDataEx(client, "jailreason", accountData_mta["adminjail_reason"], true)
					setElementDataEx(client, "account:lastlogin", accountData_mta["lastlogin"], true)
					setElementDataEx(client, "account:creationdate", accountData["registerdate"], true)
					setElementDataEx(client, "account:email", accountData["email"], true)
				
					triggerEvent("updateCharacters", client)
				
					exports.donators:loadAllPerks(client)
					local togNewsPerk, togNewsStatus = exports.donators:hasPlayerPerk(client, 3)
					if (togNewsPerk) then
						setElementDataEx(client, "tognews", tonumber(togNewsStatus), false, true)
					end
				
					--SETTINGS / MAXIME
					loadAccountSettings(client, accountData["id"])
				
					exports.anticheat:setEld(client, "appstate", tonumber(accountData_mta["appstate"])) --Server only

					goFromLoginToSelectionScreen(client)
				else
					triggerClientEvent(client,"set_authen_text",client,"Login","La cuenta '".. username .."' no existe", true)
				end
			else
				triggerClientEvent(client,"set_authen_text",client,"Login","Failed to connect to game server. Database error!")
				dbFree(qh)
			end
		end, {username, password, checksave, client}, exports.mysql:getConn("mta_owl"), preparedQuery, username)
end
addEventHandler("accounts:login:attempt",root,playerLogin)

function playerFinishTutorial()
	-- DONE TUTORIAL, RUN LOGIN
	triggerClientEvent(client, "accounts:login:attempt:client", client, 0)
    triggerEvent("social:account", client, getElementData(client, "account:id"))
end
addEvent("accounts:tutorialFinished", true)
addEventHandler("accounts:tutorialFinished", resourceRoot, playerFinishTutorial)

function goFromLoginToSelectionScreen(player)
	if source then
		player = source
	end

	-- Check if player passed application
	if (getElementData(player, "appstate") or 0) < 3 then
		if exports.integration:isPlayerTrialAdmin(player) then
			dbExec( exports.mysql:getConn('mta_owl'), "UPDATE account_details SET appstate=3, appreason=NULL WHERE account_id=? ", getElementData(player,"account:id") )
		else
			triggerClientEvent(player, "destroyLoginPanelEvent", player)
			
			setTimer(function(player)
				triggerClientEvent(player,"account:showRules",player, (getElementData(player, "appstate") or 0))
			end, 2001, 1, player)
			return false
		end
	end

	if tonumber(getElementData(player, "punishment:points")) > 0 then triggerEvent("points:checkexpiration", player, player) end

	-- TUTORIAL
	local qh = dbQuery(exports.mysql:getConn("mta_owl"), "SELECT COUNT(*) as chars FROM characters WHERE account = ?", getElementData(player,"account:id"))
	local result = dbPoll(qh, 10000)

	if (result and result[1]['chars'] < 1) then
		setTimer(function(player)
			triggerClientEvent(player, "tutorial:run", player)
		end, 2001, 1, player)
		triggerClientEvent(player, "destroyLoginPanelEvent", player)
		triggerClientEvent(player, "killLoginIntroEvent", player)

		return false
	end
	
	triggerClientEvent(player, "accounts:login:attempt:client", player, 0)
	triggerEvent("social:account", player, getElementData(player,"account:id"))
end
addEvent("goFromLoginToSelectionScreen",true)
addEventHandler("goFromLoginToSelectionScreen",root,goFromLoginToSelectionScreen)

function playerFinishApps()
	if source then
		client = source
	end
	local index = getElementData(client, "account:id")
	triggerClientEvent(client, "accounts:login:attempt:client", client, 0)--, accountCharacters[index] )
	triggerEvent( "social:account", client, index )
	triggerClientEvent (client,"destroyLoginPanelEvent",client)
	triggerClientEvent (client,"apps:destroyGUIPart3",client)
	--accountCharacters[index] = nil
end
addEvent("accounts:playerFinishApps",true)
addEventHandler("accounts:playerFinishApps",root,playerFinishApps)

--local lastClient = nil
function playerRegister(username,password,confirmPassword,email, referrer)
	local referrerID = false
	iprint(referrer)
	if referrer and referrer ~= "" then
		local preparedQueryReferrer = "SELECT * FROM `accounts` WHERE `username`='".. toSQL(referrer) .."' LIMIT 1"
		local Qu = mysql:query(preparedQueryReferrer)
		local accountExists = mysql:fetch_assoc(Qu)
		if (mysql:num_rows(Qu) > 0) then
			referrerID = tonumber(accountExists["id"])
		end
		
		mysql:free_result(Qu)
	else
		referrerID = 0
	end
	
	if not referrerID then
		triggerClientEvent(client,"set_authen_text",client,"Register","Referral username does not exist.")
		return
	end
	
	--CHECK FOR EXISTANCE OF USERNAME AND EMAIL ADDRESS / MAXIME
	local preparedQuery1 = "SELECT `id` FROM `accounts` WHERE `username`=? OR `email`=? "
	dbQuery(function(qh, username, password, confirmPassword, email, referrerID, client)
		local result = dbPoll(qh, 0)
		if result then
			if #result == 0 then
				--CHECK FOR EXISTANCE OF MTA SERIAL TO ENCOUNTER MULTIPLE ACCOUNTS PER USER / MAXIME.
				local mtaSerial = getPlayerSerial(client)
				local preparedQuery2 = "SELECT `mtaserial` FROM `account_details` WHERE `mtaserial`='".. toSQL(mtaSerial) .."' LIMIT 1"
				local Q2 = mysql:query(preparedQuery2)
				if not Q2 then
					triggerClientEvent(client,"set_authen_text",client,"Register","Error code 0003 occurred.")
					return false
				end

				if not allowMultipleAccounts then
					local usernameExisted = mysql:fetch_assoc(Q2)
					if (mysql:num_rows(Q2) > 0) and usernameExisted["id"] ~= "1" then
						triggerClientEvent(client,"set_authen_text",client,"Register","Multiple Accounts are not allowed.")
						mysql:free_result(Q2)
						return false
					end
				end
				
				mysql:free_result(Q2)

				--START CREATING ACCOUNT.
				local encryptedPW = passwordHash(password, "bcrypt", {})
				local ipAddress = getPlayerIP(client)
				
				print(encryptedPW)
				
				local preparedQuery3 = "INSERT INTO `accounts` SET `username`=?, `password`=?, `email`=?, `registerdate`=NOW(), `ip`=?, `referrer`=?, `activated`='0' "
				local userid = dbExec(exports.mysql:getConn("mta_owl"), preparedQuery3, username, encryptedPW, email, ipAddress, referrerID)
				if userid then -- registered successfully
					triggerClientEvent(client,"destroyRegisterPanelEvent",client, username, password)
					
					triggerClientEvent(client,"set_authen_text",client,"Register","Account '"..username.."' creada correctamente.")
				else
					triggerClientEvent(client,"set_authen_text",client,"Register","Could not create new account.")
					return false
				end
			else
				triggerClientEvent(client,"set_authen_text",client,"Register","Username or email existed.")
			end
		else
			triggerClientEvent(client,"set_authen_text",client,"Register","Error code 0002 occurred.")
			dbFree(qh)
		end
	end, {username, password, confirmPassword, email, referrerID, client}, exports.mysql:getConn("mta_owl"), preparedQuery1, username, email)
end
addEvent("accounts:register:attempt",true)
addEventHandler("accounts:register:attempt",root,playerRegister)

function toSQL(stuff)
	return mysql:escape_string(stuff)
end

local mysql = exports.mysql

function clientReady()
	local thePlayer = source
	local resources = getResources()
	local missingResources = false
	for key, value in ipairs(resources) do
		local resourceName = getResourceName(value)
		if resourceName == "global" or resourceName == "mysql" or resourceNmae == "pool" then
			if getResourceState(value) == "loaded" or getResourceState(value) == "stopping" or getResourceState(value) == "failed to load" then
				missingResources = true
				outputChatBox("The server is missing dependent resource '"..getResourceName(value).."'.", thePlayer, 255, 0, 0)
				outputChatBox("Intente de nuevo.", thePlayer, 255, 0, 0)
				outputChatBox("       - Hispanos RP Administration Team", thePlayer, 255, 0, 0)
				break
			end
		end
	end
	if missingResources then return end
	local willPlayerBeBanned = false
	local bannedIPs = exports.global:fetchIPs()
	local playerIP = getPlayerIP(thePlayer)
	for key, value in ipairs(bannedIPs) do
		if playerIP == value then
			outputChatBox("Su IP esta en la blacklist del Servidor..", thePlayer, 255, 0, 0)
			setTimer(outputChatBox, 1000, 1, "Fue kickeado del servidor ingrese en 10s", thePlayer, 255, 0, 0)
			setTimer(kickPlayer, 10000, 1, thePlayer, "Esta en la Blacklist del Servidor.")
			willPlayerBeBanned = true
			break
		end
	end
	if not willPlayerBeBanned then
		local bannedSerials = exports.global:fetchSerials()
		local playerSerial = getPlayerSerial(thePlayer)
		for key, value in ipairs(bannedSerials) do
			if playerSerial == value then
				outputChatBox("Su Serial esta en la blacklist del Servidor.", thePlayer, 255, 0, 0)
				setTimer(outputChatBox, 1000, 1, "Fue kickeado del Servidor, ingrse en 10s", thePlayer, 255, 0, 0)
				setTimer(kickPlayer, 10000, 1, thePlayer, "Esta en la Blacklist del Servidor.")
				willPlayerBeBanned = true
				break
			end
		end
	end
	
	if not willPlayerBeBanned then
		triggerClientEvent(thePlayer, "beginLogin", thePlayer)
	else
		triggerClientEvent(thePlayer, "beginLogin", thePlayer, "Banned.")
	end
end
addEvent("onJoin", true)
addEventHandler("onJoin", root, clientReady)

addEventHandler("accounts:login:request", root,
	function ()
		local seamless = getElementData(client, "account:seamless:validated")
		if seamless == true then
			-- outputChatBox("-- Migrated your session after a system restart", client, 0, 200, 0)
			setElementData(client, "account:seamless:validated", false, false, true)
			triggerClientEvent(client, "accounts:options", client)
			triggerClientEvent(client, "item:updateclient", client)
			return
		end
		
		triggerClientEvent(client, "accounts:login:request", client)
	end
);

function quitPlayer(quitReason, reason)
	local accountID = tonumber(getElementData(source, "account:id"))
	if accountID then
		local affected = { "ac"..tostring(accountID) }
		local dbID = getElementData(source,"dbid")
		if dbID then
			table.insert(affected, "ch"..tostring(dbID))
		end
		exports.logs:dbLog("ac"..tostring(accountID), 27, affected, "Disconnected (".. (quitReason or "Unknown reason") ..") (Name: "..getPlayerName(source)..")" )
	end
end
addEventHandler("onPlayerQuit",root, quitPlayer)