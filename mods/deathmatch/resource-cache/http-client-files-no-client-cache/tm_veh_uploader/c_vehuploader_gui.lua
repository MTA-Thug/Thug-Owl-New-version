local vehTokenID = 301
local vehTokenValue = 1

local sx,sy = guiGetScreenSize()
local dir = ":tm_veh_uploader/upload/"
loadstring(exports.dgs:dgsImportFunction())()

addEvent("vehupload:onServerFetchVehs",true)
addEvent("vehupload:onServerStartPreview",true)
addEvent("vehupload:onServerError",true)
addEvent("vehupload:openGUI",true)

local main = {}
local upload = {}
local details = {}

local status2name = {[-1] = "Deleted",[0] = "Rejected","Pending","Accepted","Added"}
local status2colour = {[-1] = {255,0,0},[0] = {225,105,97},{229,155,91},{119,221,119},{119,221,119}}
local function closeDGSWindow(tab)
	if tab.window and isElement(tab.window) then
		if tab == upload then
			showCursor(false)
		end
		
		dgsCloseWindow(tab.window)
		
		for i,v in pairs(tab) do
			tab[i] = nil
		end
	end
end

local function isElementIgnored(ignore,element)
	if type(ignore) ~= "table" then
		if ignore == element then
			return true
		end
		return false
	end
	
	for i,v in pairs(ignore or {}) do
		if v == element then
			return true
		end
	end
	return false
end

local function dgsCheckBoxDoFunction(except,func,...)
	for i,v in pairs(main) do
		if isElement(v) and getElementType(v) == "dgs-dxcheckbox" and not isElementIgnored(except,v) then
			func(v,...)
		end
	end
end

local function massStringFind(text,...)
	for i,v in pairs({...}) do
		if string.find(tostring(v):lower():gsub('%W',''),text:lower():gsub('%W','')) then
			return true
		end
	end
	return false
end

local function populateGridList(gridlist,data,cache)
	dgsGridListClear(gridlist)
	for i,v in pairs(data) do
		local row = dgsGridListAddRow(gridlist)
		if cache then
			cache[v.uploadid] = v
		end
		
		dgsGridListSetItemText(gridlist,row, 1, v.uploadid)
		dgsGridListSetItemText(gridlist,row, 2, v.vehid)
		dgsGridListSetItemText(gridlist,row, 3, v.charactername)
		dgsGridListSetItemText(gridlist,row, 4, v.description)
		dgsGridListSetItemText(gridlist,row, 5, status2name[v.status])
		dgsGridListSetItemColor(gridlist,row, 5,unpack(status2colour[v.status]))
	end
end

local function createDetailsWindow(width,height,title,data)
	if not details.window then 
		details.window = dgsCreateWindow((sx-width)/2,(sy-height)/2,width,height,("Details (%s)"):format(title),false)
		dgsWindowSetCloseButtonEnabled(details.window, false)
		details.gridlist = dgsCreateGridList(10,5,width-20,height-100,false,details.window)
		dgsGridListAddColumn(details.gridlist,"column",0.3)
		dgsGridListAddColumn(details.gridlist,"value",0.7)
		details.closebutton = dgsCreateButton(10,height-60,width-20,25,"Close",false,details.window)
		
		addEventHandler("onDgsMouseClickDown",details.closebutton,function()
			closeDGSWindow(details)
		end,false)
	else
		dgsSetText(details.window,("Details (%s)"):format(title))
		dgsBringToFront(details.window)
		dgsGridListClear(details.gridlist)
	end
	for i,v in pairs(data) do
		if i == "status" then v = status2name[v] end
		dgsGridListAddRow(details.gridlist,_,i,tostring(v))
	end
	return details.window
end

