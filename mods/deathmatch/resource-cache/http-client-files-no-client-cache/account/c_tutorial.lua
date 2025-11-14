local sx, sy = guiGetScreenSize()
local currentStage = 1
local FINAL_STAGE = 13
local currencyCharacter = exports["global"]:getCurrencyCharacter()

local TUTORIAL_STAGES = {
    [1] = {"Bienvenida", "Hola, Bienvenido/a "..exports["global"]:getServerFullName().."! \n\nHas superado con éxito la etapa de solicitud y estás en tu viaje para comenzar a jugar roles aquí. Para ayudarte a empezar, hemos creado este tutorial, ¡disfrútalo!", 1271.6337890625, -2037.69140625, 81.409843444824, 1125.6396484375, -2036.96484375, 69.880661010742},
    [2] = {"Propiedades", "Los Santos ofrece una variedad de propiedades que puede comprar, incluyendo ubicaciones comerciales y residenciales como tiendas, garajes, negocios y casas. Los nuevos personajes reciben un token de propiedad que te permite comprar una casa con un valor de hasta "..currencyCharacter.."40,000, permitiéndote comenzar a jugar de rol de inmediato como si ya fueras residente de Los Santos.\n\nAl comprar una propiedad, puede optar por utilizar un interior predeterminado proporcionado o puede cargar su propio interior mapeado personalizado, que se puede comprar con GameCoins a través de nuestro cargador de interiores en el Panel de control del usuario.", 2092.314453125, -1220.6669921875, 35.311351776123, 2108.9404296875, -1240.2802734375, 27.001424789429},
    [3] = {"Vehiculos", "Hay una gran variedad de vehículos siempre disponibles en las tiendas (sin incluir los vehículos vendidos por los jugadores) \n\nAlgunos usuarios reciben tokens de vehiculo, al igual que los token de propiedad, estas fichas te permiten comprar un vehículo de inmediato sin tener que hacer un trabajo de script. ¡No te olvides de aparcar tu nuevo vehículo! Si se produce la reaparición de un vehículo y no lo estacionas, se eliminará.", 2111.3681640625, -2116.8876953125, 21.02206993103, 2128.1513671875, -2138.896484375, 15.001725196838},
    [4] = {"DMV", "Aquí en el Departamento de Vehículos Motorizados (también conocido como DMV) puedes hacer muchas de las cosas. La razón principal por la que visitarías aquí es para adquirir una licencia de conducir, pero siempre puedes adquirir muchos tipos diferentes de licencias aquí e incluso registrar / cancelar el registro de tus vehículos. \n\nDesde el DMV también puede comprar documentos de transacción del DMV, estos le permiten vender su vehículo a otro jugador dentro del estacionamiento del DMV. (No puedes vender tu vehículo simbólico).", 1061.421875, -1752.6943359375, 25.57329750061, 1105.625, -1792.9228515625, 17.421173095703},
    [5] = {"Banco", "Aquí está el Banco de Los Santos. En el banco, puedes retirar, depositar y transferir dinero entre otros jugadores y facciones. El banco también es el lugar donde se pueden pedir tarjetas de cajero automático.", 626.2001953125, -1207.552734375, 35.195793151855, 600.30859375, -1239.025390625, 20.625173568726},
    [6] = {"Cajero", "Alrededor de Los Santos, notarás muchos cajeros automáticos.\n\nEstos se pueden utilizar arrastrando la tarjeta que pidió en el banco a la máquina misma. Dependiendo de la tarjeta que hayas comprado en el Banco, podrás retirar una cantidad determinada de un cajero automático.\n\nOfrecemos tres tipos de tarjetas de cajero automático, estas son: \n - Tarjeta Basica ("..currencyCharacter.."0 -> "..currencyCharacter.."10,000) \n - Tarjeta Premium ("..currencyCharacter.."0 -> "..currencyCharacter.."50,000) \n - Tarjeta Ultimate (ilimitado)\n\nCada tarjeta de cajero automático tiene su propio costo, puede ver los costos en el NPC del banco.", 1106.2578125, -1792.5869140625, 19.298328399658, 1110.90625, -1790.431640625, 16.59375},
    [7] = {"Ayuntamiento", "Aquí en County Hall, hay una variedad de trabajos entre los que puede elegir, estos trabajos están diseñados para ayudarlo a ponerse de pie financieramente. Entre ellos se encuentran:\n- Mantenimiento de la ciudad\n- Conductor Bus\n- Conductor Taxi\n- Repartidor\n\nOtro trabajo inicial al que no se puede apuntar en el Ayuntamiento es la pesca. Para comenzar a pescar, debe comprar una caña de pescar en una tienda general, un bote en la tienda de botes y luego dirigirse al mar. Los jugadores que deseen el trabajo de mecánico deben informar a un administrador para que lo establezca por ellos y deben tener una razón de RP para adquirir ese trabajo.", 1526.1279296875, -1712.4970703125, 25.736494064331, 1497.982421875, -1738.583984375, 18.620281219482},
    [8] = {"Conductor Taxi y Bus", "Aquí se encuentra la estación de taxis y autobuses. \n\nPodrás encontrar taxis y autobuses listos para que los tomes (¡necesitas el trabajo antes de poder conducir los vehículos y transportar a los ciudadanos de Los Santos!). Tenga en cuenta que estos vehículos deben usarse para los fines del trabajo y no para el transporte personal.Podrás encontrar taxis y autobuses listos para que los tomes (¡necesitas el trabajo antes de poder conducir los vehículos y transportar a los ciudadanos de Los Santos!). Tenga en cuenta que estos vehículos deben usarse para los fines del trabajo y no para el transporte personal.", 1823.2099609375, -1912.7138671875, 30.250659942627, 1789.2900390625, -1910.4990234375, 19.221006393433},
    [9] = {"RS Haul", "Aquí está RS Haul \n\nEn RS Haul hay 5 niveles de progresión, comenzando con las furgonetas pequeñas y subiendo hasta los grandes camiones de transporte comercial. Como conductor de RS Haul, tiene la tarea de realizar entregas a los lugares decididos por la empresa de camiones, dependiendo de cada trabajo se le pagará una cierta cantidad. Estas entregas se realizan tanto en ubicaciones preestablecidas como en tiendas de reproductores, por lo que su entrega ayuda a abastecer las tiendas y marcar la diferencia en la economía del servidor.", -104.125, -1119.65234375, 2.7560873031616, -79.01953125, -1117.978515625, 1.078125},
    [10] = {"Pesca", "¿Quieres ser el próximo Jeremy Wade y atrapar un monstruo del río?\n\n ¡Incluso puedes atrapar monstruos marinos! \n\nYa sea pescando desde la orilla o desde un barco, se sorprenderá de lo que puede pescar, ¡algunos incluso valen mucho dinero!\n\nSimplemente agarra una caña de pescar y golpea el agua, ¡líneas apretadas!", 163.1201171875, -1903.20703125, 19.174238204956, 134.77734375, -1962.0517578125, 15.005571365356},
    [11] = {"Facciones Legales", "Después de ganar un poco de dinero inicial con uno de nuestros muchos trabajos, es posible que desee comenzar a buscar unirse a una facción legal.\n\nNormalmente puedes encontrar reclutamiento para facciones legales en "..exports["global"]:getServerFullName().."o el sitio web de las facciones (los enlaces a los sitios web del gobierno se pueden encontrar en "..exports["global"]:getServerWebLink().." Y la mayoría de los sitios web de las facciones se pueden encontrar en docs."..exports["global"]:getServerWebLink()..")", 1513.9677734375, -1674.328125, 33.480712890625, 1552.08203125, -1675.1279296875, 17.445131301882},
    [12] = {"Facciones Ilegales", "¿Te apetece ganar un poco de dinero pero no quieres hacerlo por medios legales?\n\nEn ese caso, es posible que te interese unirte a una facción ilegal. Las facciones ilegales se encargan de abastecer de contrabando a las calles. Cada facción suministra diferentes tipos de contrabando. Algunas facciones ilegales juegan en las calles y algunas facciones juegan detrás de escena, dependiendo de cómo desarrolles tu personaje, tienes la opción de elegir a qué tipo de facción ilegal puedes unirte. Puedes ver las facciones ilegales en el "..exports["global"]:getServerFullName().." Foro.", 2180.5078125, -1647.9208984375, 29.288076400757, 2140.115234375, -1625.4150390625, 15.865843772888},
    [13] = {"Nota Final", "Los juegos de rol con facciones son tan infinitos como tu imaginación, explorando el servidor y conociendo gente nueva. Encontrarás muchos escenarios interesantes, tanto legales como ilegales.", 1981.0166015625, -1349.6162109375, 61.649375915527, 1925.7919921875, -1400.3291015625, 34.439781188965}
}

