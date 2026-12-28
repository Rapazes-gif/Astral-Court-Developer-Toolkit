local Duel = script and require(script.Parent.Duel) or require("./Duel")
local cards = {spark={cost=1,damage=3}, bloom={cost=1,heal=2}, nova={cost=2,damage=20}}
local function run()
    local function invalid(deck) assert(not pcall(Duel.new,cards,deck,{"spark"})) end
    invalid({})
    invalid({"missing"})
    invalid({[2]="spark"})
    assert(not pcall(Duel.new,{a={cost=-1}},{"a"},{"a"}))
    local deck = {"spark","nova"}
    local m = Duel.new(cards,deck,{"bloom"})
    deck[2] = "spark"
    cards.spark.damage = 10
    local copy = m:view(1)
    copy.hand[1] = "nova"
    copy.players[1].hp = 0
    assert(m:view(1).hand[1]=="spark" and m:view(1).players[1].hp==20)
    assert(#m:view(2).hand==0 and m:view(2).players[1].hand==nil)
    local function reject(reason,...)
        local before = m:view(1)
        local ok, err = m:act(...)
        assert(not ok and err==reason,reason)
        assert(m:view(1).revision==before.revision)
    end
    reject("wrong_turn",2,0,"pass")
    reject("bad_action",1,0,"win")
    for _, slot in ipairs({0,1.5,"1",{},0/0}) do reject("bad_slot",1,0,"play",slot) end
    assert(m:act(1,0,"play",1))
    cards.spark.damage = 3
    assert(m:view(2).players[2].hp==17)
    reject("stale",1,0,"pass")
    assert(m:act(1,1,"pass"))
    assert(m:act(2,2,"play",1))
    assert(m:view(2).players[2].hp==19)
    assert(m:act(2,3,"pass"))
    assert(m:act(1,4,"play",1))
    assert(m:view(1).winner==1)
    reject("finished",1,5,"pass")
    m = Duel.new(cards,{"nova"},{"spark"})
    reject("mana",1,0,"play",1)
    for i=0,11 do assert(m:act(1+i%2,i,"pass")) end
    assert(m:view(2).winner==2 and m:view(1).players[1].hp==0)
    print("All duel checks passed")
    return true
end
return run()
