
--[[   
                                                   
███████ ██████   ██████   ██████  ██   ██ ██    ██ 
██      ██   ██ ██    ██ ██    ██ ██  ██   ██  ██  
███████ ██████  ██    ██ ██    ██ █████     ████   
     ██ ██      ██    ██ ██    ██ ██  ██     ██    
███████ ██       ██████   ██████  ██   ██    ██    
                                                   
                                                                                                         
                                                   
]]  



local id = 201

addEventHandler('onClientResourceStart', resourceRoot, function() 
    engineImportTXD(engineLoadTXD('skin.txd'), id) 
    engineReplaceModel(engineLoadDFF('skin.dff'), id)
end)