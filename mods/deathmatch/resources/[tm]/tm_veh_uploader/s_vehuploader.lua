local currentVehicles

function startupGetVehs()
	currentVehicles = getElementsByType("vehicle")
end
addEventHandler("onResourceStart", resourceRoot, startupGetVehs)
	
local vehicleCache = {}
addEvent("vehupload:onClientPlayerUploadVeh",true)
addEvent("vehupload:onClientPlayerFetchVehs",true)
addEvent("vehupload:onClientAdminPlayerAction",true)

local db = exports.mysql:getConn("mta_owl")
local startid = nil
function checkIDStart()
	if get("vehidstart") then
		 startid = get("vehidstart")
	else
		set("vehidstart",90000) --// do not set this if you have already started doing the ids
		startid = 90000
	end
	
	iprint("Loaded vehidstart "..startid)
	
	--- ON LOAD

	local query = db:query("SELECT * FROM UploadedVehs WHERE status = 2 or status = 3")
	local result = query:poll(-1)

	if result[1] then
		local count = 0
		local failed = 0
		for i,v in pairs(result) do
			local dir = ("vehs/%s/%s"):format(v.accountid,v.customid)
			if fileExists(dir..".dff") and fileExists(dir..".txd") then
				if loadCustomVeh(v.customid,("(%s) %s"):format(v.characterid,v.description),dir..".txd",dir..".dff", v.vehid) then
					count = count + 1
				else
					iprint("failed to load "..dir..".dff")
					failed = failed + 1
				end
				
				if v.status == 2 then
					dbExec(db,"UPDATE UploadedVehs SET status = ? WHERE uploadid = ?",3,v.uploadid)
				end
			else
				iprint("failed to find "..dir..".dff")
				failed = failed + 1
			end
		end

		iprint(("VehUploader: Loaded %s vehicles | Failed to load %s vehicles"):format(count,failed))
	end

	-- SHOULD DELETE DATA OLDER THAN 7 DAYS
	local query = db:query("SELECT * FROM UploadedVehs WHERE (dateaccepted < DATE_ADD(NOW(),INTERVAL -7 DAY)) AND status = 0")
	local result = query:poll(-1)
	if result[1] then
		for i,v in pairs(result) do
			local dir = ("vehs/%s/deleting-%s."):format(v.accountid,v.uploadid)
			if fileExists(dir.."dff") and fileExists(dir.."txd") then
				fileDelete(dir.."dff")
				fileDelete(dir.."txd")
				dbExec(db,"UPDATE UploadedVehs SET status = ? WHERE uploadid = ?",-1,v.uploadid)
				iprint("DELETED PENDING SKIN FILES #"..v.uploadid)
			end
		end
	end
end
addEventHandler("onResourceStart", resourceRoot, checkIDStart)

dbExec(db,[[CREATE TABLE IF NOT EXISTS
	UploadedVehs (
	uploadid INTEGER PRIMARY KEY auto_increment,
	accountid INTEGER,
	characterid INTEGER,
	baseid INTEGER,
	customid INTEGER,
	vehid INTEGER,
	txdhash TEXT,
	dffhash TEXT,
	name TEXT,
	description TEXT,
	status INTEGER,
	daterequested TEXT,
	dateaccepted TEXT,
	acceptedby INTEGER,
	reason TEXT
)]])

--dbExec(db,"DROP TABLE UploadedVehs")

local uploadCache = {}

function findVehicle(dbid)
	local theVehicle = exports.pool:getElement("vehicle", tonumber(dbid))
	
	return theVehicle
end

function loadCustomVeh(customid,name,txd,dff,vehdbid)
	local veh = findVehicle(tonumber(vehdbid))
	
	--outputDebugString("got to 1")
		
	if not veh then return end
	
	--outputDebugString("got to 2")
	
	if not exports["newmodels"]:isCustomModID(customid) then
		local success,err = exports.newmodels:addExternalMod_CustomFilenames("vehicle",customid,getElementModel(veh),name,dff,txd)
		if success then
			if setElementData(veh, "vehicleID", 0, true) then
				setTimer(function()
					setElementData(veh, "vehicleID", tonumber(customid), true)
				end, 5000, 1)
			end
			return true
		else
			iprint(err)
		end
	else
		outputDebugString("mod already exists")
	end
