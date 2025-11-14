--loadstring(exports.dgs:dgsG2DLoadHooker())()  --Load G2D Hooker
local root = root
local IntsList1 = {}
local IntsSearchList = {}
local intID = nil
local intsTabPanel = false
local sx, sy = guiGetScreenSize()

function createIntManagerWindow(IntsList)
	if gWin then
		closeIntManager()
	end
	if (IntsList) then
		showCursor(true)
		--guiSetInputEnabled(true)
		--IntsList1 = IntsList
		gWin = guiCreateWindow(sx/2-400,sy/2-300,800,600,"Administrador de Interiores",false)
			guiWindowSetSizable(gWin,false)
			--guiSetProperty(gWin,"TitlebarEnabled","false")
		intsTabPanel = guiCreateTabPanel(0.0113,0.1417,0.9775,0.8633,true,gWin)

		bDelInt = guiCreateButton(0.0113,0.035,0.0938,0.045,"ELIMINAR",true,gWin)
			guiSetFont(bDelInt,"default-bold-small")
		bRestoreInt = guiCreateButton(0.0113,0.085,0.0938,0.045,"RESTAURAR",true,gWin)
			guiSetFont(bRestoreInt,"default-bold-small")

		bToggleInt = guiCreateButton(0.1175,0.035,0.1,0.045,"CAMBIAR",true,gWin)
			guiSetFont(bToggleInt,"default-bold-small")
		bGotoInt = guiCreateButton(0.1175,0.085,0.1,0.045,"IR A",true,gWin)
			guiSetFont(bGotoInt,"default-bold-small")

		bForceSell = guiCreateButton(0.23,0.035,0.1,0.045,"FORZAR VENTA",true,gWin)
			guiSetFont(bForceSell,"default-bold-small")
		bRemoveInt = guiCreateButton(0.23,0.085,0.1,0.045,"REMOVER",true,gWin)
			guiSetFont(bRemoveInt,"default-bold-small")

		bAdminNote = guiCreateButton(0.3425,0.035,0.1,0.045,"VERIFICAR",true,gWin)
			guiSetFont(bAdminNote,"default-bold-small")
		bSearch = guiCreateButton(0.3425,0.085,0.1,0.045,"BUSCAR",true,gWin)
			guiSetFont(bSearch,"default-bold-small")

		bClose = guiCreateButton(0.455,0.035,0.1,0.09,"CERRAR",true,gWin)
			guiSetFont(bClose,"default-bold-small")

		local lTotal = guiCreateLabel(460,25,164,17,"Total de Interiores: ",false,gWin)
		local lActive = guiCreateLabel(460,42,164,17,"Interiores Activos: ",false,gWin)
		local lDisableInts = guiCreateLabel(628,25,159,17,"Interiores Deshabilitados: ",false,gWin)
		local lInactive = guiCreateLabel(628,42,159,17,"Interiores Inactivos: ",false,gWin)
		local lOwnedbyCKs = guiCreateLabel(460,59,164,17,"Interiores de CKs: ",false,gWin)
		local lDeletedInts = guiCreateLabel(628,59,159,17,"Interiores Eliminados: ",false,gWin)

		local targetTab = {}
		local targetList = {}
		local colID = {}
		local colType = {}
		local colName = {}
		local colPrice = {}
		local colOwner = {}
		local colLastUsed = {}
		local colAddress = {} --MS
		local colLocked = {}
		local colSupplies = {}
		local colSafeInstalled = {}
		local colDisabled = {}
		local colDeleted = {}
		local colCreatedBy = {}
		local colCreatedDate = {}
		local colAdminNote = {}

		targetTab[1] = guiCreateTab( "Interiores Activos", intsTabPanel )
		targetTab[2] = guiCreateTab( "Interiores Inactivos", intsTabPanel )
		targetTab[3] = guiCreateTab( "Interiores Deshabilitados", intsTabPanel )
		targetTab[4] = guiCreateTab( "Interiores de CKs", intsTabPanel )
		targetTab[5] = guiCreateTab( "Interiores Eliminados", intsTabPanel )
		targetTab[6] = guiCreateTab( "Resultados de Búsqueda", intsTabPanel )

		targetList[1] = guiCreateGridList(0,0,1,1,true,targetTab[1])
		targetList[2] = guiCreateGridList(0,0,1,1,true,targetTab[2])
		targetList[3] = guiCreateGridList(0,0,1,1,true,targetTab[3])
		targetList[4] = guiCreateGridList(0,0,1,1,true,targetTab[4])
		targetList[5] = guiCreateGridList(0,0,1,1,true,targetTab[5])
		targetList[6] = guiCreateGridList(0,0,1,1,true,targetTab[6])

		for i = 1,6 do
			colID[i] = guiGridListAddColumn(targetList[i],"ID",0.07)
			colType[i] = guiGridListAddColumn(targetList[i],"Tipo",0.1)
			colName[i] = guiGridListAddColumn(targetList[i],"Nombre",0.25)
			colPrice[i] = guiGridListAddColumn(targetList[i],"Precio",0.07)
			colOwner[i] = guiGridListAddColumn(targetList[i],"Dueño",0.2)
			--local colLocation = guiGridListAddColumn(targetList[i],"Ubicación",0.07)
			colLastUsed[i] = guiGridListAddColumn(targetList[i],"Último Uso",0.08)
			colLocked[i] = guiGridListAddColumn(targetList[i],"Cerrado",0.06)
			colAddress[i] = guiGridListAddColumn(targetList[i], "Dirección", 0.2) --MS
			colSupplies[i] = guiGridListAddColumn(targetList[i],"Suministros",0.06)
			colSafeInstalled[i] = guiGridListAddColumn(targetList[i],"Caja Fuerte",0.06)
			colDisabled[i] = guiGridListAddColumn(targetList[i],"Deshabilitado",0.06)
			colDeleted[i] = guiGridListAddColumn(targetList[i],"Eliminado",0.08)
			colCreatedBy[i] = guiGridListAddColumn(targetList[i],"Creado Por",0.1)
			colCreatedDate[i] = guiGridListAddColumn(targetList[i],"Fecha Creación",0.17)
			colAdminNote[i] = guiGridListAddColumn(targetList[i],"Nota Admin",1)
		end
		local count = {[1]=0, [2] = 0, [3] = 0, [4] = 0, [5] = 0}
