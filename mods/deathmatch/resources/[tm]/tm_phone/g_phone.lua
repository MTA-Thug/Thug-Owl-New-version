pageTitleColor = tocolor(0, 0, 0, 255)
pageTitleColor2 = tocolor(255, 255, 255, 175)
phoneAccentColor = {31,133,222} -- also replace 249,139,6 in style/tm_phone/styleSettings.txt with whatever you change this to, but minus the {} 
anticheatRes = "anticheat" -- what is your anticheat resource called? anticheat, or anticheat?
integrationOrGlobal = "integration"

-- do you want to output green text to all players showing new adverts?
outputAdvertText = true
outputNewsText = true
useCustomAnim = true

loudspeakerDistance = 5
phoneSpeakDistance = 3

hotlineNumbers = {
	[911] = {
		hotlineEnabled = true,
		hotlineName = "911 Emergencias",
		hotlineTag = "[911]",
		hotlineColor = {255, 255, 0},
		operatorName = "Operadora del 911",
		outputGreeting = "Central al habla,",
		callReceived = "se ha recibido una llamada de:",
		factions = {1, 5},
		jobID = false,
		playDispatchSound = 1,
		requiresDuty = false,
		requiresRadio = true,
		didNotUnderstand = "Lo siento, no entendí eso, ¿podrías repetirlo?", -- only required for 911 for checkService()
		questions = {
			{msg="911, ¿qué servicio de emergencia necesitas?", ans="service"},
			{msg="¿Cuál es tu nombre?", ans="name"},
			{msg="¿Cuál es tu ubicación?", ans="location"},
			{msg="¿Cuál es la emergencia?", ans="emergency"},
			{msg="Gracias, tu llamada se ha procesado y se despachará una unidad."},
		},
	},
	[311] = {
		hotlineEnabled = true,
		hotlineName = "LSPD NO-Emergencia",
		hotlineTag = "[311]",
		hotlineColor = {255, 255, 255},
		operatorName = "LSPD Desk",
		outputGreeting = "Central al habla,",
		callReceived = "se ha recibido una llamada de:",
		factions = {1},
		jobID = false,
		playDispatchSound = 1,
		requiresDuty = false,
		requiresRadio = true,
		questions = {
			{msg="LSPD No-Emergencia, ¿cómo puedo ayudar??", ans="request"},
			{msg="¿Cuál es tu nombre?", ans="name"},
			{msg="Gracias por la llamada, nos pondremos en contacto contigo lo antes posible."},
		},
	},
[411] = {
    hotlineEnabled = true,
    hotlineName = "LSES No Emergencia",
    hotlineTag = "[411]",
    hotlineColor = {255, 50, 50},
    operatorName = "Recepción LSES",
    outputGreeting = "Hablando la Recepción,",
    callReceived = "ha entrado una llamada de:",
    factions = {5},
    jobID = false,
    playDispatchSound = 1,
    requiresDuty = false,
    requiresRadio = true,
    questions = {
        {msg="Oficina de No Emergencia de LSES, ¿en qué puedo ayudarle?", ans="request"},
        {msg="¿Cuál es su nombre?", ans="name"},
        {msg="Gracias por llamar, nos pondremos en contacto con usted lo antes posible."},
    },
},
[511] = {
    hotlineEnabled = true,
    hotlineName = "Gobierno de SA",
    hotlineTag = "[511]",
    hotlineColor = {255, 255, 255},
    operatorName = "Recepción GobSA",
    outputGreeting = "Hablando la Recepción,",
    callReceived = "ha entrado una llamada de:",
    factions = {2},
    jobID = false,
    playDispatchSound = 1,
    requiresDuty = false,
    requiresRadio = true,
    questions = {
        {msg="Oficina del Gobierno de San Andreas, ¿en qué puedo ayudarle?", ans="request"},
        {msg="¿Cuál es su nombre?", ans="name"},
        {msg="Gracias por llamar, nos pondremos en contacto con usted lo antes posible."},
    },
},
[9021] = {
    hotlineEnabled = true,
    hotlineName = "Gitanos Motorshop",
    hotlineTag = "[GM]",
    hotlineColor = {255, 255, 50},
    operatorName = "Operador de Metro",
    outputGreeting = "Hablando la Despacho,",
    callReceived = "ha entrado una llamada de:",
    factions = {9},
    jobID = false,
    playDispatchSound = 1,
    requiresDuty = true,
    requiresRadio = true,
    questions = {
        {msg="Oficina de Gitanos Motorshop, ¿en qué puedo ayudarle?", ans="request"},
        {msg="¿Cuál es su nombre?", ans="name"},
        {msg="Gracias por llamar, nos pondremos en contacto con usted lo antes posible."},
    },
},
[8294] = {
    hotlineEnabled = true,
    hotlineName = "Compañía de Taxis Amarillos",
    hotlineTag = "[YCC]",
    hotlineColor = {255, 255, 0},
    operatorName = "Operador de Taxi",
    outputGreeting = "Rango de YCC,",
    callReceived = "ha entrado una llamada de:",
    factions = false,
    jobID = 2,
    playDispatchSound = 1,
    requiresDuty = false,
    requiresRadio = false,
    questions = {
        {msg="Compañía de Taxis Amarillos, ¿puedo tomar un nombre?", ans="name"},
        {msg="¿Dónde necesita que lo recojan?", ans="location"},
        {msg="¿A dónde necesita ir?", ans="designation"},
        {msg="Gracias por llamar, asignaremos un conductor lo antes posible."},
    },
},
--[[[7332] = {
    hotlineEnabled = true,
    hotlineName = "San Andreas Network",
    hotlineTag = "[SAN]",
    hotlineColor = {255, 255, 255},
    operatorName = "Secretario de SAN",
    outputGreeting = "Recepción de SAN,",
    callReceived = "ha entrado una llamada de:",
    factions = {29},
    jobID = false,
    playDispatchSound = 1,
    requiresDuty = false,
    requiresRadio = false,
    questions = {
        {msg="Red de San Andreas, ¿puedo tomar un nombre?", ans="name"},
        {msg="¿En qué puedo ayudarle hoy?", ans="request"},
        {msg="Gracias por llamar, pasaré su mensaje."},
    },
},
[5555] = {
    hotlineEnabled = true,
    hotlineName = "Administración Federal de Aviación",
    hotlineTag = "[FAA]",
    hotlineColor = {255, 255, 255},
    operatorName = "Secretario de FAA",
    outputGreeting = "Recepción de FAA,",
    callReceived = "ha entrado una llamada de:",
    factions = {30},
    jobID = false,
    playDispatchSound = 1,
    requiresDuty = false,
    requiresRadio = false,
    questions = {
        {msg="Administración Federal de Aviación, ¿puedo tomar un nombre?", ans="name"},
        {msg="¿En qué puedo ayudarle hoy?", ans="request"},
        {msg="Gracias por llamar, pasaré su mensaje."},
    },
},
[211] = {
    hotlineEnabled = true,
    hotlineName = "Tribunales de Los Santos",
    hotlineTag = "[LSC]",
    hotlineColor = {255, 255, 255},
    operatorName = "Secretario de LSC",
    outputGreeting = "Recepción de LSC,",
    callReceived = "ha entrado una llamada de:",
    factions = {32},
    jobID = false,
    playDispatchSound = 1,
    requiresDuty = false,
    requiresRadio = false,
    questions = {
        {msg="Tribunales de Los Santos, ¿puedo tomar un nombre?", ans="name"},
        {msg="¿En qué puedo ayudarle hoy?", ans="request"},
        {msg="Gracias por llamar, pasaré su mensaje."},
    },
},
[7233] = {
    hotlineEnabled = true,
    hotlineName = "Grupo de Carga",
    hotlineTag = "[CG]",
    hotlineColor = {255, 255, 255},
    operatorName = "Secretario de CG",
    outputGreeting = "Recepción de CG,",
    callReceived = "ha entrado una llamada de:",
    factions = {31},
    jobID = false,
    playDispatchSound = 1,
    requiresDuty = false,
    requiresRadio = false,
    questions = {
        {msg="Grupo de Carga, ¿puedo tomar un nombre?", ans="name"},
        {msg="¿En qué puedo ayudarle hoy?", ans="request"},
        {msg="Gracias por llamar, pasaré su mensaje."},
		},
	},--]]
}

