-- Arrivo della recluta alla base e tradimento in missione. Solo in fase 6.
local G = require('adapter_zc.gioco')
local R = {}
function R.crea(D, log, contromisure, aspetto)
    local X = {}
    local function cdo(p) local o = G.prova(StaticFindObject, p); return G.valido(o) and o or nil end
    function X.roster()
        local r = G.prova(FindFirstOf, 'BrunoRosterManager'); return G.valido(r) and r or nil
    end
    local function membri(r)
        local l = {}
        G.prova(function() r.RosterActors:ForEach(function(_, v) local a = v:get(); if G.valido(a) then l[#l + 1] = a end end) end)
        return l
    end
    function X.trova(nome) local r = X.roster(); for _, a in ipairs(r and membri(r) or {}) do if G.nome(a) == nome then return a end end end
    -- Restituisce true solo se la recluta e' davvero nel roster.
    function X.crea_recluta(n)
        local r = X.roster(); if not r then return false end
        if X.trova(n.nome) then return true end
        local l, classe = membri(r), nil
        if D.effetti_gioco.classe_recluta ~= '' then classe = G.prova(StaticFindObject, D.effetti_gioco.classe_recluta)
        elseif l[1] then classe = G.prova(function() return l[#l]:GetClass() end) end
        local s = cdo('/Script/Bruno.Default__BrunoRosterStatics')
        if not (G.valido(classe) and s) then log('Recluta: manca la classe o BrunoRosterStatics'); return false end
        log('Recluta: creo', n.nome, 'da', G.percorso(classe))
        local ok, a = pcall(function() return s:CreateAndRecruitCharacter(r, classe, { Source = 4 }, false, false) end)
        if not (ok and G.valido(a)) then log('Recluta: creazione fallita', a); return false end
        if not G.imposta_nome(a, n.nome) then log('Recluta: creata, ma il nome non si imposta') end
        return true
    end
    function X.prepara(n, attore)
        local dati = {}
        for _, p in ipairs(n.abilita or {}) do dati[#dati + 1] = p end
        for _, c in ipairs(n.contromisure) do for _, p in ipairs(D.effetti_gioco[c].abilita) do dati[#dati + 1] = p end end
        log('Recluta', n.nome .. ': abilita aggiunte', contromisure.abilita(attore, dati), 'su', #dati)
        if D.config.aspetto then aspetto.applica(n, attore, 1) end
    end
    function X.tradisci(attore)
        local t, s = G.prova(FindFirstOf, 'TacticalGameState'), nil
        if G.valido(t) then s = G.prova(function() return t.EnemyTeam end) end
        if not G.valido(s) then log('Tradimento: squadra nemica non trovata'); return false end
        local ok, e = pcall(function()
            t:PerformTeamSwitch({ Actors = { attore }, SwitchToTeam = s, bShouldAllowTemptyTeam = true, bShouldResetActionPoints = false })
        end)
        local passata = ok and G.squadra(attore) == G.percorso(s)
        log('Tradimento:', passata and 'riuscito' or 'non riuscito', ok and '' or e)
        return passata
    end
    return X
end
return R