function runTutorial()
    tutorialWindow = dgsCreateWindow(0.78, 0.63, 0.21, 0.35, "", true)
	dgsWindowSetCloseButtonEnabled(tutorialWindow, false)
    dgsWindowSetMovable(tutorialWindow, false)
    dgsWindowSetSizable(tutorialWindow, false)
    showCursor(true)
    fadeCamera(true, 2.5)
	
	scrollPane = dgsCreateScrollPane(0.02, 0, 0.95, 0.77, true, tutorialWindow)
	dgsScrollPaneSetScrollBarState(scrollPane, true, false)
	dgsSetProperty(scrollPane,"scrollBarThick",10)
	dgsSetProperty(scrollPane, "padding", {10, 0, false})
	
    tutorialLabel = dgsCreateLabel(0.05, 0, 0.9, 1.5, "", true, scrollPane)
    dgsLabelSetHorizontalAlign(tutorialLabel, "left", true)

    backButton = dgsCreateButton(0.02, 0.8, 0.45, 0.10, "Atras", true, tutorialWindow)
    nextButton = dgsCreateButton(0.52, 0.8, 0.45, 0.10, "Continuar", true, tutorialWindow)

    setStage(1)
    addEventHandler("onDgsMouseClickDown", tutorialWindow, buttonFunctionality)
