local actual_block = nil
local IFP = {
	-- Nombre del bloque especificado en animations.xml, ruta al archivo ifp.
	[1] = { blockName = "OWL", path = "custom/owl.ifp" },
    [2] = { blockName = "GANGSS", path = "custom/gangss.ifp" },
}
ani_all = {}

function xmlToTable(xmlFile, index)
	local xml = getResourceConfig(xmlFile)
	if not xml then
		return false
	end
	local result
	if index then
		result = dumpXMLToTable(xmlFindChild(xml, "group", index), "anim")
	else
		result = dumpXMLToTable(xml, "group")
	end
	
	xmlUnloadFile(xml)
	return result
end

function dumpXMLToTable(parentNode, key)
	local results = {}
	local i = 0
	local groupNode = xmlFindChild(parentNode, key, i)
	while groupNode do
		local group = {'group', name=xmlNodeGetAttribute(groupNode, 'name'), index=i}
		table.insert(results, group)
		i = i + 1
		groupNode = xmlFindChild(parentNode, key, i)
	end
	return results
end

function ani_start()
	local width, height = guiGetScreenSize()
	ani_window = guiCreateWindow(width-560, height-(height/2), 550, 312, "Animaciones", false)
	guiWindowSetSizable(ani_window, false)

	ani_tab_panel = guiCreateTabPanel(10, 27, 530, 275, false, ani_window)

	ani_tab_all = guiCreateTab("Todos", ani_tab_panel)
		ani_grid = guiCreateGridList(7, 8, 513, 193, false, ani_tab_all)
		guiGridListSetSortingEnabled(ani_grid, false)
		
			addEventHandler("onClientGUIDoubleClick", ani_grid, ani_animation, false)
		
			guiGridListAddColumn(ani_grid, "", 0.9)
		
		ani_loop = guiCreateCheckBox(10, 221, 104, 15, "Repetir", false, false, ani_tab_all)

		ani_button = guiCreateButton(119, 221, 93, 21, "Iniciar", false, ani_tab_all)
			addEventHandler("onClientGUIClick", ani_button, ani_animation, false)
			
		ani_add_favourites = guiCreateButton(222, 221, 93, 21, "Favorito", false, ani_tab_all)
			addEventHandler("onClientGUIClick", ani_add_favourites, ani_add, false)
		
		ani_close = guiCreateButton(325, 221, 93, 21, "Cerrar", false, ani_tab_all)
			addEventHandler("onClientGUIClick", ani_close, ani_zamknij, false)

	ani_tab_favourites = guiCreateTab("Favoritos", ani_tab_panel)
		addEventHandler("onClientGUITabSwitched", ani_tab_favourites, ani_getfavourites)
		ani_grid_fav = guiCreateGridList(7, 8, 513, 193, false, ani_tab_favourites)
		guiGridListSetSortingEnabled(ani_grid_fav, false)
		
			guiGridListAddColumn(ani_grid_fav, "Bloque", 0.3)
			guiGridListAddColumn(ani_grid_fav, "Animación", 0.4)
			guiGridListAddColumn(ani_grid_fav, "Comando", 0.25)
			addEventHandler("onClientGUIDoubleClick", ani_grid_fav, ani_animation, false)
		
		ani_loop_fav = guiCreateCheckBox(10, 221, 104, 15, "Repetir", false, false, ani_tab_favourites)

		ani_button_fav = guiCreateButton(119, 221, 93, 21, "Iniciar", false, ani_tab_favourites)
			addEventHandler("onClientGUIClick", ani_button_fav, ani_animation, false)
			
		ani_add_favourites_fav = guiCreateButton(222, 221, 93, 21, "Eliminar", false, ani_tab_favourites)
			addEventHandler("onClientGUIClick", ani_add_favourites_fav, ani_del, false)
		
		ani_close_fav = guiCreateButton(325, 221, 93, 21, "Cerrar", false, ani_tab_favourites)
			addEventHandler("onClientGUIClick", ani_close_fav, ani_zamknij, false)

	guiSetVisible(ani_window, false)
	
	ani_getall()
	
	xmlFile = ani_loadfile()
	ani_aktualizuj(true)