local function generateHeadShot()
	local texture = dxCreateRenderTarget(sy,sy,true)
	local shot = dxCreateScreenSource(sx,sy)
	dxUpdateScreenSource(shot)
	dxSetRenderTarget(texture)
	dxDrawImage(sy/2-sx/2,sy/2-sy/2,sx,sy,shot)
	dxSetRenderTarget()
	local tex128 = dxCreateRenderTarget(128,128,true)
	dxSetRenderTarget(tex128)
	dxDrawImage(0,0,128,128,texture)
	dxSetRenderTarget()
	local pixels = dxGetTexturePixels(tex128)
	local width,height = dxGetPixelsSize(pixels)
	for i = 0,width-1 do
		for j = 0,height-1 do
			local pr,pg,pb = dxGetPixelColor(pixels,i,j)
			if pr <= 30 and pg >= 80 and pb <= 30 then
				dxSetPixelColor(pixels,i,j,249,93,218,0)
			end
		end
	end
	return pixels
end

local function previewModel(txd,dff,txdRaw,dffRaw,name,description,admin,vehdbid)
	if txd then
		local vehicles = getElementsByType("vehicle")
		local veh = false
		for k, v in pairs(vehicles) do
			if getElementData(v, "dbid") and tonumber(getElementData(v, "dbid")) == tonumber(vehdbid) then
				veh = v
				break
			end
		end
		
		if not veh then return end
		
		setElementFrozen(localPlayer, true)
		
		local model,x,y,z,rot,int,dim = 1,2684.2526855469, -2268.1508789062, 17.388889312744,90,0,0
		local model = getElementModel(veh)
		local veh = createVehicle(model,x,y,z,0, 0, rot)
		veh.frozen = true
		veh.dimension = dim
		veh.interior = int
		setCameraMatrix(x, y-5, z+2, veh.position,0,90) -- normal
		if type(txd) == "number" and not dff then -- IF TXD IS CUSTOMID INTEAD OF ACTUALLY BEING TXD.
			admin = true
			setElementData(veh,"vehicleID",txd)
		elseif txd and dff then
			engineImportTXD(txd,model)
			engineReplaceModel(dff,model)
		else
			destroyElement(veh)
			setCameraTarget(localPlayer)
			return
		end
		
		local vehscrollbar = dgsCreateScrollBar(sx/2 - 360/2,sy-40,360,25,true,false)
		local confirmModButton = dgsCreateButton(100,sy/2,330,35,admin and "Pass Check" or "Confirm Mod & Upload",false)
		local cancelModButton = dgsCreateButton(100,sy/2 + 40,330,35,admin and "Fail Check" or "Cancel Model & Upload",false)
		
		local function destroyPreview()
			destroyElement(vehscrollbar)
			destroyElement(confirmModButton)
			destroyElement(cancelModButton)
			engineRestoreModel(getElementModel(veh))
			destroyElement(veh)
			setElementFrozen(localPlayer, false)
			setCameraTarget(localPlayer)
		end
		
		addEventHandler("onDgsElementScroll",vehscrollbar,function(element,scrollTo,scrollFrom)
			local _,_,crot = getElementRotation(getCamera())
			crot = crot + 180
			setElementRotation(veh,0,0,crot + 360 * (scrollTo/100))
		end,false)
		
		addEventHandler("onDgsMouseClickDown",confirmModButton,function()
			if dgsGetText(source) == "Confirm Mod & Upload" then
				triggerServerEvent("vehupload:onClientPlayerUploadVeh",localPlayer,txdRaw,dffRaw,name,description,vehdbid)
				outputChatBox("VehUploader: Veh started uploading", 0, 255, 0)
				showCursor(false)
				destroyPreview()
			elseif dgsGetText(source) == "Pass Check" then
				dgsCheckBoxSetSelected(main.checkpreview,true)
				dgsSetVisible(main.window,true)
				dgsSetEnabled(main.apreviewbutton,true)
				dgsCheckBoxDoFunction(main.checkconfirm,dgsSetVisible,true)
				dgsCheckBoxDoFunction(main.checkconfirm,dgsSetProperty,"colorChecked",{tocolor(0,255,0),tocolor(0,255,0),tocolor(0,255,0)})
				dgsSetVisible(main.reasonmemo,true)
				dgsSetVisible(main.acceptbutton,true)
				dgsSetVisible(main.rejectbutton,false)
				destroyPreview()
			end
		end,false)
		
		addEventHandler("onDgsMouseClickDown",cancelModButton,function()
			if dgsGetText(source) == "Fail Check" then
				dgsSetVisible(main.window,true)
				dgsSetEnabled(main.apreviewbutton,true)
				dgsCheckBoxDoFunction(main.checkconfirm,dgsSetVisible,true)
				dgsCheckBoxDoFunction(main.checkconfirm,dgsSetProperty,"colorChecked",{tocolor(255,0,0),tocolor(255,0,0),tocolor(255,0,0)})
				dgsSetVisible(main.reasonmemo,true)
				dgsCheckBoxSetSelected(main.checkpreview,true)
				dgsSetVisible(main.rejectbutton,true)
				dgsSetVisible(main.acceptbutton,false)
			end
			destroyPreview()
		end,false)
	end
