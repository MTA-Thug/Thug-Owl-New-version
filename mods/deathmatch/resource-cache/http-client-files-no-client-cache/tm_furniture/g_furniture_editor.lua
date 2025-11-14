controlsTable = {
	controlsTitle = "Editor Muebles",
	
	controls = {
		[1] = {key="MOUSELOOK", name="Mover vista", tooltip="Mueve el objetivo de la cámara."},
		[2] = {key="MOUSERIGHT", name="Opciones de objetos", tooltip="Haga clic con el botón derecho en un objeto para ver sus opciones."},
		[3] = {key="M", name="Habilitar el Mouse", tooltip="Alterna el cursor del ratón."},
		[4] = {key="R", name="Alternar la rotación", tooltip="Alternar el modo de rotación del objeto."},
		[5] = {key="W", name="Avanzar", tooltip="Mueva la posición de la cámara/objeto hacia adelante."},
		[6] = {key="A", name="Muévete a la izquierda", tooltip="Mueva la posición de la cámara/objeto a la izquierda."},
		[7] = {key="S", name="Mover hacia atás", tooltip="Mueva la posición de la cámara/objeto hacia atrás."},
		[8] = {key="D", name="Muévete a la derecha", tooltip="Mueva la posición de la cámara/objeto a la izquierda."},
		[9] = {key="E", name="Subir", tooltip="Mueve la cámara del objeto hacia arriba."},
		[10] = {key="Q", name="Bajar", tooltip="Baja la velocidad de la cámara/objeto."},
		[11] = {key="LALT", name="Velocidad lenta", tooltip="Ralentizar la velocidad de la cámara/objeto."},
		[12] = {key="LSHIFT", name="Velocidad rápida", tooltip="Acelera la velocidad de la cámara/objeto."},
		[13] = {key="F", name="Gerente de muebles", tooltip="Abra un panel de interfaz de usuario para administrar fácilmente los muebles."},
		[14] = {key="ENTER", name="Editor de salida", tooltip="Sal del editor de muebles. (Todos los cambios se guardan automáticamente)"},
	}
}

-- camera options
cameraOptions = {
	normalMaxSpeed = 0.05,
	slowMaxSpeed = 0.01,
	fastMaxSpeed = 0.3,
	smoothMovement = true,
	acceleration = 0.3,
	decceleration = 0.15,
	mouseSensitivity = 0.1,
	maxYAngle = 188,
	key_fastMove = "lshift",
	key_slowMove = "lalt",
	key_forward = "w",
	key_backward = "s",
	key_left = "a",
	key_right = "d",
	key_up = "e",
	key_down = "q",
}