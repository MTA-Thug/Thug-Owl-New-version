function declineFriendRequest(targetPlayer)
	--outputChatBox(getPlayerName(source):gsub("_", " ") .. " declined your friend request.", targetPlayer, 255, 0, 0)
	outputChatBox(" Has rechazado la solicitud de amistad de ".. getPlayerName(targetPlayer):gsub("_", " ") ..".", source, 255, 0, 0)
end
addEvent("declineFriendSystemRequest", true)
addEventHandler("declineFriendSystemRequest", root, declineFriendRequest)
