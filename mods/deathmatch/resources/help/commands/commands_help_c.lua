local myCommandsWindow = nil
local sourcePlayer = localPlayer

function commandsHelp()
	local loggedIn = getElementData(sourcePlayer, "loggedin")
	if (loggedIn == 1) then
		if (myCommandsWindow == nil) then
			guiSetInputEnabled(true)
			myCommandsWindow = guiCreateWindow (0.15, 0.15, 0.7, 0.7, "Índice de todos los comandos de jugador disponibles", true)
			guiWindowSetSizable(myCommandsWindow, false)
			local tabPanel = guiCreateTabPanel (0, 0.1, 1, 1, true, myCommandsWindow)
			local tlBackButton = guiCreateButton(0.8, 0.04, 0.2, 0.06, "Cerrar", true, myCommandsWindow) -- close button

			local commands =
			{
				-- FIXME: Order each tab's contents (alphabetically)
				{
name = "Chat",

-- Chat Commands
{ "'u'", "Presiona 'u' [Texto]", "Responde rápidamente a un mensaje privado.", "'u' Hola, me llamo Jack. ¿Quién eres?" },
{ "'t'", "Presiona 't' [Texto IC]", "Este es el chat local en personaje.", "'t' Hola, me llamo Jack. ¿Quién eres?" },
{ "'y' o /r", "/r [Texto IC]", "Esto puede ser usado por personas que tienen una radio y están en la misma frecuencia.", "/r ¿Cuál es tu posición? Cambio." },
{ "/tuneradio", "/tuneradio [id de radio] [frecuencia]", "Sintoniza una radio en una frecuencia, permitiéndote hablar con todos los que usan la misma frecuencia. Si no se especifica id de radio, se sintoniza la primera radio.", "/tuneradio 100" },
{ "/toggleradio", "/toggleradio [slot]", "Enciende o apaga tu radio en ese slot (o si no se especifica, todas las radios que tienes).", "/toggleradio" },
{ "'b' o /b", "/b [Texto OOC]", "Este es el chat local fuera de personaje.", "/b Oye, ¿qué está pasando por aquí?" },
{ "/ooc", "/ooc [Texto OOC]", "Este es el chat global fuera de personaje.", "/ooc ¿Cómo está todo el mundo?" },
{ "/toggleooc", "/toggleooc", "Activa o desactiva el chat global fuera de personaje.", "/toggleooc" },
{ "/me", "/me [Acción IC]", "Usa esto para simular acciones de tu personaje.", "/me le da la mano al hombre." },
{ "/do", "/do [Evento IC]", "Esto se usa para simular eventos y el entorno. Similar a /me.", "/do El motor se descompone." },
{ "/pm", "/pm [jugador] [Texto OOC]", "Envía un mensaje fuera de personaje a otro jugador.", "/pm John_Doe Gracias por ayudarme." },
{ "/togpm", "/togpm", "Activa o desactiva tus PMs. Aún puedes recibir PMs de administradores o amigos. Solo para Donadores.", "/togpm" },
{ "/s", "/s [Texto IC]", "Esto se usa para simular que tu jugador está gritando.", "/s ¡Ayuda! ¡El hombre robó mi cartera!" },
{ "/f", "/f [Texto OOC]", "Este es el chat fuera de personaje para facciones para organizar el roleplay. Solo pueden usarlo las facciones (LSPD, ...)", "/f ¿Cómo están mis compañeros de facción?" },
{ "/m", "/m [Texto IC]", "Esto te permite hablar con las personas en un amplio radio con un megáfono.", "/m ¡LSPD! ¡Detén tu vehículo!" },
{ "/w", "/w [jugador] [Texto IC]", "Usa esto para susurrar a un jugador cercano a ti. Solo ustedes dos pueden verlo.", "/w Jack_Konstantine Él me está mirando." },
{ "/cw", "/cw [Texto IC]", "Usa esto para susurrar a todos los jugadores en un vehículo contigo. Solo tú y los otros ocupantes pueden verlo.", "/cw Mantén los ojos abiertos. Volveré en seguida." },
{ "/c", "/c [Texto IC]", "Usa esto para hablar en voz baja a todos los jugadores a tu alrededor.", "/c Él está caminando justo aquí." },
{ "/d o /department", "/d [Texto IC]", "Radio de Departamento para LSPD, SPD, LSES, Gov y Hex Towing.", "" },
{ "/gov", "/gov [Texto IC]", "Anuncio y noticias del Gobierno en personaje.", "/gov Idlewood Gas está actualmente cerrado." },
{ "/district", "/district [Texto IC]", "Usa esto para hablar con jugadores en la misma área del mapa.", "/district Se escucharon disparos fuertes en El Corona." },
{ "/highlight", "/highlight [jugador] [r] [g] [b]", "Destaca todos los mensajes en personaje de las personas que elijas.", "/highlight Liza_Hawkins 0 255 255" }

				},
				{
name = "Facciones",

-- Factions Commands
{ "'F3'", "Presiona 'F3'", "Muestra el menú de facción.", "'F3'" },
{ "/duty", "/duty", "Te da los ítems/armas requeridos para tu trabajo en una facción oficial.", "/duty" },
{ "/issuebadge", "/issuebadge [jugador] [número/nombre]", "Emite una placa o ID al jugador.", "/issuebadge Nathan_Daniels N.Daniels.64" },
{ "Leaders", "/fpark", "Establece la posición de estacionamiento del vehículo de facción donde respawnea.", "/fpark" },
{ "Leaders", "/togglef", "Activa o desactiva el chat OOC de la facción.", "/togglef" },
{ "PD", "/backup", "Coloca un blip de respaldo en tu personaje mostrando a otros miembros de PD dónde estás.", "/backup" },
{ "PD", "/resetbackup [nombre]", "Elimina el blip de respaldo para la unidad especificada.", "/resetbackup Red" },
{ "PD", "/fingerprint [jugador]", "Toma la huella dactilar del jugador.", "/fingerprint Richard_Banks" },
{ "PD", "/ticket [jugador] [multa] [razón]", "Emite una multa al jugador.", "/ticket Richard_Banks 500 Exceso de velocidad" },
{ "PD", "/takelicense [jugador] [licencia] [horas=0]", "Quita la licencia a un jugador. Tendrán que rehacer la licencia más tarde.", "/takelicense Daniela_Lane 1 20" },
{ "PD", "/arrest [jugador] [multa] [minutos] [crímenes]", "Arresta a un jugador por un tiempo determinado.", "/arrest Daniela_Lane 500 15 Evasión" },
{ "PD", "/release [jugador]", "Libera a un jugador de su arresto antes de que termine el tiempo.", "/release Daniela_Lane" },
{ "PD", "/jailtime", "Muestra cuánto tiempo te queda en la cárcel.", "/jailtime" },
{ "PD", "/mdc", "Abre la Computadora de Datos Móvil si estás en un vehículo.", "/mdc" },
{ "PD", "/rbs", "Abre el sistema de bloqueos de carreteras", "/rbs" },
{ "PD", "/nearbyrb", "Muestra el ID del bloqueo de carretera cercano.", "/nearbyrb" },
{ "PD", "/delrb [id] o /delroadblock [id]", "Elimina el bloqueo de carretera con ese ID.", "/delrb 3" },
{ "PD", "/delallrbs o /delallroadblocks", "Elimina todos los bloqueos de carretera.", "/delallrbs" },
{ "PD", "/deployspikes", "Despliega picos.", "/deployspikes" },
{ "PD", "/throwspikes", "Lanza picos.", "/throwspikes" },
{ "PD", "/removespikes [id]", "Elimina los picos con ese ID.", "/removespikes 3" },
{ "PD", "/toll", "Abre los peajes cercanos si estás de servicio.", "/toll" },
{ "PD", "/tolllock [id]", "Bloquea uno de los peajes", "/tolllock 10" },
{ "ES", "/heal [jugador]", "Sana a un jugador de todas las heridas y le da salud completa.", "/heal Joe" },
{ "ES", "/examine [jugador]", "Muestra las heridas del jugador.", "/examine Harry" },
{ "ES", "/firefighter", "Entra en servicio de FD", "/firefighter" },
{ "ES", "/assist", "Coloca una señal de asistencia en tu personaje mostrando a otros miembros dónde estás.", "/assist" },
{ "ES", "/toll", "Abre los peajes cercanos si estás de servicio.", "/toll" },
{ "GOV", "/setbudget [facción] [cantidad]", "Deposita dinero en la cuenta bancaria de una facción gubernamental.", "/setbudget 1 2000000" },
{ "GOV", "/settax [porcentaje]", "Establece los impuestos generales, por ejemplo, para la compra de artículos.", "/settax 12" },
{ "GOV", "/setincometax [porcentaje]", "Establece el impuesto sobre la renta que se deduce del salario en cada día de pago.", "/setincometax 10" },
{ "GOV", "/setwelfare [cantidad]", "Establece los beneficios estatales que reciben los desempleados (no en una empresa) por cada día de pago.", "/setwelfare 150" },
{ "GOV", "/gettax", "Muestra los impuestos, el impuesto sobre la renta y el bienestar.", "/gettax" },
{ "SAN", "/interview [jugador]", "Invita a alguien a una entrevista.", "/interview Hans_Vanderburg" },
{ "SAN", "/endinterview [jugador]", "Termina una entrevista.", "/endinterview Hans_Vanderburg" },
{ "SAN", "/i [Texto IC]", "Habla en las noticias si estás siendo entrevistado.", "/i Sí, fue bastante difícil pensar en esa idea." },
{ "SAN", "/tognews", "Activa o desactiva la transmisión de noticias para ti.", "/tognews" },
{ "SAN", "/news", "Envía un mensaje a SAN. Tu número de teléfono está incluido.", "/news Quiero hablar sobre Kraff." },
{ "SAN", "/forecast", "Muestra un pronóstico del tiempo.", "/forecast" },
{ "SAN", "/pollresults", "Muestra los resultados de las elecciones.", "/pollresults" },
{ "RT", "/towtruck", "Llama a una grúa a tu ubicación actual.", "/towtruck" },
{ "RT", "/resettowbackup", "Elimina el blip creado con /towtruck.", "/resettowbackup" },
{ "RT", "/impoundbike", "Marca una bicicleta que está en el depósito como impugnada.", "/impoundbike" },
{ "RT", "/unimpound [id del vehículo]", "Marca un vehículo en el lote HEX y lo desimpone.", "/unimpound" },
{ "LSIA", "/issuepilotcertificate [jugador]", "Emite un certificado de piloto al jugador.", "/issuepilotcertificate [jugador]" },
{ "LSIA", "/atcvision", "Activa el HUD mientras estás en la torre de control.", "/atcvision" },
{ "SFHR", "/makegeneric [id]", "Importa un nuevo producto, creando ítems genéricos para los líderes de facción.", "/makegeneric" }

				},
				{
name = "Vehiculos",

-- Vehicles Commands
{ "'J'", "Presiona 'J'", "Enciende o apaga el motor.", "'J'" },
{ "'K'", "Presiona 'K'", "Bloquea o desbloquea el vehículo que estás conduciendo actualmente, o el vehículo más cercano del cual tienes la llave.", "'K'" },
{ "'L'", "Presiona 'L'", "Activa o desactiva las luces.", "'L'" },
{ "'P'", "Presiona 'P'", "Activa o desactiva el Beacon de Luz de Emergencia.", "'P'" },
{ "'N'", "Presiona 'N'", "Activa o desactiva las Sirenas de Emergencia.", "'N'" },
{ "/switchseat", "/switchseat", "Cambia el asiento en los vehículos de 0 a 3, 0 significa asiento del conductor.", "/switchseat [0~3]" },
{ "/detach", "/detach", "Desacopla el remolque de tu vehículo (si lo hay).", "/detach" },
{ "/park", "/park", "Establece la posición de estacionamiento del vehículo donde respawnea.", "/park" },
{ "/sell", "/sell [jugador]", "Vende el vehículo en el que estás actualmente a otro jugador.", "/sell Nathan_Daniels" },
{ "/handbrake", "/handbrake", "Aplica o libera el freno de mano.", "/handbrake" },
{ "/eject", "/eject [jugador]", "Lanza a un jugador fuera de tu auto.", "/eject Nathan_Daniels" },
{ "/fill", "/fill [cantidad]", "Llena tu vehículo con combustible si estás en una estación de servicio, ya sea lleno o con la cantidad especificada.", "/fill" },
{ "/fillcan", "/fillcan [cantidad]", "Llena un bidón de combustible en una estación de servicio, ya sea lleno o con la cantidad especificada.", "/fillcan" },
{ "/fastrope", "/fastrope", "Desciende con cuerda desde un helicóptero en el que estás sentado.", "/fastrope" },
{ "/indicator_left", "/indicator_left", "Activa o desactiva los indicadores izquierdos.", "/indicator_left" },
{ "/indicator_right", "/indicator_right", "Activa o desactiva los indicadores derechos.", "/indicator_right" },
{ "/cc o /cruisecontrol", "/cc", "Activa o desactiva el control de crucero mientras el vehículo está en movimiento.", "/cc" },
{ "/togwindow", "/togwindow", "Activa o desactiva las ventanas de tu vehículo.", "/togwindow" }

				},
				{
name = "Propiedades",

-- Properties Commands
{ "/setbiznote [Mensaje]", "Haz esto mientras estés dentro", "Establece un mensaje de saludo/notificación para el negocio." },
{ "'F'", "Presiona 'F'", "Entra o sale de un interior.", "'F'" },
{ "'K'", "Presiona 'K'", "Bloquea o desbloquea el interior más cercano para el cual tienes la llave.", "'K'" },
{ "/sell", "/sell [jugador]", "Vende el interior en el que estás a otro jugador.", "/sell Hans_vanderburg" },
{ "/sellproperty", "/sellproperty", "Vende el interior en el que estás de vuelta al Gobierno.", "/sellproperty" },
{ "/unrent", "/unrent", "Deja de alquilar un lugar que estás rentando.", "/unrent" },
{ "/movesafe", "/movesafe", "Mueve la caja fuerte en el interior en el que estás.", "/movesafe" },
{ "/checksupplies", "/checksupplies", "Muestra cuántos suministros tienes en stock.", "/checksupplies" }

				},
				{
name = "Items",

-- Items Commands
{ "'I'", "Presiona 'I'", "Abre tu inventario.", "'I'" },
{ "'F5'", "Presiona 'F5'", "Muestra el GPS.", "'F5'" },
{ "/breathtest", "/breathtest [jugador]", "Revisa el aliento de un jugador para detectar alcohol.", "/breathtest [jugador]" },
{ "/writenote", "/writenote [Texto IC]", "Escribe una nota en una hoja de un cuaderno.", "/writenote Llámame si quieres salir - #12345" },
{ "/togglecradar", "/togglecradar", "Activa o desactiva el Radar de Policía.", "/togglecradar" },
{ "/pickup", "/pickup", "Contesta el teléfono cuando te llamen.", "/pickup" },
{ "/p", "/p [Texto IC]", "Habla por teléfono.", "/p Hola, ¿cómo estás?" },
{ "/loudspeaker", "/loudspeaker", "Activa o desactiva el altavoz del teléfono, permitiendo que otras personas alrededor escuchen la llamada.", "/loudspeaker" },
{ "/hangup", "/hangup", "Cuelga el teléfono.", "/hangup" },
{ "/togglephone", "/togglephone", "Activa o desactiva tu teléfono. Solo para donadores.", "/togglephone" },
{ "/sms", "/sms [número] [Texto IC]", "Envía un mensaje de texto a otro teléfono.", "/sms 12444 Estoy corto de tiempo ahora mismo, nos vemos luego." },
{ "/sms[...]", "/sms[1-20] [número] [Texto IC]", "Envía un mensaje de texto a otro teléfono desde un teléfono que no necesariamente es el primero.", "/sms2 12444 Estoy corto de tiempo ahora mismo, nos vemos luego." },
{ "/split", "o mantén 'shift' y haz clic izquierdo en el objeto", "Divide un objeto en varios objetos.", "" },
{ "/splits", "", "Lista todos los nombres e IDs de objetos que se pueden dividir.", "" }


					--{ "/setphonebook", "/setphonebook [phone no] [new text]", "Changes the name other people see in /phonebook.", "/setphonebook 373739 Liza Hawkins" },
				},
				{
name = "Trabajos",

-- Jobs Commands
{ "/startbus", "/startbus", "Inicia la ruta de autobús en la Estación Unity.", "/startbus" },
{ "/copykey", "/copykey [tipo] [id]", "Copia una llave de casa, negocio o vehículo.", "/copykey 1 50" },
{ "/totalvalue", "/totalvalue", "Muestra el valor total de la colección de tus fotos tomadas.", "/totalvalue" },
{ "/endjob o /quitjob", "/endjob o /quitjob", "Deja tu trabajo actual.", "/endjob" },
{ "'Horn'", "Presiona 'Horn' (corto)", "Activa o desactiva las luces del taxi.", "'Horn'" }

				},
				{
name = "Otros",

-- Misc Commands
{ "/?", "/?", "Muestra una interfaz básica de ayuda.", "/?" },
{ "/cmds", "/cmds o /help o /helpcmds", "Muestra todos los comandos disponibles para jugadores.", "/cmds" },
{ "'M' o /togglecursor", "Presiona 'M' o escribe /togglecursor", "Activa o desactiva el cursor.", "'M' o /togglecursor" },
{ "'O'", "Presiona 'O' o escribe /friends", "Activa o desactiva tu lista de amigos.", "'O' o /friends" },
{ "'R' o /reload", "Presiona 'R'", "Recarga tu arma activa.", "'R' o /reload" },
{ "'F1'", "Presiona 'F1'", "Abre la ventana con las reglas del servidor y explicaciones básicas.", "'F1'" },
{ "'F2' o /report", "Presiona 'F2' o escribe /report", "Abre una ventana para reportar problemas propios o de otro jugador.", "'F2' o /report" },
{ "/endreport", "/endreport", "Cierra tu reporte abierto, úsalo si el problema se ha resuelto.", "/endreport" },
{ "'Tab'", "Mantén presionado 'Tab'", "Muestra el marcador con el ID, nombre y ping de cada jugador.", "'Tab'" },
{ "/setwalk", "/setwalk [ID] o /setwalkingstyle [ID]", "Establece el estilo de caminar de tu personaje.", "/setwalk 128" },
{ "/walklist", "/walklist", "Lista todos los IDs de estilos de caminar disponibles.", "/walklist" },
{ "'N'", "Presiona 'N'", "Cambia el modo de tu Desert Eagle/Shotgun.", "'N'" },
{ "'F6'", "Presiona 'F6'", "Muestra el menú de idiomas.", "'F6'" },
{ "/togglespeedo", "/togglespeedo", "Activa o desactiva el velocímetro.", "/togglespeedo" },
{ "/togglelaser", "/togglelaser", "Activa o desactiva el láser de tu arma.", "/togglelaser" },
{ "/clearchat", "/clearchat", "Borra el contenido de tu chat.", "/clearchat" },
{ "/id", "/id [jugador]", "Muestra el ID y nombre del jugador con el nombre/ID dado.", "/id Jessica_Keynes" },
{ "/saveme", "/saveme", "Guarda tu posición actual y estadísticas en el servidor, solo hazlo manualmente si estás atascado.", "/saveme" },
{ "/settag", "/settag [1-8]", "Cambia la etiqueta que estás rociando con una lata de spray.", "/settag 2" },
{ "/animlist", "/animlist", "Muestra una lista de animaciones.", "/animlist" },
{ "/look", "/look [jugador]", "Muestra la edad, raza y una descripción de ese personaje.", "/look Nathan_Daniels" },
{ "/editlook", "/editlook", "Permite editar el aspecto de tu personaje.", "/editlook Nathan_Daniels" },
{ "/charity", "/charity [cantidad]", "Dona dinero a los huérfanos hambrientos.", "/charity 1337" },
{ "/admins", "/admins", "Muestra una lista de todos los administradores en línea y si están en servicio.", "/admins" },
{ "/pay", "/pay [jugador] [cantidad]", "Le da al jugador algo de dinero de tu billetera.", "/pay Ari_Viere 400" },
{ "/stats", "/stats", "Muestra tus horas jugadas, IDs de casas, IDs de vehículos, idiomas, etc.", "/stats" },
{ "/timesaved", "/timesaved", "Muestra cuánto tiempo te queda hasta el próximo pago.", "/timesaved" },
{ "/gate", "/gate", "Abre varias puertas, algunas pueden requerir membresía de facción, una placa o una contraseña.", "/gate" },
{ "/glue", "/glue", "Pega a ti mismo o al vehículo que estás conduciendo al vehículo más cercano.", "/glue" },
{ "/showfps", "/showfps", "Activa o desactiva el contador de FPS.", "/showfps" },
{ "/fp o /cockpit", "/fp o /cockpit", "Activa o desactiva la vista de cabina.", "/cockpit" },
{ "/showlicenses", "/showlicenses [jugador]", "Muestra tu licencia de conducción y armas al jugador.", "/showlicenses Darren_Baker" },
{ "/changeaccountpassword", "/changeaccountpassword [Nueva Contraseña] [Confirmar Contraseña]", "Cambia la contraseña de tu cuenta.", "/changeaccountpassword NuevaContraseña ConfirmarContraseña" }

				}
			}
			--[[
				icreaterow = guiGridListAddRow ( chatcommandslist )
				guiGridListSetItemText ( chatcommandslist, icreaterow, chatcommand, "/i", false, false )
				guiGridListSetItemText ( chatcommandslist, icreaterow, chatcommanduse, "/i <IC text>", false, false )
				guiGridListSetItemText ( chatcommandslist, icreaterow, chatcommandexplanation, "This allows an interviewee to participate in the interview." , false, false )
				guiGridListSetItemText ( chatcommandslist, icreaterow, chatcommandexample, "/i At that time, I never thought my idea would be so successful.", false, false )
				]]

			for _, levelcmds in pairs( commands ) do
				local tab = guiCreateTab( levelcmds.name, tabPanel)
				local list = guiCreateGridList(0.02, 0.02, 0.96, 0.96, true, tab)
				guiGridListAddColumn (list, "Comando", 0.15)
				guiGridListAddColumn (list, "Uso", 0.2)
				guiGridListAddColumn (list, "Explicación", 0.5)
				guiGridListAddColumn (list, "Ejemplo", 0.7)
				for _, command in ipairs( levelcmds ) do
					local row = guiGridListAddRow ( list )
					guiGridListSetItemText ( list, row, 1, command[1], false, false)
					guiGridListSetItemText ( list, row, 2, command[2], false, false)
					guiGridListSetItemText ( list, row, 3, command[3], false, false)
					guiGridListSetItemText ( list, row, 4, command[4], false, false)
				end
			end

			local tabPatchNotes = guiCreateTab( "MTA Notas e Información", tabPanel )
			local memoPatchNotes = guiCreateMemo (  0.02, 0.02, 0.96, 0.96, getElementData(getResourceRootElement(getResourceFromName("account-system")), "patchnotes:text") or "Error...", true, tabPatchNotes )
			guiMemoSetReadOnly(memoPatchNotes, true)

			addEventHandler ("onClientGUIClick", tlBackButton, function(button, state)
				if (button == "left") then
					if (state == "up") then
						guiSetVisible(myCommandsWindow, false)
						showCursor (false)
						guiSetInputEnabled(false)
						myCommandsWindow = nil
					end
				end
			end, false)

			guiBringToFront (tlBackButton)
			guiSetVisible (myadminWindow, true)
		else
			local visible = guiGetVisible (myCommandsWindow)
			if (visible == false) then
				guiSetVisible( myCommandsWindow, true)
				showCursor (true)
			else
				showCursor(false)
			end
		end
	end
end
addCommandHandler("helpcmds", commandsHelp)
addCommandHandler("comandos", commandsHelp)
addCommandHandler("help", commandsHelp)
addCommandHandler("ayuda", commandsHelp)
addCommandHandler("cmds", commandsHelp)
