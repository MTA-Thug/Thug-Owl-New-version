local 

guiIntroLabel1Bo = nil
guiIntroProceedButtonBo = nil
guiIntroWindowBo = nil
guiQuestionLabelBo = nil
guiQuestionAnswer1RadioBo = nil
guiQuestionAnswer2RadioBo = nil
guiQuestionAnswer3RadioBo = nil
guiQuestionWindowBo = nil
guiFinalPassTextLabelBo = nil
guiFinalFailTextLabelBo = nil
guiFinalRegisterButtonBo = nil
guiFinalCloseButtonBo = nil
guiFinishWindowBo = nil

-- variable for the max number of possible questions
local NoQuestions = 10
local NoQuestionToAnswer = 7
local correctAnswers = 0
local passPercent = 80
		
selection = {}

-- functon makes the intro window for the quiz
function createlicenseBoatTestIntroWindow()
	showCursor(true)
	local screenwidth, screenheight = guiGetScreenSize ()
	local Width = 450
	local Height = 200
	local X = (screenwidth - Width)/2
	local Y = (screenheight - Height)/2
	
	-- Crear la ventana de introducción
guiIntroWindowBo = guiCreateWindow(X, Y, Width, Height, "Examen Teórico de Navegación", false)
	
guiCreateStaticImage(0.35, 0.1, 0.3, 0.2, "banner.png", true, guiIntroWindowBo)
	
guiIntroLabel1Bo = guiCreateLabel(0, 0.3, 1, 0.5, [[Ahora procederás con el examen teórico de navegación. Se te harán siete preguntas basadas en la teoría de navegación. Debes obtener al menos el 90 por ciento para aprobar.

Buena suerte.]], true, guiIntroWindowBo)
	
guiLabelSetHorizontalAlign(guiIntroLabel1Bo, "center", true)
guiSetFont(guiIntroLabel1Bo, "default-bold-small")
	
guiIntroProceedButtonBo = guiCreateButton(0.4, 0.75, 0.2, 0.1, "Comenzar Examen", true, guiIntroWindowBo)
	
addEventHandler("onClientGUIClick", guiIntroProceedButtonBo, function(button, state)
	if(button == "left" and state == "up") then
		-- Comenzar el cuestionario y ocultar la ventana de introducción
		startBoatLicenceTest()
		guiSetVisible(guiIntroWindowBo, false)
	end
 end, false)
end
-- Función para crear la ventana de preguntas
function createBoatLicenseQuestionWindow(number)
	local screenwidth, screenheight = guiGetScreenSize()
	
	local Width = 450
	local Height = 200
	local X = (screenwidth - Width) / 2
	local Y = (screenheight - Height) / 2
	
	-- Crear la ventana
	guiQuestionWindowBo = guiCreateWindow(X, Y, Width, Height, "Pregunta " .. number .. " de " .. NoQuestionToAnswer, false)
	
	guiQuestionLabelBo = guiCreateLabel(0.1, 0.2, 0.9, 0.2, selection[number][1], true, guiQuestionWindowBo)
	guiSetFont(guiQuestionLabelBo, "default-bold-small")
	guiLabelSetHorizontalAlign(guiQuestionLabelBo, "left", true)
	
	if not(selection[number][2] == "nil") then
		guiQuestionAnswer1RadioBo = guiCreateRadioButton(0.1, 0.4, 0.9, 0.1, selection[number][2], true, guiQuestionWindowBo)
	end
	
	if not(selection[number][3] == "nil") then
		guiQuestionAnswer2RadioBo = guiCreateRadioButton(0.1, 0.5, 0.9, 0.1, selection[number][3], true, guiQuestionWindowBo)
	end
	
	if not(selection[number][4] == "nil") then
		guiQuestionAnswer3RadioBo = guiCreateRadioButton(0.1, 0.6, 0.9, 0.1, selection[number][4], true, guiQuestionWindowBo)
	end
	
	-- Si hay más preguntas, crear un botón de "siguiente pregunta"
	if number < NoQuestionToAnswer then
		guiQuestionNextButtonBo = guiCreateButton(0.4, 0.75, 0.2, 0.1, "Siguiente Pregunta", true, guiQuestionWindowBo)
		
		addEventHandler("onClientGUIClick", guiQuestionNextButtonBo, function(button, state)
			if(button == "left" and state == "up") then
				local selectedAnswer = 0
			
				-- Verificar los botones de radio y asignar la variable selectedAnswer a la respuesta seleccionada
				if guiRadioButtonGetSelected(guiQuestionAnswer1RadioBo) then
					selectedAnswer = 1
				elseif guiRadioButtonGetSelected(guiQuestionAnswer2RadioBo) then
					selectedAnswer = 2
				elseif guiRadioButtonGetSelected(guiQuestionAnswer3RadioBo) then
					selectedAnswer = 3
				else
					selectedAnswer = 0
				end
				
				-- No permitir que el jugador continúe si no ha seleccionado una respuesta
				if selectedAnswer ~= 0 then
					-- Si la selección es la misma que la respuesta correcta, aumentar las respuestas correctas en 1
					if selectedAnswer == selection[number][5] then
						correctAnswers = correctAnswers + 1
					end
				
					-- Ocultar la ventana actual y crear una nueva ventana para la siguiente pregunta
					guiSetVisible(guiQuestionWindowBo, false)
					createBoatLicenseQuestionWindow(number + 1)
				end
			end
		end, false)
	else
		guiQuestionSumbitButtonBo = guiCreateButton(0.4, 0.75, 0.3, 0.1, "Enviar Respuestas", true, guiQuestionWindowBo)
		
		-- Manejador para cuando el jugador hace clic en enviar
		addEventHandler("onClientGUIClick", guiQuestionSumbitButtonBo, function(button, state)
			if(button == "left" and state == "up") then
				local selectedAnswer = 0
			
				-- Verificar los botones de radio y asignar la variable selectedAnswer a la respuesta seleccionada
				if guiRadioButtonGetSelected(guiQuestionAnswer1RadioBo) then
					selectedAnswer = 1
				elseif guiRadioButtonGetSelected(guiQuestionAnswer2RadioBo) then
					selectedAnswer = 2
				elseif guiRadioButtonGetSelected(guiQuestionAnswer3RadioBo) then
					selectedAnswer = 3
				elseif guiRadioButtonGetSelected(guiQuestionAnswer4RadioBo) then
					selectedAnswer = 4
				else
					selectedAnswer = 0
				end
				
				-- No permitir que el jugador continúe si no ha seleccionado una respuesta
				if selectedAnswer ~= 0 then
					-- Si la selección es la misma que la respuesta correcta, aumentar las respuestas correctas en 1
					if selectedAnswer == selection[number][5] then
						correctAnswers = correctAnswers + 1
					end
				
					-- Ocultar la ventana actual y crear la ventana de finalización
					guiSetVisible(guiQuestionWindowBo, false)
					createBoatTestFinishWindow()
				end
			end
		end, false)
	end
