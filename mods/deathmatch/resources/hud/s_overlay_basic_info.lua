function showStats(elJugador, nombreComando, nombreJugadorObjetivo)
	if getElementData(elJugador, "loggedin") ~= 1 then
		outputChatBox("No has iniciado sesión.", elJugador, 255, 0, 0)
		return
	end

	local mostrarJugador = elJugador
	if exports.integration:isPlayerTrialAdmin(elJugador) and nombreJugadorObjetivo then
		jugadorObjetivo = exports.global:findPlayerByPartialNick(elJugador, nombreJugadorObjetivo)
		if jugadorObjetivo then
			if getElementData(jugadorObjetivo, "loggedin") == 1 then
				elJugador = jugadorObjetivo
			else
				outputChatBox("El jugador no ha iniciado sesión.", mostrarJugador, 255, 0, 0)
				return
			end
		else
			return
		end
	end
	
	local estaSuperposicionDesactivada = getElementData(mostrarJugador, "hud:isOverlayDisabled")
	-- LICENCIAS
	local licenciaCoche = getElementData(elJugador, "license.car")
	local licenciaMoto = getElementData(elJugador, "license.bike")
	local licenciaBarco = getElementData(elJugador, "license.boat")
	local licenciaPiloto = exports.mdc:getPlayerPilotLicenses(elJugador) or {}
	local licenciaPesca = getElementData(elJugador, "license.fish")
	local licenciaArma1 = getElementData(elJugador, "license.gun")
	local licenciaArma2 = getElementData(elJugador, "license.gun2")
	
	if licenciaCoche == 1 then
		licenciaCoche = "Sí"
	elseif licenciaCoche == 3 then
		licenciaCoche = "Examen teórico aprobado"
	else
		licenciaCoche = "No"
	end
	
	if licenciaMoto == 1 then
		licenciaMoto = "Sí"
	elseif licenciaMoto == 3 then
		licenciaMoto = "Examen teórico aprobado"
	else
		licenciaMoto = "No"
	end
	
	if licenciaBarco == 1 then
		licenciaBarco = "Sí"
	else
		licenciaBarco = "No"
	end
	
	local textoLicenciasPiloto = ""
	local maxMostrar = 5
	local numAgregado = 0
	local numDesbordamiento = 0
	local typeratings = 0
	
	for k,v in ipairs(licenciaPiloto) do
		local idLicencia = v[1]
		local valorLicencia = v[2]
		local nombreLicencia = v[3]
		
		if idLicencia == 7 then -- si es typerating
			if valorLicencia then
				typeratings = typeratings + 1
			end
		else
			if numAgregado >= maxMostrar then
				numDesbordamiento = numDesbordamiento + 1
			else
				if numAgregado == 0 then
					textoLicenciasPiloto = textoLicenciasPiloto .. tostring(nombreLicencia)
				else
					textoLicenciasPiloto = textoLicenciasPiloto .. ", " .. tostring(nombreLicencia)
				end
				numAgregado = numAgregado + 1
			end
		end
	end
	
	if numAgregado == 0 then
		textoLicenciasPiloto = "No"
	else
		if numDesbordamiento > 0 then
			textoLicenciasPiloto = textoLicenciasPiloto .. " (+" .. tostring(numDesbordamiento + typeratings) .. ")"
		else
			if typeratings > 0 then
				textoLicenciasPiloto = textoLicenciasPiloto .. " (+" .. tostring(typeratings) .. ")"
			else
				textoLicenciasPiloto = textoLicenciasPiloto .. "."
			end
		end
	end
	
	if licenciaPesca == 1 then
		licenciaPesca = "Sí"
	else
		licenciaPesca = "No"
	end
	
	if licenciaArma1 == 1 then
		licenciaArma1 = "Sí"
	else
		licenciaArma1 = "No"
	end
	
	if licenciaArma2 == 1 then
		licenciaArma2 = "Sí"
	else
		licenciaArma2 = "No"
	end
	
	-- VEHÍCULOS
	local idDB = tonumber(getElementData(elJugador, "dbid"))
	local idsCoches = ""
	local numCoches = 0
	local mostrarCoches = ""
	
	for key, value in ipairs(exports.pool:getPoolElementsByType("vehicle")) do
		local propietario = tonumber(getElementData(value, "owner"))

		if propietario and propietario == idDB then
			local id = getElementData(value, "dbid")
			idsCoches = idsCoches .. id .. ", "
			numCoches = numCoches + 1
			exports.anticheat:changeProtectedElementDataEx(value, "owner_last_login", exports.datetime:now(), true)
		end
	end
	
	mostrarCoches = numCoches .. "/" .. getElementData(elJugador, "maxvehicles")

	-- PROPIEDADES
	local propiedades = ""
	local numPropiedades = 0
	
	for key, value in ipairs(getElementsByType("interior")) do
		local estado = getElementData(value, "status")
		
		if estado.owner and estado.owner == idDB and getElementData(value, "name") then
			local id = getElementData(value, "dbid")
			propiedades = propiedades .. id .. ", "
			numPropiedades = numPropiedades + 1
			exports.anticheat:changeProtectedElementDataEx(value, "owner_last_login", exports.datetime:now(), true)
		end
	end

	local caracterMoneda = exports["global"]:getCurrencyCharacter()
	if (propiedades == "") then propiedades = "Ninguna.  " end
	if (idsCoches == "") then idsCoches = "Ninguno.  " end
	
	-- INFORMACIÓN RECUPERADA
	local horasJugadas = getElementData(elJugador, "hoursplayed")
	local info = {}
	
	if estaSuperposicionDesactivada then
		outputChatBox(getPlayerName(elJugador):gsub("_", " "), mostrarJugador , 255, 194, 14)
		outputChatBox(" Licencia de Conducir: " .. licenciaCoche, mostrarJugador)
		outputChatBox(" Licencia de Motocicleta: " .. licenciaMoto, mostrarJugador)
		outputChatBox(" Licencia de Embarcación: " .. licenciaBarco, mostrarJugador)
		outputChatBox(" Licencia de Piloto: " .. textoLicenciasPiloto, mostrarJugador)
		outputChatBox(" Licencia de Armas Nivel 1: " .. licenciaArma1 , mostrarJugador)
		outputChatBox(" Licencia de Armas Nivel 2: " .. licenciaArma2 , mostrarJugador)
		outputChatBox(" Permiso de Pesca: " .. licenciaPesca, mostrarJugador)
		outputChatBox(" Vehículos (" .. mostrarCoches .. "): " .. string.sub(idsCoches, 1, string.len(idsCoches)-2) , mostrarJugador)
		outputChatBox(" Propiedades (" .. numPropiedades .. "/"..(getElementData(elJugador, "maxinteriors") or 10).."): " .. string.sub(propiedades, 1, string.len(propiedades)-2) , mostrarJugador)
		outputChatBox(" Tiempo jugado con este personaje: " .. horasJugadas .. " horas." , mostrarJugador)
		outputChatBox(" Idiomas: " , mostrarJugador)
	else
		info = {
			{getPlayerName(elJugador):gsub("_", " ")},
			{""},
			{" Fecha de Nacimiento: "..exports.global:getPlayerDoB(elJugador)},
			{" Licencia de Conducir: " .. licenciaCoche},
			{" Licencia de Motocicleta: " .. licenciaMoto},
			{" Licencia de Embarcación: " .. licenciaBarco},
			{" Licencia de Piloto: " .. textoLicenciasPiloto},
			{" Licencia de Armas Nivel 1: " .. licenciaArma1},
			{" Licencia de Armas Nivel 2: " .. licenciaArma2},
			{" Permiso de Pesca: " .. licenciaPesca},
			{" Vehículos (" .. mostrarCoches .. "): " .. string.sub(idsCoches, 1, string.len(idsCoches)-2)},
			{" Propiedades (" .. numPropiedades .. "/"..(getElementData(elJugador, "maxinteriors") or 10).."): " .. string.sub(propiedades, 1, string.len(propiedades)-2)},
			{" Tiempo jugado con este personaje: " .. horasJugadas .. " horas."},
			{" Idiomas: "},
		}
	end
	
	-- IDIOMAS
	for i = 1, 3 do
		local idioma = getElementData(elJugador, "languages.lang" .. i)
		
		if idioma and idioma ~= 0 then
			local habilidad = getElementData(elJugador, "languages.lang" .. i .. "skill")
			local nombreIdioma = exports['language-system']:getLanguageName(idioma)
			
			if nombreIdioma then
				if estaSuperposicionDesactivada then
					outputChatBox("   - "..nombreIdioma.." (" .. habilidad .. "%)", mostrarJugador)
				else
					table.insert(info, {"   - "..nombreIdioma.." (" .. habilidad .. "%)"})
				end
			end
		end
	end
	
	-- CARRERA
	local trabajo = getElementData(elJugador, "job") or 0
	
	if trabajo == 0 then
		if estaSuperposicionDesactivada then
			outputChatBox(" Carrera: Desempleado", mostrarJugador)
		else
			table.insert(info, {" Carrera: Desempleado"})
		end
	else
		local nombreTrabajo = exports["job-system"]:getJobTitleFromID(trabajo)
		local nivelTrabajo = getElementData(elJugador, "jobLevel") or 1
		local progresoTrabajo = getElementData(elJugador, "jobProgress") or 0
		
		if estaSuperposicionDesactivada then
			outputChatBox(" Carrera: "..nombreTrabajo, mostrarJugador)
			outputChatBox("   - Nivel de habilidad: "..nivelTrabajo, mostrarJugador)
			outputChatBox("   - Progreso: "..progresoTrabajo, mostrarJugador)
		else
			table.insert(info, {" Carrera: "..nombreTrabajo})
			table.insert(info, {"   - Nivel de habilidad: "..nivelTrabajo})
			table.insert(info, {"   - Progreso: "..progresoTrabajo})
		end
	end
	
	-- CARGADO
	local carga = " Peso transportado: "..("%.2f/%.2f" ):format( exports["item-system"]:getCarriedWeight( elJugador ), exports["item-system"]:getMaxWeight( elJugador ) ).." kg(s)"
	
	if estaSuperposicionDesactivada then
		outputChatBox( carga, mostrarJugador)
	else
		table.insert(info, {carga})
	end
	
	-- FINANZAS
	local creditosActuales = getElementData(elJugador, "credits") or 0
	local dineroBanco = getElementData(elJugador, "bankmoney") or 0
	local dinero = getElementData(elJugador, "money") or 0
	
	if estaSuperposicionDesactivada then
		outputChatBox( " Finanzas: ", mostrarJugador)
		outputChatBox( "   - Créditos: "..exports.global:formatMoney(creditosActuales), mostrarJugador)
		outputChatBox( "   - Dinero: "..caracterMoneda..""..exports.global:formatMoney(dinero), mostrarJugador)
		outputChatBox( "   - Dinero en el banco: "..caracterMoneda..""..exports.global:formatMoney(dineroBanco), mostrarJugador)
	else
		table.insert(info, {" Finanzas: "})
		table.insert(info, {"   - Créditos: "..exports.global:formatMoney(creditosActuales)})
		table.insert(info, {"   - Dinero: "..caracterMoneda..""..exports.global:formatMoney(dinero)})
		table.insert(info, {"   - Dinero en el banco: "..caracterMoneda..""..exports.global:formatMoney(dineroBanco)})
	end
	
	if not estaSuperposicionDesactivada then
		triggerClientEvent(mostrarJugador, "hudOverlay:drawOverlayTopRight", mostrarJugador, info ) 
	end
end
addCommandHandler("estadisticas", showStats, false, false)
addCommandHandler("est", showStats, false, false)
addCommandHandler("stats", showStats, false, false)
addEvent("showStats", true)
addEventHandler("showStats", root, showStats)