end

--------- ID ACCOUNTID CHARACTERID BASEID CUSTOMID NAME DESC STATUS DATEREQUESTED DATEACCEPTED ACCEPTEDBY

local function getFreeID()
	startid = startid + 1
	set("vehidstart",startid)
	return startid-1
end

local function addFilesToMeta(...)
	local meta = xmlLoadFile("meta.xml")
	
	if not meta then
		iprint("Failed to open meta.xml")
		return false
	end
	
	for i,v in pairs({...}) do
		local node = xmlCreateChild(meta,"file")
		xmlNodeSetAttribute(node,"src",v)
	end
	
	xmlSaveFile(meta)
	xmlUnloadFile(meta)
end

local function acceptVehUpload(player,uploadid,status,vehdbid)	
	--- LOAD DATA VIA UPLOADOD
	uploadid = tonumber(uploadid)
	db:query(function(query,player,uploadid,status)
	--- DO CHECKS IF ALL PASSED THEN
		local result = query:poll(0)[1]
		if result then
			local veh = exports.pool:getElement("vehicle", tonumber(result.vehid))
	
			if not veh then return end
			
			local customid = getFreeID()
			local txddir,dffdir = ("vehs/%s/%s.txd"):format(result.accountid,customid),("vehs/%s/%s.dff"):format(result.accountid,customid)
			local dtype = status == 1 and "pending" or "deleting"
			local _txddir,_dffdir = ("vehs/%s/%s-%s.txd"):format(result.accountid,dtype,uploadid),("vehs/%s/%s-%s.dff"):format(result.accountid,dtype,uploadid)
			if fileExists(_txddir) and fileExists(_dffdir) then
				fileRename(_txddir,txddir)
				fileRename(_dffdir,dffdir)

				local adminaccountid = getElementData(player,"account:id")
				addFilesToMeta(txddir,dffdir,imgdir)
				dbExec(db,"UPDATE UploadedVehs SET customid = ?, status = ?, dateaccepted = NOW(), acceptedby = ?, reason = ? WHERE uploadid = ?",customid,2,adminaccountid,"Good Request - Follows All Rules",uploadid)
				outputChatBox("You have accepted the vehicle upload request - next refresh it will be added.", player, 0, 255, 0)
				
				--outputDebugString("Custom ID: "..customid..", Veh DBID: "..vehdbid)
				dbExec(db, "UPDATE vehicles SET custommodel = ? WHERE id = ?", tonumber(customid), vehdbid)
			else
				outputChatBox(("Missing files (%s, %s)"):format(txddir,dffdir),player)
			end
		end
	end,{player,uploadid,status},"SELECT * FROM UploadedVehs WHERE uploadid = ?",uploadid)
end

local function rejectVehUpload(player,uploadid,status,reason) -- REMOVE STATUS
	local uploadid = tonumber(uploadid)
	db:query(function(query,player,uploadid,status,reason)
	--- DO CHECKS IF ALL PASSED THEN
		local result = query:poll(0)[1]
		if result then
			local rdir = ("vehs/%s/%s%s."):format(result.accountid,result.status == 1 and "pending-" or "",result.status == 1 and uploadid or result.customid)
			local dir = ("vehs/%s/deleting-%s."):format(result.accountid,uploadid)
			if fileExists(rdir.."txd") and fileExists(rdir.."dff") then
				fileRename(rdir.."txd",dir.."txd")
				fileRename(rdir.."dff",dir.."dff")
				local adminaccountid = getElementData(player,"account:id")
				dbExec(db,"UPDATE UploadedVehs SET status = ?, dateaccepted = NOW(), acceptedby = ?, reason = ? WHERE uploadid = ? AND status != 0",0,adminaccountid,reason,uploadid)
				
				-- remove veh mod here
				
				outputChatBox(("You have rejected vehicle upload request #%s."):format(uploadid),player,255, 0, 0)
				
				if exports.newmodels:removeExternalMod(result.customid) then
					local veh = exports.pool:getElement("vehicle", tonumber(vehdbid))
					if veh then
						setElementData(veh, "vehicleID", 0, true)
					end
					dbExec(db, "UPDATE vehicles SET custommodel = ? WHERE id = ?", 0, vehdbid)
				end
				
				if (result.status == 2 or result.status == 3) then
					local src = ("vehs/%s/%s"):format(result.accountid,result.customid)
					local meta = xmlLoadFile("meta.xml")
					local nodes = xmlNodeGetChildren(meta)
					for _,node in pairs(nodes) do
						if xmlNodeGetName(node) == "file" then
							local _src = xmlNodeGetAttribute(node,"src")
							if _src == src..".txd" or _src == src..".dff" then
								xmlDestroyNode(node)
							end
						end
					end
					xmlSaveFile(meta)
					xmlUnloadFile(meta)
					--exports.newmodels:removeExternalMod(result.customid)
				end
			else
				outputChatBox(("Missing files (%s, %s)"):format(rdir.."txd",rdir.."dff"),player)
			end
		end
	end,{player,uploadid,status,reason},"SELECT * FROM UploadedVehs WHERE uploadid = ?",uploadid)