noReplyNumbers = {
	[9021] = true,
	[7575] = true,
}

weatherDetails = {
	[0] = {name="Extra Soleado", temp=32, icon = "files/icons/weather/sunny.png"},
	[1] = {name="Soleado", temp=28, icon = "files/icons/weather/sunny.png"},
	[2] = {name="Extra Soleado y con Neblina", temp=29, icon = "files/icons/weather/sunnysmoggy.png"},
	[3] = {name="Soleado y con Neblina", temp=26, icon = "files/icons/weather/sunnysmoggy.png"},
	[4] = {name="Nublado", temp=22, icon = "files/icons/weather/cloudy.png"},
	[5] = {name="Soleado", temp=24, icon = "files/icons/weather/sunny.png"},
	[6] = {name="Nublado", temp=20, icon = "files/icons/weather/cloudy.png"},
	[7] = {name="Nublado", temp=20, icon = "files/icons/weather/cloudy.png"},
	[8] = {name="Lluvioso", temp=15, icon = "files/icons/weather/rain.png"},
	[9] = {name="Brumoso", temp=15, icon = "files/icons/weather/foggy.png"},
	[10] = {name="Soleado", temp=30, icon = "files/icons/weather/sunny.png"},
	[11] = {name="Soleado", temp=35, icon = "files/icons/weather/sunny.png"},
	[12] = {name="Nublado", temp=20, icon = "files/icons/weather/cloudy.png"},
	[13] = {name="Extra Soleado", temp=32, icon = "files/icons/weather/extrasunny.png"},
	[14] = {name="Soleado", temp=28, icon = "files/icons/weather/sunny.png"},
	[15] = {name="Nublado", temp=20, icon = "files/icons/weather/cloudy.png"},
	[16] = {name="Lluvioso", temp=15, icon = "files/icons/weather/rain.png"},
	[17] = {name="Extra Soleado", temp=32, icon = "files/icons/weather/extrasunny.png"},
	[18] = {name="Soleado", temp=28, icon = "files/icons/weather/sunny.png"},
}