for _, record in ipairs(IntsList) do
	local lastUsed, isInteriorInactive = formartDays(record[8])
	local i = 1 -- interiores activos
	if record[13] ~= "0" then -- interiores eliminados
		i = 5
		count[5] = count[5] + 1
	elseif isInteriorInactive then -- interiores inactivos
		i = 2
		count[2] = count[2] + 1
	elseif record[12] == "1" then -- interiores deshabilitados
		i = 3
		count[3] = count[3] + 1
	elseif record[7] == "1" then -- interiores de personajes eliminados (CKed)
		i = 4
		count[4] = count[4] + 1
	else
		count[1] = count[1] + 1
	end

	local row = guiGridListAddRow(targetList[i])
	guiGridListSetItemText(targetList[i], row, colID[i], record[1] or "", false, true)
	guiGridListSetItemText(targetList[i], row, colType[i], intTypeName(record[2]), false, false)
	guiGridListSetItemText(targetList[i], row, colName[i], record[3] or "", false, false)
	guiGridListSetItemText(targetList[i], row, colPrice[i], record[4], false, true)
	guiGridListSetItemText(targetList[i], row, colOwner[i], charName(record[5])..cked(record[7])..accountName(record[6])..(record[20] or ""), false, false)
	guiGridListSetItemText(targetList[i], row, colLastUsed[i], lastUsed , false, false)
	guiGridListSetItemText(targetList[i], row, colAddress[i], record[21] or "", false, false) --MS
	guiGridListSetItemText(targetList[i], row, colLocked[i], record[9] == "0" and "Desbloqueado" or "Bloqueado", false, false)
	guiGridListSetItemText(targetList[i], row, colSupplies[i], record[10] or "", false, false)
	guiGridListSetItemText(targetList[i], row, colSafeInstalled[i], record[11] and "Sí" or "No", false, false)
	guiGridListSetItemText(targetList[i], row, colDisabled[i], record[12] == "1" and "Sí" or "No", false, false)
	guiGridListSetItemText(targetList[i], row, colDeleted[i], record[13] == "0" and "No" or "por "..record[13], false, false)
	guiGridListSetItemText(targetList[i], row, colCreatedBy[i], record[16] or "", false, false)
	guiGridListSetItemText(targetList[i], row, colCreatedDate[i], record[15] or "", false, false)
	guiGridListSetItemText(targetList[i], row, colAdminNote[i], record[14] or "", false, false)
end

-- Obtener estadísticas
guiSetText(lTotal , "Total de interiores: " .. count[1]+count[2]+count[3]+count[4]+count[5])
guiSetText(lActive , "Interiores activos: " .. count[1])
guiSetText(lDisableInts , "Interiores deshabilitados: " .. count[3])
guiSetText(lInactive , "Interiores inactivos: " .. count[2])
guiSetText(lOwnedbyCKs , "Interiores de personajes eliminados: " .. count[4])
guiSetText(lDeletedInts , "Interiores eliminados: " .. count[5])

