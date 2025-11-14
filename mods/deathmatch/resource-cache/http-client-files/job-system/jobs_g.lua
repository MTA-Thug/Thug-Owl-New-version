function getJobTitleFromID(jobID)
	if (tonumber(jobID)==1) then
		return "Operador de camiones"
	elseif (tonumber(jobID)==2) then
		return "Operador de taxi"
	elseif (tonumber(jobID)==3) then
		return "Operador de autobús"
	elseif (tonumber(jobID)==4) then
		return "Sanidad de calles"
	elseif (tonumber(jobID)==5) then
		return "Mecánico"
	elseif (tonumber(jobID)==6) then
		return "Cerrajero"
	elseif (tonumber(jobID)==7) then
		return "Repartidor de pizza"
	elseif (tonumber(jobID)==8) then
		return "Minero"
	else
		return "Desempleado"
	end
end