phoneButtons = {
	[1] = {displayName = "Ajustes", name = "settings", image="files/icons/Settings.png"},
	[2] = {displayName = "Mapas", name = "maps", image="files/icons/Maps.png"},
	[3] = {displayName = "Wallet", name = "wallet", image="files/icons/Wallet.png"},
	[4] = {displayName = "Notas", name = "notes", image="files/icons/Notes.png"},
	[5] = {displayName = "Clima", name = "weather", image="files/icons/Weather.png"},
	[6] = {displayName = "Telefono", name = "phone", image="files/icons/Phone.png"},
	[7] = {displayName = "Mensajes", name = "messages", image="files/icons/Messages.png"},
	[8] = {displayName = "Contactos", name = "contacts", image="files/icons/Contacts.png"},
	[9] = {displayName = "Agenda", name = "phonebook", image="files/icons/Phonebook.png"},
	[10] = {displayName = "Calculadora", name = "calculator", appStore=true, image="files/icons/Calculator.png", desc="¡Una calculadora clásica, ahora en tu teléfono! ¿Qué más podrías querer?"},
	[11] = {displayName = "App Store", name = "appstore", image="files/icons/AppStore.png"},
	[12] = {displayName = "YouTube", name = "youtube", image="files/icons/YouTube.png", appStore = true, desc="El líder mundial en plataformas de medios en línea. Ya sea que estés buscando algo para ver y matar el tiempo, o mantenerte al día con tus YouTubers favoritos, ¡ven y únete!"},
	[13] = {displayName = "YT Music", name = "youtubemusic", image="files/icons/YouTubeMusic.png", appStore = true, desc="¿Buscas música para escuchar en el gimnasio? ¿Buscas una canción específica? ¿O estás buscando algo nuevo? ¡Te tenemos cubierto!"},
	[14] = {displayName = "Google", name = "google", image="files/icons/Google.png", appStore = true, desc="Google es un motor de búsqueda que se puede usar para encontrar lo que estás buscando."},
	[15] = {displayName = "Snake", name = "snake", image="files/icons/Snake.png", appStore = true, desc="Snake es un juego retro que se originó en algunos de los primeros teléfonos móviles."},
	[16] = {displayName = "Flappy Dino", name = "flappydino", image="files/icons/FlappyDino.png", appStore = true, desc="Una versión prehistórica de un juego móvil viral pero controvertido."},
	[17] = {displayName = "Salud", name = "health", appStore=true, image="files/icons/Health.png"},
	[18] = {displayName = "Noticias", name = "news", image="files/icons/News.png", appStore = true, desc="¿Quieres estar al día con lo que está pasando en Los Santos? ¡Descarga la aplicación oficial ahora!"},
	[19] = {displayName = "Marketplace", name = "marketplace", image="files/icons/Marketplace.png", appStore = true, desc="Marketplace es un mercado en línea localizado que te permite comprar, vender e intercambiar bienes con otras personas locales."},
--[20] = {displayName = "Dark Market", name = "darkmarket", image="files/icons/DarkMarket.png", appStore = true, desc="Se recomienda no descargar esta aplicación.\n\nDescárgala bajo tu propio riesgo."},
}