end

local _id2status = {
	[0] = "deleting-",
	[1] = "pending-",
}

addEventHandler("vehupload:onClientPlayerFetchVehs",root,function(admin)
	local accountid = tostring(getElementData(client,"account:id"))
	local query = "SELECT uploadid,vehid,accountid,customid,name,description,characterid,status,reason FROM UploadedVehs WHERE accountid = ?"
	local admin = admin and exports.integration:isPlayerAdmin(client) or false
	if admin then
		query = "SELECT * FROM UploadedVehs"
	end
	db:query(function(query,client,admin)
		local result = query:poll(0)
		if result[1] then
			for i,v in pairs(result) do
				v.charactername = exports.cache:getCharacterName(v.characterid)
				-- scuffed way to get filesize
				if v.status ~= -1 then
					local dir = ("vehs/%s/%s%s"):format(v.accountid,v.customid or _id2status[v.status],v.customid and "" or v.uploadid)
						if fileExists(dir..".dff") and fileExists(dir..".txd") then
						local dff = fileOpen(dir..".dff") 
						local txd = fileOpen(dir..".txd")
						local dffSize = fileGetSize(dff)
						local txdSize = fileGetSize(txd)
						fileClose(dff)
						fileClose(txd)
						v.totalsize = math.ceil((dffSize+txdSize)/1000).."kb" -- KB
					end
				end
				if not v.customid then v.customid = "unassigned" end
			end
			client:triggerEvent("vehupload:onServerFetchVehs",client,result,admin)
		end
	end,{client,admin},query,accountid)
end)

local function playerUploadCustomVeh(player,baseid,txdhash,dffhash,name,description,rawTXD,rawDFF,vehdbid)
	local accountid = getElementData(player,"account:id")
	local characterid = getElementData(player,"dbid")
	local prepped = dbPrepareString(db,"INSERT INTO UploadedVehs (accountid, characterid, baseid, vehid, txdhash, dffhash, name, description, status, daterequested) VALUES (?,?,?,?,?,?,?,?,?,NOW())",accountid,characterid,baseid,vehdbid,txdhash,dffhash,name,description,1)
	db:query(function(query,player,accountid,rawTXD,rawDFF,name,description)
		local result,_,uploadid = query:poll(0)
		if result and uploadid then
			--local uploadid = mysql:insert_id()
			local dffdir = ("vehs/%s/pending-%s.dff"):format(accountid,uploadid)
			local txddir = ("vehs/%s/pending-%s.txd"):format(accountid,uploadid)
			
			
			local dff = fileCreate(dffdir)
			local txd = fileCreate(txddir)
			fileWrite(dff,rawDFF)
			fileWrite(txd,rawTXD)
			fileClose(dff)
			fileClose(txd)
			
			outputChatBox(("VehUploader: '%s' - '%s' added as pending (#%s)"):format(name,description,uploadid), player, 0, 255, 0)
			
		end
	end,{player,accountid,rawTXD,rawDFF,name,description},prepped)
end

