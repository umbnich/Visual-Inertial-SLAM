-- Applica alla nemesi statistiche, effetti e abilita'.
local G = require('adapter_zc.gioco')
local M = {}
local function carica(p)
    local c = G.prova(StaticFindObject, p)
    if not G.valido(c) then G.prova(LoadAsset, p); c = G.prova(StaticFindObject, p) end
    return G.valido(c) and c or nil
end
function M.crea(D, log)
    local X = {}
    local function insieme_vita(a)
        local asc, r = G.asc(a), nil
        if asc then G.prova(function() asc.SpawnedAttributes:ForEach(function(_, e)
            local s = e:get()
            if G.classe(s):find('HealthSet', 1, true) and not G.classe(s):find('Environment', 1, true) then r = s; return true end
        end) end) end
        return r
    end
    local function somma(set, campo, v)
        local ok, e = pcall(function()
            local x = set[campo]; x.BaseValue = x.BaseValue + v; x.CurrentValue = x.CurrentValue + v
        end)
        if not ok then log('Statistica non modificata:', campo, e) end
        return ok
    end
    function X.piu_vita(a, quota)
        local _, max = G.vita(a); local set = insieme_vita(a)
        if not (max and set) then log('Vita non modificabile'); return false end
        local v = math.floor(max * quota + 0.5)
        return somma(set, 'MaxHealth', v) and somma(set, 'Health', v)
    end
    function X.abilita(a, lista)
        local asc, n, ha = G.asc(a), 0, {}
        if not asc then return 0 end
        for _, p in ipairs(G.abilita(a)) do ha[p] = true end
        for _, p in ipairs(lista or {}) do
            local c = not ha[p] and carica(p)
            if c and pcall(function() asc:K2_GiveAbility(c, 1, -1) end) then n = n + 1 elseif not ha[p] then log('Abilita non assegnata:', p) end
        end
        return n
    end
    local function effetti(a, lista)
        local asc, n = G.asc(a), 0
        for _, p in ipairs(asc and lista or {}) do
            local c = carica(p)
            if c and pcall(function() asc:BP_ApplyGameplayEffectToSelf(c, 1.0, asc:MakeEffectContext()) end) then n = n + 1
            else log('Effetto non applicato:', p) end
        end
        return n
    end
    function X.applica(n, attore, K, solo_corazza)
        for _, c in ipairs(n.contromisure) do
            if not solo_corazza or c == 'corazza' then
                local d, i, e = D.contromisure[c], K.intensita(n, c), D.effetti_gioco[c]
                if d.vita then X.piu_vita(attore, d.vita * i) end
                if d.riduzione_danno then
                    local s = insieme_vita(attore); if s then somma(s, 'FlatDamageReduction', d.riduzione_danno * i) end
                end
                local f, b = effetti(attore, e.effetti), X.abilita(attore, e.abilita)
                log('Contromisura:', d.nome, '| intensita', i, '| effetti', f, '| abilita', b)
                if c ~= 'corazza' and f + b == 0 then log('  -> solo vita extra: manca il percorso in data/effetti_gioco.lua') end
            end
        end
    end
    -- Guardie e squadra: nemici gia' presenti, i piu' vicini, rinforzati e rinominati.
    function X.scorta(n, attore, nemici, quanti, quota)
        local p0 = G.prova(function() return attore:K2_GetActorLocation() end); if not p0 then return 0 end
        local l, chi = {}, G.percorso(attore)
        for _, a in ipairs(nemici) do
            local p = G.percorso(a) ~= chi and G.prova(function() return a:K2_GetActorLocation() end)
            if p then l[#l + 1] = { a = a, d = (p.X - p0.X) ^ 2 + (p.Y - p0.Y) ^ 2 } end
        end
        table.sort(l, function(x, y) return x.d < y.d end)
        local fatti = 0
        for i = 1, math.min(quanti, #l) do
            G.imposta_nome(l[i].a, 'Guardia di ' .. n.nome:match('^%S+')); X.piu_vita(l[i].a, quota); fatti = fatti + 1
        end
        log('Scorta:', fatti, 'su', quanti)
        return fatti
    end
    -- Consegna un oggetto gia' esistente nel gioco (arma unica).
    function X.consegna(p)
        local o, s, gi = carica(p), G.prova(StaticFindObject, '/Script/Bruno.Default__BrunoGameStatics'), G.prova(FindFirstOf, 'BrunoRosterManager')
        if not (o and G.valido(s) and G.valido(gi)) then log('Arma unica non consegnata:', p); return false end
        return pcall(function() s:GrantItem(gi, o, 1) end)
    end
    return X
end
return M