end

-- Función para crear la ventana que muestra el resultado final
function createBoatTestFinishWindow()
	local score = math.floor((correctAnswers / NoQuestionToAnswer) * 100)

	local screenwidth, screenheight = guiGetScreenSize()
	
	local Width = 450
	local Height = 200
	local X = (screenwidth - Width) / 2
	local Y = (screenheight - Height) / 2
	
	-- Crear la ventana
	guiFinishWindowBo = guiCreateWindow(X, Y, Width, Height, "Fin del examen", false)
	
	if score >= passPercent then
		guiCreateStaticImage(0.35, 0.1, 0.3, 0.2, "pass.png", true, guiFinishWindowBo)
	
		guiFinalPassLabelBo = guiCreateLabel(0, 0.3, 1, 0.1, "¡Felicidades! Has aprobado el examen teórico de navegación.", true, guiFinishWindowBo)
		guiSetFont(guiFinalPassLabelBo, "default-bold-small")
		guiLabelSetHorizontalAlign(guiFinalPassLabelBo, "center")
		guiLabelSetColor(guiFinalPassLabelBo, 0, 255, 0)
		
		guiFinalPassTextLabelBo = guiCreateLabel(0, 0.4, 1, 0.4, "Obtuviste " .. score .. "%, y la nota de aprobación es " .. passPercent .. "%. ¡Bien hecho!", true, guiFinishWindowBo)
		guiLabelSetHorizontalAlign(guiFinalPassTextLabelBo, "center", true)
		
		guiFinalRegisterButtonBo = guiCreateButton(0.35, 0.8, 0.3, 0.1, "Continuar", true, guiFinishWindowBo)
		
		-- Si el jugador ha aprobado el cuestionario y hace clic en continuar
		addEventHandler("onClientGUIClick", guiFinalRegisterButtonBo, function(button, state)
			if(button == "left" and state == "up") then
				-- Actualizar los datos del jugador para indicar que ha aprobado la teoría.
				
				-- Restablecer las respuestas correctas
				correctAnswers = 0
				toggleAllControls(true)
				-- Limpiar
				destroyElement(guiIntroLabel1Bo)
				destroyElement(guiIntroProceedButtonBo)
				destroyElement(guiIntroWindowBo)
				destroyElement(guiQuestionLabelBo)
				destroyElement(guiQuestionAnswer1RadioBo)
				destroyElement(guiQuestionAnswer2RadioBo)
				destroyElement(guiQuestionAnswer3RadioBo)
				destroyElement(guiQuestionWindowBo)
				destroyElement(guiFinalPassTextLabelBo)
				destroyElement(guiFinalRegisterButtonBo)
				destroyElement(guiFinishWindowBo)
				guiIntroLabel1Bo = nil
				guiIntroProceedButtonBo = nil
				guiIntroWindowBo = nil
				guiQuestionLabelBo = nil
				guiQuestionAnswer1RadioBo = nil
				guiQuestionAnswer2RadioBo = nil
				guiQuestionAnswer3RadioBo = nil
				guiQuestionWindowBo = nil
				guiFinalPassTextLabelBo = nil
				guiFinalRegisterButtonBo = nil
				guiFinishWindowBo = nil
				
				correctAnswers = 0
				selection = {}
				
				showCursor(false)
				
				triggerServerEvent("acceptBoatLicense", localPlayer)
			end
		end, false)
		
	else -- el jugador ha fallado, 
	
	guiCreateStaticImage(0.35, 0.1, 0.3, 0.2, "fail.png", true, guiFinishWindowBo)
	
	guiFinalFailLabelBo = guiCreateLabel(0, 0.3, 1, 0.1, "Lo siento, no has aprobado esta vez.", true, guiFinishWindowBo)
	guiSetFont(guiFinalFailLabelBo, "default-bold-small")
	guiLabelSetHorizontalAlign(guiFinalFailLabelBo, "center")
	guiLabelSetColor(guiFinalFailLabelBo, 255, 0, 0)
	
	guiFinalFailTextLabelBo = guiCreateLabel(0, 0.4, 1, 0.4, "Obtuviste " .. math.ceil(score) .. "%, y la nota de aprobación es " .. passPercent .. "%.", true, guiFinishWindowBo)
	guiLabelSetHorizontalAlign(guiFinalFailTextLabelBo, "center", true)
	
	guiFinalCloseButtonBo = guiCreateButton(0.2, 0.8, 0.25, 0.1, "Cerrar", true, guiFinishWindowBo)
	
	-- si el jugador hace clic en el botón de cerrar
	addEventHandler("onClientGUIClick", guiFinalCloseButtonBo, function(button, state)
		if(button == "left" and state == "up") then
			destroyElement(guiIntroLabel1Bo)
			destroyElement(guiIntroProceedButtonBo)
			destroyElement(guiIntroWindowBo)
			destroyElement(guiQuestionLabelBo)
			destroyElement(guiQuestionAnswer1RadioBo)
			destroyElement(guiQuestionAnswer2RadioBo)
			destroyElement(guiQuestionAnswer3RadioBo)
			destroyElement(guiQuestionWindowBo)
			destroyElement(guiFinalPassTextLabelBo)
			destroyElement(guiFinalRegisterButtonBo)
			destroyElement(guiFinishWindowBo)
			guiIntroLabel1Bo = nil
			guiIntroProceedButtonBo = nil
			guiIntroWindowBo = nil
			guiQuestionLabelBo = nil
			guiQuestionAnswer1RadioBo = nil
			guiQuestionAnswer2RadioBo = nil
			guiQuestionAnswer3RadioBo = nil
			guiQuestionWindowBo = nil
			guiFinalPassTextLabelBo = nil
			guiFinalRegisterButtonBo = nil
			guiFinishWindowBo = nil
			
			selection = {}
			correctAnswers = 0
			
			showCursor(false)
		end
	end, false)
 end
        
