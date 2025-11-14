loadstring(exports.dgs:dgsImportFunction())()

attachedPhones = {}

function replacePhone()
	phoneTXD = engineLoadTXD("files/phonemodel.txd")
	engineImportTXD(phoneTXD, 330)

	phoneDFF = engineLoadDFF("files/phonemodel.dff", 330)
	engineReplaceModel(phoneDFF, 330)
end
addEventHandler("onClientResourceStart", resourceRoot, replacePhone)