
addEventHandler('onClientResourceStart',resourceRoot,function () 
txd = engineLoadTXD ( "podnosnik_maly.txd" ) --Coloque o nome do TXD
engineImportTXD ( txd, 1958 ) --Coloque o ID do objeto que você quer modificar
col = engineLoadCOL ( "podnosnik_duzy.col" ) --Coloque o nome do arquivo COL
engineReplaceCOL ( col, 1958 ) --Coloque o ID do objeto que você quer modificar
dff = engineLoadDFF ( "podnosnik_duzy.dff", 0 ) --Coloque o nome do DFF e não mexa nesse 0
engineReplaceModel ( dff, 1958 ) --Coloque o ID do objeto que você quer modificar
engineSetModelLODDistance(1958, 180) --ID do objeto e a distância que ele irá carregar - distancia está como 500
end)

addEventHandler('onClientResourceStart',resourceRoot,function () 
txd = engineLoadTXD ( "podnosnik_maly.txd" ) --Coloque o nome do TXD
engineImportTXD ( txd, 1959 ) --Coloque o ID do objeto que você quer modificar
col = engineLoadCOL ( "podnosnik_maly.col" ) --Coloque o nome do arquivo COL
engineReplaceCOL ( col, 1959 ) --Coloque o ID do objeto que você quer modificar
dff = engineLoadDFF ( "podnosnik_maly.dff", 0 ) --Coloque o nome do DFF e não mexa nesse 0
engineReplaceModel ( dff, 1959 ) --Coloque o ID do objeto que você quer modificar
engineSetModelLODDistance(1959, 180) --ID do objeto e a distância que ele irá carregar - distancia está como 500
end)