function getListFromActiveTab(intsTabPanel)
	if intsTabPanel then
		if guiGetSelectedTab(intsTabPanel) == targetTab[1] then
			return targetList[1], 1
		elseif guiGetSelectedTab(intsTabPanel) == targetTab[2] then
			return targetList[2], 2
		elseif guiGetSelectedTab(intsTabPanel) == targetTab[3] then
			return targetList[3], 3
		elseif guiGetSelectedTab(intsTabPanel) == targetTab[4] then
			return targetList[4], 4
		elseif guiGetSelectedTab(intsTabPanel) == targetTab[5] then
			return targetList[5], 5
		elseif guiGetSelectedTab(intsTabPanel) == targetTab[6] then
			return targetList[6], 6
		else
			return false, false
		end
	else
		return false, false
	end
end

addEventHandler("onClientGUIClick", bClose, singleClickedGate)

addEventHandler("onClientGUIClick", bSearch, 
            function(button)
		if button == "left" then
			if wInteriorSearch then
				destroyElement(wInteriorSearch)
				wInteriorSearch = nil
			end
			showCursor(true)
			guiSetInputEnabled(true)
			wInteriorSearch = guiCreateWindow(sx/2-176,sy/2-52,352,104,"Búsqueda de Interiores",false)
			guiWindowSetSizable(wInteriorSearch,false)
			local lText = guiCreateLabel(10,22,341,16,"Ingresa cualquier información relacionada con un interior (ID, Nombre, Propietario, Precio,...) :",false,wInteriorSearch)
			guiSetFont(lText,"default-small")
			local eSearch = guiCreateEdit(10,38,331,31,"Buscar...",false,wInteriorSearch)
			addEventHandler("onClientGUIFocus", eSearch, function ()
				guiSetText(eSearch , "")
			end, false)
			local bCancel = guiCreateButton(10,73,169,22,"CANCELAR",false,wInteriorSearch)
			guiSetFont(bCancel,"default-bold-small")
			addEventHandler("onClientGUIClick", bCancel, function(button)
				if button == "left" and wInteriorSearch then
					destroyElement(wInteriorSearch)
					wInteriorSearch = nil
              -- showCursor(false)
		-- guiSetInputEnabled(false)
				end
			end, false)
 local bGo = guiCreateButton(179,73,162,22,"IR",false,wInteriorSearch)
guiSetFont(bGo,"default-bold-small")
addEventHandler("onClientGUIClick", bGo, function(button)
	if button == "left" and wInteriorSearch then
		triggerServerEvent("interiorManager:Search", localPlayer, guiGetText(eSearch))
		destroyElement(wInteriorSearch)
		wInteriorSearch = nil
		-- showCursor(false)
		-- guiSetInputEnabled(false)
	         end
   end, false)
       end
      end, false)
addEventHandler("onClientGUIClick", bDelInt,
	function(button)
		if button == "left" then
			local row, col = -1, -1
			local activeList = getListFromActiveTab(intsTabPanel)
			if activeList then
				row, col = guiGridListGetSelectedItem(activeList)
				if row ~= -1 and col ~= -1 then
					local gridID = guiGridListGetItemText(activeList, row, 1)
					if triggerServerEvent("interiorManager:delint", localPlayer, localPlayer, gridID) then
						-- closeIntManager()
						-- triggerServerEvent("interiorManager:openit", localPlayer, localPlayer)
					end
				else
					guiSetText(gWin, "Necesitas seleccionar un interior de la lista a continuación primero.")
				end
			end
		end
	end, false)

addEventHandler("onClientGUIClick", bToggleInt,
	function(button)
		if button == "left" then
			local row, col = -1, -1
			local activeList = getListFromActiveTab(intsTabPanel)
			if activeList then
				row, col = guiGridListGetSelectedItem(activeList)
				if row ~= -1 and col ~= -1 then
					local gridID = guiGridListGetItemText(activeList, row, 1)
					if triggerServerEvent("interiorManager:disableInt", localPlayer, localPlayer, gridID) then
						-- closeIntManager()
						-- triggerServerEvent("interiorManager:openit", localPlayer, localPlayer)
					end
				else
					guiSetText(gWin, "Necesitas seleccionar un interior de la lista a continuación primero.")
				end
			end
		end
	end, false)

addEventHandler("onClientGUIClick", bGotoInt,
	function(button)
		if button == "left" then
			local row, col = -1, -1
			local activeList = getListFromActiveTab(intsTabPanel)
			if activeList then
				row, col = guiGridListGetSelectedItem(activeList)
				if row ~= -1 and col ~= -1 then
					local gridID = guiGridListGetItemText(activeList, row, 1)
					if triggerServerEvent("interiorManager:gotoInt", localPlayer, localPlayer, gridID) then
						-- closeIntManager()
						-- triggerServerEvent("interiorManager:openit", localPlayer, localPlayer)
					end
				else
					guiSetText(gWin, "Necesitas seleccionar un interior de la lista a continuación primero.")
				end
			end
		end
	end, false)

