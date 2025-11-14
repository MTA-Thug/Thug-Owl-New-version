---- NPC
local tailor = createPed(56, 204.2822265625, -157.830078125, 1000.5234375,180)
tailor.dimension = 20
tailor.interior = 14
setElementData(tailor, "talk", 1, false )
setElementData(tailor, "name", "Skin Lady", false )
setElementData(tailor, "rpp.npc.type", "skinped", false )
setElementFrozen(tailor, true)
---

function loadMods()
	local greenScreenTXD = engineLoadTXD("files/greenscreen.txd")
	engineImportTXD(greenScreenTXD, 1880)
	local greenScreenDFF = engineLoadDFF("files/greenscreen.dff", 1880)
	engineReplaceModel(greenScreenDFF, 1880)
	local greenScreenCOL = engineLoadCOL("files/greenscreen.col")
	engineReplaceCOL(greenScreenCOL, 1880)
end
addEventHandler("onClientResourceStart", resourceRoot, loadMods)

local skinUCPResourceName = "tm_skin_uploader"

local sx,sy = guiGetScreenSize()
local dir = ":"..skinUCPResourceName.."/upload/"
loadstring(exports.dgs:dgsImportFunction())()

local notChatBoxing = false
function dontChatbox()
	dgsSetInputMode("no_binds_when_editing")
	notChatBoxing = true
end

addEvent("skinupload:onServerFetchSkins",true)
addEvent("skinupload:onServerStartPreview",true)
addEvent("skinupload:onServerError",true)
addEvent("skinupload:openGUI",true)

local main = {}
local upload = {}
local details = {}

local status2name = {[-1] = "Deleted",[0] = "Rejected","Pending","Accepted","Added"}
local status2colour = {[-1] = {255,0,0},[0] = {225,105,97},{229,155,91},{119,221,119},{119,221,119}}
local function closeDGSWindow(tab)
	if tab.window and isElement(tab.window) then
		dgsCloseWindow(tab.window)
		
		for i,v in pairs(tab) do
			tab[i] = nil
		end
		
		if tab == upload then
			--showCursor(false)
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
		dgsGridListSetItemText(gridlist,row, 2, v.charactername)
		dgsGridListSetItemText(gridlist,row, 3, v.description)
		dgsGridListSetItemText(gridlist,row, 4, status2name[v.status])
		dgsGridListSetItemColor(gridlist,row, 4,unpack(status2colour[v.status]))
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