end
-- Función para iniciar el cuestionario
function startBoatLicenceTest()
	-- Elegir un conjunto aleatorio de preguntas
	chooseBoatTestQuestions()
	-- Crear la ventana de preguntas con la pregunta número 1
	createBoatLicenseQuestionWindow(1)
end

-- Función para elegir las preguntas que se usarán en el cuestionario
function chooseBoatTestQuestions()
	-- Bucle a través de selecciones y hacer que cada una sea una pregunta aleatoria
	for i = 1, 10 do
		-- Elegir un número aleatorio entre 1 y el número máximo de preguntas
		local number = math.random(1, NoQuestions)
		
		-- Verificar si la pregunta ya ha sido seleccionada
		if testBoatQuestionAlreadyUsed(number) then
			repeat -- si lo ha sido, seguir cambiando el número hasta que no lo haya sido
				number = math.random(1, NoQuestions)
			until not testBoatQuestionAlreadyUsed(number)
		end
		
		-- Establecer la pregunta a la aleatoria
		selection[i] = questionsBoat[number]
	end
end

-- Función que devuelve verdadero si la pregunta ya ha sido utilizada
function testBoatQuestionAlreadyUsed(number)
	local same = 0
	
	-- Bucle a través de todas las preguntas seleccionadas actuales
	for i, j in pairs(selection) do
		-- Si una pregunta seleccionada es la misma que la nueva pregunta
		if j[1] == questionsBoat[number][1] then
			same = 1 -- establecer same a 1
		end
	end
	
	-- Si same es 1, la pregunta ya ha sido seleccionada, devolver verdadero
	if same == 1 then
		return true
	else
		return false
	end
end