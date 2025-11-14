jetWashMinutes = 1
jetwashPrice = 3
jetwashMachineID = 50016
jetwashGunID = 50015
polishedSteps = 10

jetWashTitleText = "Maquina Jet Wash"
jetWashExpireText = "* El tiempo de Karcher a expirado *"
cantReachText = "¡No puedes alcanzar la Karcher"
currencyCharacter = exports["global"]:getCurrencyCharacter()
jetWashLabelText = "Insertar "..currencyCharacter..""..jetwashPrice.." para "..jetWashMinutes.." minutos de uso del Karcher"
putBackText = "Coloque el arma de nuevo"
startButtonText = "Insertar "..currencyCharacter..""..jetwashPrice..""
closeButtonText = "Cerrar"

putBackMeText = "vuelve a colocar la pistola de lavado a presión."
takeGunMeText = "toma la pistola de lavado a presión."
noMoneyText = "¡No tienes suficiente dinero para usar el lavado a presión!"
inUseText = "* Este Jet Wash está actualmente en uso. *"

vehicleMustBeCleanText = "Esto %s ¡Debe limpiarse antes de pulirse!"
polishVehicleText = "Tu pules el %s."
polishVehicleMeText = "pule el %s."

giveOwnerMoney = true -- enable /setjetwashowner and giving the money to the jetwash owner every day at 12am(midnight) automatically

--tm_controls
usingTMControls = true -- are you using the tm_controls resource to display the controls UI?
controlsTable = {
	controlsTitle = "Jetwash",
	
	controls = {
		[1] = {key="MOUSERIGHT", name="Pistola de lavado a presión", tooltip="Mantenga presionado el botón de clic derecho para pasar al estado de puntería."},
		[2] = {key="MOUSELEFT", name="Agua de lavado a presión contra incendios", tooltip="Mantenga presionado el botón de clic izquierdo para rociar agua."},
	}
}

replaceTextures = {
	{"*grunge*", noWhite=false},
	{"*remap**", noWhite=true},
	{"*body*", noWhite=true},
	
	-- custom
	--{"hellraiser92pj512", noWhite=true}, -- example
}