local function previewModel(txd,dff,txdRaw,dffRaw,name,description,admin)
	if txd then
		local model,x,y,z,rot,int,dim = 1,greenScreenPos[1], greenScreenPos[2], greenScreenPos[3] + 0.476612091064, greenScreenPos[4], 14, 20
		local ped = createPed(model,x,y,z,rot)
		ped.frozen = true
		ped.dimension = dim
		ped.interior = int
		setCameraMatrix(ped.position + ped.matrix.forward * 1.8,ped.position,0,90) -- normal
		if type(txd) == "number" and not dff then -- IF TXD IS CUSTOMID INTEAD OF ACTUALLY BEING TXD.
			admin = true
			setElementData(ped,"skinID",txd)
		elseif txd and dff then
			engineImportTXD(txd,model)
			engineReplaceModel(dff,model)
		else
			destroyElement(ped)
			setCameraTarget(localPlayer)
			return
		end
		
		showCursor(true)
		
		local pedscrollbar = dgsCreateScrollBar(sx/2 - 360/2,sy-40,360,25,true,false)
		local confirmModButton = dgsCreateButton(100,sy/2,330,35,admin and "Pass Check" or "Confirm Mod & Upload",false)
		local cancelModButton = dgsCreateButton(100,sy/2 + 40,330,35,admin and "Fail Check" or "Cancel Model & Upload",false)
		local genImageButton,green
		
		local function destroyPreview()
			destroyElement(pedscrollbar)
			destroyElement(confirmModButton)
			destroyElement(cancelModButton)
			if genImageButton then destroyElement(genImageButton) end
			if green then destroyElement(green) end
			engineRestoreModel(getElementModel(ped))
			destroyElement(ped)
			setCameraTarget(localPlayer)
		end
		
		if admin then
			genImageButton = dgsCreateButton(100,sy/2 - 40,330,35,"Generate Item Image",false)
			dgsSetEnabled(genImageButton,false)
			green = createObject(1880, greenScreenPos[1], greenScreenPos[2], greenScreenPos[3])
			setElementRotation(green, 0, 0, greenScreenPos[4]-90)
			green.interior = int green.dimension = dim
			
			addEventHandler("onDgsMouseClickDown",genImageButton,function()
				local pos = ped:getBonePosition(8)
				setCameraMatrix(pos + ped.matrix.forward*1.3,pos,0,35)
				
				setTimer(function()
					main.image = dxConvertPixels(generateHeadShot(),"png")
					
					dgsCheckBoxSetSelected(main.checkpreview,true)
					dgsCheckBoxSetSelected(main.checkimage,true)
					dgsSetVisible(main.window,true)
					dgsSetEnabled(main.apreviewbutton,true)
					dgsCheckBoxDoFunction(main.checkconfirm,dgsSetVisible,true)
					dgsCheckBoxDoFunction(main.checkconfirm,dgsSetProperty,"colorChecked",{tocolor(0,255,0),tocolor(0,255,0),tocolor(0,255,0)})
					dgsSetVisible(main.reasonmemo,true)
					dgsSetVisible(main.acceptbutton,true)
					dgsSetVisible(main.rejectbutton,false)
					destroyPreview()
				end,1000,1)
				

			end,false)
		end
		
		addEventHandler("onDgsElementScroll",pedscrollbar,function(element,scrollTo,scrollFrom)
			local _,_,crot = getElementRotation(getCamera())
			crot = crot + 180
			setElementRotation(ped,0,0,crot + 360 * (scrollTo/100))
		end,false)
		
		addEventHandler("onDgsMouseClickDown",confirmModButton,function()
			if dgsGetText(source) == "Confirm Mod & Upload" then
				triggerServerEvent("skinupload:onClientPlayerUploadSkin",localPlayer,txdRaw,dffRaw,name,description)
				outputChatBox("SkinUpload: Skin started uploading", 0, 255, 0)
				showCursor(false)
				destroyPreview()
			elseif dgsGetText(source) == "Pass Check" then
				dgsSetEnabled(genImageButton,true)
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

local function validateFiles(name,description)
	local txddir,dffdir = dir..name..".txd",dir..name..".dff"
	if fileExists(txddir) and fileExists(dffdir) then
		if description and string.len(description) > 10 then
			local skinTXD = fileOpen(txddir)
			local skinTXDSize = fileGetSize(skinTXD)
			local skinDFF = fileOpen(dffdir)
			local skinDFFSize = fileGetSize(skinDFF)
			local skinTXDRaw = fileRead(skinTXD,skinTXDSize)
			local skinDFFRaw = fileRead(skinDFF,skinDFFSize)
			fileClose(skinTXD)
			fileClose(skinDFF)
			local txd = engineLoadTXD(skinTXDRaw)
			local dff = engineLoadDFF(skinDFFRaw)
			
			if txd and dff then
				local totalsize = (skinTXDSize+skinDFFSize)/1000 -- KB
				if totalsize > maxFileSize then
					return false, ("File size is too big: %sKB, max file size is "..maxFileSize.."MB."):format(math.floor(totalsize))
				end
				return true,txd,dff,skinTXDRaw,skinDFFRaw
			end
			
			return false, "Failed/Error loading TXD/DFF."
		else
			return false, "Description too short."
		end
	else
		return false, "Files do not exist."
	end
end

local function createUploadGUI(width,height)	
	upload.window = dgsCreateWindow((sx-width)/2,(sy-height)/2,width,height,"Skin Uploader - New Upload",false)
	dgsWindowSetCloseButtonEnabled(upload.window,false)
	dgsWindowSetSizable(upload.window,false)
	
	upload.warninglabel = dgsCreateLabel(10,5,330,35,"WARNING: By uploading a custom skin you agree to the rules assigned ot it. If the skin breaks the rules you are liable to punishment accordingly.",false,upload.window)
	dgsSetFont(upload.warninglabel,"default-bold")
	dgsLabelSetHorizontalAlign(upload.warninglabel,"center",true)
	
	upload.instructionslabel = dgsCreateLabel(10,60,330,35,"Instructions: You must put the mod .DFF and .TXD(With matching file names, ie; mafia.TXD and mafia.DFF), inside 'skin-uploader/upload' inside your MTA client resources folder. Upon upload, the skin will be pending until reviewed and accepted or denied by a member of staff.",false,upload.window)
	dgsLabelSetHorizontalAlign(upload.instructionslabel,"center",true)
	upload.modnameedit = dgsCreateEdit(10,170,330,35,"",false,upload.window)
	dgsSetProperty(upload.modnameedit,"placeHolder","Mod File Name")
	dgsSetProperty(upload.modnameedit,"maxLength",15)
	upload.moddescedit = dgsCreateEdit(10,225,330,35,"",false,upload.window)
	dgsSetProperty(upload.moddescedit,"placeHolder","Mod Description; Casual Clothing")
	dgsSetProperty(upload.moddescedit,"maxLength",30)
	
	upload.uploadbutton = dgsCreateButton(10,270,330,35,"Validate Details",false,upload.window)
	upload.cancelbutton = dgsCreateButton(10,310,330,35,"Cancel",false,upload.window)
	
	addEventHandler("onDgsMouseClickDown",upload.cancelbutton,function()
		closeDGSWindow(upload)
		
		createMainSkinUploadGUI(650,450)
	end,false)
	
	addEventHandler("onDgsMouseClickDown",upload.uploadbutton,function()
		local validated,txd,dff,txdRaw,dffRaw = validateFiles(dgsGetText(upload.modnameedit),dgsGetText(upload.moddescedit))
		if validated then
			previewModel(txd,dff,txdRaw,dffRaw,dgsGetText(upload.modnameedit),dgsGetText(upload.moddescedit))
			closeDGSWindow(upload)
		else
			local reason = txd -- do something
			outputChatBox("SkinUpload: Something went wrong; #FFFFFF"..reason, 255, 0, 0, true)
		end
	end,false)
end

function createMainSkinUploadGUI(width,height)
	if not notChatBoxing then
		addEventHandler("onClientRender", root, dontChatbox)
	end
	showCursor(true)
	
	main.window = dgsCreateWindow((sx-width)/2,(sy-height)/2,width,height,"Skin Uploader - UCP",false)
	dgsWindowSetCloseButtonEnabled(main.window,false)
	dgsWindowSetSizable(main.window,false)
	
	main.tabpanel = dgsCreateTabPanel(10,5,630,410,false,main.window)
	main.tabmyskin = dgsCreateTab("My Skins",main.tabpanel)
	
	main.gridlist = dgsCreateGridList(5,5,455,380,false,main.tabmyskin)
	dgsSetProperty(main.gridlist,"sortEnabled",false)
	
	dgsSetProperty(main.gridlist,"sortEnabled",false)
	dgsGridListAddColumn(main.gridlist, "uid",0.1)
	dgsGridListAddColumn(main.gridlist, "Character Name",0.25)
	dgsGridListAddColumn(main.gridlist, "Skin Description",0.4)
	dgsGridListAddColumn(main.gridlist, "Status",0.25)
	
	triggerServerEvent("skinupload:onClientPlayerFetchSkins",localPlayer)
	
	main.uploadbutton = dgsCreateButton(465,5,160,35,"Upload",false,main.tabmyskin)
	main.detailsbutton = dgsCreateButton(465,50,160,35,"Details",false,main.tabmyskin)
	main.claimbutton = dgsCreateButton(465,95,160,35,"Claim Clothing ("..exports["global"]:getCurrencyCharacter().."100)",false,main.tabmyskin)
	main.closebutton = dgsCreateButton(465,380-30,160,35,"Close",false,main.tabmyskin)
	
	main.myskinscache = {}
	
	
	addEventHandler("skinupload:onServerFetchSkins",root,function(data,admin)
		if admin then return end
		populateGridList(main.gridlist,data,main.myskinscache)		
	end)
	
	addEventHandler("onDgsMouseClickDown",main.closebutton,function()
		if notChatBoxing then
			removeEventHandler("onClientRender", root, dontChatbox)
		end
		
		showCursor(false)
		closeDGSWindow(main)
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.uploadbutton,function()
		closeDGSWindow(main)
		createUploadGUI(350,380)
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.detailsbutton,function()
		local sRow = dgsGridListGetSelectedItem(main.gridlist)
		local uploadid = tonumber(dgsGridListGetItemText(main.gridlist,sRow,1))
		if uploadid and main.myskinscache[uploadid] then
			local data = main.myskinscache[uploadid]
			createDetailsWindow(350,380,data.name,data)
		end
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.claimbutton,function()
		local sRow = dgsGridListGetSelectedItem(main.gridlist)
		local uploadid = tonumber(dgsGridListGetItemText(main.gridlist,sRow,1))
		if uploadid and main.myskinscache[uploadid] then
			local data = main.myskinscache[uploadid]
			if data.status == 3 then
				triggerServerEvent("skinupload:onClientPlayerClaimClothing",localPlayer,data.customid,data.description)
			end
		end
	end,false)
	
	if not (exports["integration"]:getAdminLevel(localPlayer) >= 2) then return end
	
	main.tabadmin = dgsCreateTab("All Skins (Admin)",main.tabpanel)
	
	main.agridlist = dgsCreateGridList(5,5,455,380,false,main.tabadmin)
	
	dgsSetProperty(main.agridlist,"sortEnabled",false)
	dgsGridListAddColumn(main.agridlist, "uid",0.1)
	dgsGridListAddColumn(main.agridlist, "Character Name",0.25)
	dgsGridListAddColumn(main.agridlist, "Skin Description",0.4)
	dgsGridListAddColumn(main.agridlist, "Status",0.25)
	
	main.searchedit = dgsCreateEdit(465,5,160,25,"",false,main.tabadmin)
	dgsSetProperty(main.searchedit,"placeHolder"," Search...")
	dgsSetProperty(main.searchedit,"padding",{8,5})
	
	main.adetailsbutton = dgsCreateButton(465,40,160,35,"Details",false,main.tabadmin)
	main.apreviewbutton = dgsCreateButton(465,85,160,35,"Preview",false,main.tabadmin)
	
	dgsSetEnabled(main.adetailsbutton,false)
	dgsSetEnabled(main.apreviewbutton,false)
	main.checkpreview = dgsCreateCheckBox(465,130,160,20,"Previewed",false,false,main.tabadmin)
	main.checkimage = dgsCreateCheckBox(465,150,160,20,"Image",false,false,main.tabadmin)
	dgsSetEnabled(main.checkpreview,false)
	dgsSetEnabled(main.checkimage,false)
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
	
	main.rejectbutton = dgsCreateButton(465,310,160,35,"Reject Skin",false,main.tabadmin)
	main.acceptbutton = dgsCreateButton(465,350,160,35,"Accept Skin",false,main.tabadmin)
	
	dgsSetVisible(main.acceptbutton,false)
	dgsSetVisible(main.rejectbutton,false)
	
	addEventHandler("onDgsTabSelect",main.tabadmin,function()
		triggerServerEvent("skinupload:onClientPlayerFetchSkins",localPlayer,true)
	end)
	
	main.allskinscache = {}
	
	addEventHandler("skinupload:onServerFetchSkins",root,function(data,admin)
		if not admin then return end
		populateGridList(main.agridlist,data,main.allskinscache)
	end)
	
	addEventHandler("onDgsTextChange",main.searchedit,function()
		local text = dgsGetText(source)
		if #text ~= 0 then
			local temp = {}
			for i,v in pairs(main.allskinscache) do
				if massStringFind(text,v.uploadid,v.characterid,v.accountid,v.charactername,v.description,v.name,status2name[v.status]) then
					table.insert(temp,v)
				end
			end
			populateGridList(main.agridlist,temp)
		else
			populateGridList(main.agridlist,main.allskinscache)
		end
	end,false)
		
	addEventHandler("onDgsMouseClickDown",main.adetailsbutton,function()
		local sRow = dgsGridListGetSelectedItem(main.agridlist)
		local uploadid = tonumber(dgsGridListGetItemText(main.agridlist,sRow,1))
		if uploadid and main.allskinscache[uploadid] then
			local data = main.allskinscache[uploadid]
			createDetailsWindow(350,380,data.name,data)
		end
	end,false)
	
	addEventHandler("onDgsMouseClickUp",main.agridlist,function()
		local sRow = dgsGridListGetSelectedItem(main.agridlist)
		local uploadid = sRow ~= -1 and tonumber(dgsGridListGetItemText(main.agridlist,sRow,1)) or false
		local found = uploadid and main.allskinscache[uploadid] 
		local data = main.allskinscache[uploadid]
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
			local customid,status = tonumber(main.allskinscache[uploadid].customid), tonumber(main.allskinscache[uploadid].status)
			if customid and status == 3 then
				iprint("Customid")
				dgsSetEnabled(source,false)
				previewModel(customid)
				dgsSetVisible(main.window,false)
			else
				local status = main.allskinscache[uploadid].status
				if status == 1 or status == 0 or status == 2 then
					dgsSetEnabled(source,false)
					triggerServerEvent("skinupload:onClientAdminPlayerAction",localPlayer,"preview",uploadid,status)
				end
			end
		end
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.acceptbutton,function()
		local sRow = dgsGridListGetSelectedItem(main.agridlist)
		local uploadid = sRow ~= -1 and tonumber(dgsGridListGetItemText(main.agridlist,sRow,1)) or false
		if not uploadid then return end
		--if main.allskinscache[uploadid] and (main.allskinscache[uploadid].status ~= 1 and main.allskinscache[uploadid].status ~= 0) then return end
		if main.allskinscache[uploadid] and (main.allskinscache[uploadid].status ~= 1 and main.allskinscache[uploadid].status ~= 3 and main.allskinscache[uploadid].status ~= 0) then return end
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
			outputChatBox("SkinUpload: Can't accept skin, missing checks.", 255, 0, 0)
		elseif dgsCheckBoxGetSelected(main.checkconfirm) then
			dgsSetEnabled(main.acceptbutton,false)
			dgsSetEnabled(main.rejectbutton,false)
			triggerServerEvent("skinupload:onClientAdminPlayerAction",localPlayer,"accept",uploadid,main.allskinscache[uploadid].status,main.image)
			--triggerServerEvent("skinupload:onClientPlayerFetchSkins",localPlayer,true)
			dgsGridListClear(main.agridlist)
			main.allskinscache = {}
			closeDGSWindow(main)
			showCursor(false)
		else
			dgsSetVisible(main.checkconfirm,true)
		end
	end,false)
	
	addEventHandler("onDgsMouseClickDown",main.rejectbutton,function()
		if dgsCheckBoxGetSelected(main.checkimage) or not dgsCheckBoxGetSelected(main.checkpreview) then return end --- CHECK IMAGE IMPLIES THAT IT HAS ON PREVEIEW ACCEPT BUTTON WAS HIT NOT FAIL
		local sRow = dgsGridListGetSelectedItem(main.agridlist)
		local uploadid = sRow ~= -1 and tonumber(dgsGridListGetItemText(main.agridlist,sRow,1)) or false
		if not uploadid then return end
		if main.allskinscache[uploadid] and (main.allskinscache[uploadid].status ~= 1 and main.allskinscache[uploadid].status ~= 2 and main.allskinscache[uploadid].status ~= 3) then return end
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
			triggerServerEvent("skinupload:onClientAdminPlayerAction",localPlayer,"reject",uploadid,main.allskinscache[uploadid].status,txt)
			main.reason = nil
			closeDGSWindow(main)
			showCursor(false)
		end
	end,false)
end

local function openMainUploadGUI()
	if not main.window then
		if localPlayer.dimension ~= tailor.dimension then
			outputChatBox("You must be stood in the clothing store to use this.", 255, 0, 0)
			return
		end
		
		createMainSkinUploadGUI(650,450)
	end
end
addEventHandler("skinupload:openGUI",root,openMainUploadGUI)

addCommandHandler("skinucp", function()
	if exports["integration"]:isPlayerTrialAdmin(localPlayer) then openMainUploadGUI() end
end)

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

addEventHandler("skinupload:onServerStartPreview",root,function(txdRaw,dffRaw)
	local txd = engineLoadTXD(txdRaw)
	local dff = engineLoadDFF(dffRaw)
	previewModel(txd,dff,nil,nil,nil,nil,true)
	dgsSetVisible(main.window,false)
end)