wallpapers = {
	[1] = {wallpapername = "Personalizado", image="files/wallpapers/1.png", textColor={0, 0, 0}},
	[2] = {wallpapername = "Galaxia", image="files/wallpapers/2.png", textColor={255, 255, 255}},
	[3] = {wallpapername = "Tokio", image="files/wallpapers/3.png", textColor={255, 255, 255}},
	[4] = {wallpapername = "Naturaleza", image="files/wallpapers/4.png", textColor={255, 255, 255}},
	[5] = {wallpapername = "Floración", image="files/wallpapers/5.png", textColor={255, 255, 255}},
	[6] = {wallpapername = "Corazones", image="files/wallpapers/6.png", textColor={255, 255, 255}},
	[7] = {wallpapername = "Puente Nocturno", image="files/wallpapers/7.png", textColor={255, 255, 255}},
	[8] = {wallpapername = "Camuflaje", image="files/wallpapers/8.png", textColor={255, 255, 255}},
	[9] = {wallpapername = "Espacio", image="files/wallpapers/9.png", textColor={255, 255, 255}},
	[10] = {wallpapername = "Bosque de Galaxias", image="files/wallpapers/10.png", textColor={255, 255, 255}},
	[11] = {wallpapername = "Mantente Fresco", image="files/wallpapers/11.png", textColor={255, 255, 255}},
	[12] = {wallpapername = "Abstracto", image="files/wallpapers/12.png", textColor={255, 255, 255}},
	[13] = {wallpapername = "Nubes", image="files/wallpapers/13.png", textColor={255, 255, 255}},
	[14] = {wallpapername = "Motociclista", image="files/wallpapers/14.png", textColor={255, 255, 255}},
	[15] = {wallpapername = "Mármol", image="files/wallpapers/15.png", textColor={255, 255, 255}},
	[16] = {wallpapername = "Tokio", image="files/wallpapers/16.png", textColor={255, 255, 255}},
	[17] = {wallpapername = "Naturaleza", image="files/wallpapers/17.png", textColor={255, 255, 255}},
	[18] = {wallpapername = "Floración", image="files/wallpapers/18.png", textColor={0, 0, 0}},
	[19] = {wallpapername = "Corazones", image="files/wallpapers/19.png", textColor={0, 0, 0}},
	[20] = {wallpapername = "Puente Nocturno", image="files/wallpapers/20.png", textColor={255, 255, 255}},
	[21] = {wallpapername = "Camuflaje", image="files/wallpapers/21.png", textColor={255, 255, 255}},
	[22] = {wallpapername = "Espacio", image="files/wallpapers/22.png", textColor={255, 255, 255}},
	[23] = {wallpapername = "Bosque de Galaxias", image="files/wallpapers/23.png", textColor={255, 255, 255}},
	[24] = {wallpapername = "Mantente Fresco", image="files/wallpapers/24.png", textColor={0, 0, 0}},
	[25] = {wallpapername = "Abstracto", image="files/wallpapers/25.png", textColor={255, 255, 255}},
}

