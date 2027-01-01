-- Applica il ferito che cammina. Il passo ridotto tocca solo il valore corrente, mai quello di base:
-- cosi' non resta attaccato al personaggio dopo la missione.
local G, F = require('adapter_zc.gioco'), require('core.feriti')
local M = {}
function M.crea(D, log, dopo, finestra)
    local C, X, unita, letta, giro = D.feriti, {}, {}, -1, 0
    local function chiedi(nome, a)
        local s = G.prova(StaticFindObject, '/Script/BitReactorGame.Default__BitReactorGameStatics_Unit')
        if not G.valido(s) then return nil end
        return G.prova(function() return s[nome](s, a) end)
    end
    local function posto(a) local p = G.prova(function() return a:K2_GetActorLocation() end); return p and { x = p.X, y = p.Y, z = p.Z } end
    -- Rileggere tutti i personaggi costa: lo si fa di rado.
    local function aggiorna(m, subito)
        if not subito and os.time() - letta < 15 then return end
        letta = os.time()
        for _, a in ipairs(G.alleati(m)) do
            local p = G.percorso(a)
            if p and not (unita[p] and G.valido(unita[p].a)) then unita[p] = { a = a } end
        end
    end
    local function applica(p, u)
        local set = G.insieme(u.a, 'CombatSet'); local io = posto(u.a)
        if not (set and io) then log('Ferito: statistiche di combattimento non trovate', p); return nil end
        local altri = {}
        for q, v in pairs(unita) do
            if q ~= p and G.valido(v.a) then
                local z = posto(v.a); local vita = G.vita(v.a)
                if z then z.sano = not v.stato and (vita or 0) > 0; altri[#altri + 1] = z end
            end
        end
        local aiutato = F.accompagnato(io, altri, C.distanza_aiuto)
        local ok, r = pcall(function()
            local passo = set.MovementPerAP.CurrentValue
            if u.scritto and math.abs(passo - u.scritto) < 0.01 then passo = u.passo end   -- e' il nostro: riparti dall'originale
            u.passo = passo
            local l = F.limiti({ passo = passo, azioni = set.ActionPoints.CurrentValue, movimento = set.MovementActionPoints.CurrentValue }, aiutato, C)
            set.MovementPerAP.CurrentValue = l.passo; u.scritto = set.MovementPerAP.CurrentValue
            set.ActionPoints.BaseValue, set.ActionPoints.CurrentValue = l.azioni, l.azioni   -- il gioco li ridà a ogni turno
            if l.blocca then set.SpecialActionPoints.BaseValue, set.SpecialActionPoints.CurrentValue = 0, 0 end
            return l
        end)
        if not ok then log('Ferito: statistiche non modificate', r); return nil end
        log('FERITO', G.nome(u.a), '| passo', u.passo, '->', r.passo, '| accompagnato', aiutato, '| attacchi bloccati', r.blocca)
        return r
    end
    local function rendi_ferito(p, u)
        u.stato = 'ferito'
        local l = applica(p, u); if not l then return end
        giro = giro % #C.rialzato + 1
        local nome = G.nome(u.a)
        finestra.apri({ momento = 'ferito', titolo = (C.titolo:gsub('{nome}', function() return nome end)),
            testo = C.rialzato[giro] .. '\n\n' .. (l.blocca and C.effetto or C.effetto_parziale), scelte = {}, durata = 4500 }, function() end)
    end
    local function guarisci(u)
        if u.scritto and G.valido(u.a) then
            local set = G.insieme(u.a, 'CombatSet')
            G.prova(function() if math.abs(set.MovementPerAP.CurrentValue - u.scritto) < 0.01 then set.MovementPerAP.CurrentValue = u.passo end end)
        end
        u.stato, u.scritto, u.passo = nil, nil, nil
    end
    function X.battito(m)
        aggiorna(m)
        for p, u in pairs(unita) do
            if not G.valido(u.a) then unita[p] = nil
            else
                local giu, morto = chiedi('IsUnitDowned', u.a), chiedi('IsUnitDead', u.a)
                if giu ~= nil then
                    local nuovo, rialzato = F.passa(u.stato, giu == true, morto == true)
                    if nuovo == 'a_terra' and u.stato ~= 'a_terra' then log('A TERRA', G.nome(u.a)); guarisci(u) end
                    u.stato = nuovo
                    if rialzato then rendi_ferito(p, u) end
                elseif not X.avvisato then X.avvisato = true; log('Ferito: il gioco non dice chi e a terra') end
            end
        end
    end
    -- Il gioco ridà i punti a inizio turno: si aspetta un attimo, poi si riapplica.
    function X.turno()
        dopo(500, function()
            for p, u in pairs(unita) do if u.stato == 'ferito' and G.valido(u.a) then applica(p, u) end end
        end)
    end
    function X.fine() for _, u in pairs(unita) do guarisci(u) end; unita, letta = {}, -1 end
    -- Prova: rende ferito il primo operativo in campo; di nuovo, lo guarisce.
    function X.prova(m)
        aggiorna(m, true)
        local l = {}
        for p, u in pairs(unita) do
            if u.stato == 'ferito' then guarisci(u); log('PROVA ferito: guarito', G.nome(u.a), '(i punti tornano al prossimo turno)'); return end
            if not u.stato and G.valido(u.a) and (G.vita(u.a) or 0) > 0 then l[#l + 1] = p end
        end
        table.sort(l)
        if not l[1] then log('PROVA ferito: serve una missione con la tua squadra in campo'); return end
        rendi_ferito(l[1], unita[l[1]])
    end
    return X
end
return M
