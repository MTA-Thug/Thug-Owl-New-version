loadstring(exports.dgs:dgsG2DLoadHooker())()  --Load G2D Hooker

--MAXIME
local deathSound = nil
local ckSound = nil
function playerWasted (thePlayer)
	deathSound = playSound("deathFX/wasted.mp3",false)
	setSoundVolume(deathSound, 0.2)
	setGameSpeed (0.1)
end
addEventHandler ( "onClientPlayerWasted", localPlayer, playerWasted )

function playerSpawn()
	if deathSound and isElement(deathSound) then
		destroyElement(deathSound)
	end
	setGameSpeed (1)
end
addEventHandler ( "onClientPlayerSpawn", localPlayer, playerSpawn )
local sx, sy = guiGetScreenSize()
local gui = {}
function showCkWindow()
	triggerServerEvent("updateCharacters", localPlayer)
	setTimer(function()
		triggerEvent("accounts:logout", localPlayer)
		setGameSpeed (1)
		closeCkWindow()

		ckSound = playSound("deathFX/cked.mp3", false)
		setSoundVolume(ckSound, 0.4)

		triggerEvent("es-system:closeRespawnButton", localPlayer)

		gui.window = guiCreateWindow(sx/2-350/2, sy/2-300/2, 350, 300, "¡Has sido CK'd!", false)

		gui.label = guiCreateLabel(0.05, 0.05, 0.9, 0.7, string.gsub(getPlayerName(localPlayer), "_", " ").." ha sido CK-ed recientemente!\n\nCK (Character killing) es la forma menos común en que un personaje es eliminado en el juego y se usa solo en situaciones donde es necesario. \n\nCuando mueres por un CK, es permanente y la única forma de recuperar los bienes que pertenecían a este personaje es a través de un perk de transferencia de estadísticas en Características Premium (F10).\n\nAhora serás redirigido a la pantalla de selección de personajes ya que era la única opción que tenías.", true, gui.window)
		guiLabelSetHorizontalAlign(gui.label, "left", true)
		guiLabelSetVerticalAlign(gui.label, "center", true)

		gui.bClose = guiCreateButton(0.05, 0.8, 0.9, 0.15, "OK", true, gui.window)
		addEventHandler("onClientGUIClick", gui.bClose,
		function ()
			if source == gui.bClose then
				closeCkWindow()
			end
		end, false)
	end, 2000, 1)
end
addEvent("showCkWindow", true)
addEventHandler ( "showCkWindow", localPlayer, showCkWindow )

function closeCkWindow()
	if gui.window and isElement(gui.window) then
		destroyElement(gui.window)
		--setElementData(localPlayer, "exclusiveGUI", false, false)
	end
end