end

function ani_loadfile()
	local file = xmlLoadFile("favourite.xml")
	if not file then
		file = xmlCreateFile("favourite.xml", "favourites")
	end
	
	xmlSaveFile(file)
	
	if xmlFindChild(file, "animation", 0) then
		local childrens = xmlNodeGetChildren(file)
		
		for key, node in pairs(childrens) do
			local anim = xmlNodeGetAttribute(node, "animation")
			local block = xmlNodeGetAttribute(node, "block")
			
			if not isAnimation(block, anim) then
				xmlDestroyNode(node)
				xmlSaveFile(file)
			end
		end
	end

	return file
end

function isAnimation(block, name)
	for key, value in pairs(ani_all) do
		if value.group == block and value.anim == name then
			return true
		end
	end
	return false
end

function ani_zamknij()
	if guiGetVisible(ani_window) then
		guiSetVisible(ani_window, false)
		showCursor(false)	
	end
end

function ani_otworz()
	if not guiGetVisible(ani_window) then
		guiSetVisible(ani_window, true)
		showCursor(true)
	end
end
	
function ani_add()
	local texto = guiGridListGetItemText(ani_grid, guiGridListGetSelectedItem(ani_grid), 1)
	if texto ~= "" then
		if texto ~= "..." then
			if actual_block and texto then
				if isAnimation(actual_block, texto) then
					local add_confirm_window = guiCreateWindow(648, 361, 296, 125, "Animaciones", false)
					guiWindowSetSizable(add_confirm_window, false)
					guiSetInputEnabled(true)

					local add_confirm_label = guiCreateLabel(11, 34, 270, 20, "Atajo de comando (deja en blanco para ninguno):", false, add_confirm_window)
					local add_confirm_edit = guiCreateEdit(10, 60, 276, 25, "", false, add_confirm_window)
					local add_confirm_back = guiCreateButton(11, 95, 108, 20, "Volver", false, add_confirm_window)
					local add_confirm_save = guiCreateButton(178, 95, 108, 20, "Guardar", false, add_confirm_window)
					
					addEventHandler("onClientGUIClick", add_confirm_window, function()
						if source == add_confirm_save then
							if string.match(guiGetText(add_confirm_edit), "%w") then
								local child = xmlCreateChild(xmlFile, "animation")
								
								xmlNodeSetAttribute(child, "block", actual_block)
								xmlNodeSetAttribute(child, "animation", texto)
								if guiGetText(add_confirm_edit) ~= "" then
									xmlNodeSetAttribute(child, "command", guiGetText(add_confirm_edit))
									outputChatBox("Puedes usar tu animación escribiendo /anim " .. guiGetText(add_confirm_edit) .. ".", 0, 255, 0)
								end
								
								xmlSaveFile(xmlFile)
								
								destroyElement(add_confirm_window)
								guiSetInputEnabled(false)
							else
								guiSetText(add_confirm_label, "¡Caracteres inválidos detectados!")
							end
						elseif source == add_confirm_back then
							destroyElement(add_confirm_window)
							guiSetInputEnabled(false)
						end
					end)
				end
			end
		end
	end
end


function ani_del()
	local seleccionado = guiGridListGetSelectedItem(ani_grid_fav)
	if seleccionado ~= -1 then
		local texto = guiGridListGetItemText(ani_grid_fav, seleccionado, 1)
		if texto ~= "" then
			if texto ~= "..." then
				local bloque = guiGridListGetItemText(ani_grid_fav, seleccionado, 1)
				local indice = tonumber(guiGridListGetItemData(ani_grid_fav, seleccionado, 1))
				local animacion = guiGridListGetItemText(ani_grid_fav, seleccionado, 2)
				
				if bloque and animacion then
					local nodo = xmlFindChild(xmlFile, "animation", indice-1)
					if nodo then
						xmlDestroyNode(nodo)
					end
					xmlSaveFile(xmlFile)
					ani_getfavourites()
				end
			end
		end
	end
