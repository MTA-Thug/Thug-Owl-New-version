function attachTrailer(theTruck)
	if theTruck then
		setElementData(source, "towed:by", theTruck)
	end
end
addEventHandler("onTrailerAttach", getRootElement(), attachTrailer)

function detachTrailer(theTruck)
	setElementData(source, "towed:by", nil)
end
addEventHandler("onTrailerDetach", getRootElement(), detachTrailer)