addEventHandler("onClientGUIClick", bRestoreInt,
	function(button)
		if button == "left" then
			local row, col = -1, -1
			local activeList = getListFromActiveTab(intsTabPanel)
			if activeList then
				row, col = guiGridListGetSelectedItem(activeList)
				if row ~= -1 and col ~= -1 then
					local gridID = guiGridListGetItemText(activeList, row, 1)
					if triggerServerEvent("interiorManager:restoreInt", localPlayer, localPlayer, gridID) then
						-- closeIntManager()
						-- triggerServerEvent("interiorManager:openit", localPlayer, localPlayer)
					end
				else
					guiSetText(gWin, "Necesitas seleccionar un interior de la lista a continuación primero.")
				end
			end
		end 
      end, false)
                    
addEventHandler("onClientGUIClick", bRemoveInt,
	function(button)
		if button == "left" then
			local row, col = -1, -1
			local activeList = getListFromActiveTab(intsTabPanel)
			if activeList then
				local row, col = guiGridListGetSelectedItem(activeList)
				if row ~= -1 and col ~= -1 then
					local gridID = guiGridListGetItemText(activeList, row, 1)
					if triggerServerEvent("interiorManager:removeInt", localPlayer, localPlayer, gridID) then
						-- cerrarIntManager()
						-- triggerServerEvent("interiorManager:openit", localPlayer, localPlayer)
					end
				else
					guiSetText(gWin, "Necesitas seleccionar un interior de la lista de abajo primero.")
				end
			end
		end
	end,
false)

addEventHandler("onClientGUIClick", bForceSell,
	function(button)
		if button == "left" then
			local row, col = -1, -1
			local activeList = getListFromActiveTab(intsTabPanel)
			if activeList then
				local row, col = guiGridListGetSelectedItem(activeList)
				if row ~= -1 and col ~= -1 then
					local gridID = guiGridListGetItemText(activeList, row, 1)
					if triggerServerEvent("interiorManager:forceSellInt", localPlayer, localPlayer, gridID) then
						-- cerrarIntManager()
						-- triggerServerEvent("interiorManager:openit", localPlayer, localPlayer)
					end
				else
					guiSetText(gWin, "Necesitas seleccionar un interior de la lista de abajo primero.")
				end
			end
		end
	end,
false)

addEventHandler("onClientGUIClick", bAdminNote,
	function(button)
		if button == "left" then
			local row, col = -1, -1
			local activeList = getListFromActiveTab(intsTabPanel)
			if activeList then
				local row, col = guiGridListGetSelectedItem(activeList)
				if row ~= -1 and col ~= -1 then
					local gridID = guiGridListGetItemText(activeList, row, 1)
					if triggerServerEvent("interiorManager:openAdminNote", localPlayer, localPlayer, gridID) then
						-- guiGridListRemoveRow(activeList, row)
					end
				else
					guiSetText(gWin, "Necesitas seleccionar un interior de la lista de abajo primero.")
				end
			end
		end
	end,
false)

function fetchSearchResults(interiorsResultList)
	if interiorsResultList then
		local i = 6
		guiGridListClear(targetList[i])
		local activeList, index = getListFromActiveTab(intsTabPanel)
		if index ~= i then
			guiSetSelectedTab(intsTabPanel, targetTab[i])
		end
		for _, record in ipairs(interiorsResultList) do
			local row = guiGridListAddRow(targetList[i])
			guiGridListSetItemText(targetList[i], row, colID[i], record[1] or "", false, true)
			guiGridListSetItemText(targetList[i], row, colType[i], intTypeName(record[2]), false, false)
			guiGridListSetItemText(targetList[i], row, colName[i], record[3] or "", false, false)
			guiGridListSetItemText(targetList[i], row, colPrice[i], record[4], false, true)
			guiGridListSetItemText(targetList[i], row, colOwner[i], charName(record[5])..cked(record[7])..accountName(record[6])..(record[20] or ""), false, false)
			local lastUsed, isInteriorInactive = formartDays(record[8])
			guiGridListSetItemText(targetList[i], row, colLastUsed[i], lastUsed, false, false)
			guiGridListSetItemText(targetList[i], row, colAddress[i], record[21] or "", false, false) --MS: Añadido para agregar la dirección a los resultados de búsqueda
			guiGridListSetItemText(targetList[i], row, colLocked[i], record[9] == "0" and "Desbloqueado" or "Bloqueado", false, false)
			guiGridListSetItemText(targetList[i], row, colSupplies[i], record[10] or "", false, false)
			guiGridListSetItemText(targetList[i], row, colSafeInstalled[i], record[11] and "Sí" or "No", false, false)
			guiGridListSetItemText(targetList[i], row, colDisabled[i], record[12] == "1" and "Sí" or "No", false, false)
			guiGridListSetItemText(targetList[i], row, colDeleted[i], record[13] == "0" and "No" or "por "..record[13], false, false)
			guiGridListSetItemText(targetList[i], row, colCreatedBy[i], record[16] or "", false, false)
			guiGridListSetItemText(targetList[i], row, colCreatedDate[i], record[15] or "", false, false)
			guiGridListSetItemText(targetList[i], row, colAdminNote[i], record[14] or "", false, false)
		end
	end