phoneCases = {
	[1] = {displayName="Ninguno"},
	[2] = {displayName="Funda Verde", image="files/cases/green.png"},
	[3] = {displayName="Funda Azul", image="files/cases/blue.png"},
	[4] = {displayName="Funda Rosa", image="files/cases/pink.png"},
	[5] = {displayName="Funda Dorada", image="files/cases/gold.png"},
	[6] = {displayName="Funda Roja", image="files/cases/red.png"},
	[7] = {displayName="Funda Supreme", image="files/cases/supreme.png"},
	[8] = {displayName="Funda BAPE x OVO", image="files/cases/bapeovo.png"},
}

customWallpaperID = 1

-- NO CAMBIES EL ID DE VIBRACIÓN
ringtones = {
	[1] = {ringtonename = "Jingle", sound="files/sounds/ring1.mp3", volume=0.4},
	[2] = {ringtonename = "Antiguo", sound="files/sounds/ring2.mp3", volume=0.4},
	[3] = {ringtonename = "Ciber", sound="files/sounds/ring3.mp3", volume=0.4},
	[4] = {ringtonename = "Campana", sound="files/sounds/ring4.mp3", volume=0.8},
	[5] = {ringtonename = "Vibración", sound="files/sounds/vibrate.mp3", volume=0.8, hidden=true},
	[6] = {ringtonename = "Timbre Lindo", sound="files/sounds/ring5.wav", volume=0.4},
	[7] = {ringtonename = "Teléfono Retro", sound="files/sounds/ring6.wav", volume=0.8},
	[8] = {ringtonename = "Teléfono Rotativo", sound="files/sounds/ring7.wav", volume=0.4},
}

-- NO CAMBIES EL ID DE VIBRACIÓN
messagetones = {
	[1] = {messagetonename = "Campana", sound="files/sounds/sms1.mp3", volume=0.4},
	[2] = {messagetonename = "Nivel Alto", sound="files/sounds/sms2.mp3", volume=0.4},
	[3] = {messagetonename = "Campana Larga", sound="files/sounds/sms3.mp3", volume=0.4},
	[4] = {messagetonename = "Vibración", sound="files/sounds/vibrate.mp3", volume=0.4, hidden=true},
	[5] = {messagetonename = "Beat de SMS", sound="files/sounds/sms4.mp3", volume=0.4},
	[6] = {messagetonename = "Canción de SMS", sound="files/sounds/sms5.mp3", volume=0.4},
}

blips_name = {
    [0] = "Parada de autobús",
    [2] = "Vehículo localizado",
    [5] = "LSIA",
    [22] = "Hospital",
    [11] = "Desguace",
    [14] = "Fábrica",
    [21] = "Panorama",
    [41] = "Ayuntamiento",
    [45] = "Binco",
    [30] = "LSPD",
    [36] = "DMV",
    [54] = "Gimnasio",
    [55] = "Gasolinera",
    [52] = "Banco",
    [47] = "Pesca",
    [56] = "Concesionario de autos",
    [63] = "Pay 'n' Spray",
    [32] = "Mi propiedad",
    [40] = "Trabajo",
    [51] = "Trabajo",
    [58] = "Alquiler de vehículos",
    [34] = "Alquiler de scooters",
}

-- VARIABILIZED NAMES ETC FOR THE PHONE, EASIER TRANSLATION. START

--SETTINGS PAGE START
securitySettingsTitleText = "Seguridad"
wallpaperSettingsTitleText = "Fondo de pantalla"
ringtoneSettingsTitleText = "Tonos de llamada"
messagetoneSettingsTitleText = "Tonos de mensaje"
settingsTitleText = "Ajustes"
wallpaperURLText = "URL del fondo de pantalla:"
redRgbText = "Rojo RGB: (0-255)"
greenRgbText = "Verde RGB: (0-255)"
blueRgbText = "Azul RGB: (0-255)"
errorNotifText = "* ¡Error! *"