end

function ani_getfavourites()
	if xmlFile then
		if guiGridListClear(ani_grid_fav) then
			for key, nodo in pairs(xmlNodeGetChildren(xmlFile)) do
				local bloque = xmlNodeGetAttribute(nodo, "block")
				local anim = xmlNodeGetAttribute(nodo, "animation")
				local comando = xmlNodeGetAttribute(nodo, "command") or "N/A"
			
				local fila = guiGridListAddRow(ani_grid_fav)
				guiGridListSetItemText(ani_grid_fav, fila, 1, tostring(bloque), false, false)
				guiGridListSetItemText(ani_grid_fav, fila, 2, tostring(anim), false, false)
				guiGridListSetItemData(ani_grid_fav, fila, 1, tostring(key))
				guiGridListSetItemText(ani_grid_fav, fila, 3, tostring(comando), false, false)
			end
		end
	end
end

function ani_animation()
	if source == ani_grid then
		local texto = guiGridListGetItemText(ani_grid, guiGridListGetSelectedItem(ani_grid), 1)
		if texto ~= "" then
			if texto == "..." then
				ani_aktualizuj(true)
				actual_block = nil
			else
				if guiGridListGetItemText(ani_grid, 0, 1) ~= "..." then
					actual_block = texto
					ani_aktualizuj(false, tonumber(guiGridListGetItemData(ani_grid, guiGridListGetSelectedItem(ani_grid), 1)))
				else
					if texto == "" then
						applyAnimation()
					else
						applyAnimation(actual_block, texto, guiCheckBoxGetSelected(ani_loop))
					end
				end
			end
		end
	else
		local bloque = guiGridListGetItemText(ani_grid_fav, guiGridListGetSelectedItem(ani_grid_fav), 1)
		local anim = guiGridListGetItemText(ani_grid_fav, guiGridListGetSelectedItem(ani_grid_fav), 2)
		if texto ~= "" then
			applyAnimation(bloque, anim, guiCheckBoxGetSelected(ani_loop_fav))
		end
	end
end

function ani_getall()
	for key, nodo in pairs(xmlToTable("animations.xml")) do
		for index, grupo in pairs(xmlToTable("animations.xml", nodo.index)) do
			table.insert(ani_all, { ["group"] = nodo.name, ["anim"] = grupo.name } )
		end
	end
end

function ani_aktualizuj(estado, index)
	if guiGridListClear(ani_grid) then
		if estado then
			for _, grupo in pairs(xmlToTable("animations.xml")) do
				local fila = guiGridListAddRow(ani_grid)
				guiGridListSetItemText(ani_grid, fila, 1, tostring(grupo["name"]), false, false)
				guiGridListSetItemData(ani_grid, fila, 1, tostring(grupo["index"]))
				guiGridListSetItemText(ani_grid, fila, 2, tostring(grupo["name"]), false, false)
			end
		else
			if index then
				local fila = guiGridListAddRow(ani_grid)
				guiGridListSetItemText(ani_grid, fila, 1, "...", false, false)
				
				for _, grupo in pairs(xmlToTable("animations.xml", index)) do
					local fila = guiGridListAddRow(ani_grid)
					guiGridListSetItemText(ani_grid, fila, 1, tostring(grupo["name"]), false, false)
					guiGridListSetItemData(ani_grid, fila, 1, tostring(grupo["index"]))
				end
			end
		end
	end
end

