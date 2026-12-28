-- Deterministic two-seat duel. Keep each instance on the server.
local Duel = {}

local function integer(x, low, high)
    return type(x) == "number" and x >= low and x <= high and x % 1 == 0
end

local function player(cards, deck)
    assert(type(deck) == "table" and #deck >= 1 and #deck <= 100, "invalid deck size")
    local pile = {}
    local count = 0
    for i, id in pairs(deck) do
        assert(integer(i, 1, #deck), "deck must be a dense array")
        assert(type(id) == "string" and cards[id], "unknown card")
        count = count + 1
        pile[i] = id
    end
    assert(count == #deck, "deck has gaps")
    return {hp = 20, mana = 0, cap = 0, hand = {}, pile = pile, nextCard = 1, fatigue = 0}
end

local function draw(p)
    local id = p.pile[p.nextCard]
    if id then
        p.nextCard = p.nextCard + 1
        p.hand[#p.hand + 1] = id
    else
        p.fatigue = p.fatigue + 1
        p.hp = math.max(0, p.hp - p.fatigue)
    end
end

function Duel.new(definitions, first, second)
    local cards = {}
    for id, card in pairs(definitions) do
        assert(type(id) == "string" and type(card) == "table", "invalid definition")
        local damage, heal = card.damage or 0, card.heal or 0
        assert(integer(card.cost, 0, 10) and integer(damage, 0, 20)
            and integer(heal, 0, 20), "invalid card stats")
        cards[id] = {cost = card.cost, damage = damage, heal = heal}
    end
    local players = {player(cards, first), player(cards, second)}
    local active, revision, winner = 1, 0, nil
    local function startTurn()
        local p = players[active]
        p.cap = math.min(10, p.cap + 1)
        p.mana = p.cap
        draw(p)
        if p.hp == 0 then winner = 3 - active end
    end
    startTurn()

    local match = {}
    function match:act(seat, expected, action, slot)
        if winner then return false, "finished" end
        if seat ~= active then return false, "wrong_turn" end
        if expected ~= revision then return false, "stale" end
        local p, enemy = players[seat], players[3 - seat]
        if action == "play" then
            if not integer(slot, 1, #p.hand) then return false, "bad_slot" end
            local card = cards[p.hand[slot]]
            if p.mana < card.cost then return false, "mana" end
            table.remove(p.hand, slot)
            p.mana = p.mana - card.cost
            p.hp = math.min(20, p.hp + card.heal)
            enemy.hp = math.max(0, enemy.hp - card.damage)
            if enemy.hp == 0 then winner = seat end
        elseif action == "pass" then
            active = 3 - active
            startTurn()
        else
            return false, "bad_action"
        end
        revision = revision + 1
        return true
    end

    function match:view(seat)
        assert(seat == 1 or seat == 2, "invalid seat")
        local out = {active = active, revision = revision, winner = winner, players = {}, hand = {}}
        for i, p in ipairs(players) do
            out.players[i] = {hp = p.hp, mana = p.mana, cap = p.cap,
                handSize = #p.hand, remaining = #p.pile - p.nextCard + 1, fatigue = p.fatigue}
        end
        for i, id in ipairs(players[seat].hand) do out.hand[i] = id end
        return out
    end
    return match
end

return Duel