customWallpaperText = "Fondo de pantalla personalizado"

selectedWallpaperText = "Fondo de pantalla seleccionado:"
saveWallpaperText = "Guardar fondo de pantalla"

selectedMessageToneText = "Tonos de mensaje seleccionado:"
saveMessageToneText = "Guardar tono de mensaje"

selectedRingtoneText = "Tonos de llamada seleccionado:"
saveRingtoneText = "Guardar tono de llamada"
soundModeText = "Modo de sonido"

hideCallerIDText = "Ocultar identificador:"
--SETTINGS PAGE END

--SECURITY PAGE START
securityTitleText = "Seguridad"
pinCodeLabelText = "Código PIN:"
noPinText = "SIN PIN"
removePinText = "Eliminar PIN"
changePinText = "Cambiar PIN"
pinLengthText = "Debe tener 4 caracteres."
newPinCodeText = "Nuevo PIN:"
incorrectPinText = "PIN incorrecto"
pinTitleText = "PIN:"
--SECURITY PAGE END

--MAPS PAGE START
mapsTitleText = "Mapas"
--MAPS PAGE END

--WEATHER 
noSignalText = "Sin señal..."
nextForecastText = "Próximo pronóstico"
-- WEATHER END

--WALLET PAGE START
currentBalanceText = "Saldo actual:"
transactionsText = "Transacciones:"
transferText = "Transferir dinero:"
transferAmountText = "Cantidad:"
transferAccNumberText = "Número de cuenta:"
transferMoneyText = "Transferir dinero"
bankTransferConfirmText = "El Banco Maze de Los Santos no se hace responsable de a quién y a dónde envía su dinero. Al transferir dinero a otra cuenta, acepta que esta operación es permanente."
selectAccText = "Seleccionar cuenta:"
viewOtherText = "Ver otras cuentas"
currencyText = exports["global"]:getCurrencyCharacter() -- Este parece ser un valor exportado desde otro lugar en el código
transferReferenceText = "Referencia:"
--WALLET PAGE END

--NOTES PAGE START
notesTitleText = "Notas"
createNoteText = "Crear nota"
editNoteText = "Editar nota"
saveNoteText = "Guardar nota"
deleteNoteText = "Eliminar nota"
--NOTES PAGE END

--PHONE PAGE START
phoneTitleText = "Teléfono"
		phoneNumberAreaCode = "(555)-"
	--PHONE PAGE END
	
--PHONE PAGE START
messagesTitleText = "Mensajes"
newMessageText = "Nuevo mensaje"
phoneNumberMessageText = "Número de teléfono:"
receivedMessageText = "Recibido"
receivedFromMessageText = "Recibido de"
sentMessageText = "Enviado"
sentByMessageText = "Enviado por"
incomingCallText = "Llamada entrante"
callingText = "Llamando"
lineBusyText = "Línea ocupada"
callEndedText = "Llamada finalizada"
callDisconnectedText = "Llamada desconectada"
hiddenNumberText = "Número oculto"
callHistoryTitleText = "Historial de llamadas"
inText = "↑"
outText = "↓"
--PHONE PAGE END

--HEALTH PAGE START
healthTitleText = "Salud"
hitpointsText = "Puntos de vida"
armorText = "Armadura"
--HEALTH PAGE END

--CONTACTS PAGE START
contactsTitleText = "Contactos"
myNumberText = "Mi número:"
newContactTitleText = "Nuevo contacto"
editContactTitleText = "Editar contacto"
newContactNameText = "Nombre del contacto:"
newContactNumberText = "Número de teléfono:"
newContactNote = "Nota del contacto:"
saveContactText = "Guardar contacto"
deleteContactText = "Eliminar contacto"
alreadySavedNumberText = "¡El número ya está guardado!"
--CONTACTS PAGE END

--PHONEBOOK PAGE START
phonebookTitleText = "Directorio telefónico"
--PHONEBOOK PAGE END

--ADVERTS PAGE START
advertsTitleText = "Mercado"
viewAdvertTitleText = "Ver anuncio"
fetchingAdvertsText = "Obteniendo anuncios..."
postAdvertTitleText = "Publicar anuncio"
editAdvertTitleText = "Editar anuncio"
advertSettingsTitleText = "Configuración de anuncios"