end

local function validateFiles(name,description,vehid)
	if not tonumber(vehid) then
		return false, "Invalid vehicle ID"
	else
		local vehicles = getElementsByType("vehicle")
		local veh = false
		for k, v in pairs(vehicles) do
			if getElementData(v, "dbid") and tonumber(getElementData(v, "dbid")) == tonumber(vehid) then
				veh = v
				break
			end
		end
		
		if not veh then
			return false, "Vehicle does not exist"
		end
		
		if veh and (getElementData(veh, "owner") and tonumber(getElementData(veh, "owner")) ~= tonumber(getElementData(localPlayer, "dbid"))) then
			return false, "You do not own this vehicle"
		end
	end
	
	local txddir,dffdir = dir..name..".txd",dir..name..".dff"
	if fileExists(txddir) and fileExists(dffdir) then
		if description and string.len(description) > 10 then
			local vehicleTXD = fileOpen(txddir)
			local vehicleTXDSize = fileGetSize(vehicleTXD)
			local vehicleDFF = fileOpen(dffdir)
			local vehicleDFFSize = fileGetSize(vehicleDFF)
			local vehicleTXDRaw = fileRead(vehicleTXD,vehicleTXDSize)
			local vehicleDFFRaw = fileRead(vehicleDFF,vehicleDFFSize)
			fileClose(vehicleTXD)
			fileClose(vehicleDFF)
			local txd = engineLoadTXD(vehicleTXDRaw)
			local dff = engineLoadDFF(vehicleDFFRaw)
			
			if txd and dff then
				local totalsize = (vehicleTXDSize+vehicleDFFSize)/1000 -- KB
				if totalsize > 10000 then
					return false, ("File size too big %sKB, max size 10MB"):format(math.floor(totalsize))
				end
				return true,txd,dff,vehicleTXDRaw,vehicleDFFRaw
			end
			
			return false, "Failed Error Loading TXD/DFF"
		else
			return false,"Description Too Short"
		end
	else
		return false,"Files don't exist."
	end
end

