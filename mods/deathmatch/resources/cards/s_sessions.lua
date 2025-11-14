-- manage all playing card "sessions"
-- a session, for where this script is concerned, is play session with a single host and multiple participatns.
local sessions = {}
local joined_seat_ids = 0

local function triggerSessionEvent(session, eventName, ...)
    for player, _ in pairs(session.players) do
        triggerClientEvent(player, eventName, ...)
    end
end

-- remove the player from any active session
function leaveSession(player)
    local session = sessions[player]
    if not session then return end

    if session.host == player then
        triggerSessionEvent(session, "cards:session_closed", resourceRoot)

        for p, _ in pairs(session.players) do
            sessions[p] = nil
        end

        triggerEvent("sendAme", player, "guarda su " .. session.item.name .. ".", 255, 51, 102)
    else
        session.players[player] = nil
        session.seats[player] = nil

        sessions[player] = nil

        triggerSessionEvent(session, "cards:player_left_session", resourceRoot, player, session.seats)
    end
end

addEvent("cards:leave_session", true)
addEventHandler("cards:leave_session", root, function() leaveSession(client or source) end)
addEventHandler("onPlayerQuit", root, function() leaveSession(source) end)

-- Solo nos importa si el jugador ha dejado su último mazo de cartas de ese tipo
addEvent("cards:leave_session_if_host")
addEventHandler("cards:leave_session_if_host", root, function(itemValue)
    local session = sessions[source]
    if session and session.host == source and session.item.value == (itemValue or 1) then
        leaveSession(source)
    end
end)

-- Unirse a una sesión existente
function joinSession(player, host)
    leaveSession(player)

    local session = sessions[host]
    if not session then
        return false, "El jugador no está organizando una sesión"
    end

    -- Asigna un asiento; no lo disminuimos, al final eso no importa a menos que juegues millones de juegos
    joined_seat_ids = joined_seat_ids + 1
    session.seats[player] = { joined_seat_ids, player }

    -- Envía a todos los jugadores actuales una notificación de que el jugador se unió
    triggerSessionEvent(session, "cards:player_join_session", resourceRoot, player, joined_seat_ids)

    -- Mano vacía
    session.players[player] = {}

    -- Sincroniza el estado actual del juego
    sessions[player] = session
    triggerClientEvent(player, "cards:setup_session", resourceRoot, { players = session.players, host = host, seats = session.seats, deck_left = session.deck_left })
    return true
end

addEvent("cards:invite_player", true)
addEventHandler("cards:invite_player", root, function(playerToInvite)
    client = client or source
    if not isElement(playerToInvite) then return end

    -- ¿Estamos organizando la sesión?
    local session = sessions[client]
    if not session or session.host ~= client then return end

    if not sessions[playerToInvite] then
        if joinSession(playerToInvite, client) then
            -- Se unió exitosamente
        else
            outputChatBox("No se pudo invitar a " .. getPlayerName(playerToInvite):gsub("_", " ") .. ".", client, 255, 0, 0)
        end
    else
        outputChatBox(getPlayerName(playerToInvite):gsub("_", " ") .. " ya está jugando.", client, 255, 0, 0)
    end
end)

-- El jugador hizo clic en un mazo de cartas
function openCardDeck(player, itemValue, itemName)
    leaveSession(player)

    itemName = itemName or "mazo de cartas"
    itemValue = itemValue or 1

    triggerEvent("sendAme", player, "abre su " .. itemName .. ".", 255, 51, 102)

    local session = {
        host = player,
        item = { name = itemName, value = itemValue },

        -- Los jugadores tienen una mano
        players = { [player] = {} },

        -- Orden de los asientos para los jugadores: cartas en la mesa, luego el anfitrión siempre se sienta primero
        seats = {
            [player] = { -1, player }
        },
        deck_count = math.max(1, exports['item-system']:countItems(player, 77, itemValue)),
        game = decks[itemValue] or decks['default']
    }
    shuffleCards(session)

    sessions[player] = session

    -- Sincroniza el estado inicial de las cartas
    triggerClientEvent(player, "cards:setup_session", resourceRoot, { players = session.players, host = player, seats = session.seats, deck_left = session.deck_left })
end