end
addEvent("interiorManager:FetchSearchResults", true)
addEventHandler("interiorManager:FetchSearchResults", localPlayer, fetchSearchResults)
        end
    end
addEvent("createIntManagerWindow", true)
addEventHandler("createIntManagerWindow", localPlayer, createIntManagerWindow)

function formartDays(days)
	if not days then
	return "Desconocido", false
elseif tonumber(days) == 0 then
	return "Hoy", false
elseif tonumber(days) >= 14 then
	return days.." días atrás (inactivo)", true
else
	return days.." días atrás", false
 end
end

function intTypeName(intType)
	local intTypeName = "Desconocido"
	if intType == "0" then
		intTypeName = "Casa"
	elseif intType == "1" then
		intTypeName = "Negocio"
	elseif intType == "2" then
		intTypeName = "Gobierno"
	elseif intType == "3" then
		intTypeName = "Alquilable"
	end
	return intTypeName
end

function cked(ckStatus)
	local cked = ""
	if ckStatus == "1" then
		cked = " - CKed"
	end
	return cked
end

function charName(name)
	local charName = ""
	if name then
		charName = name:gsub("_", " ")
	end
	return charName
end

function accountName(id)
	local accountName = ""
	if id then
		local name = exports.cache:getUsernameFromId(id)
		if name then
			accountName = " ("..name..")"
		end
	end
	return accountName
end

function closeIntManager()
	if gWin then
		removeEventHandler("onClientGUIClick", root, singleClickedGate)
		destroyElement(gWin)
		gWin = nil
		if wInteriorSearch then
			destroyElement(wInteriorSearch)
			wInteriorSearch = nil
		end
		showCursor(false)
		guiSetInputEnabled(false)
		intsTabPanel = nil
	end
end

function singleClickedGate()
	if source == bClose then
		closeIntManager()
	end
end

local notes = {}
local bAddNote = nil
local gAdminNote = nil
local newNoteLabel, newNoteMemo = nil
local currentNote = nil