local function createUploadGUI(width,height)	
	upload.window = dgsCreateWindow((sx-width)/2,(sy-height)/2,width,height,"Veh Uploader - New Upload",false)
	dgsWindowSetCloseButtonEnabled(upload.window,false)
	dgsWindowSetSizable(upload.window,false)
	
	--[[upload.warninglabel = dgsCreateLabel(10,5,330,35,"WARNING: Uploading a custom vehicle will cost you 1 Vehicle Token. If the vehicle is deleted, you will not be refunded the 1 Vehicle Token.",false,upload.window)
	dgsSetFont(upload.warninglabel,"default-bold")
	dgsLabelSetHorizontalAlign(upload.warninglabel,"center",true)]]
	
	upload.instructionslabel = dgsCreateLabel(10,10,330,35,"Instructions: You must put the mod .DFF and .TXD(With matching file names, ie; sentinel.TXD and sentinel.DFF), inside 'tm_veh_uploader/upload' inside your MTA client resources folder. Upon upload, the vehicle will be pending until reviewed and accepted or denied by a member of staff.",false,upload.window)
	dgsLabelSetHorizontalAlign(upload.instructionslabel,"center",true)
	upload.modnameedit = dgsCreateEdit(10,170,330,35,"",false,upload.window)
	dgsSetProperty(upload.modnameedit,"placeHolder","Mod File Name")
	dgsSetProperty(upload.modnameedit,"maxLength",15)
	upload.moddescedit = dgsCreateEdit(10,225,330,35,"",false,upload.window)
	dgsSetProperty(upload.moddescedit,"placeHolder","Mod Description; 1992 Nissan 240SX with RB Bodykit")
	dgsSetProperty(upload.moddescedit,"maxLength",30)
	upload.vehidedit = dgsCreateEdit(10,280,330,35,"",false,upload.window)
	dgsSetProperty(upload.vehidedit,"placeHolder","Vehicle ID; 123")
	dgsSetProperty(upload.vehidedit,"maxLength",16)
	dgsEditSetTextFilter(upload.vehidedit,"%D")
	
	upload.uploadbutton = dgsCreateButton(10,320,330,35,"Validate Details",false,upload.window)
	upload.cancelbutton = dgsCreateButton(10,360,330,35,"Cancel",false,upload.window)
	
	addEventHandler("onDgsMouseClickDown",upload.cancelbutton,function()
		closeDGSWindow(upload)
	end,false)
	
	addEventHandler("onDgsMouseClickDown",upload.uploadbutton,function()
		local validated,txd,dff,txdRaw,dffRaw = validateFiles(dgsGetText(upload.modnameedit), dgsGetText(upload.moddescedit), dgsGetText(upload.vehidedit))
		if validated then
			previewModel(txd,dff,txdRaw,dffRaw,dgsGetText(upload.modnameedit),dgsGetText(upload.moddescedit), false, dgsGetText(upload.vehidedit))
			closeDGSWindow(upload)
		else
			local reason = txd -- do something
			outputChatBox("VehUploader: Something went wrong; "..reason, 255, 0, 0)
		end
	end,false)
end