function applyAnimation(bloque, anim, loop)
	for customAnimationBlockIndex, customAnimationBlock in ipairs(IFP) do 
		if (bloque == customAnimationBlock.blockName) then
			setPedAnimation(localPlayer, tostring(bloque), tostring(anim), 0, loop, true, true)
			triggerServerEvent("onCustomAnimationSet", resourceRoot, localPlayer, tostring(bloque), tostring(anim), loop)
			isLocalPlayerAnimating = true
		else
			triggerServerEvent("AnimationSet", localPlayer, tostring(bloque), tostring(anim), loop)
		end
	end
end

function ani_init()
	if not guiGetVisible(ani_window) then
		ani_otworz()
	else
		ani_zamknij()
	end
end
addCommandHandler("animselect", ani_init)

function ani_stop()
	applyAnimation()
end
addCommandHandler("animstop", ani_stop)

addEventHandler("onClientResourceStart", getResourceRootElement(getThisResource()), ani_start)

function commandAnimation(comando, atajo)
	if not atajo then
		outputChatBox("Sintaxis: /" .. comando .. " [atajo de animación]", 255, 215, 0)
		outputChatBox("Para asignar atajos de animación, usa /animselect.", 255, 215, 0)
	else
		if xmlFile then
			for key, nodo in pairs(xmlNodeGetChildren(xmlFile)) do
				if xmlNodeGetAttribute(nodo, "command") and string.lower(xmlNodeGetAttribute(nodo, "command")) == string.lower(atajo) then
					local bloque = xmlNodeGetAttribute(nodo, "block")
					local anim = xmlNodeGetAttribute(nodo, "animation")
					if isAnimation(bloque, anim) then
						applyAnimation(bloque, anim, false)
					end
				end
			end
		end
	end
end
addCommandHandler("anim", commandAnimation)

function loadCustomAnimations()
	for customAnimationBlockIndex, customAnimationBlock in ipairs(IFP) do 
		local ifp = engineLoadIFP(customAnimationBlock.path, customAnimationBlock.blockName)
		if not ifp then
			outputDebugString("Error al cargar '"..customAnimationBlock.path.."'")
		end
	end
	triggerServerEvent("onCustomAnimationSyncRequest", resourceRoot, localPlayer)
end
addEventHandler("onClientResourceStart", getResourceRootElement(getThisResource()), loadCustomAnimations)

addEvent("onClientCustomAnimationSyncRequest", true)
addEventHandler("onClientCustomAnimationSyncRequest", root,
    function(playerAnimations)
        for player, anims in pairs(playerAnimations) do 
            if isElement(player) then 
                if anims.current then 
                    setPedAnimation(player, anims.current[1], anims.current[2]) 
                end
                if anims.replacedPedBlock then 
                    ReplacePedBlockAnimations(player, anims.replacedPedBlock)
                end
            end
        end 
    end 
)

addEvent("onClientCustomAnimationSet", true)
addEventHandler("onClientCustomAnimationSet", root,
	function(blockName, animationName, loop)
        if source == localPlayer then return end
        if blockName == false then 
            setPedAnimation(source, false)
            return
        end 
		setPedAnimation(source, blockName, animationName, 0, loop, true, true)
    end 
)

addEvent("onClientCustomAnimationReplace", true)
addEventHandler("onClientCustomAnimationReplace", root,
    function(ifpIndex)
        if source == localPlayer then return end
        ReplacePedBlockAnimations(source, ifpIndex)
    end 
)

addEvent("onClientCustomAnimationRestore", true)
addEventHandler("onClientCustomAnimationRestore", root,
    function(blockName)
        if source == localPlayer then return end
        engineRestoreAnimation(source, blockName)
    end 
)

setTimer(
    function()
        if isLocalPlayerAnimating then 
            if not getPedAnimation(localPlayer) then
                isLocalPlayerAnimating = false
                triggerServerEvent("onCustomAnimationStop", resourceRoot, localPlayer)
            end
        end
    end, 100, 0
)
