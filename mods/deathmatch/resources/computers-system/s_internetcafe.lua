addEvent("computers:on", true)
addEventHandler("computers:on", root,
	function()
		triggerEvent("sendAme",  client, "enciende la computadora.")
	end
)
