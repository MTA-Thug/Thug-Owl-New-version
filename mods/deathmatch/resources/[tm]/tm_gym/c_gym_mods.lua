function replaceMods()
	engineImportTXD(engineLoadTXD("files/gym_weights.txd"), 2913)
	engineReplaceModel(engineLoadDFF("files/kmb_bpress.dff"), 2913, true)
	
	engineImportTXD(engineLoadTXD("files/gym_weights.txd"), 3071)
	engineReplaceModel(engineLoadDFF("files/kmb_dumbbell_r.dff"), 3071, true)
	
	engineImportTXD(engineLoadTXD("files/gym_weights.txd"), 3072)
	engineReplaceModel(engineLoadDFF("files/kmb_dumbbell_l.dff"), 3072, true)
	
	engineImportTXD(engineLoadTXD("files/gym_weights.txd"), 2916)
	engineReplaceModel(engineLoadDFF("files/kmb_dumbbell.dff"), 2916, true)
	
	engineImportTXD(engineLoadTXD("files/gym_weights.txd"), 2915)
	engineReplaceModel(engineLoadDFF("files/kmb_dumbbell2.dff"), 2915, true)
	
	engineImportTXD(engineLoadTXD("files/genintint_gym.txd"), 2630)
	engineReplaceModel(engineLoadDFF("files/gym_bike.dff"), 2630, true)
end
addEventHandler("onClientResourceStart", resourceRoot, replaceMods)