function drawAdminNotes(tabAdminNote)
	if tabAdminNote and isElement(tabAdminNote) then
		cleanAllNotesGUI()
		guiSetText(bAddNote, "AGREGAR NUEVA NOTA")
		gAdminNote = guiCreateGridList(0,0,1,1,true,tabAdminNote)
		local note_colDate = guiGridListAddColumn(gAdminNote,"Fecha",0.25)
		local note_colNote = guiGridListAddColumn(gAdminNote,"Contenido",0.5)
		local note_colCreator = guiGridListAddColumn(gAdminNote,"Creador",0.1)
		local note_colNoteId = guiGridListAddColumn(gAdminNote,"ID de Nota",0.1)
		for i, note in ipairs(notes) do
			local row = guiGridListAddRow(gAdminNote)
			guiGridListSetItemText(gAdminNote, row, note_colDate, note.date , false, true)
			guiGridListSetItemText(gAdminNote, row, note_colNote, note.note, false, false)
			guiGridListSetItemText(gAdminNote, row, note_colCreator, note.creatorname, false, false)
			guiGridListSetItemText(gAdminNote, row, note_colNoteId, note.id, false, false)
		end
		addEventHandler("onClientGUIDoubleClick", gAdminNote, function (button, state)
			if source == gAdminNote then
				local row, col = guiGridListGetSelectedItem( source )
				if row ~= -1 and col ~= -1 then
					local noteId = guiGridListGetItemText( source , row, 4 )
					drawNewNote(tabAdminNote, #notes<1, noteId, button == "left")
				end
			end
		end)
	end
end

function drawNewNote(tabAdminNote, isNotesEmpty, noteId, editExiting)
	if tabAdminNote and isElement(tabAdminNote) then
		cleanAllNotesGUI()
		guiSetText(bAddNote, "MOSTRAR NOTAS")
		local margin = 0.01
		local textH = 0.1
		local text = "Puedes crear una nueva entrada de nota a continuación:"
		if noteId then
			currentNote = getNoteFromId(noteId)
			if editExiting then
				text = "Editando nota #" .. noteId .. " por " .. currentNote.creatorname .. ". El creador de esta nota será transferido a ti al finalizar:"
				currentNote.edit = true
			else
				text = "Visualizando nota #" .. noteId .. " por " .. currentNote.creatorname .. ". Para editar, haz doble clic IZQUIERDO en su lugar."
			end
		elseif isNotesEmpty then
			text = "No se encontró ninguna nota en este interior. " .. text
		end
		local curMemo = currentNote and currentNote.note or nil
		newNoteLabel = guiCreateLabel(margin, margin*2, 1-margin*2, textH, text, true, tabAdminNote)
		newNoteMemo = guiCreateMemo(margin, margin*2+textH, 1-margin*2, 0.85, curMemo or "", true, tabAdminNote)
		if currentNote and not currentNote.edit then
			guiMemoSetReadOnly(newNoteMemo, true)
		end
	end
end

function getNoteFromId(id)
	for i, note in pairs(notes) do
		if tonumber(note.id) == tonumber(id) then
			return note
		end
	end
end

function cleanAllNotesGUI()
	if newNoteLabel and isElement(newNoteLabel) then destroyElement(newNoteLabel) newNoteLabel = nil destroyElement(newNoteMemo) newNoteMemo = nil end
	if gAdminNote and isElement(gAdminNote) then destroyElement(gAdminNote) gAdminNote = nil end
	currentNote = nil
end

function createCheckIntWindow(result, adminTitle, history, notes1, players)
	if checkIntWindow then
		closeCheckIntWindow()
	end
	showCursor(true)
	guiSetInputEnabled(true)
	notes = notes1
	checkIntWindow = guiCreateWindow(sx/2-300, sy/2-233, 600, 466, "Administrador de Interiores - Nota Administrativa - " .. adminTitle .. " " .. getElementData(localPlayer, "account:username"), false)
	guiWindowSetSizable(checkIntWindow, false)
	local lIntNameID = guiCreateLabel(12, 27, 365, 17, "Nombre/ID del Interior: ", false, checkIntWindow)
	local lOwner = guiCreateLabel(12, 44, 365, 17, "Propietario: ", false, checkIntWindow)
	local lLastUsed = guiCreateLabel(12, 112, 163, 17, "Último Uso: ", false, checkIntWindow)
	local lLocked = guiCreateLabel(372, 61, 163, 17, "Bloqueado: ", false, checkIntWindow)
	--local lSupplies = guiCreateLabel(372, 95, 163, 17, "Suministros: ", false, checkIntWindow) Ya no está en uso, puede ser reutilizado
	local lDeleted = guiCreateLabel(372, 27, 163, 17, "Eliminado: ", false, checkIntWindow)
	local lPrice = guiCreateLabel(12, 78, 163, 17, "Precio: ", false, checkIntWindow)
	local lType = guiCreateLabel(12, 61, 163, 17, "Tipo: ", false, checkIntWindow)
	local lDisabled = guiCreateLabel(372, 44, 163, 17, "Desactivado: ", false, checkIntWindow)
	local lHasSafe = guiCreateLabel(372, 78, 163, 17, "Tiene Caja Fuerte: ", false, checkIntWindow)
	local lCreateDate = guiCreateLabel(372, 112, 200, 17, "Fecha de Creación: ", false, checkIntWindow)
	local lCreateBy = guiCreateLabel(372, 129, 200, 17, "Creado Por: ", false, checkIntWindow)
	local lAddress = guiCreateLabel(12, 95, 365, 17, "Dirección: ", false, checkIntWindow) -- MS: Cambiado de lLocation a lAddress (Ubicación añadida al final de la dirección)
	--local lLocation = guiCreateLabel(12, 95, 163, 17, "Ubicación: ", false, checkIntWindow)
	local lToken = guiCreateLabel(372, 146, 365, 17, "Token Usado: ", false, checkIntWindow)
	local lAdminNote = guiCreateLabel(12, 133, 80, 17, "Nota Administrativa: ", false, checkIntWindow)
	guiSetFont(lAdminNote, "default-bold-small")
	local checkIntTabPanel = guiCreateTabPanel(12, 156, 576, 269, false, checkIntWindow)
	local tabAdminNote = guiCreateTab("Nota Administrativa", checkIntTabPanel)
	local bCopyAdminInfo = guiCreateButton(110, 133, 220, 20, "Copiar Tu Nombre Administrador & Fecha Actual", false, checkIntWindow)

	local tabHistory = guiCreateTab("Historial", checkIntTabPanel)
	local gHistory = guiCreateGridList(0, 0, 1, 1, true, tabHistory)
	local colDate = guiGridListAddColumn(gHistory, "Fecha", 0.25)
	local colAction = guiGridListAddColumn(gHistory, "Acción", 0.5)
	local colActor = guiGridListAddColumn(gHistory, "Actor", 0.1)
	local colLogID = guiGridListAddColumn(gHistory, "Entrada de Registro", 0.1)
	
	local tabPlayers = guiCreateTab("Jugadores", checkIntTabPanel)
	local gPlayers = guiCreateGridList(0, 0, 1, 1, true, tabPlayers)
	local colCharacter = guiGridListAddColumn(gPlayers, "Personaje", 0.35)
	local colAccount = guiGridListAddColumn(gPlayers, "Cuenta", 0.35)
	local colLogged = guiGridListAddColumn(gPlayers, "Última vez visto", 0.25)
	
	for i, v in ipairs(players) do
		guiGridListAddRow(gPlayers, v[2]:gsub("_", " "), v[1], v[3])
	end
	
	--local district = getZoneName ( result[1][19], result[1][20], result[1][21], false ) .. ", " .. getZoneName ( result[1][19], result[1][20], result[1][21], true ) --MS: Añadido, ya que la ubicación ni siquiera tenía nada para configurarla en primer lugar.

	--fetching shit
	guiSetText(lIntNameID, "Nombre/ID del Interior: ("..result[1][1]..") "..result[1][3])
	guiSetText(lOwner, "Propietario: "..charName(result[1][5])..cked(result[1][7])..accountName(result[1][6])..(result[1][22] or ""))
	guiSetText(lLastUsed, "Último Uso: "..formartDays(result[1][8]))
	guiSetText(lLocked, "Bloqueado: "..(result[1][9] == "0" and "Desbloqueado" or "Bloqueado"))
	--guiSetText(lSupplies, "Suministros: "..result[1][10] or "") Ya no está en uso debido a la actualización de suministro en JSON
	guiSetText(lDeleted, "Eliminado: "..(result[1][15] == "0" and "No" or " por "..result[1][15]))
	guiSetText(lPrice, "Precio: "..exports["global"]:getCurrencyCharacter()..""..result[1][4] or "")
	guiSetText(lType, "Tipo: "..intTypeName(result[1][2]) or "")
	guiSetText(lDisabled, "Desactivado: "..(result[1][12] == "1" and "Sí" or "No"))
	guiSetText(lHasSafe, "Tiene Caja Fuerte: "..(result[1][11] and "Sí" or "No"))
	guiSetText(lCreateDate, "Fecha de Creación: "..(result[1][17] or ""))
	guiSetText(lCreateBy, "Creado Por: "..(result[1][18] or ""))
	guiSetText(lToken, "Token Usado: " .. (result[1][23] == "1" and "Sí" or "No"))
	guiSetText(lAddress, "Dirección: "..((result[1][23] and result[1][24]) or "")) --MS: Estableciendo el texto de dirección + texto de ubicación en él

	-- Fetching history
	if history then
		for _, h in ipairs(history) do
			local row = guiGridListAddRow(gHistory)
			guiGridListSetItemText(gHistory, row, colDate, h[1] or "N/A", false, true)
			guiGridListSetItemText(gHistory, row, colAction, h[2] or "N/A", false, false)
			guiGridListSetItemText(gHistory, row, colActor, h[3] or "N/A", false, false)
			guiGridListSetItemText(gHistory, row, colLogID, h[4] or "N/A", false, false)
		end
		-- guiGridListAutoSizeColumn ( gHistory, 1 )
		-- guiGridListAutoSizeColumn ( gHistory, 2 )
		-- guiGridListAutoSizeColumn ( gHistory, 3 )
		-- guiGridListAutoSizeColumn ( gHistory, 4 )
	end

	bAddNote = guiCreateButton(212+100,430,90,28,"ADD NEW NOTE",false,checkIntWindow)
		guiSetFont(bAddNote,"default-bold-small")
	addEventHandler( "onClientGUIClick", bAddNote,
		function( button )
			if button == "left" then
				if guiGetText(bAddNote) == "ADD NEW NOTE" then
					drawNewNote(tabAdminNote, #notes<1)
				else
					drawAdminNotes(tabAdminNote)
				end
			end
		end,
	false)
	if notes and #notes>0 then
		drawAdminNotes(tabAdminNote, notes)
	else
		drawNewNote(tabAdminNote, #notes<1)
	end



	local bToggleInt1 = guiCreateButton(212,430,90,28,"TOGGLE INT",false,checkIntWindow)
		guiSetFont(bToggleInt1,"default-bold-small")
	addEventHandler( "onClientGUIClick", bToggleInt1,
		function( button )
			if button == "left" then
				triggerServerEvent("interiorManager:disableInt", localPlayer, localPlayer, result[1][1])
			end
		end,
	false)

	--local bGotoSafe = guiCreateButton(312,430,90,28,"GO TO SAFE",false,checkIntWindow)
		--guiSetFont(bGotoSafe,"default-bold-small")
		--guiSetEnabled(bGotoSafe, false)

	local bGotoInt1, bRestoreInt1, bDelInt1 = nil
	if result[1][15] ~= "0" then --deleted
		bRestoreInt1 = guiCreateButton(12,430,90,28,"RESTORE INT",false,checkIntWindow)
		guiSetFont(bRestoreInt1,"default-bold-small")
		addEventHandler( "onClientGUIClick", bRestoreInt1,
			function( button )
				if button == "left" then
					if triggerServerEvent("interiorManager:restoreInt", localPlayer, localPlayer, result[1][1]) then
						--setTimer(function ()
							triggerServerEvent("interiorManager:checkint", localPlayer, localPlayer, "checkint", result[1][1])
						--end, 50, 1)
					end
				end
			end,
		false)
		bRemoveInt1 = guiCreateButton(112,430,90,28,"REMOVE INT",false,checkIntWindow)
		guiSetFont(bRemoveInt1,"default-bold-small")
		addEventHandler( "onClientGUIClick", bRemoveInt1,
			function( button )
				if button == "left" then
					if triggerServerEvent("interiorManager:removeInt", localPlayer, localPlayer, result[1][1]) then
						closeCheckIntWindow()
					end
				end
			end,
		false)
		if exports["integration"]:getAdminLevel(arrayPlayer) < 6 then
			guiSetEnabled(bRemoveInt1, false)
		end
		guiSetEnabled(bToggleInt1, false)
	else
		bGotoInt1 = guiCreateButton(12,430,90,28,"GO TO INT",false,checkIntWindow)
		guiSetFont(bGotoInt1,"default-bold-small")
		addEventHandler( "onClientGUIClick", bGotoInt1,
			function( button )
				if button == "left" then
					triggerServerEvent("interiorManager:gotoInt", localPlayer, localPlayer, result[1][1])
				end
			end,
		false)
		bDelInt1 = guiCreateButton(112,430,90,28,"DEL INT",false,checkIntWindow)
		guiSetFont(bDelInt1,"default-bold-small")
		addEventHandler( "onClientGUIClick", bDelInt1,
			function( button )
				if button == "left" then
					if triggerServerEvent("interiorManager:delint", localPlayer, localPlayer, result[1][1]) then
						triggerServerEvent("interiorManager:checkint", localPlayer, localPlayer, "checkint", result[1][1])
					end
				end
			end,
		false)
	end

	if result[1][11] then --if has safe
		--guiSetEnabled(bGotoSafe, true)
	end

	local bSave = guiCreateButton(412,430,90,28,"SAVE",false,checkIntWindow)
		guiSetFont(bSave,"default-bold-small")
	local bClose = guiCreateButton(509,430,79,28,"CLOSE",false,checkIntWindow)
		guiSetFont(bClose,"default-bold-small")

	addEventHandler( "onClientGUIClick", bClose,
		function( button )
			if button == "left" then
				closeCheckIntWindow()
			end
		end,
	false)

	addEventHandler( "onClientGUIClick", bCopyAdminInfo,
		function( button )
			if button == "left" then
				local time = getRealTime()
				local date = time.monthday
				local month = time.month+1
				local year = time.year+1900
				local adminUsername = getElementData( localPlayer, "account:username" )
				local content = " ("..adminTitle.." "..adminUsername.." on "..date.."/"..month.."/"..year..")"
				if setClipboard(content) then
					guiSetText(checkIntWindow, "Copied: '"..content.."'")
				end
			end
		end,
	false)

	addEventHandler( "onClientGUIClick", bSave,
		function( button )
			if button == "left" then
				--if triggerServerEvent("interiorManager:saveAdminNote", localPlayer, localPlayer, guiGetText(mAdminNote),result[1][1] ) then
				--	outputChatBox("Admin Note on '("..result[1][1]..") "..result[1][3].."' has been successfully saved!", 0,255,0)
				--end
				local noteMemo = nil
				if newNoteMemo and isElement(newNoteMemo) then
					noteMemo = guiGetText(newNoteMemo) or nil
				end
				if noteMemo == "" or noteMemo == "\n" then
					noteMemo = nil
				end
				if noteMemo or (currentNote and currentNote.edit and currentNote.note~=noteMemo) then
					triggerServerEvent("interiorManager:saveAdminNote", localPlayer, result[1][1] , noteMemo, currentNote and currentNote.id)
					exports.global:playSoundSuccess()
					closeCheckIntWindow()
				else
					outputChatBox("Nothing to save.")
				end
			end
		end,
	false)
end
addEvent("createCheckIntWindow", true)
addEventHandler("createCheckIntWindow", localPlayer, createCheckIntWindow)

function closeCheckIntWindow()
	if checkIntWindow then
		destroyElement(checkIntWindow)
		checkIntWindow = nil
		showCursor(false)
		guiSetInputEnabled(false)
		cleanAllNotesGUI()
	end
end
