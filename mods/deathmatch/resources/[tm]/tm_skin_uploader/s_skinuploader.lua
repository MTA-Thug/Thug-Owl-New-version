	local skinCache = {}
addEvent("skinupload:onClientPlayerUploadSkin",true)
addEvent("skinupload:onClientPlayerFetchSkins",true)
addEvent("skinupload:onClientAdminPlayerAction",true)
addEvent("skinupload:onClientPlayerClaimClothing",true)

set("idstart",40000) --// do not set this if you have already started doing the ids

local startid = get("idstart") -- I DON'T KNOW WHERE THIS IS STORED I THOUGHT IT WAS IN META

iprint("Loaded idstart "..startid)

local db = exports.mysql:getConn("mta_owl")

--dbExec(db,"DROP TABLE UploadedSkins")
 
dbExec(db,[[CREATE TABLE IF NOT EXISTS
	UploadedSkins (
	uploadid INTEGER PRIMARY KEY auto_increment,
	accountid INTEGER,
	characterid INTEGER,
	baseid INTEGER,
	customid INTEGER,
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

local uploadCache = {}

local function loadCustomSkin(customid,name,txd,dff)
	local success,err = exports.newmodels:addExternalMod_CustomFilenames("ped",customid,1,name,dff,txd)
	if success then
		return true
	else
		iprint(err)
	end
end

--- ON LOAD

local query = db:query("SELECT * FROM UploadedSkins WHERE status = 2 or status = 3")
local result = query:poll(-1)

if result[1] then
	local count = 0
	local failed = 0
	for i,v in pairs(result) do
		local dir = ("skins/%s/%s"):format(v.accountid,v.customid)
		if fileExists(dir..".dff") and fileExists(dir..".txd") then
			if loadCustomSkin(v.customid,("(%s) %s"):format(v.characterid,v.description),dir..".txd",dir..".dff") then
				count = count + 1
			else
				failed = failed + 1
			end
			if v.status == 2 then
				dbExec(db,"UPDATE UploadedSkins SET status = ? WHERE uploadid = ?",3,v.uploadid)
			end
		else
			iprint("failed to find "..dir..".dff")
			failed = failed + 1
		end
	end
	-- local _temp = {}
	-- setTimer(function()
		-- for i,v in pairs(getElementsByType("player")) do
			-- local skinID = tonumber(getElementData(v,"skinID"))
			-- if skinID and skinID >= 40000 then
				-- removeElementData(v,"skinID")
				-- _temp[v] = skinID
				-- setElementModel(v,0)
			-- end
		-- end
		
		-- setTimer(function()
			-- for player,skinid in pairs(_temp) do
				-- setElementData(player,"skinID",skinid)
			-- end
		-- end,750,1)
	-- end,250,1)
	iprint(("SkinUploader: Loaded %s skins | Failed to load %s skins"):format(count,failed))
end

-- SHOULD DELETE DATA OLDER THAN 7 DAYS
local query = db:query("SELECT * FROM UploadedSkins WHERE (dateaccepted < DATE_ADD(NOW(),INTERVAL -7 DAY)) AND status = 0")
local result = query:poll(-1)
if result[1] then
	for i,v in pairs(result) do
		local dir = ("skins/%s/deleting-%s."):format(v.accountid,v.uploadid)
		if fileExists(dir.."dff") and fileExists(dir.."txd") then
			fileDelete(dir.."dff")
			fileDelete(dir.."txd")
			dbExec(db,"UPDATE UploadedSkins SET status = ? WHERE uploadid = ?",-1,v.uploadid)
			iprint("DELETED PENDING SKIN FILES #"..v.uploadid)
		end
	end
end


--------- ID ACCOUNTID CHARACTERID BASEID CUSTOMID NAME DESC STATUS DATEREQUESTED DATEACCEPTED ACCEPTEDBY


local function getFreeID()
	startid = startid + 1
	set("idstart",startid)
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

local function acceptSkinUpload(player,uploadid,status,image)
	--- LOAD DATA VIA UPLOADOD
	uploadid = tonumber(uploadid)
	db:query(function(query,player,uploadid,status,image)
	--- DO CHECKS IF ALL PASSED THEN
		local result = query:poll(0)[1]
		if result then
			if result.status and tonumber(result.status) == 3 then 
				local imgdir = ("images/%s.png"):format(result.customid)
				if fileExists(imgdir) then
					fileDelete(imgdir) 
				end
				
				local file = fileCreate(imgdir)
				fileWrite(file,image)
				fileClose(file)
				
				exports.hud:sendBottomNotification(player, "SkinUploader", "You have updated the skin image - this will be shown on the next restart.")
				
				return
			end
			
			local customid = getFreeID()
			local txddir,dffdir = ("skins/%s/%s.txd"):format(result.accountid,customid),("skins/%s/%s.dff"):format(result.accountid,customid)
			local dtype = status == 1 and "pending" or "deleting"
			local _txddir,_dffdir = ("skins/%s/%s-%s.txd"):format(result.accountid,dtype,uploadid),("skins/%s/%s-%s.dff"):format(result.accountid,dtype,uploadid)
			if fileExists(_txddir) and fileExists(_dffdir) then
				fileRename(_txddir,txddir)
				fileRename(_dffdir,dffdir)
				local imgdir = ("images/%s.png"):format(customid)
				local file = fileCreate(imgdir)
				fileWrite(file,image)
				fileClose(file)
				local adminaccountid = getElementData(player,"account:id")
				addFilesToMeta(txddir,dffdir,imgdir)
				dbExec(db,"UPDATE UploadedSkins SET customid = ?, status = ?, dateaccepted = NOW(), acceptedby = ?, reason = ? WHERE uploadid = ?",customid,2,adminaccountid,"Good Request - Follows All Rules",uploadid)
				outputChatBox("You have accepted the skinupload request - next refresh it will be added.", player, 0, 255, 0)
				local uplayer = exports.cache:getPlayerByAccountID(result.accountid)
				iprint("HELLO",uplayer)
				if uplayer then
					outputChatBox(("Your skin #%s %s has been accepted, it will be added within the next 24 hours. (4am Server Time)"):format(uploadid,result.description), player, 0, 255, 0)
				end
			else
				outputChatBox(("Missing files (%s, %s)"):format(txddir,dffdir),player)
			end
		end
	end,{player,uploadid,status,image},"SELECT * FROM UploadedSkins WHERE uploadid = ?",uploadid)
end

local function rejectSkinUpload(player,uploadid,status,reason) -- REMOVE STATUS
	local uploadid = tonumber(uploadid)
	db:query(function(query,player,uploadid,status,reason)
	--- DO CHECKS IF ALL PASSED THEN
		local result = query:poll(0)[1]
		if result then
			local rdir = ("skins/%s/%s%s."):format(result.accountid,result.status == 1 and "pending-" or "",result.status == 1 and uploadid or result.customid)
			local dir = ("skins/%s/deleting-%s."):format(result.accountid,uploadid)
			if fileExists(rdir.."txd") and fileExists(rdir.."dff") then
				fileRename(rdir.."txd",dir.."txd")
				fileRename(rdir.."dff",dir.."dff")
				local adminaccountid = getElementData(player,"account:id")
				dbExec(db,"UPDATE UploadedSkins SET status = ?, dateaccepted = NOW(), acceptedby = ?, reason = ? WHERE uploadid = ? AND status != 0",0,adminaccountid,reason,uploadid)

				local uplayer = exports.cache:getPlayerByAccountID(result.accountid)
				if uplayer then
					outputChatBox(("Your skin #%s %s has been rejected."):format(uploadid,result.description), uplayer, 0, 255, 0)
				end
				outputChatBox(("You have rejected skin upload request #%s."):format(uploadid),"success")
				if (result.status == 2 or result.status == 3) then
					local src = ("skins/%s/%s"):format(result.accountid,result.customid)
					local imgsrc = ("images/%s.png"):format(result.customid)
					local meta = xmlLoadFile("meta.xml")
					local nodes = xmlNodeGetChildren(meta)
					for _,node in pairs(nodes) do
						if xmlNodeGetName(node) == "file" then
							local _src = xmlNodeGetAttribute(node,"src")
							if _src == src..".txd" or _src == src..".dff" or _src == imgsrc then
								xmlDestroyNode(node)
							end
						end
					end
					fileDelete(imgsrc)
					xmlSaveFile(meta)
					xmlUnloadFile(meta)
					--exports.newmodels:removeExternalMod(result.customid)
					
					if result.customid and tonumber(result.customid) then
						exports["item-system"]:deleteAll(16, tonumber(result.customid))
					end
					
					--exports.newmodels:removeExternalMod(result.customid)
				end
			else
				outputChatBox(("Missing files (%s, %s)"):format(rdir.."txd",rdir.."dff"),player)
			end
		end
	end,{player,uploadid,status,reason},"SELECT * FROM UploadedSkins WHERE uploadid = ?",uploadid)
end

local _id2status = {
	[0] = "deleting-",
	[1] = "pending-",
}

addEventHandler("skinupload:onClientPlayerFetchSkins",root,function(admin)
	local accountid = tostring(getElementData(client,"account:id"))
	local query = "SELECT uploadid,accountid,customid,name,description,characterid,status,reason FROM UploadedSkins WHERE accountid = ?"
	local admin = admin and exports.integration:isPlayerAdmin(client) or false
	if admin then
		query = "SELECT * FROM UploadedSkins"
	end
	db:query(function(query,client,admin)
		local result = query:poll(0)
		if result[1] then
			for i,v in pairs(result) do
				v.charactername = exports.cache:getCharacterName(v.characterid)
				-- scuffed way to get filesize
				if v.status ~= -1 then
					local dir = ("skins/%s/%s%s"):format(v.accountid,v.customid or _id2status[v.status],v.customid and "" or v.uploadid)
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
			client:triggerEvent("skinupload:onServerFetchSkins",client,result,admin)
		end
	end,{client,admin},query,accountid)
end)


local function playerUploadCustomSkin(player,baseid,txdhash,dffhash,name,description,rawTXD,rawDFF)
	local accountid = getElementData(player,"account:id")
	local characterid = getElementData(player,"dbid")
	local prepped = dbPrepareString(db,"INSERT INTO UploadedSkins (accountid, characterid, baseid, txdhash, dffhash, name, description, status, daterequested) VALUES (?,?,?,?,?,?,?,?,NOW())",accountid,characterid,baseid,txdhash,dffhash,name,description,1)
	db:query(function(query,player,accountid,rawTXD,rawDFF,name,description)
		local result,_,uploadid = query:poll(0)
		if result and uploadid then
			--local uploadid = mysql:insert_id()
			local dffdir = ("skins/%s/pending-%s.dff"):format(accountid,uploadid)
			local txddir = ("skins/%s/pending-%s.txd"):format(accountid,uploadid)
			
			
			local dff = fileCreate(dffdir)
			local txd = fileCreate(txddir)
			fileWrite(dff,rawDFF)
			fileWrite(txd,rawTXD)
			fileClose(dff)
			fileClose(txd)
			
			outputChatBox(("SkinUpload: '%s' - '%s' added as pending (#%s)"):format(name,description,uploadid), player, 0, 255, 0)
			
		end
	end,{player,accountid,rawTXD,rawDFF,name,description},prepped)
end

addEventHandler("skinupload:onClientPlayerUploadSkin",root,function(rawTXD,rawDFF,name,description)
	-- CHECK IF MD5 OF RAWTXD/RAWDFF EXIST IF EXIST THEN FAIL
	
	local txdhash,dffhash = md5(rawTXD),md5(rawDFF)
	-- db:query(function(query,client,txdhash,dffhash,name,description,rawTXD,rawDFF)
		-- local result = query:poll(0)
		-- if result[1] then
			-- exports.notifications:addNotification(client,("SkinUpload: File Already Exists (txd = %s, dff = %s)"):format(result[1].txdhash == txdhash and "Duplicate" or "Ok",result[1].dffhash and "Duplicate" or "Ok"),"error")
			-- return false
		-- end
		
		playerUploadCustomSkin(client,0,txdhash,dffhash,name,description,rawTXD,rawDFF)
		
	-- end,{client,txdhash,dffhash,name,description,rawTXD,rawDFF},"SELECT * FROM UploadedSkins WHERE txdhash = ?",txdhash,dffhash)
end)

addEventHandler("skinupload:onClientPlayerClaimClothing",root,function(customid,description)
	if exports.global:hasMoney(client,100) then
		if exports["item-system"]:giveItem(client,16,customid) then
			exports.global:takeMoney(client,100)
			outputChatBox(("You have claimed '%s'"):format(description), client, 0, 255, 0)
		else
		outputChatBox("You cannot claim this clothing - Inventory Full.", client, 255, 0, 0)
		end
	else
		outputChatBox("You cannot claim this clothing - Missing "..exports["global"]:getCurrencyCharacter().."100", client, 255, 0, 0)
	end
end)

addEventHandler("skinupload:onClientAdminPlayerAction",root,function(action,...)
	if exports.integration:isPlayerAdmin(client) and client == source then
		if action == "preview" then
			local uploadid,status = unpack({...})
			db:query(function(query,client,status)
				local result = query:poll(0)[1]
				if result then
					if result.status == 1 or result.status == 0 or result.status == 2 then -- if pending/deleting
						local accountid,uploadid,dtype = result.accountid,result.uploadid,status == 1 and "pending" or "deleting"
						local txddir,dffdir = ("skins/%s/%s-%s.txd"):format(accountid,dtype,uploadid),("skins/%s/%s-%s.dff"):format(accountid,dtype,uploadid)
						if result.status == 2 and result.customid then
							txddir,dffdir = ("skins/%s/%s.txd"):format(accountid,result.customid),("skins/%s/%s.dff"):format(accountid,result.customid)
						end
						if fileExists(txddir) and fileExists(dffdir) then
							local txdFile,dffFile = fileOpen(txddir),fileOpen(dffdir)
							local txdRaw,dffRaw = fileRead(txdFile,fileGetSize(txdFile)),fileRead(dffFile,fileGetSize(dffFile))
							fileClose(txdFile)
							fileClose(dffFile)
							client:triggerEvent("skinupload:onServerStartPreview",client,txdRaw,dffRaw)
						end
					end
				end
			end,{client,status},"SELECT uploadid,accountid,status,customid FROM UploadedSkins WHERE uploadid = ?",uploadid)
		elseif action == "accept" then
			local uploadid,status,image = unpack({...})
			acceptSkinUpload(client,uploadid,status,image)
		elseif action == "reject" then
			local uploadid,status,reason = unpack({...})
			rejectSkinUpload(client,uploadid,status,reason)
		end
	end
end)

addEventHandler("onResourceStop",resourceRoot,function()
	for i,v in pairs(getElementsByType("player")) do
		local skinID = tonumber(getElementData(v,"skinID"))
		if skinID and skinID >= 40000 then
			setElementData(v, "skinID", nil)
			setElementModel(v,0)
		end
	end
	
	for i = 40000,startid-1 do
		exports.newmodels:removeExternalMod(i)
	end	
end)

setTimer(function()
	if getRealTime().hour == 4 then
		outputChatBox("Clothing Restart. Please reconnect to fix any issues")
		restartResource(resource)
	end
end,60*30*1000 + 23,0)