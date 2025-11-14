--[[   
                                                   
███████ ██████   ██████   ██████  ██   ██ ██    ██ 
██      ██   ██ ██    ██ ██    ██ ██  ██   ██  ██  
███████ ██████  ██    ██ ██    ██ █████     ████   
     ██ ██      ██    ██ ██    ██ ██  ██     ██    
███████ ██       ██████   ██████  ██   ██    ██    
                                                   
                                                                                                         
                                                   
]]                                                   

addEventHandler('onClientResourceStart',resourceRoot,function () 
txd = engineLoadTXD( 'entregas.txd' ) 
engineImportTXD( txd, 468 ) 
dff = engineLoadDFF('wayfarer.dff', 468) 
engineReplaceModel( dff, 468 )
end)
