local Duel = script and require(script.Parent.Duel) or require("./Duel")
local cards = {bolt={cost=1,damage=5}}
local deck = {"bolt","bolt","bolt","bolt"}
local function benchmark(n)
    local start = os.clock()
    for _ = 1,n do
        local match = Duel.new(cards,deck,deck)
        for turn=0,6 do
            local seat = 1 + turn%2
            assert(match:act(seat,2*turn,"play",1))
            if turn < 6 then assert(match:act(seat,2*turn+1,"pass")) end
        end
        assert(match:view(1).winner==1)
    end
    local seconds = os.clock()-start
    print(string.format("%d matches, %.3f seconds, %.2f microseconds per match",n,seconds,1e6*seconds/n))
end
benchmark(10000)
return benchmark