local function createMainVehUploadGUI(width,height)
	showCursor(true)
	
	main.window = dgsCreateWindow((sx-width)/2,(sy-height)/2,width,height,"Vehicle Uploader - UCP",false)
	dgsWindowSetCloseButtonEnabled(main.window,false)
	dgsWindowSetSizable(main.window,false)
	--[[local tokens = exports["item-system"]:countItems(localPlayer, vehTokenID, vehTokenValue)
	main.tokenlabel = dgsCreateLabel(465,5,180,35,"Vehicle Tokens: "..tokens,false,main.window)
	dgsLabelSetHorizontalAlign(main.tokenlabel,"center",true)]]
	
	main.tabpanel = dgsCreateTabPanel(10,5,630,410,false,main.window)
	main.tabmyvehicle = dgsCreateTab("My Vehicles",main.tabpanel)
	
	main.gridlist = dgsCreateGridList(5,5,455,380,false,main.tabmyvehicle)
	dgsSetProperty(main.gridlist,"sortEnabled",false)
	
	dgsSetProperty(main.gridlist,"sortEnabled",false)
	dgsGridListAddColumn(main.gridlist, "uid",0.1)
	dgsGridListAddColumn(main.gridlist, "vid",0.1)
	dgsGridListAddColumn(main.gridlist, "Character Name",0.25)
	dgsGridListAddColumn(main.gridlist, "Veh Description",0.4)
	dgsGridListAddColumn(main.gridlist, "Status",0.25)
	
	triggerServerEvent("vehupload:onClientPlayerFetchVehs",localPlayer)
	
	main.uploadbutton = dgsCreateButton(465,5,160,35,"Upload",false,main.tabmyvehicle)
	main.detailsbutton = dgsCreateButton(465,50,160,35,"Details",false,main.tabmyvehicle)
	main.closebutton = dgsCreateButton(465,380-30,160,35,"Close",false,main.tabmyvehicle)
	
	main.myvehiclescache = {}
	
	addEventHandler("vehupload:onServerFetchVehs",root,function(data,admin)
		if admin then return end
		populateGridList(main.gridlist,data,main.myvehiclescache)		
	end)
	
	addEventHandler("onDgsMouseClickDown",main.closebutton,function()
		showCursor(false)
		closeDGSWindow(main)
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.uploadbutton,function()
		--[[local token = exports["item-system"]:hasItem(localPlayer, vehTokenID, vehTokenValue)
		if not token then
			return outputChatBox("SkinUpload: You do not have any Vehicle Tokens.", 255, 0, 0)
		end]]
		closeDGSWindow(main)
		createUploadGUI(350,430)
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.detailsbutton,function()
		local sRow = dgsGridListGetSelectedItem(main.gridlist)
		local uploadid = tonumber(dgsGridListGetItemText(main.gridlist,sRow,1))
		if uploadid and main.myvehiclescache[uploadid] then
			local data = main.myvehiclescache[uploadid]
			createDetailsWindow(350,380,data.name,data)
		end
	end,false)
	
	if getElementData(localPlayer,"adminlevel") and tonumber(getElementData(localPlayer,"adminlevel")) <= 2 then return end
	
	main.tabadmin = dgsCreateTab("All Vehicles (Admin)",main.tabpanel)
	
	main.agridlist = dgsCreateGridList(5,5,455,380,false,main.tabadmin)
	
	dgsSetProperty(main.agridlist,"sortEnabled",false)
	dgsGridListAddColumn(main.agridlist, "uid",0.1)
	dgsGridListAddColumn(main.agridlist, "vid",0.1)
	dgsGridListAddColumn(main.agridlist, "Character Name",0.25)
	dgsGridListAddColumn(main.agridlist, "Veh Description",0.4)
	dgsGridListAddColumn(main.agridlist, "Status",0.25)
	
	main.searchedit = dgsCreateEdit(465,5,160,25,"",false,main.tabadmin)
	dgsSetProperty(main.searchedit,"placeHolder"," Search...")
	dgsSetProperty(main.searchedit,"padding",{8,5})
	
	main.adetailsbutton = dgsCreateButton(465,40,160,35,"Details",false,main.tabadmin)
	main.apreviewbutton = dgsCreateButton(465,85,160,35,"Preview",false,main.tabadmin)
	
	dgsSetEnabled(main.adetailsbutton,false)
	dgsSetEnabled(main.apreviewbutton,false)
	main.checkpreview = dgsCreateCheckBox(465,130,160,20,"Previewed",false,false,main.tabadmin)
	dgsSetEnabled(main.checkpreview,false)
	main.checkdesc = dgsCreateCheckBox(465,170,160,20,"Description",false,false,main.tabadmin)
	main.checktxd = dgsCreateCheckBox(465,190,160,20,"TXD",false,false,main.tabadmin)
	main.checkdff = dgsCreateCheckBox(465,210,160,20,"DFF",false,false,main.tabadmin)
	main.checkconfirm = dgsCreateCheckBox(465,285,160,20,"Confirm (Accept/Reject)",false,false,main.tabadmin)
	main.reasonmemo = dgsCreateMemo(465,230,160,50,false,false,main.tabadmin)
	dgsSetProperty(main.reasonmemo,"wordWrap",2)
	dgsSetProperty(main.reasonmemo,"placeHolder"," Extra Notes...")
	dgsSetVisible(main.reasonmemo,false)
	for i,v in pairs(main) do
		if string.find(i,"check") then
			dgsSetVisible(v,false)
		end
	end
	
	main.rejectbutton = dgsCreateButton(465,310,160,35,"Reject Veh",false,main.tabadmin)
	main.acceptbutton = dgsCreateButton(465,350,160,35,"Accept Veh",false,main.tabadmin)
	--[[main.closebutton = dgsCreateButton(465,380-30,160,35,"Close",false,main.tabadmin)
	
	addEventHandler("onDgsMouseClickDown",main.closebutton,function()
		showCursor(false)
		closeDGSWindow(main)
	end,false)]]
	
	dgsSetVisible(main.acceptbutton,false)
	dgsSetVisible(main.rejectbutton,false)
	
	addEventHandler("onDgsTabSelect",main.tabadmin,function()
		triggerServerEvent("vehupload:onClientPlayerFetchVehs",localPlayer,true)
	end)
	
	main.allvehiclescache = {}
	
	addEventHandler("vehupload:onServerFetchVehs",root,function(data,admin)
		if not admin then return end
		populateGridList(main.agridlist,data,main.allvehiclescache)
	end)
	
	addEventHandler("onDgsTextChange",main.searchedit,function()
		local text = dgsGetText(source)
		if #text ~= 0 then
			local temp = {}
			for i,v in pairs(main.allvehiclescache) do
				if massStringFind(text,v.uploadid,v.vehid,v.characterid,v.accountid,v.charactername,v.description,v.name,status2name[v.status]) then
					table.insert(temp,v)
				end
			end
			populateGridList(main.agridlist,temp)
		else
			populateGridList(main.agridlist,main.allvehiclescache)
		end
	end,false)
		
	addEventHandler("onDgsMouseClickDown",main.adetailsbutton,function()
		local sRow = dgsGridListGetSelectedItem(main.agridlist)
		local uploadid = tonumber(dgsGridListGetItemText(main.agridlist,sRow,1))
		if uploadid and main.allvehiclescache[uploadid] then
			local data = main.allvehiclescache[uploadid]
			createDetailsWindow(350,380,data.name,data)
		end
	end,false)
	
	addEventHandler("onDgsMouseClickUp",main.agridlist,function()
		local sRow = dgsGridListGetSelectedItem(main.agridlist)
		local uploadid = sRow ~= -1 and tonumber(dgsGridListGetItemText(main.agridlist,sRow,1)) or false
		local found = uploadid and main.allvehiclescache[uploadid] 
		local data = main.allvehiclescache[uploadid]
		main.reason = nil
		dgsSetEnabled(main.adetailsbutton,found)
		dgsSetEnabled(main.apreviewbutton,found)
		dgsSetText(main.reasonmemo,"")
		for i,v in pairs(main) do
			if string.find(i,"check") then
				dgsSetVisible(v,false)
				dgsSetProperty(v,"colorChecked",{tocolor(255,255,255),tocolor(255,255,255),tocolor(255,255,255)})
				dgsCheckBoxSetSelected(v,false)
			end
		end
		dgsSetVisible(main.reasonmemo,false)
		dgsSetVisible(main.acceptbutton,false)
		dgsSetVisible(main.rejectbutton,false)
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.apreviewbutton,function()
		local sRow = dgsGridListGetSelectedItem(main.agridlist)
		local uploadid = sRow ~= -1 and tonumber(dgsGridListGetItemText(main.agridlist,sRow,1)) or false
		if uploadid then
			local customid,status = tonumber(main.allvehiclescache[uploadid].customid), tonumber(main.allvehiclescache[uploadid].status)
			if customid and status == 3 then
				iprint("Customid")
				previewModel(customid,nil,nil,nil,nil,nil,true,main.allvehiclescache[uploadid].vehid)
				dgsSetEnabled(source,false)
				--previewModel(customid)
				dgsSetVisible(main.window,false)
			else
				local status = main.allvehiclescache[uploadid].status
				if status == 1 or status == 0 or status == 2 then
					dgsSetEnabled(source,false)
					triggerServerEvent("vehupload:onClientAdminPlayerAction",localPlayer,"preview",uploadid,status)
				end
			end
		end
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.acceptbutton,function()
		local sRow = dgsGridListGetSelectedItem(main.agridlist)
		local uploadid = sRow ~= -1 and tonumber(dgsGridListGetItemText(main.agridlist,sRow,1)) or false
		if not uploadid then return end
		if main.allvehiclescache[uploadid] and (main.allvehiclescache[uploadid].status ~= 1 and main.allvehiclescache[uploadid].status ~= 0) then return end
		local allaccepted = true
		for i,v in pairs(main) do
			if string.find(i,"check") and v ~= main.checkconfirm then
				if not dgsCheckBoxGetSelected(v) then
					allaccepted = false
					break
				end
			end
		end
		if not allaccepted then
			outputChatBox("VehUploader: Can't accept vehicle, missing checks.", 255, 0, 0)
		elseif dgsCheckBoxGetSelected(main.checkconfirm) then
			dgsSetEnabled(main.acceptbutton,false)
			dgsSetEnabled(main.rejectbutton,false)
			triggerServerEvent("vehupload:onClientAdminPlayerAction",localPlayer,"accept",uploadid,main.allvehiclescache[uploadid].status,main.image)
			--triggerServerEvent("vehupload:onClientPlayerFetchVehs",localPlayer,true)
			dgsGridListClear(main.agridlist)
			main.allvehiclescache = {}
			closeDGSWindow(main)
			showCursor(false)
		else
			dgsSetVisible(main.checkconfirm,true)
		end
		
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.rejectbutton,function()
		if not dgsCheckBoxGetSelected(main.checkpreview) then return end --- CHECK IMAGE IMPLIES THAT IT HAS ON PREVEIEW ACCEPT BUTTON WAS HIT NOT FAIL
		local sRow = dgsGridListGetSelectedItem(main.agridlist)
		local uploadid = sRow ~= -1 and tonumber(dgsGridListGetItemText(main.agridlist,sRow,1)) or false
		if not uploadid then return end
		if main.allvehiclescache[uploadid] and (main.allvehiclescache[uploadid].status ~= 1 and main.allvehiclescache[uploadid].status ~= 2 and main.allvehiclescache[uploadid].status ~= 3) then return end
		if not main.reason then
			main.reason = {
				description = dgsCheckBoxGetSelected(main.checkdesc),
				txd = dgsCheckBoxGetSelected(main.checktxd),
				dff = dgsCheckBoxGetSelected(main.checkdff)
			}
			dgsSetVisible(main.checkconfirm,true)
		elseif main.reason and dgsCheckBoxGetSelected(main.checkconfirm) then
			local txt = ""
			if main.reason.description then
				txt = txt .. "Invalid Description "
			end
			if main.reason.txd then
				txt = txt .. "Invalid TXD "
			end
			if main.reason.dff then
				txt = txt .. "Invalid DFF"
			end
			iprint("ello ello ello")
			triggerServerEvent("vehupload:onClientAdminPlayerAction",localPlayer,"reject",uploadid,main.allvehiclescache[uploadid].status,txt)
			main.reason = nil
			closeDGSWindow(main)
			showCursor(false)
		end
	end,false)