end
addEvent("tutorial:run", true)
addEventHandler("tutorial:run", root, runTutorial)

function setStage(stage)
	dgsScrollPaneSetScrollPosition(scrollPane, 0)
	
    if (stage > FINAL_STAGE) then 
        currentStage = -1
        fadeCamera(false)
        dgsSetText(tutorialWindow, ""..exports["global"]:getServerFullName().." Tutorial - Finalizado")
        dgsSetText(tutorialLabel, "Has completado el tutorial, ¿qué te gustaría hacer a continuación?")
        dgsSetText(nextButton, "Crear personaje")
    else
        dgsSetText(tutorialWindow, ""..exports["global"]:getServerFullName().." Tutorial - " .. TUTORIAL_STAGES[stage][1])
        dgsSetText(tutorialLabel, TUTORIAL_STAGES[stage][2])
		
		--[[local width,height = dgsLabelGetTextSize(tutorialLabel)
		dgsSetSize(tutorialWindow, width, height+25, false)
		dgsSetPosition(tutorialWindow, sx-width, sy-height-25, false)]]
		
        setCameraMatrix(TUTORIAL_STAGES[stage][3], TUTORIAL_STAGES[stage][4], TUTORIAL_STAGES[stage][5], TUTORIAL_STAGES[stage][6], TUTORIAL_STAGES[stage][7], TUTORIAL_STAGES[stage][8], 0, 90)
        
        if not dgsGetVisible(tutorialWindow) then 
            dgsSetVisible(tutorialWindow, true)
        end
    end
end

function buttonFunctionality(button, state)
    if (button == "left") and (source == backButton or source == nextButton) and dgsGetText(source) ~= "Crear personaje" then 
		dgsSetEnabled(nextButton, false)
		dgsSetEnabled(backButton, false)
		
		setTimer(function()
			dgsSetEnabled(nextButton, true)
			dgsSetEnabled(backButton, true)
		end, 2500, 1)
	end
	
    if (button == "left") and (source == backButton) then 
        if (currentStage == 1) then 
            return
        elseif (currentStage == -1) then 
            currentStage = FINAL_STAGE
            fadeClientScreen()
            dgsSetText(nextButton, "Continuar")
            setTimer(setStage, 1000, 1, currentStage)
        else
            currentStage = currentStage - 1
            fadeClientScreen()
            setTimer(setStage, 1000, 1, currentStage)
        end            
    elseif (button == "left") and (source == nextButton) then 
        if (currentStage == -1) then
			fadeCamera(true, 2.5)
			
            removeEventHandler("onClientGUIClick", tutorialWindow, buttonFunctionality)
            destroyElement(tutorialWindow)   
            triggerServerEvent("accounts:tutorialFinished", resourceRoot)
        else
            currentStage = currentStage + 1
            fadeClientScreen()
            setTimer(setStage, 1000, 1, currentStage)
        end
    end
end

function fadeClientScreen()
    fadeCamera(false)
    setTimer(function()
        fadeCamera(true, 2.5)
    end, 1000, 1)
end
