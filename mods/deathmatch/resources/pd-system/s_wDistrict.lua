addEvent("weaponDistrict:doDistrict", true)

function weaponDistrict_doDistrict(name)
	exports["chat-system"]:districtIC(client, _, "Escucharías una serie de fuertes disparos de " .. name .. " resonando en los alrededores")
end

addEventHandler("weaponDistrict:doDistrict", root, weaponDistrict_doDistrict)