-- Baraja un mazo de cartas
function shuffleCards(session)
    local deck_count = session.deck_count
    local deck = {}

    -- Asegúrate de no añadir cartas que aún estén en juego (realismo, etc.)
    local cards_in_play = {}
    for _, cards in pairs(session.players) do
        for _, v in ipairs(cards) do
            local card = v.card
            cards_in_play[card] = (cards_in_play[card] or 0) + 1
        end
    end

    -- Construye una copia del mazo
    for _, card in ipairs(session.game.cards) do
        -- Inserta deck_count cartas de este tipo
        for i = 1, deck_count do
            local in_play = cards_in_play[card] or 0
            if in_play > 0 then
                cards_in_play[card] = in_play - 1
            else
                cards_in_play[card] = nil
                table.insert(deck, card)
            end
        end
    end

    local shuffled_deck = {}
    while #deck > 0 do
        local id = math.random(1, #deck)
        table.insert(shuffled_deck, deck[id])
        table.remove(deck, id)
    end

    session.card_pile = shuffled_deck
    session.next_card_to_draw = 1
    session.deck_left = #session.card_pile
end

function playerShuffleCards()
    local session = sessions[client]
    if session and session.host == client then
        shuffleCards(session)

        triggerEvent("sendAme", client, "baraja su " .. session.item.name .. ".", 255, 51, 102)
        triggerSessionEvent(session, "cards:shuffled", resourceRoot, session.deck_left)
    end
end

addEvent("cards:shuffle", true)
addEventHandler("cards:shuffle", resourceRoot, playerShuffleCards)

-- Dibuja una carta del mazo
function drawCard(session)
    local deck = session.card_pile
    local card = deck[session.next_card_to_draw]
    if card then
        session.next_card_to_draw = session.next_card_to_draw + 1
        session.deck_left = session.deck_left - 1
        return card
    else
        return false, 'El mazo de cartas está vacío'
    end
end

-- Reparte una carta a un jugador
function dealCard(dealt_to, shown)
    local session = sessions[client]
    if session and session.host == client and session.players[dealt_to] and #session.players[dealt_to] < MAX_CARDS then
        local card, error = drawCard(session)
        if card then
            table.insert(session.players[dealt_to], { card = card, shown = shown })
            triggerSessionEvent(session, "cards:dealt_card", resourceRoot, dealt_to, { card = card, shown = shown }, session.deck_left)

            local cardName = "carta boca abajo"
            if shown then
                cardName = card.label
            end

            if dealt_to == client then
                triggerEvent("sendAme", client, "toma una " .. cardName .. ".", 255, 51, 102)
            else
                triggerEvent("sendAme", client, "reparte una " .. cardName .. " a " .. getPlayerName(dealt_to):gsub("_", " ") .. ".", 255, 51, 102)
            end
        else
            outputChatBox("Tu mazo está vacío, barájalo antes de repartir más cartas.", client, 255, 0, 0)
        end
    end
end

addEvent("cards:deal_card", true)
addEventHandler("cards:deal_card", resourceRoot, dealCard)

-- Inicia un nuevo juego
function newGame()
    local session = sessions[client]
    if session and session.host == client then
        for player, _ in pairs(session.players) do
            session.players[player] = {}
        end

        triggerEvent("sendAme", client, "pone todas las cartas en la pila de descarte.", 255, 51, 102)
        triggerSessionEvent(session, "cards:started_new_game", resourceRoot)
    end
end

addEvent("cards:new_game", true)
addEventHandler("cards:new_game", resourceRoot, newGame)

-- Revela una carta o todas las cartas de la mano del jugador
function revealCard(card_no)
    local session = sessions[client]
    if session then
        local any = false
        local cards = session.players[client]

        if card_no then -- Queremos mostrar una sola carta
            local card = cards[card_no]
            if card and not card.shown then
                card.shown = true
                triggerEvent("sendAme", client, "revela una " .. card.card.label .. ".", 255, 51, 102)
                triggerSessionEvent(session, "cards:update_hand", resourceRoot, client, cards)
            end
        else -- Revelar todas las cartas
            local displayed_labels = {}
            for _, card in ipairs(cards) do
                if not card.shown then
                    card.shown = true
                    any = true
                end
                table.insert(displayed_labels, card.card.label)
            end

            if any then
                triggerEvent("sendAme", client, "revela sus cartas: " .. table.concat(displayed_labels, " ") .. ".", 255, 51, 102)
                triggerSessionEvent(session, "cards:update_hand", resourceRoot, client, cards)
            end
        end
    end
end

addEvent("cards:reveal", true)
addEventHandler("cards:reveal", resourceRoot, revealCard)