addEventHandler("vehupload:onClientPlayerUploadVeh",root,function(rawTXD,rawDFF,name,description,vehdbid)
	-- CHECK SKIN TOKENS, CHECK IF MD5 OF RAWTXD/RAWDFF EXIST IF EXIST THEN FAIL
	--local tokens = getElementData(client,"account:vehicletokens") or 0
	--[[local token = exports["item-system"]:hasItem(client, vehTokenID, vehTokenValue)
	if not token then
		return outputChatBox("VehUploader: You are missing 1 vehicle token", client, 0, 255, 0)
	end]]
	local txdhash,dffhash = md5(rawTXD),md5(rawDFF)
	-- db:query(function(query,client,txdhash,dffhash,name,description,rawTXD,rawDFF)
		-- local result = query:poll(0)
		-- if result[1] then
			-- exports.notifications:addNotification(client,("VehUploader: File Already Exists (txd = %s, dff = %s)"):format(result[1].txdhash == txdhash and "Duplicate" or "Ok",result[1].dffhash and "Duplicate" or "Ok"),"error")
			-- return false
		-- end
		
		exports["item-system"]:takeItem(client, vehTokenID, vehTokenValue)
		--[[setElementData(client,"account:vehicletokens",getElementData(client,"account:vehicletokens")-1, true)
		db:exec("UPDATE accounts SET vehicletokens = vehicletokens - 1 WHERE id = ?",accountid)]]
		playerUploadCustomVeh(client,0,txdhash,dffhash,name,description,rawTXD,rawDFF, vehdbid)
		
	-- end,{client,txdhash,dffhash,name,description,rawTXD,rawDFF},"SELECT * FROM UploadedVehs WHERE txdhash = ?",txdhash,dffhash)
end)

addEventHandler("vehupload:onClientAdminPlayerAction",root,function(action,...)
	if exports.integration:isPlayerAdmin(client) and client == source then
		if action == "preview" then
			local uploadid,status = unpack({...})
			db:query(function(query,client,status)
				local result = query:poll(0)[1]
				if result then
					if result.status == 1 or result.status == 0 or result.status == 2 then -- if pending/deleting
						local accountid,uploadid,dtype = result.accountid,result.uploadid,status == 1 and "pending" or "deleting"
						local txddir,dffdir = ("vehs/%s/%s-%s.txd"):format(accountid,dtype,uploadid),("vehs/%s/%s-%s.dff"):format(accountid,dtype,uploadid)
						if result.status == 2 and result.customid then
							txddir,dffdir = ("vehs/%s/%s.txd"):format(accountid,result.customid),("vehs/%s/%s.dff"):format(accountid,result.customid)
						end
						if fileExists(txddir) and fileExists(dffdir) then
							local txdFile,dffFile = fileOpen(txddir),fileOpen(dffdir)
							local txdRaw,dffRaw = fileRead(txdFile,fileGetSize(txdFile)),fileRead(dffFile,fileGetSize(dffFile))
							fileClose(txdFile)
							fileClose(dffFile)
							client:triggerEvent("vehupload:onServerStartPreview",client,txdRaw,dffRaw, result.vehid)
						end
					end
				end
			end,{client,status},"SELECT uploadid,accountid,status,customid,vehid FROM UploadedVehs WHERE uploadid = ?",uploadid)
		elseif action == "accept" then
			local uploadid,status = unpack({...})
			db:query(function(query,client,status)
				local result = query:poll(0)[1]
				if result then
					acceptVehUpload(client,uploadid,status,result.vehid)
				end
			end,{client,status},"SELECT uploadid,accountid,status,customid,vehid FROM UploadedVehs WHERE uploadid = ?",uploadid)
		elseif action == "reject" then
			local uploadid,status,reason = unpack({...})
			rejectVehUpload(client,uploadid,status,reason)
		end
	end
end)

addEventHandler("onResourceStop",resourceRoot,function()
	--[[for i,v in pairs(getElementsByType("vehicle")) do
		local vehicleID = tonumber(getElementData(v,"vehicleID"))
		if vehicleID and vehicleID >= 50000 then
			setElementData(v, "vehicleID", nil, true)
		end
	end
	
	for i = 50000,startid-1 do
		if exports.newmodels:removeExternalMod(i) then
			outputDebugString("removed ".. i)
		end
	end]]	
end)

setTimer(function()
	if getRealTime().hour == 4 then
		outputChatBox("Vehicle Uploader Restarted. Please reconnect to fix any issues.")
		restartResource(resource)
	end
end,60*30*1000 + 23,0)