advertTitleText = "Título:"
advertPriceText = "Precio: ("..currencyText..")"
advertDescText = "Descripción:"
advertPhotoText = "Foto: (URL 128x128px)"
advertTypeText = "Tipo:"
checkAdvertText = "Ver anuncio"
postAdvertText = "Publicar anuncio"
editAdvertText = "Editar anuncio"
deleteAdvertText = "Eliminar anuncio"
maxAdvertsText = "¡Has superado el número máximo de anuncios!\n\nElimina un anuncio si deseas crear uno nuevo."
oocUsernameText = "Nombre de usuario OOC:"
phoneAdText = "Número:"
postedByText = "Publicado por:"
postedDateText = "Fecha de publicación:"
--ADVERTS PAGE END

--OTHER PAGES
postNewsTitleText = "Publicar artículo"
newsFirstTimeText = "¡Hola, parece que es tu primera vez aquí!\n\nPor favor, configura un username:"
newsTitleText = "Título:"
newsPriceText = "Precio: ("..currencyText..")"
newsDescText = "Descripción:"
newsPhotoText = "Foto: (URL, relación de aspecto 16:9)"
newsTypeText = "Tipo:"
checkNewsText = "Ver artículo"
postNewsText = "Publicar artículo"
editNewsText = "Editar artículo"
newsArticleText = "Artículo de noticias"

phoneScaleText = "Escala del teléfono"

--/AME'S, NOTIFICATIONS ETC FOR PHONE START
pullPhoneOutText = "saca su teléfono."
pullPhoneOutText2 = "saca su %s."
putsPhoneAwayText = "guarda su teléfono."
putsPhoneAwayText2 = "guarda su %s."
turnPhoneOnText = "enciende su teléfono."
turnPhoneOffText = "apaga su teléfono."
sendTextMessageText = "envía un mensaje de texto."
receiveTextMessageText = "recibe un mensaje de texto."
startCallingText = "inicia una llamada telefónica."
startRingingText = "empieza a sonar su teléfono."
answerCallText = "contesta una llamada."
endCallText = "finaliza una llamada."
phoneIsCallingText = "¡Tu teléfono con el número"
phoneIsCalling2Text = "¡está llamando!"
pTalkText = "[TELÉFONO]"
loudSpeakerText = "[ALTAVOZ]"
radioChatText = "[RADIO]"
--/AME'S, NOTIFICATIONS ETC FOR PHONE END

--UPDATE V2.0 FIX:
advertOutputText = "ANUNCIO"
advertFirstTimeText = "¡Hola, parece que es tu primera vez aquí!\n\nPorfavor, configura un usuario:"
changeLaterText = "¡No podrás cambiar esto más adelante!"
saveUsernameText = "Guardar nombre de usuario"
welcomeBackText = "Bienvenido de nuevo,"
thereCurrentlyText = "Actualmente hay"
youCurrentlyHaveText = "Actualmente tienes"
welcomeJobCentreText = "¡Bienvenido al Centro de Empleo, esperamos que encuentres lo que estás buscando!"
activeListingsText = "listados activos."
otherAdvertsTitleText = "Otros anuncios:"
propertyAdvertsTitleText = "Anuncios de propiedades:"
vehicleAdvertsTitleText = "Anuncios de vehículos:"
checkWallpaperText = "Ver fondo de pantalla"
saveWallpaperText = "Guardar fondo de pantalla"
homeTabText = "Inicio"
propertyTabText = "Propiedades"
vehiclesTabText = "Vehículos"
otherTabText = "Otros"
crimesTabText = "Delitos"
eventsTabText = "Eventos"

personalTabText = "Personal"
businessTabText = "Negocios"
transferTabText = "Transferir"

selectAccountText = "Seleccionar una cuenta"

newsOutputText = "NOTICIAS"
latestNewsText = "Últimas noticias:"
editNewsTitleText = "Editar noticia"
editNewsText = "Editar noticia"
deleteNewsText = "Eliminar noticia"