end

local function openMainUploadGUI()
	if not main.window then
		createMainVehUploadGUI(650,450)
	end
end

addEventHandler("vehupload:openGUI",root,openMainUploadGUI)

addEventHandler("onClientKey",root,function(key,state)
	if key == "escape" and state then
		if (main.window and isElement(main.window)) or (upload.window and isElement(upload.window)) or (details.window and isElement(details.window)) then
			cancelEvent(true)
			showCursor(false)
			if details.window then closeDGSWindow(details) end
			if main.window then closeDGSWindow(main) end
			if upload.window then closeDGSWindow(upload) end
		end
	end
end)

addEventHandler("vehupload:onServerStartPreview",root,function(txdRaw,dffRaw,vehid)
	local txd = engineLoadTXD(txdRaw)
	local dff = engineLoadDFF(dffRaw)
	previewModel(txd,dff,nil,nil,nil,nil,true,vehid)
	dgsSetVisible(main.window,false)
end)

addCommandHandler("vehucp",openMainUploadGUI)

---- NPC

--[[local tailor = createPed(50,2647.3740234375, -2247.9619140625, 13.546875,0)
tailor.dimension = 0
tailor.interior = 0
setElementData(tailor, "talk", 1, false )
setElementData(tailor, "name", "Slick Rick", false )
setElementFrozen(tailor, true)]]

---