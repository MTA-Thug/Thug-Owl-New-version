-- TRADUCCIÓN
partImageText = "Imagen"
partNameText = "Nombre"
partConditionText = "Condición"
partPriceText = "Precio"
toolsTabName = "Herramientas"
helpButtonText = "Ayuda"
inspectButtonText = "Inspeccionar"
doubleClickToPurchaseText = "¡Haz 'Doble Clic' en un artículo para comprarlo!"
purchaseText = "Aquí tienes %s. Que tengas un buen día."
givePurchaseText = "le da %s un %s."
femaleText = "señora"
maleText = "señor"

repairButtonText = "Reparar"
inspectRepairFirstText = "Debes inspeccionar esto antes de repararlo."

replaceButtonText = "Reemplazar"
inspectReplaceFirstText = "Debes inspeccionar esto antes de reemplazarlo."
inspectFirstText = "Debes inspeccionar esto antes de hacer algo con ello."
nearEngineText = "¡Debes estar cerca de la parte delantera del vehículo para reemplazar esto!"
noMoneyText = "¡No tienes suficiente dinero para esto!"
noSpaceText = "¡No tienes suficiente espacio para esto!"

alreadyInspectingPartText = "Actualmente estás haciendo algo."
alreadyInspectedText = "Ya has inspeccionado esto."
requiresInsepectionText = "Ocupa inspección"
noRepairText = "Esta parte no se puede reparar."
inspectMeText = "inspecciona el %s."
inspectedItemText = "Inspeccionas el %s, su condición es %s/100%%."
inspectRepairItemText = "Esta parte se puede reparar usando un %s."
inspectReplaceItemText = "Esta parte se puede reemplazar usando un %s."
inspectToolItemText = "Esto requerirá las siguientes herramientas: %s."

majorBrokenPartText = "¡Algo importante está roto y el vehículo no arranca!"
somewhatBrokenPartText = "¡El vehículo tiene dificultades para arrancar!"

replacingText = "reemplazando"
repairingText = "reparando"
repairOrReplacePartMeTexts = {
	{"se agacha y comienza a %s el %s."},
	{"se tumba y comienza a %s el %s."},
	{"coloca sus herramientas y comienza a %s el %s."},
	{"prepara sus herramientas y comienza a %s el %s."},
}

successfulRepairText = "Has reparado con éxito el %s."
successfulReplaceText = "Has reemplazado con éxito el %s."
needRequiredRepairPartText = "No tienes el artículo de reparación necesario para este vehículo o parte."
needRequiredReplacePartText = "No tienes el artículo de reemplazo necesario para este vehículo o parte."
needRequiredToolsText = "No tienes las herramientas necesarias para este trabajo."


maintenanceHelpText = [[
	Bienvenido al panel de Mantenimiento de Vehículos.
	
	Como mecánico, podrás usar esta interfaz para inspeccionar, reparar y reemplazar partes de vehículos nunca antes vistos.
	Esto obliga a las personas a cuidar sus vehículos y crea trabajo para los talleres mecánicos.
	
	¡Cuanto más rápido conduzcas, más se desgastarán tus piezas!
	
	Primero puedes inspeccionar una parte, lo que te permite interactuar (Reparar/Reemplazar) con ella. Ciertas partes pueden ser reparadas, pero algunas solo pueden ser reemplazadas.
	Si una parte puede ser reparada, debe hacerse antes de que esté más del 50% desgastada.
	
	Es posible que vehículos específicos tengan partes de otros vehículos, por ejemplo, un Elegy puede tener un Turbo e Intercooler.
	También es posible que los autos y las motocicletas usen diferentes partes.
	
	Algunas partes delanteras y traseras son intercambiables, ¡pero otras son específicas!
	
	Ciertos trabajos requieren ciertas herramientas. Cuando inspeccionas una parte, las herramientas mostradas en texto verde son las que tienes contigo, ¡y las herramientas en texto rojo son las que te faltan!
	
	¡Colecciona herramientas, guarda repuestos! Incluso puedes aprender algo nuevo.
	
]]


accentColour = {182, 182, 182}

-- VARIABLES
windowFadeTime = 1000 -- the time for the UI to fade in/out, set to false if you don't want it to fade
maintenanceRateVariable = 1 -- this is the rate of degradation on maintenance parts. 1 = 100%, 2 = 200%, 0.5 = 50%, 0.25 = 25% 
minutesToForget = 5 -- how many minutes before condition of parts on vehicles is "forgotten", since there's a local "memory" that stores condition
mechanicTime = 15 -- How many seconds to complete a maintenance task?
easyShopInflationRate = 1 -- leave this at 1 if you are happy with the prices or wish to edit them individually, if not consider 1 = 100%, 2 = 200%, 0.5 = 50%, 0.25 = 25%
closeWindowAfterPurchase = false -- change to true if you want the shop window to close after each purchase

toolItemID = 58002 -- What have you set the custom tool item ID as in g_items?
repairPartItemID = 58003 -- What have you set the custom tool item ID as in g_items?
replacePartItemID = 58004 -- What have you set the custom tool item ID as in g_items?

-- you cannot simply "add" categories to this so don't try it, this is left here so it's easier for you to translate.
maintenanceCategories = {
	[1] = "Motor",
	[2] = "Chasis",
	[3] = "Eléctrico",
}

shopPedPos = {
	xyz = {-2023.0673828125, -120.03515625, 1039.1955566406},
	rot = 358,
	int = 21,
	dim = 119,
	skin = 50,
	name = "Pedro Quintanilla",
}