caseSettingsTitleText = "Seleccionar un caso"
buyCaseText = "Comprar caso"
caseCost = 5

darkMarketTitleText = "Mercado negro"
listingsTabText = "Listados"
messagesTabText = "Mensajes"
gunsCategoryText = "Armas"
drugsCategoryText = "Drogas"
otherCategoryText = "Otros"
allCategoryText = "Todos"
darkMarketLoginInfoText = "Por favor, inicia sesión con tu nombre de usuario y contraseña."
darkMarketRegisterInfoText = "O regístrate usando el botón de abajo."
darkMarketUsernameText = "Nombre de usuario:"
darkMarketPasswordText = "Contraseña:"
darkMarketLoginText = "Iniciar sesión"
darkMarketRegisterText = "Registrarse"
darkMarketPostText = "Publicar listado"
darkDeleteListingText = "Eliminar listado"
selectCategoryText = "Seleccionar una categoría"
darkAdNameText = "Anuncio"
darkMessagerText = "Usuario"
darkMessagerMessageText = "Mensaje"
darkRegisterTitleText = "Registrarse"
darkMarketRegisterInfoPageText = "Por favor, introduce un nombre de usuario y contraseña que recuerdes. Estos no se pueden recuperar."

appInstallText = "Instalar"
appUninstallText = "Desinstalar"
		
-- VARIABILIZED NAMES ETC FOR THE PHONE, EASIER TRANSLATION. END

-- Global functions
function isLeapYear(year)
    if year then year = math.floor(year)
    else year = getRealTime().year + 1900 end
    return ((year % 4 == 0 and year % 100 ~= 0) or year % 400 == 0)
end

function getTimestamp(year, month, day, hour, minute, second)
    -- initiate variables
    local monthseconds = { 2678400, 2419200, 2678400, 2592000, 2678400, 2592000, 2678400, 2678400, 2592000, 2678400, 2592000, 2678400 }
    local timestamp = 0
    local datetime = getRealTime()
    year, month, day = year or datetime.year + 1900, month or datetime.month + 1, day or datetime.monthday
    hour, minute, second = hour or datetime.hour, minute or datetime.minute, second or datetime.second
    
    -- calculate timestamp
    for i=1970, year-1 do timestamp = timestamp + (isLeapYear(i) and 31622400 or 31536000) end
    for i=1, month-1 do timestamp = timestamp + ((isLeapYear(year) and i == 2) and 2505600 or monthseconds[i]) end
    timestamp = timestamp + 86400 * (day - 1) + 3600 * hour + 60 * minute + second
    
    timestamp = timestamp - 3600 --GMT+1 compensation
    if datetime.isdst then timestamp = timestamp - 3600 end
    
    return timestamp
end

function getATimeStamp()
	local time = getRealTime()
	local hours = time.hour
	local minutes = time.minute
	local seconds = time.second

    local monthday = time.monthday
	local month = time.month
	local year = time.year

    local formattedTime = string.format("%02d-%02d %02d:%02d", month + 1, monthday, hours, minutes)
	return formattedTime
end

local extensions = { 
	[".jpg"] = true,
	[".png"] = true,
}

function isURLValid(url)
	local url = url:lower()
	local _extensions = ""
	
	for extension, _ in pairs ( extensions ) do
		if _extensions ~= "" then
			_extensions = _extensions .. ", " .. extension
		else
			_extensions = extension
		end
		
		if string.find ( url, extension, 1, true ) then
			return true
		end
	end
	
	return false, "La extensión de imagen es invalida. Extensiones validas: " .. _extensions
end

function table.reverse(t) 
    local reversedTable = {} 
    local itemCount = #t  
    for k, v in ipairs(t) do 
        reversedTable[itemCount + 1 - k] = v  
    end 
    return reversedTable  
end 

alphabetSortFunc = [[
	local arg = {...}
	local a = arg[1]
	local b = arg[2]
	local column = dgsElementData[self].sortColumn
	local texta,textb = a[column][1],b[column][1]
	return texta < textb
]]

function getPhoneTime()
	local hour, minute = getTime()
	
	return string.format("%02d:%02d", hour, minute)
end