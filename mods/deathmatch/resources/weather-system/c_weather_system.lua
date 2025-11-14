function snowInfoGUI()
	if isElement(GUIEditor.window[1]) then destroyElement(GUIEditor.window[1]) end
	GUIEditor.window[1] = guiCreateWindow(576, 198, 464, 522, "Información del Rol de Nieve", false)
	guiWindowSetSizable(GUIEditor.window[1], false)

	GUIEditor.button[1] = guiCreateButton(11, 487, 436, 25, "Cerrar", false, GUIEditor.window[1])
	addEventHandler("onClientGUIClick", GUIEditor.button[1], function ()
			if isElement(GUIEditor.window[1]) then destroyElement(GUIEditor.window[1]) end
		end, false)
	GUIEditor.tabpanel[1] = guiCreateTabPanel(9, 23, 439, 459, false, GUIEditor.window[1])

	GUIEditor.tab[1] = guiCreateTab("Inicio", GUIEditor.tabpanel[1])

	GUIEditor.memo[1] = guiCreateMemo(5, 7, 427, 424, [[ Hola,

	Diciembre está sobre nosotros, con el invierno a solo 2 semanas de distancia y la nevada aumentando alrededor del mundo. Nuestra zona de rol ficticia, San Andreas, ahora está comenzando a experimentar nevadas y temperaturas de todos los rangos. Este es un evento a nivel de servidor, ya sea que quieras participar visualmente o no, se espera que sigas las reglas.

	Recordatorio:
	/snow para alternar la nevada.
	/groundsnow para alternar los shaders de nieve en el suelo.
	/snowsettings para personalizar la nevada.

	*Nota: la violación de estas reglas puede resultar en castigo administrativo por powergaming.
	*Nota: los quitanieves y las motos de nieve pueden operar como si tuvieran neumáticos de nieve instalados.
	*Nota: las motos de nieve no son motocicletas en términos de restricciones de uso. ]], false, GUIEditor.tab[1])
	guiMemoSetReadOnly(GUIEditor.memo[1], true)

	GUIEditor.tab[2] = guiCreateTab("Nivel 0", GUIEditor.tabpanel[1])

	GUIEditor.memo[2] = guiCreateMemo(5, 7, 427, 424, [[ Escarcha, temperaturas bajo cero (Nivel 0)

	Temperatura: Desde -5°C hasta 0°C | Desde 23°F hasta 32°F

	Aviso del clima: Se aconsejan neumáticos para nieve

	Ajustes de nieve: 0 (solo /snow, no molestes editando a 0)

	REGULACIONES
	Vehículo:
	Velocidad máxima en pavimento: 120 km/h, 135 km/h con neumáticos de nieve
	Velocidad máxima fuera de carretera: 50 km/h, 60 km/h con neumáticos de nieve.
	Mostrar temor al hielo
	Preferir el uso de carreteras recientemente pavimentadas. (Si el servicio de pavimentación está anunciado)
	Rango de visibilidad: Regular, controlado por la densidad de la niebla si la hay.

	Persona:
	Equipamiento de invierno
	Jugar en la nieve, de lo contrario, evitar vagar en el frío sin razón.
	Rango de visibilidad: Regular, controlado por la densidad de la niebla si la hay. ]], false, GUIEditor.tab[2])
	guiMemoSetReadOnly(GUIEditor.memo[2], true)

	GUIEditor.tab[3] = guiCreateTab("Nivel 1", GUIEditor.tabpanel[1])

	GUIEditor.memo[3] = guiCreateMemo(5, 7, 427, 424, [[ Tormenta de nieve (Nivel 1)

	Temperatura: Desde -12°C hasta -6°C | Desde 10°F hasta 21°F

	Aviso del clima: Se aconsejan neumáticos para nieve

	Ajustes de nieve:
	Densidad: 1000
	Tamaño de copo de nieve: 1-3
	Velocidad del viento de nieve: 7
	Velocidad de caída de nieve: 1-3

	REGULACIONES
	Vehículo:
	Velocidad máxima en pavimento: 80 km/h, 90 km/h con neumáticos de nieve
	Velocidad máxima fuera de carretera: 20 km/h, 30 km/h con neumáticos de nieve.
	Mostrar temor al hielo
	Preferir el uso de carreteras recientemente pavimentadas. (Si el servicio de pavimentación está anunciado)
	Motos usadas menos.
	Rango de visibilidad: 80 pies (70 para motocicletas)

	Persona:
	Equipamiento de invierno
	Jugar en la nieve, de lo contrario, evitar vagar en el frío sin razón.
	Rango de visibilidad: 65 pies ]], false, GUIEditor.tab[3])
	guiMemoSetReadOnly(GUIEditor.memo[3], true)

	GUIEditor.tab[4] = guiCreateTab("Nivel 2", GUIEditor.tabpanel[1])

	GUIEditor.memo[4] = guiCreateMemo(5, 7, 427, 424, [[ Tormenta de nieve (Nivel 2)

	Temperatura: Desde -18°C hasta -9°C | Desde -0.4°F hasta 16°F

	Aviso del clima: Se aconsejan neumáticos para nieve
	Aviso del clima: Advertencia de congelamiento
	Aviso del clima: Aeronaves Aterrizadas (IC)

	Ajustes de nieve:
	Densidad: 3500
	Tamaño de copo de nieve: 2-4
	Velocidad del viento de nieve: 40
	Velocidad de caída de nieve: 5-9

	REGULACIONES
	Vehículo:
	Velocidad máxima en pavimento: 50 km/h, 65 km/h con neumáticos de nieve
	Velocidad máxima fuera de carretera: 15 km/h, 20 km/h con neumáticos de nieve
	Mostrar temor al hielo
	Preferir el uso de carreteras recientemente pavimentadas. (Si el servicio de pavimentación está anunciado)
	Motos usadas menos
	Rango de visibilidad: 50 pies (30 para motocicletas)

	Persona:
	Equipamiento de invierno obligatorio
	Jugar en la nieve, de lo contrario, evitar vagar en el frío sin razón.
	Rango de visibilidad: 30 pies ]], false, GUIEditor.tab[4])
	guiMemoSetReadOnly(GUIEditor.memo[4], true)

	GUIEditor.tab[5] = guiCreateTab("Nivel 3", GUIEditor.tabpanel[1])

	GUIEditor.memo[5] = guiCreateMemo(5, 7, 427, 424, [[ Tormenta de nieve (Nivel 3)

	Temperatura: Desde -22°C hasta -9°C | Desde -7.6°F hasta 16°F

	Aviso del clima: Se aconsejan neumáticos para nieve
	Aviso del clima: Advertencia severa de congelamiento
	Aviso del clima: Aeronaves Aterrizadas (IC)

	Ajustes de nieve:
	Densidad: 5000
	Tamaño de copo de nieve: 2-4
	Velocidad del viento de nieve: 80
	Velocidad de caída de nieve: 7-12

	REGULACIONES
	Vehículo:
	Velocidad máxima en pavimento: 35 km/h, 45 km/h con neumáticos de nieve
	Velocidad máxima fuera de carretera: 10 km/h
	Mostrar temor al hielo
	Preferir el uso de carreteras recientemente pavimentadas. (Si el servicio de pavimentación está anunciado)
	Motos no usadas.
	Aeronaves Aterrizadas (OOC)
	Rango de visibilidad: 25 pies

	Persona:
	Equipamiento de invierno obligatorio
	Jugar en la nieve, de lo contrario, evitar vagar en el frío sin razón.
	Nieve densa, imposible correr - trotar muy cansado.
	Nieve fuerte golpeando la piel expuesta.
	Rango de visibilidad: 15 pies ]], false, GUIEditor.tab[5])
	guiMemoSetReadOnly(GUIEditor.memo[5], true)

	GUIEditor.tab[6] = guiCreateTab("Nivel 4", GUIEditor.tabpanel[1])

	GUIEditor.memo[6] = guiCreateMemo(5, 7, 427, 424, [[ Blancura total (Nivel 4)

	Temperatura: Desde -22°C hasta -9°C | Desde -7.6°F hasta 16°F

	Aviso del clima: Se aconsejan neumáticos para nieve
	Aviso del clima: Advertencia severa de congelamiento
	Aviso del clima: Aeronaves Aterrizadas (IC)

	Ajustes de nieve:
	Densidad: 7000
	Tamaño de copo de nieve: 3-5
	Velocidad del viento de nieve: 100
	Velocidad de caída de nieve: 10-15

	REGULACIONES
	Vehículo:
	Velocidad máxima en pavimento: 20 km/h, 30 km/h con neumáticos de nieve
	Velocidad máxima fuera de pavimento: Prohibido
	Mostrar temor al hielo
	Preferir el uso de carreteras recientemente pavimentadas. (Si el servicio de pavimentación está anunciado)
	Motos no usadas.
	Aeronaves Aterrizadas (OOC)
	Rango de visibilidad: 10 pies

	Persona:
	Equipamiento de invierno obligatorio
	Jugar en la nieve, de lo contrario, evitar vagar en el frío sin razón.
	Nieve densa, imposible correr - trotar muy cansado.
	Nieve fuerte golpeando la piel expuesta.
	Rango de visibilidad: 5 pies ]], false, GUIEditor.tab[6])
	guiMemoSetReadOnly(GUIEditor.memo[6], true)
end
--addCommandHandler("snowinfo", snowInfoGUI, false, false)
